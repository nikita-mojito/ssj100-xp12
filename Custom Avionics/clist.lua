defineProperty("COMP", globalPropertyf("screens/COMP"))
defineProperty("PA", globalPropertyf("screens/PA"))
defineProperty("LINE", globalPropertyf("screens/LINE"))

defineProperty("line1", globalPropertys("pd/line1"))
defineProperty("line2", globalPropertys("pd/line2"))
defineProperty("line3", globalPropertys("pd/line3"))
defineProperty("line4", globalPropertys("pd/line4"))
defineProperty("line5", globalPropertys("pd/line5"))
defineProperty("line6", globalPropertys("pd/line6"))
defineProperty("line7", globalPropertys("pd/line7"))
defineProperty("line8", globalPropertys("pd/line8"))
defineProperty("line9", globalPropertys("pd/line9"))
defineProperty("line10", globalPropertys("pd/line10"))
defineProperty("line11", globalPropertys("pd/line11"))
defineProperty("line12", globalPropertys("pd/line12"))
defineProperty("line13", globalPropertys("pd/line13"))
defineProperty("line14", globalPropertys("pd/line14"))
defineProperty("line15", globalPropertys("pd/line15"))
defineProperty("line16", globalPropertys("pd/line16"))
defineProperty("line17", globalPropertys("pd/line17"))
defineProperty("line18", globalPropertys("pd/line18"))
defineProperty("line19", globalPropertys("pd/line19"))
defineProperty("line20", globalPropertys("pd/line20"))
defineProperty("line21", globalPropertys("pd/line21"))
defineProperty("line22", globalPropertys("pd/line22"))
defineProperty("line23", globalPropertys("pd/line23"))
defineProperty("line24", globalPropertys("pd/line24"))
defineProperty("line25", globalPropertys("pd/line25"))
defineProperty("line26", globalPropertys("pd/line26"))
defineProperty("line27", globalPropertys("pd/line27"))
defineProperty("line28", globalPropertys("pd/line28"))
defineProperty("line29", globalPropertys("pd/line29"))
defineProperty("line30", globalPropertys("pd/line30"))
defineProperty("line31", globalPropertys("pd/line31"))
defineProperty("line32", globalPropertys("pd/line32"))
defineProperty("line33", globalPropertys("pd/line33"))
defineProperty("line34", globalPropertys("pd/line34"))
defineProperty("line35", globalPropertys("pd/line35"))
defineProperty("line36", globalPropertys("pd/line36"))
defineProperty("line37", globalPropertys("pd/line37"))
defineProperty("line38", globalPropertys("pd/line38"))
defineProperty("line39", globalPropertys("pd/line39"))

defineProperty("m", globalPropertyf("pd/m"))

local line={line1, line2, line3, line4, line5, line6, line7, line8, line9, line10, line11, line12, line13, line14, line15, line16, line17, line18, line20, line21, line22, line23, line24, line25, line26, line27, line28, line29, line30, line31, line32, line33, line34, line35, line36, line37, line38, line39}

defineProperty("dsp1", globalPropertyf("DSP1"))
local text={
"--- prestart ---",
"1. Turn on pax and batteries",
"2. Turn on interior lighting",
"3. Push external power to on",
"4. in gr panel connect the GPU",
"5. set air to ground in oh panel",
"6. set temperatures for your comfort",
"   level",
"7. set air fans according to ",
"   weather conditions",
"8. load or input flightplan",
"9. contact atc",
"10. set qnh and other data",
"11. on the wf panel set flight data ",
"12. open left forward door",
"13. on the wf panel start loading",
"14. welcome the passengers onboard",
"",
"--- start ---",
"15. ask atc for start",
"16. close doors and announce",
"17. check cabin ready",
"18. engage fuel pumps",
"19. open Ltank and etank valeves",
"20. press apu master switch",
"21. check electical screen",
"22. turn on nav lights",
"23. engage apu and wait till avail",
"24. engage apu generator",
"25. disonect gpu",
"26. engage cross feed valve and combi",
"27, on the gr panel remove all locks",
"28. choose distance to push",
"29. choose direction of push",
"30. release parking brake",
"31. start pushback",
"32. start safety onboard",
"33. set hydraulic systems on auto",
"34. set left engine master to on",
"35. set engine start to ign",
"36. press left starter",
"37. set right engine master to on",
"38. press right starter",
"39. switch engine start to norm",
"",
"--- before taxi ---",
"40. engage both bleed air valves",
"41. engage generators",
"42. disconnect apu generator",
"43. turn on cargo heat",
"44. turn on de ice as needed",
"45. engage galley power (if needed)",
"46. disengage apu",
"47. set cabin alt and vvi",
"",
"--- taxi ---",
"48. ask atc for premission",
"49. check doors and cruise page",
"50. set steering to ground",
"51. check that starter is on norm",
"52. start taxi. speed limit is 15 kts",
"53. line up ranway and report to atc",
"",
"--- take off and climb",
"55. annouce prepare for takeoff",
"56. set flaps to appropriate level",
"57. get atc premission",
"58. set transponder to mode c",
"59. set autobrakes to rto",
"60. push throttle to toga",
"61. reach v2 to set steering to air",
"62. reach v1 and pullback on the stick",
"63. reach 15 ft and retract gear",
"64. continue climb to FL100 at 250 kts",
"65. retract the flaps",
"66. annouce contunue climb",
"67. reach cruise level and annouce",
"68. turn off seatbelts sign (if applicable)"
}
set(m, 0)
function update()
	local pa=get(PA)
	local comp=get(COMP)
	
	
	M=get(m)
	
	if comp==4 then
		for i=1,38 do
			set(line[i], text[i+M])
		end
	end	
	
	
end

PLUS_pd = findCommand("PLUS_pd")
function PLUS_pd_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
	set(m, math.min(get(m)+1, 78-38))
	end
return 0
end
registerCommandHandler(PLUS_pd, 0, PLUS_pd_handler)

MINUS_pd = findCommand("MINUS_pd")
function MINUS_pd_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
	set(m, math.max(get(m)-1,0))
	end
return 0
end
registerCommandHandler(MINUS_pd, 0, MINUS_pd_handler)	

PPLUS_pd = findCommand("PPLUS_pd")
function PPLUS_pd_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
	set(m, math.min(get(m)+10, 78-38))
	end
return 0
end
registerCommandHandler(PPLUS_pd, 0, PPLUS_pd_handler)

MMINUS_pd = findCommand("MMINUS_pd")
function MMINUS_pd_handler(phase)  -- for all commands phase equals: 0 on press; 1 while holding; 2 on release
	if 0 == phase then
	set(m, math.max(get(m)-10,0))
	end
return 0
end
registerCommandHandler(MMINUS_pd, 0, MMINUS_pd_handler)	
