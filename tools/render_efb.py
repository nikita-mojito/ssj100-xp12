"""Render the actual EFB draw calls with its bundled bitmap font, outside XP."""
from pathlib import Path
import re
import sys
sys.path.insert(0,str(Path(__file__).parent/'.efb_test_deps'))
from PIL import Image,ImageDraw
from test_efb import runtime,ROOT
chars={}
for line in (ROOT/'Custom Avionics/font_2.fnt').read_text().splitlines():
    if line.startswith('char '):
        values={k:int(v) for k,v in re.findall(r'(\w+)=(-?\d+)',line)}
        chars[values['id']]=values
atlas=Image.open(ROOT/'Custom Avionics/font_2.png').convert('RGBA')
lua=runtime();g=lua.globals();v=g['values']
v['sim/flightmodel/position/latitude']=56.1729
v['sim/flightmodel/position/longitude']=92.4933
v['sim/flightmodel/weight/m_total']=40750
v['sim/flightmodel/weight/m_fuel_total']=5200
v['sim/time/zulu_time_sec']=27900
v['WF/loadMsg']=''
v['sim/aircraft/weight/acf_m_empty']=30723
v['screens/NumPas']=80;v['screens/CargoWT']=1600
v['screens/Distance']=900;v['screens/Alternative']=250
v['screens/Contingiency']=3;v['screens/Taxi']=12;v['screens/Apu']=20
v['WF/targetCG']=24
lua.execute((ROOT/'Custom Avionics/FW.lua').read_text())
g.update()
canvas=None
def rectangle(x,y,w,h,r,b,c,a=1):
    ImageDraw.Draw(canvas).rectangle((x,768-y-h,x+w,768-y),fill=tuple(int(max(0,min(1,k))*255) for k in (r,b,c)))
def text(font,x,y,s,r,b,c,scale=1):
    for ch in str(s):
        a=chars.get(ord(ch),chars.get(ord('?')))
        glyph=atlas.crop((a['x'],a['y'],a['x']+a['width'],a['y']+a['height']))
        glyph=glyph.resize((max(1,round(a['width']*scale)),max(1,round(a['height']*scale))))
        color=Image.new('RGBA',glyph.size,tuple(int(max(0,min(1,k))*255) for k in (r,b,c))+(255,))
        color.putalpha(glyph.getchannel('A'))
        canvas.alpha_composite(color,(round(x+a['xoffset']*scale),round(768-y-17*scale+a['yoffset']*scale)))
        x+=a['xadvance']*scale
g.drawRectangle=rectangle;g.drawText=text
lua.execute((ROOT/'Custom Avionics/efb.lua').read_text())
g.update()
out=ROOT/'docs/efb-preview';out.mkdir(parents=True,exist_ok=True)
for i,page in enumerate(['home','ofp','perf','load','ground','checklist','map','settings']):
    canvas=Image.new('RGBA',(1024,768))
    g.draw();g.onMouseDown(None,30,660-i*73,1);g.draw()
    canvas.save(out/(page+'.png'))
g.draw();g.onMouseDown(None,30,660-2*73,1);g.draw()
g.onMouseDown(None,430,620,1);g.draw()
canvas.save(out/'perf-landing.png')
print(out)
