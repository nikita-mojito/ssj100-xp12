size = { 2048, 2048 }

-- 3D panel issue workaround
fixedPanelWidth = 2048
fixedPanelHeight = 2048

-- General
defineProperty("local_FN", createGlobalPropertyi("frame_number", 0))
createProp("frame_time", "float", 0); -- time since last frame
createProp("flight_time", "float", 0); -- time since start of flight
createProp("power", "float", 0); -- is power on
createProp("zero", "float", 0); -- nothing
createProp("easy", "float", 0); -- prof/archade
createProp("volumeX", "float", 1);
createProp("FBW", "float", 1);
createProp("erunig", "float", 0);
createProp("kriha", "float", 0);
createProp("model/controls/folding_table_l", "float", 0);
createProp("model/controls/folding_table_r", "float", 0);

createProp("eda1", "float", 1);
createProp("eda2", "float", 1);


-- 3D remove
createProp("3d/rem0", "float", 0);
createProp("3d/rem1", "float", 0);
createProp("3d/rem2", "float", 0);
createProp("3d/rem3", "float", 0);
createProp("3d/rem4", "float", 0);
createProp("3d/rem5", "float", 0);

-- Buttons

createProp("pull", "float", 1);
createProp("radio/left/switch", "float", 0);
createProp("radio/vhf1/rx_switch", "float", 0); -- radiolampa VHF1 receive mode
createProp("radio/vhf2/rx_switch", "float", 0); -- radiolampa VHF2 receive mode
createProp("radio/right/switch", "float", 0);
-- Effective RMP2 power: the right RMP is powered only when RMP1 and RMP2 switches are ON.
createProp("radio/rmp2/powered", "float", 0);
-- Linked VHF selection for RMP1/RMP2, matching the RLE. VHF1 is selected initially.
-- Selection outputs are separate from the momentary click inputs, so the Lua
-- update loop cannot cancel the cockpit click or leave the lamps stuck incorrectly.
createProp("radio/rmp_left/vhf1", "float", 1);
createProp("radio/rmp_left/vhf2", "float", 0);
createProp("radio/rmp_right/vhf1", "float", 1);
createProp("radio/rmp_right/vhf2", "float", 0);
createProp("radio/rmp/button/left/vhf1", "float", 0);
createProp("radio/rmp/button/left/vhf2", "float", 0);
createProp("radio/rmp/button/right/vhf1", "float", 0);
createProp("radio/rmp/button/right/vhf2", "float", 0);
createProp("fo", "float", 1);
createProp("capt", "float", 1);
createProp("irs1", "float", 1);
createProp("irs2", "float", 0);
createProp("irs3", "float", 0);
createProp("adr1", "float", 0);
createProp("adr2", "float", 0);
createProp("adr3", "float", 0);
createProp("align", "float", 0);
createProp("firetest", "float", 0);
createProp("firetest1", "float", 0);
createProp("firetest2", "float", 0);
createProp("autobutton", "float", 0);
createProp("but/sim/cockpit2/fuel/fuel_tank_pump_on0", "float", 0);
createProp("sim/cockpit2/switches/belts", "float", 0);
createProp("but/sim/cockpit2/fuel/fuel_tank_pump_on1", "float", 0);
createProp("but/sim/cockpit2/fuel/fuel_tank_pump_on2", "float", 0);
createProp("but/sim/cockpit2/fuel/fuel_tank_pump_on3", "float", 0);
createProp("but/sim/cockpit2/fuel/fuel_tank_pump_on4", "float", 0);
createProp("but/fuel/pumpLt", "float", 0);
createProp("but/fuel/pumpRt", "float", 0);
createProp("but/fuel/butL1", "float", 0);
createProp("but/fuel/butL2", "float", 0);
createProp("but/fuel/butR1", "float", 0);
createProp("but/fuel/butR2", "float", 0);
createProp("but/fuel/cross", "float", 0);
createProp("but/fuel/jettisonACT", "float", 0);
createProp("but/fuel/jettisonARM", "float", 0);

createProp("but/lights/emer", "float", 0);
createProp("but/lights/tail", "float", 0);
createProp("but/lights/cabin", "float", 0.5);
createProp("but/lights/pilot", "float", 0);

createProp("but/gear/autoL", "float", 0);
createProp("but/gear/autoR", "float", 0);
createProp("but/gear/autoF", "float", 0);
createProp("but/gear/emer", "float", 0);
createProp("but/gear/coolant", "float", 0);

createProp("but/temp/airL", "float", 1);
createProp("but/temp/airR", "float", 1);
createProp("but/temp/airG", "float", 1);
createProp("but/temp/airbleed", "float", 0);
createProp("but/temp/heater", "float", 1);

createProp("but/temp/fan_avio", "float", 0);
createProp("but/temp/smoke_extract", "float", 0);
createProp("but/temp/smoke_off", "float", 0);
createProp("but/temp/cooling", "float", 0);

createProp("but/air/auto_alt", "float", 0);
createProp("but/air/auto_vvi", "float", 0);
createProp("but/air/vent", "float", 0);
createProp("but/air/extract", "float", 0);
createProp("but/air/test", "float", 0);
createProp("but/air/mask_on", "float", 0);
createProp("but/air/oxy_off", "float", 0);

createProp("but/ice/ignite0", "float", 0);
createProp("but/ice/ignite1", "float", 0);
createProp("but/ice/window", "float", 0);
createProp("but/ice/pitot", "float", 0);
createProp("but/ice/aoa", "float", 0);
createProp("but/ice/wing", "float", 0);
createProp("but/ice/inlet", "float", 0);

createProp("but/fire/disch0", "float", 0);
createProp("but/fire/disch1", "float", 0);
createProp("but/fire/disch2", "float", 0);
createProp("but/fire/disch3", "float", 0);
createProp("but/fire/disch4", "float", 0);
createProp("but/fire/fireL", "float", 0);
createProp("but/fire/fireA", "float", 0);
createProp("but/fire/fireR", "float", 0);

createProp("but/hyd/aux", "float", 0);

createProp("but/apu/start", "float", 0);
createProp("but/apu/sw", "float", 0);
createProp("but/elec/bat1", "float", 0);
createProp("but/elec/bat2", "float", 0);
createProp("but/elec/bat3", "float", 0);
createProp("but/elec/bat4", "float", 0);
createProp("but/elec/genL", "float", 0);
createProp("but/elec/genR", "float", 0);
createProp("but/elec/genA", "float", 0);
createProp("but/elec/galley", "float", 0);
createProp("but/elec/ext", "float", 0);
createProp("but/elec/disc1", "float", 0);
createProp("but/elec/disc2", "float", 0);
createProp("but/elec/disc3", "float", 0);
createProp("but/elec/avio", "float", 0);

