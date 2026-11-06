defineProperty("s11", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[0]"))
defineProperty("s12", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[8]"))
defineProperty("s13", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[22]"))
defineProperty("s14", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[23]"))
defineProperty("s15", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[24]"))
defineProperty("s16", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[25]"))
defineProperty("s17", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[29]"))
defineProperty("s18", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[30]"))
defineProperty("s19", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[31]"))

defineProperty("s21", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[0]"))
defineProperty("s22", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[8]"))
defineProperty("s23", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[22]"))
defineProperty("s24", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[23]"))
defineProperty("s25", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[24]"))
defineProperty("s26", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[25]"))
defineProperty("s27", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[29]"))
defineProperty("s28", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[30]"))
defineProperty("s29", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[31]"))

defineProperty("p21", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[1]"))
defineProperty("p22", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[9]"))
defineProperty("p23", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[10]"))
defineProperty("p24", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[11]"))
defineProperty("p25", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[12]"))
defineProperty("p26", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[13]"))
defineProperty("p27", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[14]"))
defineProperty("p28", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[15]"))
defineProperty("p29", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[19]"))
defineProperty("p210", globalPropertyf("sim/flightmodel2/wing/spoiler2_deg[21]"))

defineProperty("p11", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[1]"))
defineProperty("p12", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[9]"))
defineProperty("p13", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[10]"))
defineProperty("p14", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[11]"))
defineProperty("p15", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[12]"))
defineProperty("p16", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[13]"))
defineProperty("p17", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[14]"))
defineProperty("p18", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[15]"))
defineProperty("p19", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[19]"))
defineProperty("p110", globalPropertyf("sim/flightmodel2/wing/spoiler1_deg[21]"))

local s={s11, s12, s13, s14, s15, s16, s17, s18, s19, p11, p12, p13, p14, p15, p16, p17, p18, p19, p110,s21, s22, s23, s24, s25, s26, s27, s28, s29, p21, p22, p23, p24, p25, p26, p27, p28, p29, p210}


defineProperty("FBW", globalPropertyf("FBW"))


function update()
	
	if get(FBW)==1 then for i=1,38 do set(s[i], 0) end end
	
end



