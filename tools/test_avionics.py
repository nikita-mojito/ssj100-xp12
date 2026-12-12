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