createProp("but/startL", "float", 0);
createProp("but/startR", "float", 0);


-- Animations
createProp("anim/deflection0", "float", 0);
createProp("anim/deflection1", "float", 0);
createProp("anim/deflection2", "float", 0);
createProp("anim/doorF", "float", 0);
createProp("anim/doorBR", "float", 0);
createProp("anim/gearRflag", "float", 0);
createProp("anim/gearLflag", "float", 0);

createProp("anim/GPUdoor", "float", 0);
createProp("anim/wiper", "float", 0);

createProp("anim/tireR", "float", 0);
createProp("anim/tireL", "float", 0);
createProp("anim/tireF", "float", 0);

createProp("animations/chair1", "float", 0);
createProp("animations/chair2", "float", 0);
createProp("animations/blade1", "float", 1);
createProp("animations/blade2", "float", 1);



-- Animation/rain
createProp("rain/glass", "float", 0);
createProp("rain/glass0", "float", 0);
createProp("rain/glass1", "float", 0);
createProp("rain/glass2", "float", 0);
createProp("rain/glass3", "float", 0);
createProp("rain/glass4", "float", 0);
createProp("rain/glass5", "float", 0);
createProp("rain/glass6", "float", 0);
createProp("rain/glass7", "float", 0);
createProp("rain/glass8", "float", 0);
createProp("rain/glass9", "float", 0);
createProp("rain/glass10", "float", 0);
createProp("rain/glass11", "float", 0);
createProp("rain/glass12", "float", 0);
createProp("rain/glass13", "float", 0);
createProp("rain/glass14", "float", 0);
createProp("rain/glass15", "float", 0);
createProp("rain/glass16", "float", 0);

createProp("rain/glass01", "float", 0);
createProp("rain/glass011", "float", 0);
createProp("rain/glass21", "float", 0);
createProp("rain/glass31", "float", 0);
createProp("rain/glass41", "float", 0);
createProp("rain/glass51", "float", 0);
createProp("rain/glass61", "float", 0);
createProp("rain/glass71", "float", 0);
createProp("rain/glass81", "float", 0);
createProp("rain/glass91", "float", 0);
createProp("rain/glass101", "float", 0);
createProp("rain/glass111", "float", 0);
createProp("rain/glass121", "float", 0);
createProp("rain/glass131", "float", 0);
createProp("rain/glass141", "float", 0);
createProp("rain/glass151", "float", 0);
createProp("rain/glass161", "float", 0);

createProp("rain/mud0", "float", 0);
createProp("rain/mud1", "float", 0);
createProp("rain/mud2", "float", 0);
createProp("rain/mud3", "float", 0);
createProp("rain/mud4", "float", 0);
createProp("rain/mud5", "float", 0);
createProp("rain/mud6", "float", 0);
createProp("rain/mud7", "float", 0);
createProp("rain/mud8", "float", 0);
createProp("rain/mud9", "float", 0);
createProp("rain/mud10", "float", 0);
createProp("rain/mud11", "float", 0);
createProp("rain/mud12", "float", 0);
createProp("rain/mud13", "float", 0);
createProp("rain/mud14", "float", 0);
createProp("rain/mud15", "float", 0);
createProp("rain/mud16", "float", 0);

createProp("rain/drop1", "float", 0);
createProp("rain/drop2", "float", 0);
createProp("rain/drop3", "float", 0);
createProp("rain/drop4", "float", 0);
createProp("rain/drop5", "float", 0);
createProp("rain/drop6", "float", 0);
createProp("rain/drop7", "float", 0);
createProp("rain/drop8", "float", 0);

createProp("rain/smudge", "float", 0);
createProp("rain/smudge1", "float", 0);
createProp("rain/smudge2", "float", 0);
createProp("rain/smudge3", "float", 0);
createProp("rain/smudge4", "float", 0);
createProp("rain/smudge5", "float", 0);
createProp("rain/smudge6", "float", 0);
createProp("rain/smudge7", "float", 0);
createProp("rain/smudge8", "float", 0);


-- Ice
createProp("ice/small0", "float", 0);
createProp("ice/small1", "float", 0);
createProp("ice/small2", "float", 0);
createProp("ice/small3", "float", 0);
createProp("ice/small4", "float", 0);
createProp("ice/small5", "float", 0);
createProp("ice/small6", "float", 0);
createProp("ice/small7", "float", 0);
createProp("ice/ice", "float", 0);
createProp("prep/ice_angle", "float", 0);

createProp("ice/ignite0", "float", 0);
createProp("ice/ignite1", "float", 0);
createProp("ice/window", "float", 0);
createProp("ice/pitot", "float", 0);
createProp("ice/aoa", "float", 0);
createProp("ice/wing", "float", 0);
createProp("ice/inlet", "float", 0);

createProp("ice/glass", "float", 0);
createProp("ice/war1", "string", 0);

-- Wingflex

createProp("anim/WingPress1R", "float", 0);
createProp("anim/WingPress2R", "float", 0);
createProp("anim/WingPress3R", "float", 0);

createProp("anim/WingPress1L", "float", 0);
createProp("anim/WingPress2L", "float", 0);
createProp("anim/WingPress3L", "float", 0);

createProp("anim/EngRPress", "float", 0);

-- Lighting

createProp("lights/navR", "float", 0);
createProp("lights/navL", "float", 0);
createProp("lights/navRglass", "float", 0);
createProp("lights/navLglass", "float", 0);
createProp("lights/landing", "float", 0);
createProp("lights/landingDR", "float", 0);
createProp("lights/landingDL", "float", 0);
createProp("lights/landingglass", "float", 0);
createProp("lights/tail", "float", 0);
createProp("lights/emer", "float", 0);
createProp("lights/cabin", "float", 0);
createProp("lighting/CKPTdoor", "float", 0);
createProp("lights/ref", "float", 0);
createProp("lights/signs", "float", 0);
createProp("lights/wing_beacon", "float", 0);
createProp("lights/fusbeacon", "float", 0);


createProp("lights/flood", "float", 0.5);
createProp("lights/pilot", "float", 0);
createProp("lights/brt", "float", 0);
createProp("lights/knob0", "float", 1);
createProp("lights/knob1", "float", 1);
createProp("lights/knob2", "float", 1);
createProp("lights/knob3", "float", 1);
createProp("lights/knob4", "float", 1);
createProp("lights/start", "float", 0);

createProp("lights/night", "float", 1);

