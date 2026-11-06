size = {400, 550}

defineProperty("dsp1", globalPropertyf("DSP1"))
defineProperty("dsp2", globalPropertyf("DSP2"))
defineProperty("dsp3", globalPropertyf("DSP3"))
defineProperty("dsp4", globalPropertyf("DSP4"))

defineProperty("brt", globalPropertyf("misc/reflect"))
defineProperty("brtB", globalPropertyf("misc/reflectB"))
defineProperty("night", globalPropertyf("sim/graphics/scenery/percent_lights_on")) -- how dark it is

imageR={loadImage("reflectionsR.png", 0,0, 635*2, 290*2),loadImage("reflectionsRn.png", 0,0, 635*2, 290*2)}
imageM={loadImage("reflectionsM.png", 0,0, 635*2, 290*2),loadImage("reflectionsMn.png", 0,0, 635*2, 290*2)}
imageS={loadImage("reflectionsS.png", 0,0, 635*2, 290*2),loadImage("reflectionsSn.png", 0,0, 635*2, 290*2)}
imageU={loadImage("reflectionsU.png", 0,0, 635*2, 290*2),loadImage("reflectionsUb.png", 0,0, 635*2, 290*2)}
imageC={loadImage("reflectionsC.png", 0,0, 635*2, 290*2),loadImage("reflectionsCn.png", 0,0, 635*2, 290*2),loadImage("reflectionsCb.png", 0,0, 635*2, 290*2)}

defineProperty("X", globalPropertyf("sim/graphics/view/pilots_head_x")) 
defineProperty("Y", globalPropertyf("sim/graphics/view/pilots_head_y")) 
defineProperty("Z", globalPropertyf("sim/graphics/view/pilots_head_z")) 
defineProperty("psi", globalPropertyf("sim/graphics/view/pilots_head_psi")) 
defineProperty("theta", globalPropertyf("sim/graphics/view/pilots_head_the")) 

j=0
function draw()

	local Dark=get(night)

--	set(brt,0.1)
	local x=get(X)+0.460248
	local y=get(Y)-0.5212
	local z=get(Z)+10.85
	
	if get(psi)<180 then 
		x=x-get(psi)*0.01
	else
		x=x-(get(psi)-360)*0.01
	end
	
	if get(theta)<180 then 
		y=y-get(theta)*0.01
	else
		y=y-(get(theta)-360)*0.01
	end
	

	if Dark>0.5 then j=2 else j=1 end
	drawTexturePart(imageR[j], 2240, 1510, 570, 510, 0.265-x*0.14, 0+y*0.35, 0.28, 0.5,1,1,1,get(brt))
	drawTexturePart(imageM[j], 2810, 1510, 420, 510, 0.26-(x-0.435)*0.14, 0+y*0.35, 0.22, 0.5,1,1,1,get(brt))
	drawTexturePart(imageR[j], 3520, 1510, 570, 510, 0.265+(x-0.812)*0.14, 0+y*0.35, 0.28, 0.5,1,1,1,get(brt))
	drawTexturePart(imageS[j], 3230, 1510, 280, 510, 0.262+(x-0.812)*0.14, 0+y*0.35, 0.14, 0.5,1,1,1,get(brt))
	drawTexturePart(imageS[j], 1960, 1510, 280, 510, 0.265-x*0.14, 0+y*0.35, 0.14, 0.5,1,1,1,get(brt))
	drawTexturePart(imageU[1], 2530, 1360, 420, 150, 0.3-(x-0.41)*0.14, 0.2+(y*0.5+z*0.5)*0.35, 0.22, 0.2,1,1,1,get(brt))
	drawTexturePart(imageU[1], 2950, 1340, 280, 170, 0.25-(x-0.41)*0.14, 0.2+z*0.35, 0.23*1.2, 0.2*1.2,1,1,1,get(brt))
	drawTexturePart(imageC[j], 2860, 1150, 310, 170, 0.155+(x-0.45)*0.14, 0.2+y*0.35, 0.52, 0.4,1,1,1,get(brt))
	--set(brtB, 1)
	drawTexturePart(imageU[2], 2530, 1360, 420, 150, 0.3-(x-0.41)*0.14, 0.2+(y*0.5+z*0.5)*0.35, 0.22, 0.2,1,1,1,get(brtB))	
	drawTexturePart(imageU[2], 2950, 1340, 280, 170, 0.25-(x-0.41)*0.14, 0.2+z*0.35, 0.23*1.2, 0.2*1.2,1,1,1,get(brtB))
	drawTexturePart(imageC[3], 2860, 1150, 310, 170, 0.155+(x-0.45)*0.14, 0.2+y*0.35, 0.52, 0.4,1,1,1,get(brtB))
	
	
	
	
	
	
	
	
	
	
	
	--set(dsp1, get(brtB))
	--set(dsp2, get(brt))
	--set(dsp3, Dark)
	--set(dsp4, -get(psi)+q360)
end