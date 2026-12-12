from pathlib import Path
import sys
import tempfile
import unittest
from efb_data import airports, simbrief
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools/.efb_test_deps'))
from lupa.lua51 import LuaRuntime

def runtime():
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.execute('''
    values={} commands={} labels={}
    function globalPropertyf(n) return n end
    globalPropertys=globalPropertyf
    function get(n) return values[n] or 0 end
    function set(n,v) values[n]=v end
    function loadFont(n) return n end
    function drawRectangle(...) end
    function drawText(f,x,y,s,...) labels[#labels+1]=s end
    function findCommand(n) return n end
    function commandOnce(n) commands[#commands+1]=n end
    ''')
    lua.globals().panelDir=str(ROOT).replace('\\','/')
    return lua

class EFBTests(unittest.TestCase):
    def test_airport_parser_geometry_and_priority_inputs(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'apt.dat'
            p.write_text('I\n1200\n1 0 0 0 TEST Test Airport\n100 45 1 0 0 0 0 0 09 0 0 0 0 0 0 0 0 27 0 0.02\n120 Taxi line\n111 0 0\n112 0 0.001 0.0001 0.0011\n115 0 0.002\n1201 0 0 both 1\n1201 0 0.002 both 2\n1202 1 2 oneway taxiway A\n99\n')
            records=list(airports(p))
            self.assertEqual(len(records),1)
            self.assertEqual(records[0]['id'],'TEST')
            self.assertTrue(any(s.startswith('T ') for s in records[0]['rows']))
            self.assertIn('E 1 2 oneway taxiway A',records[0]['rows'])

    def test_simbrief_import_preserves_units_and_flags_mismatch(self):
        from io import BytesIO
        xml=b'<OFP><origin><icao_code>NFFN</icao_code></origin><destination><icao_code>NZAA</icao_code></destination><aircraft><icaocode>B789</icaocode></aircraft><params><units>lbs</units></params><text><plan_html>&lt;pre&gt;FULL PLAN&lt;br/&gt;NEXT LINE&lt;/pre&gt;</plan_html></text></OFP>'
        with tempfile.TemporaryDirectory() as d, patch('efb_data.DATA',Path(d)), patch('efb_data.urllib.request.urlopen',return_value=BytesIO(xml)):
            simbrief('123')
            text=(Path(d)/'ofp.txt').read_text()
            self.assertIn('AIRCRAFT MISMATCH: B789',text)
            self.assertIn('UNITS: lbs',text)
            self.assertIn('FULL PLAN\nNEXT LINE',text)

    def test_compile_active_lua(self):
        lua=runtime()
        compile=lua.eval('function(s) local f,e=loadstring(s); return f~=nil,e end')
        for p in [ROOT/'avionics.lua',*list((ROOT/'Custom Avionics').glob('*.lua'))]:
            ok,error=compile(p.read_text(encoding='utf-8-sig'))
            self.assertTrue(ok,f'{p}: {error}')

    def test_routing_one_way_and_unreachable(self):
        lua=runtime(); m=lua.execute((ROOT/'Custom Avionics/efb_map.lua').read_text())
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'airport.txt'
            p.write_text('N 1 0 0\nN 2 0 0.001\nN 3 0 0.002\nN 4 1 1\nE 1 2 oneway taxiway A\nE 2 3 twoway taxiway B\n')
            a=m.read(str(p))
            path,distance=m.route(a,'1','3')
            self.assertEqual(len(path),2);self.assertAlmostEqual(distance,222.39,places=1)
            self.assertIsNone(m.route(a,'3','1'))
            self.assertIsNone(m.route(a,'1','4'))
        self.assertEqual(m.clip(0,200,1100,200,150,130,995,615),(150,200,995,200))
        self.assertIsNone(m.clip(0,0,20,20,150,130,995,615))

    def test_pages_controls_and_ground_interlock(self):
        lua=runtime();g=lua.globals();v=g['values']
        v['sim/flightmodel/position/latitude']=56.1729
        v['sim/flightmodel/position/longitude']=92.4933
        v['WF/loadMsg']=''
        lua.execute((ROOT/'Custom Avionics/efb.lua').read_text())
        g.update()
        for i in range(8):
            g.draw();g.onMouseDown(None,30,660-i*73,1);g.draw()
        g.draw();g.onMouseDown(None,30,660-4*73,1);g.draw()
        g.onMouseDown(None,180,540,1)
        self.assertIsNone(v['elec/gpu1'])
        v['sim/flightmodel/failures/onground_any']=1
        v['sim/cockpit2/controls/parking_brake_ratio']=1
        g.draw();g.onMouseDown(None,180,540,1)
        self.assertEqual(v['elec/gpu1'],1)
        g.onMouseDown(None,30,660-3*73,1);g.draw()
        g.onMouseDown(None,535,610,1)
        self.assertEqual(v['screens/NumPas'],1)
        g.draw();g.onMouseDown(None,180,150,1)
        self.assertEqual(g.commands[1],'LOAD')
        v['WF/LOAD']=1.5
        g.draw();g.onMouseDown(None,180,150,1)
        self.assertEqual(len(g.commands),1) # Never invoke legacy unload on repeat click.
        g.draw();g.onMouseDown(None,950,25,1)
        self.assertEqual(v['efb/window_visible'],0)

if __name__=='__main__':
    unittest.main()