createProp("lights/door0", "float", 1);
createProp("lights/door1", "float", 1);
createProp("lights/door2", "float", 1);
createProp("lights/door3", "float", 1);
createProp("lights/door4", "float", 1);
createProp("lights/door5", "float", 1);
createProp("lights/cabin", "float", 1);

-- Air Cond

createProp("temp/set0", "float", 0);
createProp("temp/set1", "float", 0);
createProp("temp/set2", "float", 0);
createProp("temp/set3", "float", 0);
createProp("temp/heater", "float", 0);

createProp("temp/act0", "float", 0);
createProp("temp/act1", "float", 0);
createProp("temp/act2", "float", 0);
createProp("temp/act3", "float", 0);
createProp("temp/avio", "float", 0);

createProp("hotair1", "float", 0);
createProp("hotair2", "float", 0);
createProp("hotairGPU", "float", 0);

createProp("temp/fan0", "float", 0);
createProp("temp/fan1", "float", 0);
createProp("temp/fan2", "float", 0);
createProp("temp/fan3", "float", 0);

createProp("temp/airL", "float", 0);
createProp("temp/airR", "float", 0);
createProp("temp/airG", "float", 0);

createProp("xap/temp_handle0", "float", 0.45);
createProp("xap/temp_handle1", "float", 0.45);
createProp("xap/temp_handle2", "float", 0.45);
createProp("xap/temp_handle3", "float", 0.45);

-- Pack fan handles.  These default to the position the aircraft loads with, since
-- start.lua never presets them; 0.1 left the packs with almost no authority, so the
-- cabin warmed up at 0.02 C/s.  Half travel gives a sane default warm-up rate.
createProp("xap/fan_handle0", "float", 0.5);
createProp("xap/fan_handle1", "float", 0.5);
createProp("xap/fan_handle2", "float", 0.5);
createProp("xap/fan_handle3", "float", 0.5);

createProp("air/cap1", "float", 0);
createProp("air/cap2", "float", 0);

createProp("FogLevelCockpit", "float", 0);
createProp("FrostLevel", "float", 0);

createProp("temp/fan_avio", "float", 0);
createProp("temp/smoke_extract", "float", 0);
createProp("temp/smoke_off", "float", 0);
createProp("temp/cooling", "float", 0);

createProp("temp/war1", "string", 0);
createProp("temp/war2", "string", 0);

-- Air
createProp("air/bleed", "float", 0);
createProp("air/inpsi0", "float", 0);
createProp("air/inpsi1", "float", 0);
createProp("air/out0", "float", 0);
createProp("air/out1", "float", 0);

createProp("air/auto_alt", "float", 1);
createProp("air/auto_vvi", "float", 0);
createProp("air/vent", "float", 0);
createProp("air/extract", "float", 0);
createProp("air/test", "float", 0);

createProp("air/alt_handle", "float", 0);
createProp("air/vvi_handle", "float", 0);

createProp("air/cap2", "float", 0);
createProp("air/cap3", "float", 0);
createProp("air/cap4", "float", 0);

createProp("air/oxygen", "float", 0);
createProp("air/mask_on", "float", 0);
createProp("air/oxy_off", "float", 0);
createProp("air/recirc", "float", 0);




-- Ewngines and blade rotation
createProp("blades/angle1", "float", 0);
createProp("blades/angle2", "float", 0);

createProp("apu/start", "float", 0);
createProp("apu/sw", "float", 0);

-- Fma

createProp("fma/thramodes", "int", 0);
createProp("fma/fdamodes", "int", 0);
createProp("fma/machamodes", "int", 0);
createProp("fma/appamodes", "int", 0);
createProp("fma/altah", "int", 0);
createProp("fma/autopa", "int", 0);
createProp("fma/hdgreca", "int", 0);
createProp("fma/lnavreca", "int", 0);
createProp("fma/gsstarreca", "int", 0);
createProp("fma/gsonla", "int", 0);
createProp("fma/thrusta", "int", 0);
createProp("fma/thrusttoa", "int", 0);
createProp("fma/vsamodes", "int", 0);
createProp("fma/climba", "int", 0);
createProp("fma/desca", "int", 0);
createProp("fma/sogon", "int", 0);
createProp("fma/sogonnd", "int", 0);
createProp("fma/sogsup", "int", 1);
createProp("fma/takeoff_on", "int", 0);
createProp("fma/landing_on", "int", 0);
createProp("fma/irsona", "int", 0);
createProp("fma/nosmoking", "int", 0);
createProp("fma/seatbelta", "int", 0);
createProp("fma/elecapus", "int", 0);
createProp("fma/apubleedoks", "int", 0);
createProp("fma/parkbrks", "int", 0);
createProp("fma/extpwrs", "int", 0);
createProp("fma/doorops", "int", 0);
createProp("fma/gatrka", "int", 0);
createProp("fma/gatrks", "int", 0);
createProp("fma/podg", "int", 0);
createProp("fma/speeddegs", "int", 0);
createProp("fma/atgotovks", "int", 0);
createProp("fma/brakehots", "int", 0);
createProp("fma/brakehotson", "int", 0);
createProp("fma/retardson", "int", 0);
createProp("fma/flapsoffs", "int", 0);



-- Misc

createProp("misc/version", "string", "5.5.2");
createProp("misc/regime", "string", "real");
createProp("misc/volume", "string", "real");

createProp("misc/busON", "int", 0);

createProp("misc/snow", "float", 0);
createProp("misc/range", "float", 0);

createProp("misc/AoA", "float", 0);
createProp("misc/wiper", "float", 2);
createProp("misc/ra", "float", 0);
createProp("AP/zaborniks", "float", 0);
createProp("AP/zaborniksco", "float", 0);
createProp("AP/zaborokno", "float", 0);
createProp("AP/zaboroknoco", "float", 0);

-- Misc maps
createProp("misc/mapson", "float", 0);

createProp("misc/map1", "float", 0);
createProp("misc/map2", "float", 0);
createProp("misc/map3", "float", 0);
createProp("misc/map4", "float", 0);
createProp("misc/map5", "float", 0);
createProp("misc/map6", "float", 0);
createProp("misc/map7", "float", 0);
createProp("misc/map8", "float", 0);
createProp("misc/map9", "float", 0);
createProp("misc/map10", "float", 0);
createProp("misc/map11", "float", 0);
createProp("misc/map12", "float", 0);
createProp("misc/map13", "float", 0);
createProp("misc/map14", "float", 0);
createProp("misc/map15", "float", 0);

