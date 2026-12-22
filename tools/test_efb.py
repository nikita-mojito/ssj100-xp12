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
    function createGlobalPropertyf(n,v)
        if values[n]==nil then values[n]=v end
        return n
    end
    createGlobalPropertys=createGlobalPropertyf
    function logInfo(...) end
    function logWarning(...) end
    function registerCommandHandler(...) end
    function get(n)
        if type(n)=='boolean' then return n end
        return values[n] or 0
    end
    function set(n,v) values[n]=v end
    function defineProperty(n,v) if rawget(_G,n)==nil then _G[n]=v end end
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
            self.assertIn('H 0',records[0]['rows'])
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

    def test_native_ui_taxi_step_and_cancel_load_command(self):
        app=(ROOT/'plugins/SSJ100-95/ui/app.js').read_text(encoding='utf-8')
        plugin=(ROOT/'plugins/SSJ100-95/src/main.c').read_text(encoding='utf-8')
        self.assertIn("['Taxi time', 'Taxi', 5, 0, 60, 'min']",app)
        self.assertIn("name: 'CANCEL_LOAD'",app)
        self.assertIn('strcmp(name,"CANCEL_LOAD")==0',plugin)
        self.assertIn('XPLMSetDataf(g_b[B_LOAD].ref,0.0f)',plugin)
        self.assertNotIn("setData('load',0)",app)
        self.assertIn("perfNumber('WIND FROM', 'windDir', ops.windDir, 10",app)
        self.assertIn("Math.round(value / 10) * 10",app)
        self.assertIn('data-wb-field="${key}"',app)
        self.assertIn('async function updateWbField(target)',app)
        self.assertIn("key === 'NumPas' ? Math.floor(bounded)",app)
        self.assertIn("if (e.target.dataset.wbField) { await updateWbField",app)

    def test_onground_integer_dataref_and_interlock_diagnostics(self):
        app=(ROOT/'plugins/SSJ100-95/ui/app.js').read_text(encoding='utf-8')
        plugin=(ROOT/'plugins/SSJ100-95/src/main.c').read_text(encoding='utf-8')
        lua=(ROOT/'Custom Avionics/FW.lua').read_text(encoding='utf-8')
        self.assertIn('if (index==B_ONGROUND) return (float)XPLMGetDatai',plugin)
        self.assertIn('function groundDetails()',app)
        self.assertIn('Parking ${Number(sim.parking) > 0.5',app)
        self.assertIn('return value(B_ONGROUND)==1.0f && value(B_PARKING)>0.5f;',plugin)
        self.assertNotIn('value(B_GS)<0.5f',plugin)
        self.assertNotIn('Number(sim.gs) < 0.5',app)
        self.assertIn('local function canLoad()\n\treturn get(onground)==1\nend',lua)
        for removed in ['GS_LIMIT_MS','N1_LIMIT_PCT','get(ENGN)','get(ENGN2)','get(door1)','get(groundspeed)']:
            self.assertNotIn(removed,lua)

    def test_themes_runway_tora_and_real_checklist_assets(self):
        ui=ROOT/'plugins/SSJ100-95/ui'
        app=(ui/'app.js').read_text(encoding='utf-8')
        index=(ui/'index.html').read_text(encoding='utf-8')
        self.assertIn("return 'dark';",app)
        self.assertIn("a === 'theme-dark' || a === 'theme-light'",app)
        self.assertIn("if (a === 'perf-airport-load') return loadPerfAirport();",app)
        self.assertIn("a === 'perf-number'",app)
        self.assertIn('Geometry length is an estimate only',app)
        self.assertIn('function expandRunways(rows)',app)
        self.assertIn("call('probeTerrain'",app)
        self.assertIn('<script src="afm_data.js"></script>',index)
        self.assertIn('<script src="checklists.js"></script>',index)
        self.assertIn('window.EFB_CHECKLISTS', (ui/'checklists.js').read_text(encoding='utf-8'))

    def test_balance_slider_preserves_mass_and_seat_limits(self):
        lua=runtime()
        balance=lua.execute((ROOT/'Custom Avionics/efb_balance.lua').read_text())
        for target in [None,-50,0,50]:
            counts,masses,fwd,aft,met=balance.allocate(80,2000,target)
            self.assertEqual(sum(counts.values()),80)
            self.assertEqual(sum(masses.values()),80*95)
            self.assertAlmostEqual(fwd+aft,2000,places=5)
            self.assertGreaterEqual(fwd,0);self.assertLessEqual(fwd,1945)
            self.assertGreaterEqual(aft,0);self.assertLessEqual(aft,2255)
            for i,seats in enumerate([15,25,25,25,18],1):
                self.assertGreaterEqual(counts[i],0);self.assertLessEqual(counts[i],seats)

    def test_fw_cg_target_recalculation_and_datarefs(self):
        lua=runtime();g=lua.globals();v=g['values']
        v['sim/aircraft/weight/acf_m_empty']=30723
        v['screens/NumPas']=60;v['screens/CargoWT']=1000
        v['screens/Distance']=500;v['screens/Alternative']=100
        v['screens/Taxi']=10;v['screens/Apu']=10
        lua.execute((ROOT/'Custom Avionics/FW.lua').read_text())
        g.update()
        automatic=v['WF/towCG']
        self.assertGreater(automatic,0)
        v['WF/targetCG']=24
        g.update()
        self.assertAlmostEqual(v['WF/towCG'],24,places=1)
        self.assertEqual(v['WF/PW'],60*95)
        self.assertEqual(v['WF/CW'],1000)
        self.assertEqual(v['WF/cgTargetMet'],1)

    def test_afm_performance_tables_and_boundaries(self):
        lua=runtime()
        perf=lua.execute((ROOT/'Custom Avionics/efb_perf.lua').read_text())
        result=perf.takeoff(30000,1,18,1.0)
        self.assertEqual((result.vr,result.v2,result.v1,result.trim),(126,128,126,-1.1))
        result=perf.takeoff(45880,2,24,0.9)
        self.assertEqual((result.vr,result.v2,result.v1,result.trim),(139,142,125,-1.9))
        self.assertIsNone(perf.takeoff(24000,1,18,1.0).trim)
        self.assertIsNone(perf.trim(28000,1,30))
        self.assertIsNone(perf.takeoff(46000,1,20,1.0))
        self.assertEqual(perf.vref(40000,6),143)
        self.assertEqual(perf.vref(41000,6),145)
        self.assertEqual(perf.vref(24000,1),152)
        self.assertIsNone(perf.vref(48000,6))

    def test_avionics_has_no_sasl_popup_and_native_plugin_owns_window(self):
        source=(ROOT/'avionics.lua').read_text(encoding='utf-8-sig')
        self.assertNotIn('efbWindow = subpanel',source)
        self.assertNotIn('efb_window_logic{',source)
        self.assertNotIn('efb_bezel{',source)
        self.assertNotIn('efb{position=',source)
        plugin=(ROOT/'plugins/SSJ100-95/src/main.c').read_text(encoding='utf-8')
        for required in [
            '"SSJ100_EFB_TOGGLE"',
            '"SSJ100-95",g_toggle_command',
            'xplm_WindowContentTypeBrowser',
            'xplm_WindowPopOut',
            'XPLMWindowAddBrowserFunction',
            'XPLMWindowSetURL',
            'XPLMSetWindowTitle(g_window,"iLabs SSJ")',
            '"probeTerrain",browser_probe_terrain',
            'info.structSize=sizeof(info)',
            'XPLMProbeTerrainXYZ',
            'XPLMGetMagneticVariation',
        ]:
            self.assertIn(required,plugin)
        self.assertTrue((ROOT/'plugins/SSJ100-95/64/win.xpl').is_file())
        self.assertIn('startup must remain hidden',plugin)
        self.assertGreaterEqual(plugin.count('XPLMSetWindowIsVisible(g_window,0)'),2)
        for asset in ['index.html','styles.css','afm_data.js','logic.js','checklists.js','app.js']:
            self.assertTrue((ROOT/'plugins/SSJ100-95/ui'/asset).is_file())

if __name__=='__main__':
    unittest.main()
