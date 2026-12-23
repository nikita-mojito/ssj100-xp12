"""Lua 5.1 compilation and mocked-dataref regressions (not a flight test).
Install lupa into tools/.test_deps to run with the bundled Python.
"""
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools/.test_deps'))
from lupa.lua51 import LuaRuntime


def runtime():
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute('''
        values={}
        function globalPropertyf(n) return n end
        globalPropertyi=globalPropertyf
        globalPropertyd=globalPropertyf
        globalPropertys=globalPropertyf
        function get(n) return values[n] or 0 end
        function set(n,v) values[n]=v end
        function defineProperty(n,v) _G[n]=v end
        function createGlobalPropertyf(n,v) values[n]=v return n end
        createGlobalPropertyi=createGlobalPropertyf
        createGlobalPropertys=createGlobalPropertyf
        function loadSample(n) return n end
        function findCommand(n) return n end
        function registerCommandHandler(...) end
        function playSample(...) end
        function stopSample(...) end
        function commandOnce(...) end
        function logInfo(...) end
    ''')
    return lua

class AvionicsTests(unittest.TestCase):
    def test_compile_all_active_lua(self):
        lua=runtime()
        compile_chunk=lua.eval('function(s,n) local f,e=loadstring(s,n); return f~=nil,e end')
        paths=[ROOT/'avionics.lua', *sorted((ROOT/'Custom Avionics').glob('*.lua'))]
        for path in paths:
            with self.subTest(file=path.name):
                ok,error=compile_chunk(path.read_text(encoding='utf-8-sig'),str(path))
                self.assertTrue(ok,error)

    def pitch(self):
        lua=runtime()
        source=(ROOT/'Custom Avionics/FBW.lua').read_text(encoding='utf-8-sig')
        lua.execute(source+'''
            TEST={pitch=updatePitch, reset=resetControl, slew=pitchSlew,
                state=function() return pitchRateIntegral,pitchGIntegral end,
                q=q, g=loadFactor, tas=tas, flap=flapActual}
        ''')
        t=lua.globals().TEST
        values=lua.globals()['values']
        values[t.g]=1
        values[t.tas]=100
        return lua,t,values

    def test_pitch_damps_uncommanded_rotation(self):
        for rate,sign in [(3,-1),(-3,1)]:
            lua,t,v=self.pitch()
            v[t.q]=rate
            for _ in range(30):
                elevator,*_=t.pitch(.02,0,0,2,0,180,1000,True,False)
            self.assertGreater(elevator*sign,0)

    def test_pitch_limits_and_integrators(self):
        for stick in [-1,1]:
            lua,t,v=self.pitch()
            for _ in range(1000):
                elevator,*_=t.pitch(.02,stick,0,2,0,180,1000,True,False)
                self.assertTrue(-22<=elevator<=27)
            rate,load=t.state()
            self.assertLessEqual(abs(rate),7)
            self.assertLessEqual(abs(load),12)
            self.assertGreater(elevator*stick,0)

    def test_pitch_takeover_starts_at_actual_surface(self):
        lua,t,v=self.pitch()
        t.slew(20,.1)
        t.reset()
        v['sim/flightmodel2/wing/elevator1_deg[8]']=10
        v['sim/flightmodel2/wing/elevator1_deg[9]']=10
        self.assertAlmostEqual(t.slew(20,.02),-9.2)

    def test_ground_does_not_accumulate_pitch_integrals(self):
        lua,t,v=self.pitch()
        for _ in range(100):
            t.pitch(.02,1,0,2,0,80,0,False,False)
        self.assertEqual(t.state(),(0,0))

    def speed_references(self):
        lua=runtime()
        lua.execute((ROOT/'Custom Avionics/speed_reference.lua').read_text(encoding='utf-8-sig'))
        v=lua.globals()['values']
        v['sim/flightmodel/weight/m_total']=40000
        v['sim/flightmodel2/position/pressure_altitude']=5000
        v['sim/cockpit2/gauges/indicators/airspeed_kts_pilot']=200
        v['sim/flightmodel2/controls/flap1_deploy_ratio']=0
        v['sim/flightmodel2/gear/on_ground[2]']=1
        v['sim/flightmodel2/gear/on_ground[6]']=1
        return lua,v

    def test_speed_reference_tables_and_interpolation(self):
        lua,v=self.speed_references()
        cases=[
            (28000,215,129.2608695652,156.4056521740),
            (32000,215,138.3043478261,167.3482608696),
            (36000,215,147.3478260870,178.2908695652),
            (38000,216.5,151.8695652174,183.7621739131),
            (40000,218,156.3913043478,189.2334782609),
            (42000,221.5,160.9130434783,194.7047826087),
            (44000,225,165.4347826087,200.1760869565),
        ]
        for mass,gd,vsr,s in cases:
            with self.subTest(mass=mass):
                v['sim/flightmodel/weight/m_total']=mass
                lua.globals().update()
                self.assertAlmostEqual(v['SWS/green_dot'],gd)
                self.assertAlmostEqual(v['SWS/vsr_clean'],vsr)
                self.assertAlmostEqual(v['SWS/s_speed'],s)
                self.assertAlmostEqual(v['SWS/green_dot_delta'],gd-200)
                self.assertAlmostEqual(v['SWS/s_speed_delta'],s-200)

    def test_speed_reference_altitude_and_configuration(self):
        lua,v=self.speed_references()
        v['sim/flightmodel2/position/pressure_altitude']=20000
        lua.globals().update()
        self.assertAlmostEqual(v['SWS/vsr_clean'],163.5043478261)
        self.assertAlmostEqual(v['SWS/s_speed'],197.8402608696)
        v['sim/flightmodel/weight/m_total']=30000
        v['sim/flightmodel2/position/pressure_altitude']=5000
        v['sim/cockpit2/controls/flap_ratio[0]']=.5
        lua.globals().update()
        self.assertAlmostEqual(v['SWS/f_speed'],123.9)
        v['sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot']=1000
        v['sim/cockpit2/gauges/indicators/vvi_fpm_pilot']=-500
        v['sim/flightmodel2/gear/on_ground[2]']=0
        v['sim/flightmodel2/gear/on_ground[6]']=0
        lua.globals().update()
        self.assertEqual(v['SWS/speed_phase'],1)
        self.assertAlmostEqual(v['SWS/f_speed'],130)
        v['sim/cockpit2/controls/flap_ratio[0]']=.75
        lua.globals().update()
        self.assertAlmostEqual(v['SWS/f_speed'],123.9)
        v['sim/cockpit2/autopilot/TOGA_status']=2
        lua.globals().update()
        self.assertEqual(v['SWS/speed_phase'],2)
        self.assertAlmostEqual(v['SWS/f_speed'],123.9)

    def test_speed_reference_visibility_and_ias_independence(self):
        lua,v=self.speed_references()
        lua.globals().update()
        self.assertEqual(v['SWS/green_dot_visible'],0)
        v['sim/flightmodel2/gear/on_ground[2]']=0
        v['sim/flightmodel2/gear/on_ground[6]']=0
        lua.globals().update()
        self.assertEqual(v['SWS/green_dot_visible'],1)
        gd=v['SWS/green_dot']
        v['sim/cockpit2/gauges/indicators/airspeed_kts_pilot']=260
        lua.globals().update()
        self.assertEqual(v['SWS/green_dot'],gd)
        self.assertAlmostEqual(v['SWS/green_dot_delta'],gd-260)
        v['sim/cockpit2/controls/flap_ratio[0]']=.25
        v['sim/flightmodel2/position/pressure_altitude']=20000
        lua.globals().update()
        self.assertEqual(v['SWS/s_speed_visible'],1)
        self.assertEqual(v['SWS/green_dot_visible'],0)
        v['sim/flightmodel2/position/pressure_altitude']=20001
        lua.globals().update()
        self.assertEqual(v['SWS/s_speed_visible'],0)
        for handle,expected in ((0,0),(.25,0),(.5,1),(.75,1),(1,0)):
            v['sim/cockpit2/controls/flap_ratio[0]']=handle
            v['sim/flightmodel2/position/pressure_altitude']=5000
            lua.globals().update()
            self.assertEqual(v['SWS/f_speed_visible'],expected)

    def test_hscs_manual_and_native_ap_freeze_at_50ft(self):
        # Manual/normal-law path: STAB is accepted only on ground or <=50 ft.
        for ra,on_ground,expected in ((40,0,-4.08),(50,0,-4.08),(51,0,-4.0),(500,1,-4.08)):
            lua=runtime()
            source=(ROOT/'Custom Avionics/FBW.lua').read_text(encoding='utf-8-sig')
            lua.execute(source+'''
                TEST={stab=updateStabilizer,reset=resetControl}
            ''')
            v=lua.globals()['values']
            v['sim/flightmodel2/controls/stabilizer_deflection_degrees']=-4
            v['sim/flightmodel2/controls/flap1_deploy_ratio']=1
            v['sim/flightmodel/failures/onground_any']=on_ground
            lua.globals().TEST.reset()
            lua.globals().TEST.stab(.1,0,1,False,500,on_ground==0,False)
            v['sim/cockpit2/controls/elevator_trim']=.1
            lua.globals().TEST.stab(.1,0,1,False,ra,on_ground==0,False)
            self.assertAlmostEqual(v['sim/flightmodel2/controls/stabilizer_deflection_degrees'],expected,places=5)

        # The native AP has a separate THS mirror: it must freeze as well.
        lua=runtime()
        source=(ROOT/'Custom Avionics/FBW.lua').read_text(encoding='utf-8-sig')
        lua.execute(source+'''
            TEST={apSurfaces=updateApSurfaces}
        ''')
        v=lua.globals()['values']
        v['sim/flightmodel2/controls/stabilizer_deflection_degrees']=-4
        v['sim/flightmodel2/controls/flap1_deploy_ratio']=1
        v['sim/flightmodel/failures/onground_any']=0
        v['sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot']=100
        lua.globals().TEST.apSurfaces(True,.1,-12,2,.8,False)
        v['sim/cockpit2/controls/elevator_trim']=.1
        lua.globals().TEST.apSurfaces(True,.1,-12,2,.8,False)
        self.assertLess(v['sim/flightmodel2/controls/stabilizer_deflection_degrees'],-4)
        for ra in (50,40):
            v['sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot']=ra
            frozen=v['sim/flightmodel2/controls/stabilizer_deflection_degrees']
            v['sim/cockpit2/controls/elevator_trim']=.2
            lua.globals().TEST.apSurfaces(True,.1,-12,2,.8,False)
            self.assertEqual(v['sim/flightmodel2/controls/stabilizer_deflection_degrees'],frozen)

    def test_ecam_engine_labels_use_symmetric_n1(self):
        info=(ROOT/'Custom Avionics/info.lua').read_text(encoding='utf-8-sig')
        self.assertIn('N0>70 and N0<88 and get(ALT)>1500 then set(n0, "CLB")',info)
        self.assertIn('N1>70 and N1<88 and get(ALT)>1500 then set(n1, "CLB")',info)
        self.assertIn('N1>88 and N1<95 and get(ALT)<1500 then set(n1, "TOGA")',info)
        self.assertIn('N1>95 and get(ALT)<1500 then set(n1, "MAX")',info)

    def test_manual_vs_arms_selected_altitude(self):
        ap=(ROOT/'Custom Avionics/AP.lua').read_text(encoding='utf-8-sig')
        self.assertIn('findCommand("sim/autopilot/alt_vs")',ap)
        self.assertNotIn('findCommand("sim/autopilot/vertical_speed")',ap)

    def test_speed_reference_isolated_from_native_tape(self):
        acf=(ROOT/'ssj-100.acf').read_text(encoding='utf-8-sig')
        self.assertIn('EFIS_airspeed el_airspeed.png',acf)
        self.assertIn('EFIS_localizer el_localizer.png',acf)
        self.assertEqual(acf.count('gen_pointer GREEN DOT'),1)
        marker=acf.split('gen_pointer GREEN DOT',1)[1].split('gen_rotary MDA/NADP',1)[0]
        self.assertIn('KEY_FRAME -60.000000 -210.000000',marker)
        self.assertIn('KEY_FRAME 60.000000 210.000000',marker)
        self.assertIn('SHOW_GREATER -35.000000 SWS/green_dot_delta[0]',marker)
        self.assertIn('SHOW_LESS 35.000000 SWS/green_dot_delta[0]',marker)
        self.assertIn('SWS/green_dot_visible[0]',marker)
        self.assertTrue((ROOT/'cockpit_3d/generic/PFD/green_dot_marker.png').is_file())
        self.assertTrue((ROOT/'cockpit_3d/generic/PFD/green_dot_marker-1.png').is_file())
        for name,dataref in (('S SPEED','s_speed'),('F SPEED','f_speed')):
            self.assertEqual(acf.count(f'gen_pointer {name}'),1)
            marker=acf.split(f'gen_pointer {name}',1)[1].split('gen_rotary MDA/NADP',1)[0]
            self.assertIn(f'SWS/{dataref}_delta[0]',marker)
            self.assertIn(f'SWS/{dataref}_visible[0]',marker)
            self.assertIn('KEY_FRAME -60.000000 -210.000000',marker)
            self.assertIn('SHOW_GREATER -35.000000',marker)
            self.assertIn('SHOW_LESS 35.000000',marker)
            stem=dataref.replace('_delta','')
            self.assertTrue((ROOT/f'cockpit_3d/generic/PFD/{stem}_marker.png').is_file())
            self.assertTrue((ROOT/f'cockpit_3d/generic/PFD/{stem}_marker-1.png').is_file())
        avionics=(ROOT/'avionics.lua').read_text(encoding='utf-8-sig')
        self.assertIn('speed_reference{}',avionics)
        self.assertNotIn('pfd_speed_markers{',avionics)
        self.assertEqual(acf.count('gen_pointer OVERSPEED'),18)
        self.assertTrue((ROOT/'cockpit_3d/generic/PFD/overspeed_marker.png').is_file())
        self.assertTrue((ROOT/'cockpit_3d/generic/PFD/overspeed_marker-1.png').is_file())
        self.assertEqual(acf.count('gen_pointer STALL '),18)
        for i in range(18):
            marker=acf.split(f'gen_pointer STALL {i}',1)[1].split('\n\n',1)[0]
            self.assertIn(f'DATAREF SWS/stall_delta[{i}]',marker)
            self.assertIn('SHOW_EQUAL 1.000000 SWS/stall_visible[0]',marker)
            self.assertIn('KEY_FRAME -60.000000 -210.000000',marker)
            self.assertIn('KEY_FRAME 60.000000 210.000000',marker)
        self.assertTrue((ROOT/'cockpit_3d/generic/PFD/stall_marker.png').is_file())
        self.assertTrue((ROOT/'cockpit_3d/generic/PFD/stall_marker-1.png').is_file())

    def test_stall_speed_tables_and_tape_segments(self):
        lua,v=self.speed_references()
        v['sim/flightmodel2/gear/on_ground[2]']=0
        v['sim/flightmodel2/gear/on_ground[6]']=0
        cases=[
            (0,0,156.3913043478),
            (.25,.1,118.0),
            (.25,0,122.5),
            (.5,.5,116.0),
            (.75,.75,113.0),
            (1,1,112.0),
        ]
        for handle,actual,stall in cases:
            with self.subTest(handle=handle,actual=actual):
                v['sim/cockpit2/controls/flap_ratio[0]']=handle
                v['sim/flightmodel2/controls/flap1_deploy_ratio']=actual
                lua.globals().update()
                self.assertAlmostEqual(v['SWS/stall_speed'],stall)
                self.assertEqual(v['SWS/stall_visible'],1)
                for i in range(18):
                    self.assertAlmostEqual(v[f'SWS/stall_delta[{i}]'],stall-200-i*4)
        previous=v['SWS/stall_speed']
        v['sim/cockpit2/gauges/indicators/airspeed_kts_pilot']=150
        lua.globals().update()
        self.assertEqual(v['SWS/stall_speed'],previous)
        v['sim/flightmodel2/gear/on_ground[2]']=1
        v['sim/flightmodel2/gear/on_ground[6]']=1
        lua.globals().update()
        self.assertEqual(v['SWS/stall_visible'],0)

    def test_overspeed_limit_and_tape_segments(self):
        lua,v=self.speed_references()
        lua.globals().update()
        self.assertAlmostEqual(v['SWS/overspeed_limit'],308)
        for i in range(18):
            self.assertAlmostEqual(v[f'SWS/overspeed_delta[{i}]'],108+i*4)
        for handle,actual,limit in ((.25,.1,230),(.25,0,250),(.5,.5,200),(.75,.75,190),(1,1,180)):
            v['sim/cockpit2/controls/flap_ratio[0]']=handle
            v['sim/flightmodel2/controls/flap1_deploy_ratio']=actual
            lua.globals().update()
            self.assertAlmostEqual(v['SWS/overspeed_limit'],limit)
        v['sim/cockpit2/controls/flap_ratio[0]']=0
        v['sim/flightmodel2/controls/flap1_deploy_ratio']=0
        v['sim/flightmodel2/position/pressure_altitude']=40000
        lua.globals().update()
        self.assertLess(v['SWS/overspeed_limit'],308)
        self.assertGreater(v['SWS/overspeed_limit'],150)

    def test_clock_pause_and_reload(self):
        lua=runtime()
        v=lua.globals()['values']
        v['sim/time/total_flight_time_sec']=10
        lua.execute((ROOT/'Custom Avionics/time_logic.lua').read_text())
        v['sim/time/total_flight_time_sec']=10.02
        lua.globals().update()
        self.assertAlmostEqual(v['frame_time'],.02)
        v['sim/time/paused']=1
        v['sim/time/total_running_time_sec']=100
        lua.globals().update()
        self.assertEqual(v['frame_time'],0)
        v['sim/time/paused']=0
        v['sim/time/total_flight_time_sec']=0
        lua.globals().update()
        self.assertEqual(v['frame_time'],0)
        self.assertEqual(v['flight_time'],0)

if __name__=='__main__':
    unittest.main(verbosity=2)