createCommand("misc/M1", "main_menu_subpanel")
createCommand("misc/M2", "main_menu_subpanel")
createCommand("misc/M3", "main_menu_subpanel")
createCommand("misc/M4", "main_menu_subpanel")
createCommand("misc/M5", "main_menu_subpanel")
createCommand("misc/M6", "main_menu_subpanel")
createCommand("misc/M7", "main_menu_subpanel")
createCommand("misc/M8", "main_menu_subpanel")
createCommand("misc/M9", "main_menu_subpanel")
createCommand("misc/M10", "main_menu_subpanel")
createCommand("misc/M11", "main_menu_subpanel")
createCommand("misc/M12", "main_menu_subpanel")
createCommand("misc/M13", "main_menu_subpanel")
createCommand("misc/M14", "main_menu_subpanel")
createCommand("misc/M15", "main_menu_subpanel")


-- Misc pressure
createProp("misc/PS", "float", 1);
createProp("pressure", "float", 0);
createCommand("QNHPSI", "main_menu_subpanel")

-- Misc Voltmeter
createProp("misc/volt", "float", 0);
createProp("misc/voltmeter", "float", 0);

-- Misc CKPT
createProp("door/angle", "float", 0);
createProp("door/lock", "float", 0);
createProp("ground", "float", 1);

-- Misc reflections and lihts

createProp("misc/ref/PFD", "float", 0);

createProp("misc/ref/EFIS", "float", 0);
createProp("misc/ref/EFIS2", "float", 0);

createProp("misc/ref/SFD0", "float", 0);
createProp("misc/ref/SFD1", "float", 0);
createProp("misc/ref/SFD2", "float", 0);
createProp("misc/ref/SFD3", "float", 0);
createProp("misc/ref/SFD4", "float", 0);
createProp("misc/ref/SFD5", "float", 0);
createProp("misc/ref/SFD6", "float", 0);
createProp("misc/ref/SFD7", "float", 0);
createProp("misc/ref/SFD8", "float", 0);
createProp("misc/ref/SFD9", "float", 0);

createProp("misc/ref/midL", "float", 0);
createProp("misc/ref/midR", "float", 0);

createProp("misc/ref/ecam0", "float", 0);
createProp("misc/ref/ecam1", "float", 0);
createProp("misc/ref/ecam2", "float", 0);
createProp("misc/ref/ecam3", "float", 0);
createProp("misc/ref/ecam4", "float", 0);
createProp("misc/ref/ecam5", "float", 0);
createProp("misc/ref/ecam6", "float", 0);
createProp("misc/ref/ecam7", "float", 0);
createProp("misc/ref/ecam8", "float", 0);
createProp("misc/ref/ecam9", "float", 0);

createProp("misc/reflect", "float", 0);
createProp("misc/reflectB", "float", 0);
createProp("misc/windows", "float", 0);

-- Engines
createProp("eng/idleL", "float", 0);
createProp("eng/idleR", "float", 0);
createProp("startL", "float", 0);
createProp("startR", "float", 0);
createProp("eng/starter", "float", 0);
createProp("misc/throttle", "float", 0);

-- Autopilot
createCommand("LNAV", "main_menu_subpanel")
createCommand("VNAV", "main_menu_subpanel")
createCommand("HZ", "main_menu_subpanel")
createCommand("ALTHOLD", "main_menu_subpanel")
createCommand("CLB", "main_menu_subpanel")
createCommand("DES", "main_menu_subpanel")

createCommand("APUP", "main_menu_subpanel")
createCommand("APDN", "main_menu_subpanel")
createCommand("METRIC", "main_menu_subpanel")
createCommand("APGA", "main_menu_subpanel")
createCommand("ATGOTOV", "main_menu_subpanel")
createCommand("ZAB", "main_menu_subpanel")
createCommand("ZABCO", "main_menu_subpanel")
createCommand("ZABOKNO", "main_menu_subpanel")
createCommand("ZABOKNOCO", "main_menu_subpanel")

createProp("AP/des", "float", 0);
createProp("AP/clbdown", "float", 0);
createProp("AP/clbup", "float", 0);
createProp("AP/active_vert_mode", "float", 0); -- 0=VS manual, 1=CLB, 2=DES (latched in AP.lua, flown by FBW.lua, annunciated by fma.lua + the FMA in the .acf)
createProp("AP/manvs", "float", 0);            -- 1=pilot took the V/S selector back from CLB/DES
createProp("AP/vvi_auto", "float", 0);         -- V/S last commanded by the CLB/DES controller; AP.lua compares it with the dial to spot pilot input
createProp("AP/clb", "float", 0);
createProp("AP/althold", "float", 0);
createProp("AP/lnav", "float", 0);
createProp("AP/vnav", "float", 0);
createProp("AP/hz", "float", 0);
createProp("AP/fl", "float", 0);
createProp("AP/flM", "float", 0);
createProp("AP/hdg", "float", 0);
createProp("AP/step", "float", 0);
createProp("AP/ALTpos", "float", 0);
createProp("disp/alt", "float", 0);
createProp("disp/metric", "float", 0);
createProp("AP/ga", "float", 0);
createProp("AP/gaE", "float", 0);
createProp("AP/gatrk", "float", 0);
createProp("AP/podgot", "float", 0);
createProp("sim/flightmodel/parts/tire_vrt_def_veh", "float", 0);
createProp("AP/speeddeg", "float", 0);
createProp("AP/speedwarn", "float", 0);
createProp("AP/speedup", "float", 0);
createProp("AP/speeddown", "float", 0);
createProp("AP/atgotovka", "int", 0);
createProp("AP/afloors", "int", 0);
createProp("AP/vsdegs", "int", 0);
createProp("AP/retards", "int", 0);
createProp("AP/deltap", "int", 0);
createProp("AP/deltap", "int", 0);
createProp("AP/deltaps", "int", 0);
createProp("AP/deltapw", "int", 0);
createProp("AP/lwings", "int", 0);
createProp("AP/flapsoff", "int", 0);
createProp("flaps/pos", "float", 0); -- physical flap position for the ECAM FLAPS annunciators in the .acf
createProp("flaps/req", "float", 0); -- flap REQUEST from the pedestal lever, fed to FBW.lua; Lua-owned so XP12's stale sim flaprqst can't self-deploy the flaps

--user id- alexander nikitenko
-- Distance

createProp("DTD", "float", 0);
createProp("DTDpointer", "float", 0);

-- Display
createCommand("testPLUS", "main_menu_subpanel")
createCommand("testMINUS", "main_menu_subpanel")
dspd={}
dspc={}
for i=1,15 do
	dspd[i] = createGlobalPropertys("DSP"..i, "")
	dspc[i] = createGlobalPropertys("DSPc"..i, "")
