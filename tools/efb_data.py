"""Build offline EFB airport data; optionally fetch the user's latest SimBrief OFP.
Usage: python tools/efb_data.py [--simbrief USERNAME_OR_ID]
Uses standard-library HTTPS only. No credentials are stored.
"""
from pathlib import Path
import argparse
import json
import os
import re
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'Custom Avionics/efb_data'

def atomic(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_suffix('.tmp')
    temp.write_text(text, encoding='utf-8')
    os.replace(temp, path)

def sources(xp):
    ini = xp / 'Custom Scenery/scenery_packs.ini'
    if ini.exists():
        for line in ini.read_text(encoding='utf-8-sig').splitlines():
            if line.startswith('SCENERY_PACK '):
                name = line[13:].strip()
                if name == '*GLOBAL_AIRPORTS*':
                    yield xp / 'Global Scenery/Global Airports/Earth nav data/apt.dat'
                else:
                    yield xp / name / 'Earth nav data/apt.dat'
    yield xp / 'Global Scenery/Global Airports/Earth nav data/apt.dat'

def airports(path):
    airport = None
    previous = first = None
    feature = None
    with path.open(encoding='utf-8', errors='replace') as f:
        for line in f:
            p = line.split()
            if not p:
                continue
            if p[0] in ('1', '16', '17', '99'):
                previous = first = None
                feature = None
                if airport:
                    yield airport
                airport = None
                if p[0] != '99' and len(p) >= 6:
                    airport = dict(id=p[4], name=' '.join(p[5:]), rows=[f'H {p[1]}'], lat=None, lon=None)
            elif airport:
                try:
                    if p[0] in ('110','120','130'):
                        feature = 'T' if p[0]=='120' else 'P'
                        previous = first = None
                    elif p[0] in ('111','112','113','114','115','116') and len(p)>=3 and feature:
                        node=(float(p[1]),float(p[2]),None)
                        if p[0] in ('112','114','116') and len(p)>=5:
                            node=(node[0],node[1],(float(p[3]),float(p[4])))
                        def segment(a,b):
                            # Incoming handle is reflected about the Bezier node.
                            c1=a[2] or a[:2]
                            c2=(2*b[0]-b[2][0],2*b[1]-b[2][1]) if b[2] else b[:2]
                            last=a[:2]
                            steps=8 if a[2] or b[2] else 1
                            for i in range(1,steps+1):
                                t=i/steps;u=1-t
                                point=tuple(u**3*a[j]+3*u*u*t*c1[j]+3*u*t*t*c2[j]+t**3*b[j] for j in (0,1))
                                airport['rows'].append(f'{feature} {last[0]:.7f} {last[1]:.7f} {point[0]:.7f} {point[1]:.7f}')
                                last=point
                        if previous:
                            segment(previous,node)
                        if first is None:
                            first=node
                        previous=node
                        if p[0] in ('113','114'):
                            segment(node,first)
                            previous=first=None
                        elif p[0] in ('115','116'):
                            previous=first=None
                    elif p[0] == '100' and len(p) >= 20:
                        a,b,c,d = map(float, (p[9],p[10],p[18],p[19]))
                        airport['lat'],airport['lon'] = a,b
                        airport['rows'].append(f'R {a} {b} {c} {d} {p[8]}/{p[17]}')
                    elif p[0] == '1201' and len(p) >= 5:
                        a,b = float(p[1]),float(p[2])
                        if airport['lat'] is None:
                            airport['lat'],airport['lon'] = a,b
                        airport['rows'].append(f'N {p[4]} {a} {b}')
                    elif p[0] == '1202' and len(p) >= 5:
                        airport['rows'].append('E '+ ' '.join(p[1:]))
                except ValueError:
                    continue
    if airport:
        yield airport

def build(xp):
    seen, index = set(), []
    for path in dict.fromkeys(sources(xp)):
        if not path.exists():
            continue
        print('Reading', path, flush=True)
        for a in airports(path):
            ident = a['id']
            if not re.fullmatch(r'[A-Za-z0-9_-]{1,16}',ident) or ident in seen:
                continue
            seen.add(ident) # Highest scenery priority wins, including empty overrides.
            if a['lat'] is None:
                continue
            name = a['name'].replace('|',' ')
            index.append(f"{ident}|{a['lat']}|{a['lon']}|{name}")
            atomic(DATA / 'airports' / (ident+'.txt'), '\n'.join(a['rows'])+'\n')
    atomic(DATA/'airports.txt','\n'.join(index)+'\n')
    atomic(DATA/'sources.json',json.dumps([str(p) for p in dict.fromkeys(sources(xp)) if p.exists()],indent=2))
    print(f'Indexed {len(index)} airports.')

def simbrief(user):
    key = 'userid' if user.isdigit() else 'username'
    url = 'https://www.simbrief.com/api/xml.fetcher.php?'+urllib.parse.urlencode({key:user})
    with urllib.request.urlopen(url, timeout=30) as response:
        data = response.read(12_000_001)
    if len(data)>12_000_000:
        raise ValueError('OFP response is too large')
    root = ET.fromstring(data)
    if not root.findtext('origin/icao_code'):
        raise ValueError('No SimBrief flight plan found for this user')
    lines = []
    aircraft=root.findtext('aircraft/icaocode') or ''
    if aircraft not in ('SU95','RRJ95'):
        lines.extend(['AIRCRAFT MISMATCH: '+aircraft+' / THIS EFB IS FOR SSJ-100',
                      'OFP VIEW ONLY - DO NOT USE THESE VALUES AS SSJ PERFORMANCE',''])
    for title,key in [('FLIGHT','general/flight_number'),('ORIGIN','origin/icao_code'),
        ('DESTINATION','destination/icao_code'),('ALTERNATE','alternate/icao_code'),
        ('AIRCRAFT','aircraft/icaocode'),('UNITS','params/units'),('BLOCK FUEL','fuel/plan_ramp'),
        ('ROUTE','general/route'),('DEPARTURE METAR','weather/orig_metar'),
        ('ARRIVAL METAR','weather/dest_metar')]:
        lines.append(title+': '+(root.findtext(key) or '--'))
    lines += ['', 'NAVIGATION LOG']
    for fix in root.findall('navlog/fix'):
        lines.append(' / '.join((fix.findtext(k) or '--') for k in ('ident','via_airway','altitude_feet','wind_dir','wind_spd')))
    text = root.findtext('text/plan_html') or ''
    import html
    text = re.sub(r'<br\s*/?>','\n',text,flags=re.I)
    text = html.unescape(re.sub('<[^>]+>','',text))
    lines += ['', 'FULL OFP', text]
    atomic(DATA/'ofp.txt','\n'.join(lines))
    print('Saved OFP. Press RELOAD in the EFB.')

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--xplane',type=Path,default=ROOT.parents[1])
    parser.add_argument('--simbrief')
    parser.add_argument('--ofp-only',action='store_true')
    args=parser.parse_args()
    if not args.ofp_only:
        build(args.xplane)
    if args.simbrief:
        simbrief(args.simbrief)