end

function dsp(item, data, c)
	set(dspd[item], data)
	if not c then set(dspc[item], 'g')
	else set(dspc[item], c) end
end

------------ sound

createProp("maxF", "float", 260);
createProp("minF", "float", 35);
createProp("maxB", "float", 375);
createProp("minB", "float", 225);
createProp("volume", "float", 200);


-- Front wheel stearing
createProp("xap/steering_status", "float", 0);
createProp("xap/steering_angle", "float", 0);
createProp("gear/autoL", "float", 0);
createProp("gear/autoR", "float", 0);
createProp("gear/autoF", "float", 0);
createProp("gear/autoRTO", "float", 0);
createProp("gear/rto_brake_request", "float", 0);
createProp("gear/rto_last_drop", "int", 0);
createProp("gear/rto_prepared", "int", 0);
createProp("gear/auto_decel", "int", 0);
createProp("gear/auto_brake_pressure", "float", 0);
createProp("gear/auto_brake_pressure_before", "float", 0);
createProp("gear/emer", "float", 0);
createProp("gear/emer_cover", "float", 0);

-- Fire

createProp("fire/disch0", "float", 0);
createProp("fire/disch1", "float", 0);
createProp("fire/disch2", "float", 0);
createProp("fire/disch3", "float", 0);
createProp("fire/disch4", "float", 0);
createProp("fire/fireL", "float", 0);
createProp("fire/fireA", "float", 0);
createProp("fire/fireR", "float", 0);

createProp("fire/squid0", "float", 0);
createProp("fire/squid1", "float", 0);
createProp("fire/squid2", "float", 0);


createProp("fireLlight", "float", 0);
createProp("fireAlight", "float", 0);
createProp("fireRlight", "float", 0);

-- Brake system
createProp("brake_temp1", "float", 0);
createProp("brake_temp2", "float", 0);
createProp("brake_temp3", "float", 0);

createProp("brakeheat1", "float", 0);
createProp("brakeheat2", "float", 0);
createProp("brakeheat3", "float", 0);

createProp("gear/coolant", "float", 0);

createProp("tyre/pressL", "float", 40);
createProp("tyre/pressR", "float", 40);

------------- Screens
createProp("screens/COMP", "float", 5);
createProp("screens/PA", "float", 0);
createProp("screens/LINE", "float", 0);

------------ Screens WF

createProp("screens/NumPas", "float", 0);
createProp("screens/CargoWT", "float", 0);
createProp("screens/Distance", "float", 0);
createProp("screens/Alternative", "float", 0);
createProp("screens/Contingiency", "float", 0);
createProp("screens/Apu", "float", 0);
createProp("screens/Taxi", "float", 0);

createProp("WF/PW", "float", 0);
createProp("WF/CW", "float", 0);
createProp("WF/TF", "float", 0);
createProp("WF/CF", "float", 0);
createProp("WF/PF", "float", 0);
createProp("WF/TW", "float", 0);
createProp("WF/NF", "float", 0);
createProp("WF/LOAD", "float", 0);
createProp("WF/loadingN", "float", 0);

-- SSJ100-95 EFB window visibility. The EFB is never drawn on the aircraft panel.
createProp("efb/window_visible", "float", 0);



------------ Screens PA
createProp("sound/S11", "float", 0);
createProp("sound/S12", "float", 0);
createProp("sound/S13", "float", 0);
createProp("sound/S14", "float", 0);
createProp("sound/S15", "float", 0);
createProp("sound/S16", "float", 0);
createProp("sound/S17", "float", 0);

createProp("sound/S21", "float", 0);
createProp("sound/S22", "float", 0);
createProp("sound/S23", "float", 0);
createProp("sound/S24", "float", 0);
createProp("sound/S25", "float", 0);
createProp("sound/S26", "float", 0);
createProp("sound/S27", "float", 0);
createProp("sound/S28", "float", 0);

createProp("sound/S31", "float", 0);
createProp("sound/S32", "float", 0);
createProp("sound/S33", "float", 0);
createProp("sound/S34", "float", 0);
createProp("sound/S35", "float", 0);
createProp("sound/S36", "float", 0);
createProp("sound/S37", "float", 0);

------------ Screens PREP
createProp("prep/push_dir", "float", 0);
createProp("prep/push_dst", "float", 0);
createProp("prep/pushing", "float", 0);


createCommand("COMP1", "main_menu_subpanel")
createCommand("COMP2", "main_menu_subpanel")
createCommand("COMP3", "main_menu_subpanel")
createCommand("COMP4", "main_menu_subpanel")
createCommand("COMP5", "main_menu_subpanel")
createCommand("COMP6", "main_menu_subpanel")
createCommand("COMPup", "main_menu_subpanel")
createCommand("COMPdn", "main_menu_subpanel")
createCommand("RIGHT", "main_menu_subpanel")
createCommand("LEFT", "main_menu_subpanel")
createCommand("UP", "main_menu_subpanel")
createCommand("DOWN", "main_menu_subpanel")
createCommand("PLUS", "main_menu_subpanel")
createCommand("PPLUS", "main_menu_subpanel")
createCommand("MINUS", "main_menu_subpanel")
createCommand("MMINUS", "main_menu_subpanel")
createCommand("ENGAGE", "main_menu_subpanel")

createCommand("PLUS_fw", "main_menu_subpanel")
createCommand("PPLUS_fw", "main_menu_subpanel")
createCommand("MINUS_fw", "main_menu_subpanel")
createCommand("MMINUS_fw", "main_menu_subpanel")
createCommand("PLUS_prep", "main_menu_subpanel")
createCommand("MINUS_prep", "main_menu_subpanel")
createCommand("PLUS_wl", "main_menu_subpanel")
createCommand("MINUS_wl", "main_menu_subpanel")
createCommand("PLUS_pd", "main_menu_subpanel")
createCommand("PPLUS_pd", "main_menu_subpanel")
createCommand("MINUS_pd", "main_menu_subpanel")
createCommand("MMINUS_pd", "main_menu_subpanel")
createCommand("PPLUS_wl", "main_menu_subpanel")
createCommand("MMINUS_wl", "main_menu_subpanel")

createCommand("LOAD", "main_menu_subpanel")
createCommand("PLAY", "main_menu_subpanel")
createCommand("PUSHBACK", "main_menu_subpanel")

createProp("prep/pushT_long", "float", 40);
createProp("prep/pushT_lat", "float", 0);
createProp("prep/pushT_angle", "float", 0);
createProp("prep/pushT_is", "float", 0);
createProp("prep/pushT_tire", "float", 1);
createProp("prep/pushT_tire_rot", "float", 0);

createProp("prep/lock1", "float", 1);
createProp("prep/lock2", "float", 1);
createProp("prep/lock3", "float", 1);
createProp("prep/lock4", "float", 1);
createProp("prep/lock5", "float", 1);
createProp("prep/lock6", "float", 1);
createProp("prep/ice", "float", 0);
createProp("gpu/remove", "float", 0);
createProp("gpu/rot", "float", 0);

----------- Screens Clist
createProp("pd/m", "float", 0);
createProp("pd/line1", "string", 0);
createProp("pd/line2", "string", 0);
createProp("pd/line3", "string", 0);
createProp("pd/line4", "string", 0);
createProp("pd/line5", "string", 0);
createProp("pd/line6", "string", 0);
createProp("pd/line7", "string", 0);
createProp("pd/line8", "string", 0);
createProp("pd/line9", "string", 0);
createProp("pd/line10", "string", 0);
createProp("pd/line11", "string", 0);
createProp("pd/line12", "string", 0);
createProp("pd/line13", "string", 0);
createProp("pd/line14", "string", 0);
createProp("pd/line15", "string", 0);
createProp("pd/line16", "string", 0);
createProp("pd/line17", "string", 0);
createProp("pd/line18", "string", 0);
createProp("pd/line19", "string", 0);
createProp("pd/line20", "string", 0);
createProp("pd/line21", "string", 0);
createProp("pd/line22", "string", 0);
createProp("pd/line23", "string", 0);
createProp("pd/line24", "string", 0);
createProp("pd/line25", "string", 0);
createProp("pd/line26", "string", 0);
createProp("pd/line27", "string", 0);
createProp("pd/line28", "string", 0);
createProp("pd/line29", "string", 0);
createProp("pd/line30", "string", 0);
createProp("pd/line31", "string", 0);
createProp("pd/line32", "string", 0);
createProp("pd/line33", "string", 0);
createProp("pd/line34", "string", 0);
createProp("pd/line35", "string", 0);
createProp("pd/line36", "string", 0);
createProp("pd/line37", "string", 0);
createProp("pd/line38", "string", 0);
createProp("pd/line39", "string", 0);

----------- Electrical
createProp("elec/gpu1", "float", 0);
createProp("elec/gpu2", "float", 0);

createProp("elec/bat1", "float", 0);
createProp("elec/bat2", "float", 0);
createProp("elec/bat3", "float", 0);
createProp("elec/bat4", "float", 0);
createProp("elec/genL", "float", 0);
createProp("elec/genR", "float", 0);
createProp("elec/genA", "float", 0);
createProp("elec/galley", "float", 0);
createProp("elec/ext", "float", 0);
createProp("elec/disc1", "float", 0);
createProp("elec/disc2", "float", 0);
createProp("elec/disc3", "float", 0);

createProp("elec/cap1", "float", 0);
createProp("elec/cap2", "float", 0);
createProp("elec/cap3", "float", 0);
createProp("elec/cap4", "float", 0);
createProp("elec/cap5", "float", 0);
createProp("elec/cap6", "float", 0);
createProp("elec/cap7", "float", 0);
createProp("elec/cap8", "float", 0);

createProp("elec/load", "float", 0);
createProp("elec/lighting/load", "float", 0);
createProp("elec/aircond/load", "float", 0);
createProp("elec/AP/load", "float", 0);
createProp("elec/apu/load", "float", 0);
createProp("elec/fuel/load", "float", 0);
createProp("elec/hyd/load", "float", 0);

createProp("elec/genfailL", "float", 0);
createProp("elec/genfailR", "float", 0);
createProp("elec/genfailA", "float", 0);

createProp("elec/bat1load", "float", 0);
createProp("elec/bat2load", "float", 0);
createProp("elec/bat3load", "float", 0);
createProp("elec/bat4load", "float", 0);

createProp("elec/bat1v", "float", 0);
createProp("elec/bat2v", "float", 0);
createProp("elec/bat3v", "float", 0);
createProp("elec/bat4v", "float", 0);

createProp("elec/batcap1", "float", 35);
createProp("elec/batcap2", "float", 35);
createProp("elec/batcap3", "float", 35);
createProp("elec/batcap4", "float", 35);

createProp("elec/AClV", "float", 0);
createProp("elec/ACrV", "float", 0);
createProp("elec/DClV", "float", 0);
createProp("elec/DCrV", "float", 0);

createProp("elec/AClA", "float", 0);
createProp("elec/ACrA", "float", 0);
createProp("elec/DClA", "float", 0);
createProp("elec/DCrA", "float", 0);

createProp("elec/genlV", "float", 0);
createProp("elec/genrV", "float", 0);
createProp("elec/genaV", "float", 0);

createProp("elec/genlP", "float", 0);
createProp("elec/genrP", "float", 0);
createProp("elec/genaP", "float", 0);

createProp("elec/genlF", "float", 0);
createProp("elec/genrF", "float", 0);
createProp("elec/genaF", "float", 0);

createProp("elec/genE", "float", 0);
createProp("elec/geneV", "float", 0);
createProp("elec/geneP", "float", 0);



------------- Hydraulics

createProp("hyd/aux", "float", 0);
createProp("hyd/press1", "float", 0);
createProp("hyd/press2", "float", 0);
createProp("hyd/press3", "float", 0);
createProp("hyd/press4", "float", 0);

createProp("hyd/sys1", "float", 0);
createProp("hyd/sys2", "float", 0);
createProp("hyd/sys3", "float", 0);
createProp("hyd/sys4", "float", 0);

createProp("hyd/flow1", "float", 0);
createProp("hyd/flow2", "float", 0);

createProp("hyd/quan1", "float", 0);
createProp("hyd/quan2", "float", 0);

createProp("hyd/war1", "string", 0);
createProp("hyd/war2", "string", 0);
createProp("hyd/war3", "string", 0);
createProp("hyd/war4", "string", 0);
createProp("hyd/war5", "string", 0);
createProp("hyd/war6", "string", 0);

----------- Zoom
createCommand("ZOOM1", "main_menu_subpanel")
createCommand("ZOOM2", "main_menu_subpanel")
createCommand("ZOOM3", "main_menu_subpanel")
createCommand("ZOOM4", "main_menu_subpanel")
createCommand("ZOOM5", "main_menu_subpanel")
createCommand("ZOOM6", "main_menu_subpanel")
createCommand("ZOOM7", "main_menu_subpanel")
createCommand("ZOOM8", "main_menu_subpanel")
createCommand("ZOOM10", "main_menu_subpanel")

------------ APU
createProp("apu_FF", "float", 0);

---------- Fuel
createProp("fuel/LM", "float", 0);
createProp("fuel/RM", "float", 0);
createProp("fuel/LL", "float", 0);
createProp("fuel/RR", "float", 0);
createProp("fuel/Lt", "float", 0);
createProp("fuel/Rt", "float", 0);

createProp("fuel/cross", "float", 0);
createProp("fuel/start", "float", 0);

createProp("fuel/fuelLeft", "float", 0);
createProp("fuel/fuelRight", "float", 0);

createProp("fuel/butL1", "float", 0);
createProp("fuel/butL2", "float", 0);
createProp("fuel/butR1", "float", 0);
createProp("fuel/butR2", "float", 0);

createProp("fuel/pumpLt", "float", 0);
createProp("fuel/pumpRt", "float", 0);

createProp("fuel/jettisonARM", "float", 0);
createProp("fuel/jettisonACT", "float", 0);
createProp("fuel/cap1", "float", 0);
createProp("fuel/cap2", "float", 0);
createProp("galley/cap", "float", 0);
createProp("fuel/warntotal", "float", 0);


-- New
createProp("1-sim/joy_roll", "float", 0);
createProp("1-sim/joy_pitch", "float", 0);

----------- ECAM
createProp("ecam/mode", "float", 0);
createProp("ecam/submode", "float", 0);
createProp("ecam/sfd", "float", 0);
createProp("ecam/sfd1", "float", 0);
createProp("ecam/sfd2", "float", 0);
createProp("ecam/ecam", "float", 0);
createProp("ecam/SFDmode", "float", 0);
createProp("ecam/SFDsubmode", "float", 0);

createCommand("ecam/MODE0", "main_menu_subpanel")
createCommand("ecam/MODE1", "main_menu_subpanel")
createCommand("ecam/MODE2", "main_menu_subpanel")
createCommand("ecam/MODE3", "main_menu_subpanel")
createCommand("ecam/MODE4", "main_menu_subpanel")
createCommand("ecam/MODE5", "main_menu_subpanel")
createCommand("ecam/MODE6", "main_menu_subpanel")
createCommand("ecam/MODE7", "main_menu_subpanel")
createCommand("ecam/MODE8", "main_menu_subpanel")
createCommand("ecam/MODE9", "main_menu_subpanel")
createCommand("ecam/MODE10", "main_menu_subpanel")
createCommand("ecam/MODE11", "main_menu_subpanel")
createCommand("ecam/MODE12", "main_menu_subpanel")
createCommand("ecam/MODE13", "main_menu_subpanel")
createCommand("ecam/MODE14", "main_menu_subpanel")
createCommand("ecam/MODE15", "main_menu_subpanel")

--- FCTL
createProp("ecam/alr_trim", "float", 0);
createProp("ecam/elv_trim", "float", 0);
createProp("ecam/brk_trim", "float", 0);
createProp("ecam/nw_trim", "float", 0);
createProp("ecam/pitch_trim", "float", 0);
createProp("ecam/roll_trim", "float", 0);

-----------Info
createProp("ecam/ff0", "float", 0);
createProp("ecam/ff1", "float", 0);

createProp("endurence_lin_h", "float", 0);
createProp("endurence_lin_m", "float", 0);
createProp("endurence_avg_h", "float", 0);
createProp("endurence_avg_m", "float", 0);
createProp("distance_lin", "float", 0);
createProp("distance_avg", "float", 0);

createProp("time_tot_h", "float", 0);
createProp("time_tot_m", "float", 0);
createProp("time_tot_s", "float", 0);

createProp("fuel_use", "float", 0);
createProp("fuel_used", "float", 0);

createProp("dist_dst", "float", 0);
createProp("time_dst_h", "float", 0);
createProp("time_dst_m", "float", 0);

createProp("nm_flown", "float", 0);

createProp("info/line1", "string", 0);
createProp("info/status", "string", 0);
createProp("info/line2", "string", 0);
createProp("info/line3", "string", 0);
createProp("info/line4", "string", 0);
createProp("info/takeoff_ok", "float", 0);
createProp("info/line6", "string", 0);
createProp("info/line7", "string", 0);
createProp("info/line8", "string", 0);
createProp("info/line9", "string", 0);
createProp("info/line10", "string", 0);
createProp("info/line11", "string", 0);
createProp("info/line12", "string", 0);
createProp("info/line13", "string", 0);
createProp("info/line14", "string", 0);
createProp("info/line15", "string", 0);
createProp("info/line16", "string", 0);

createProp("info/liner1", "string", 0);
createProp("info/liner2", "string", 0);
createProp("info/liner3", "string", 0);
createProp("info/liner4", "string", 0);
createProp("info/landing_ok", "float", 0);
createProp("info/seatbelts", "float", 0);
createProp("info/nosmoke", "float", 0);
createProp("info/liner8", "string", 0);
createProp("info/liner9", "string", 0);
createProp("info/liner10", "string", 0);
createProp("info/liner11", "string", 0);
createProp("info/liner12", "string", 0);
createProp("info/liner13", "string", 0);
createProp("info/liner14", "string", 0);
createProp("info/irsok", "float", 0);
createProp("info/apubleedok", "float", 0);
createProp("info/takeoff_check", "float", 0);
createProp("info/landing_check", "float", 0);
createProp("info/elecapu", "float", 0);
createProp("info/parkbrk", "float", 0);
createProp("info/extpwr", "float", 0);
createProp("info/doorop", "float", 0);

createProp("ecam/n0", "string", 0);
createProp("ecam/n1", "string", 0);


-- FBW
createProp("fbw/war1", "string", 0);
createProp("fbw/war2", "string", 0);

-- failures
createProp("fai/door0", "float", 0);
createProp("fai/door1", "float", 0);
createProp("fai/door2", "float", 0);
createProp("fai/door3", "float", 0);
createProp("fai/door4", "float", 0);
createProp("fai/door5", "float", 0);



createProp("text/test", "string", "");
createProp("text/flch", "string", "");
createProp("text/ra", "string", "");




-- Shortbuts
createCommand("shortcuts/batteries", "main_menu_subpanel")
createCommand("shortcuts/apu_master", "main_menu_subpanel")
createCommand("shortcuts/apu_start", "main_menu_subpanel")
createCommand("shortcuts/apu_generator", "main_menu_subpanel")
createCommand("shortcuts/external_power", "main_menu_subpanel")
createCommand("shortcuts/ground_air", "main_menu_subpanel")
createCommand("shortcuts/air_apu", "main_menu_subpanel")
createCommand("shortcuts/air_both", "main_menu_subpanel")
createCommand("shortcuts/hydraulic_system_auto_tgl", "main_menu_subpanel")
createCommand("shortcuts/fuel_pumps", "main_menu_subpanel")
createCommand("shortcuts/igniter", "main_menu_subpanel")
createCommand("shortcuts/starter_L", "main_menu_subpanel")
createCommand("shortcuts/starter_R", "main_menu_subpanel")
createCommand("shortcuts/steering_tgl", "main_menu_subpanel")
createCommand("shortcuts/brake_tgl", "main_menu_subpanel")
createCommand("shortcuts/autobrake_rto", "main_menu_subpanel")
createCommand("shortcuts/deice", "main_menu_subpanel")
createCommand("shortcuts/press_auto", "main_menu_subpanel")
createCommand("shortcuts/FBW", "main_menu_subpanel")

createCommand("shortcuts/rmi_1", "main_menu_subpanel")
createCommand("shortcuts/rmi_2", "main_menu_subpanel")
createCommand("shortcuts/spoiler_arm", "main_menu_subpanel")
createCommand("shortcuts/cabin_press_up", "main_menu_subpanel")
createCommand("shortcuts/cabin_press_down", "main_menu_subpanel")
createCommand("shortcuts/vvi_up", "main_menu_subpanel")
createCommand("shortcuts/vvi_down", "main_menu_subpanel")
createCommand("shortcuts/generators_all", "main_menu_subpanel")
createCommand("shortcuts/batteries_all", "main_menu_subpanel")
createCommand("shortcuts/pitot_sensors", "main_menu_subpanel")
createCommand("shortcuts/surf_heat", "main_menu_subpanel")
createCommand("shortcuts/window_heat", "main_menu_subpanel")
createCommand("shortcuts/con_ign", "main_menu_subpanel")
createCommand("shortcuts/inlet_heat", "main_menu_subpanel")
createCommand("shortcuts/cargo_heat", "main_menu_subpanel")

createProp("zoom/DCT", "float", 0);


defineProperty("override_throttles", globalPropertyi("sim/operation/override/override_throttles"))
defineProperty("override_mixture", globalPropertyi("sim/operation/override/override_mixture"))
defineProperty("override_cs", globalPropertyf("sim/operation/override/override_control_surfaces"))
defineProperty("override_fc", globalPropertyf("sim/operation/override/override_flightcontrol"))
defineProperty("override_gearbrake", globalPropertyf("sim/operation/override/override_gearbrake"))
defineProperty("rto_brake_release", globalPropertyf("gear/rto_brake_request"))
defineProperty("native_rto_release", globalPropertyi("sim/cockpit2/switches/auto_brake_level"))
defineProperty("auto_brake_pressure_release", globalPropertyf("gear/auto_brake_pressure"))
defineProperty("auto_brake_pressure_before_release", globalPropertyf("gear/auto_brake_pressure_before"))
defineProperty("wheel_brake_release", globalPropertyf("sim/cockpit2/controls/wheel_brake_ratio"))
defineProperty("pilot_brake_left_available_release", globalPropertyi("sim/joystick/joy_mapped_axis_avail[6]"))
defineProperty("pilot_brake_right_available_release", globalPropertyi("sim/joystick/joy_mapped_axis_avail[7]"))
defineProperty("pilot_brake_left_release", globalPropertyf("sim/joystick/joy_mapped_axis_value[6]"))
defineProperty("pilot_brake_right_release", globalPropertyf("sim/joystick/joy_mapped_axis_value[7]"))

createProp("man1", "float", 0);
createProp("man2", "float", 0);

function newInterpolator(dataTable)
	return newRamzInterpolator(dataTable)
end

function interpolate(var, interpolator)
	return ramzTarate(interpolator, var)
end

function onAvionicsDone()
commandEnd(findCommand("sim/starters/engage_starter_1"))
commandEnd(findCommand("sim/starters/engage_starter_2"))
commandEnd(findCommand("sim/starters/engage_starter_3"))
set(override_throttles, 0)
set(override_mixture, 0)
set(override_cs, 0)
set(override_fc, 0)
set(override_gearbrake, 0)
if get(auto_brake_pressure_release) > 0 then
    set(wheel_brake_release, math.max(get(auto_brake_pressure_before_release),
        get(pilot_brake_left_available_release) == 1 and get(pilot_brake_left_release) or 0,
        get(pilot_brake_right_available_release) == 1 and get(pilot_brake_right_release) or 0))
    set(auto_brake_pressure_release, 0)
end
-- Release any legacy native RTO selection on unload.
if get(rto_brake_release) > 0 then
    set(rto_brake_release, 0)
    set(native_rto_release, 1)
end
end


panel1 = subpanel {
    position = { 50 , 20 , 300, 400 };
    noBackground = false;
    noClose = true;
    movable = true;
    clickable = true;
    noResize = true;
    components = {
		 panel1 {
         position = { 0, 0, 462, 512 },

         };
	};
}

-- The EFB is a native XPLM browser window in plugins/SSJ100-95.
-- No SASL popup or panel component is registered, so desktop edges cannot clip it.

function update()
    -- Native throttle authority by default; active controllers request overrides.
    set(override_throttles, 0)
	if get(local_FN) == 0 then
		table.insert(components, engine_sound{locX = 4.4, locY = -1.6, locZ = -1.97, engn_num = 1})
		table.insert(components, engine_sound{locX = -4.4, locY = -1.6, locZ = -1.97, engn_num = 2})
	end
updateAll(components)
end

XPversion = getXPVersion()

components={
time_logic{},
start{},
power{},
culculations{},
animations{},
animations2{},
blades{},
sound{},
PA{},
FW{},
PREP{},
screens{},
info{},
AP{},
map{},
ice{},
lighting{},
fuel{},
nose_wheel{},
fma{},
speed_reference{},
-- zoom{},
ECAM{},
misc{},
ias_clamp{},
aircond{},
failures{},
apu{},
hydraulic{},
clist{},
-- Custom ARMED touchdown / rejected-takeoff deployment, before surface control.
auto_speedbrakes{},
FBW{},
FBW2{},
buttons{},
-- flap_test{} отключён: стенд пришивал cg_offset_z каждый кадр, и X-Plane
-- перекидывала вес между крайними станциями, ломая верификацию загрузки EFB.

reflect{
	position={0, 0, 400, 550}
},


panel_logic {
	panel_20 = panel1,
	},
-- Apply the start throttle limit after APU, FBW and button updates.
starter{},

-- Native EFB window and SSJ100_EFB_TOGGLE are owned by plugins/SSJ100-95.

}
