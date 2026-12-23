--[[RRJ-95/SSJ-100
  Program Script Name	:	efb.lua
  Editing Author Name :	Nikita K.
  Revisions:
  DATE          REV NO        		DESCRIPTION
  2026-08-15	v1.4				Start of Dev

--]]
-- SSJ EFB: native SASL display, offline scenery maps and aircraft controls.
size={1024,768}
defineProperty('popup',false)
local font=loadFont('font_2.fnt')
local base=nil
for _,p in ipairs({(panelDir or '.')..'/Custom Avionics/',(panelDir or '.')..'/', 'Custom Avionics/'}) do
    local f=io.open(p..'efb_map.lua','r')
    if f then f:close(); base=p; break end
end
assert(base,'EFB module directory not found')
local map=assert(loadfile(base..'efb_map.lua'))()
local perf=assert(loadfile(base..'efb_perf.lua'))()
local data=base..'efb_data/'
local refs={}
local function prop(n) if not refs[n] then refs[n]=globalPropertyf(n) end return refs[n] end
local function val(n) return get(prop(n)) or 0 end
local function put(n,v) set(prop(n),v) end
local latref='sim/flightmodel/position/latitude'
local lonref='sim/flightmodel/position/longitude'
local gsref='sim/flightmodel/position/groundspeed'
local hdgref='sim/flightmodel/position/true_psi'
local brake='sim/cockpit2/controls/parking_brake_ratio'
local pages={'HOME','OFP','PERF','W&B','GROUND','CHECKLIST','MAP','SETTINGS'}
local page='HOME'
local hits,checked,airports,ofp={},{},{},{}
local airport,selected,route,startNode=nil,nil,{},nil
local zoom,follow,planning,panX,panY=0.12,true,false,0,0
local brightness,ofpPage,checkPage=1,1,1
local perfTab,tow,ldw,toFlap,ldgFlap,v1Ratio='T',40000,36000,1,6,1.0
local status='READY'
local timer=10
local dragging=nil
local C={bg={0.025,0.038,0.065},panel={0.05,0.075,0.115},button={0.09,0.13,0.19},
    white={0.91,0.94,0.98},muted={0.52,0.62,0.73},blue={0.13,0.43,0.83},
    cyan={0.2,0.81,0.86},green={0.3,0.85,0.58},amber={1,0.7,0.27}}
local function rect(x,y,w,h,c) drawRectangle(x,y,w,h,c[1]*brightness,c[2]*brightness,c[3]*brightness,1) end
local function text(x,y,s,c,k) c=c or C.white; drawText(font,x,y,tostring(s),c[1]*brightness,c[2]*brightness,c[3]*brightness,k or 1) end
local function button(x,y,w,h,label,fn,active)
    rect(x,y,w,h,active and C.blue or C.button); text(x+10,y+13,label,C.white,0.8)
    hits[#hits+1]={x=x,y=y,w=w,h=h,fn=fn}
end
local function numberControl(y,label,value,step,minValue,maxValue,onChange)
    text(160,y+14,label,C.muted,0.8)
    text(350,y+14,string.format('%.0f',value),C.white,1)
    button(460,y,45,40,'-',function() onChange(math.max(minValue,value-step)) end)
    button(515,y,45,40,'+',function() onChange(math.min(maxValue,value+step)) end)
end
local function line(x1,y1,x2,y2,c,width)
    local a,b,d,e=map.clip(x1,y1,x2,y2,150,130,995,615)
    if not a then return end
    -- Legacy SASL builds differ in line APIs; rectangles work on this runtime.
    local count=math.ceil(math.max(math.abs(d-a),math.abs(e-b)))
    count=math.max(count,1)
    for i=0,count,2 do rect(a+(d-a)*i/count,b+(e-b)*i/count,width or 2,width or 2,c) end
end
local function safeGround()
    return val('sim/flightmodel/failures/onground_any')==1 and val(gsref)<0.5 and val(brake)>0.5
end
local function guarded(fn)
    return function() if safeGround() then fn() else status='STOP AIRCRAFT / SET PARKING BRAKE' end end
end
local function setPerfRatio(mouseX)
    v1Ratio=0.70+0.30*math.max(0,math.min(1,(mouseX-175)/350))
    v1Ratio=math.floor(v1Ratio*100+0.5)/100
end
local function setCgTarget(mouseX)
    if not safeGround() then status='STOP AIRCRAFT / SET PARKING BRAKE';return end
    if val('WF/LOAD')==1 then status='CG EDIT DISABLED DURING LOAD';return end
    local cg=12+24*math.max(0,math.min(1,(mouseX-625)/330))
    cg=math.floor(cg*10+0.5)/10
    put('WF/targetCG',cg)
    status=string.format('TARGET TOW CG %.1f%% MAC / RELOAD REQUIRED',cg)
end
local function reload()
    ofp={}
    local f=io.open(data..'ofp.txt','r')
    if f then
        for s in f:lines() do
            s=s:gsub('[^ -~]','?')
            if s=='' then ofp[#ofp+1]='' end
            while #s>0 do ofp[#ofp+1]=s:sub(1,78); s=s:sub(79) end
        end
        f:close()
    end
    ofpPage=1
end
local f=io.open(data..'airports.txt','r')
if f then
    for s in f:lines() do
        local id,lat,lon,name=s:match('^([^|]+)|([^|]+)|([^|]+)|(.+)$')
        if id then airports[#airports+1]={id=id,lat=tonumber(lat),lon=tonumber(lon),name=name} end
    end
    f:close()
end
reload()
local checklists={
    {'COCKPIT PREPARATION','Batteries and electrical power','Interior lighting','Ground power connected / selected','Air conditioning configured','Flight plan and fuel checked','Altimeters and flight instruments','Passengers / cargo loaded','Departure briefing complete'},
    {'ENGINE START','Start clearance received','Doors closed / cabin ready','Fuel pumps and valves configured','APU available / generator on','GPU disconnected','Covers and chocks removed','Hydraulic systems AUTO','Engine 1 and 2 started / parameters checked','Ignition NORMAL'},
    {'BEFORE TAXI','Bleeds and generators configured','APU as required','Flight controls checked','Takeoff flaps selected','Trim set from load sheet','Brakes and steering checked','Taxi clearance received'},
    {'BEFORE TAKEOFF','Cabin ready','Takeoff briefing complete','Flight instruments and speeds checked','Transponder and lights set','Runway and departure verified'},
    {'APPROACH / LANDING','Arrival briefing complete','Landing data and altimeters set','Seat belts ON','Landing gear DOWN','Landing flaps set','Spoilers and autobrake checked','Landing checklist complete'},
    {'PARKING / SHUTDOWN','Parking brake SET','Electrical supply established','Engines shut down','Seat belts OFF','Beacon OFF','Ground services as required'}
}
local fields={
    {'PASSENGERS','screens/NumPas',1,0,108}, {'CARGO KG','screens/CargoWT',100,0,4200},
    {'TRIP KM','screens/Distance',100,0,6000},{'ALTERNATE KM','screens/Alternative',50,0,2000},
    {'RESERVE %','screens/Contingiency',1,0,10},{'TAXI MIN','screens/Taxi',5,0,60},
    {'APU MIN','screens/Apu',5,0,60}}
local services={{'GPU 1','elec/gpu1'},{'GPU 2','elec/gpu2'},
    {'PAX DOOR L','sim/cockpit2/switches/custom_slider_on[0]'},
    {'PAX DOOR R','sim/cockpit2/switches/custom_slider_on[1]'},
    {'CARGO FWD','sim/cockpit2/switches/custom_slider_on[10]'},
    {'CARGO AFT','sim/cockpit2/switches/custom_slider_on[11]'},
    {'DE-ICING','prep/ice'}}
local function point(lat,lon)
    local centerLat=follow and val(latref) or (selected and selected.lat or val(latref))
    local centerLon=follow and val(lonref) or (selected and selected.lon or val(lonref))
    local x,y=map.project(lat,lon,centerLat,centerLon)
    return 572+x*zoom+panX,370+y*zoom+panY
end
local function mapPage()
    text(153,662,selected and (selected.id..' / '..selected.name:sub(1,38)) or 'NO NEARBY AIRPORT',C.white,1)
    button(150,625,130,35,'FOLLOW',function() follow=true; panX=0;panY=0 end,follow)
    button(290,625,130,35,'AIRPORT',function() follow=false;panX=0;panY=0 end,not follow)
    button(430,625,150,35,'PLAN TAXI',function() planning=not planning end,planning)
    button(590,625,120,35,'CLEAR',function() route={};startNode=nil end)
    button(850,625,65,35,'+',function() zoom=math.min(1.5,zoom*1.5) end)
    button(925,625,65,35,'-',function() zoom=math.max(0.008,zoom/1.5) end)
    rect(150,130,845,485,{0.025,0.065,0.060})
    if airport then
        for _,r in ipairs(airport.lines) do
            local x,y=point(r[1],r[2]);local u,v=point(r[3],r[4])
            line(x,y,u,v,r[5]=='T' and C.amber or C.button,1)
        end
        for _,r in ipairs(airport.runways) do
            local x,y=point(r[1],r[2]);local u,v=point(r[3],r[4]);line(x,y,u,v,C.muted,5)
            if x>155 and x<900 and y>150 and y<595 then text(x,y,r[5],C.white,0.7) end
        end
        for _,e in ipairs(airport.edges) do
            local a,b=airport.nodes[e.from],airport.nodes[e.to]
            if a and b then
                local x,y=point(a.lat,a.lon);local u,v=point(b.lat,b.lon);line(x,y,u,v,C.amber,2)
                if e.name~='' and x>160 and x<925 and y>145 and y<595 and math.abs(x-u)+math.abs(y-v)>35 then text(x,y,e.name:sub(1,10),C.muted,0.65) end
            end
        end
        for _,e in ipairs(route) do
            local a,b=airport.nodes[e.from],airport.nodes[e.to]
            local x,y=point(a.lat,a.lon);local u,v=point(b.lat,b.lon);line(x,y,u,v,C.cyan,4)
        end
        if planning then
            for id,n in pairs(airport.nodes) do
                local x,y=point(n.lat,n.lon)
                if x>160 and x<980 and y>145 and y<600 then rect(x-3,y-3,6,6,id==startNode and C.cyan or C.amber) end
            end
        end
    else text(190,370,'NO AIRPORT GEOMETRY WITHIN 40 KM',C.amber) end
    local x,y=point(val(latref),val(lonref)); local h=math.rad(val(hdgref))
    line(x,y,x+math.sin(h)*20,y+math.cos(h)*20,C.cyan,4)
    line(x-8,y-3,x,y+3,C.cyan,3);line(x,y+3,x+8,y-3,C.cyan,3)
    text(165,105,'NORTH UP / '..string.format('%.0f M',100/zoom)..' PER 100 PX',C.muted,0.75)
    text(165,78,airport and #airport.edges==0 and 'SCENERY HAS NO TAXI ROUTING NETWORK / ROUTE PLANNING UNAVAILABLE' or (planning and 'SELECT START NODE, THEN DESTINATION. FOLLOW ATC CLEARANCE.' or 'AIRPORT MODE: ARROW BUTTONS PAN THE MAP.'),C.muted,0.75)
    for i,d in ipairs({{'<',-100,0},{'>',100,0},{'UP',0,-100},{'DN',0,100}}) do
        button(715+(i-1)*70,85,60,35,d[1],function() follow=false;panX=panX+d[2];panY=panY+d[3] end)
    end
end
function draw()
    hits={}
    rect(0,0,1024,768,C.bg);rect(0,0,130,768,C.panel)
    text(18,726,'SUPERJET',C.cyan,0.9);text(18,704,'FLIGHT BAG',C.muted,0.7)
    for i,name in ipairs(pages) do button(9,642-(i-1)*73,112,54,name,function() page=name;status='READY' end,page==name) end
    text(153,731,'SSJ 100 / '..page,C.white,1.15)
    local z=math.floor(val('sim/time/zulu_time_sec'))%86400
    text(840,731,string.format('%02d:%02dZ',math.floor(z/3600),math.floor(z%3600/60)),C.cyan)
    rect(150,706,845,1,C.button)
    if page=='MAP' then mapPage()
    elseif page=='HOME' then
        text(158,652,'READY FOR YOUR NEXT FLIGHT',C.white,1.25)
        text(158,620,selected and ('NEAR '..selected.id..' / '..selected.name:sub(1,45)) or 'ACQUIRING AIRPORT',C.muted,0.85)
        local cards={{'GROUND SPEED',val(gsref)*1.943844,'KT'},{'ALTITUDE',val('sim/cockpit2/gauges/indicators/altitude_ft_pilot'),'FT'},
            {'FUEL',val('sim/flightmodel/weight/m_fuel_total'),'KG'},{'GROSS WEIGHT',val('sim/flightmodel/weight/m_total'),'KG'}}
        for i,c in ipairs(cards) do
            local x=155+((i-1)%2)*425;local y=420-math.floor((i-1)/2)*170
            rect(x,y,405,145,C.panel);text(x+20,y+110,c[1],C.muted,0.85)
            text(x+20,y+55,string.format('%.0f',c[2]),C.white,1.8);text(x+20,y+22,c[3],C.cyan,0.8)
        end
        button(155,155,260,50,'OPEN FLIGHT PLAN',function() page='OFP' end)
        button(440,155,260,50,'AIRPORT MOVING MAP',function() page='MAP' end)
    elseif page=='OFP' then
        text(155,655,'DISPATCH / OPERATIONAL FLIGHT PLAN',C.white,1.1)
        button(845,640,140,40,'RELOAD',reload)
        if #ofp==0 then
            text(155,550,'NO FLIGHT PLAN LOADED',C.amber)
            text(155,510,'Import your SimBrief OFP with tools/efb_data.py.',C.muted,0.85)
            text(155,475,'See docs/EFB.md for the import command.',C.muted,0.85)
        end
        for i=1,20 do text(155,600-i*23,ofp[(ofpPage-1)*20+i] or '',C.white,0.8) end
        button(155,70,110,40,'PREVIOUS',function() ofpPage=math.max(1,ofpPage-1) end)
        button(280,70,110,40,'NEXT',function() ofpPage=math.min(math.max(1,math.ceil(#ofp/20)),ofpPage+1) end)
        text(420,84,'PAGE '..ofpPage..' / '..math.max(1,math.ceil(#ofp/20)),C.muted,0.8)
    elseif page=='W&B' then
        text(155,655,'LOAD PLANNING',C.white,1.1)
        for i,item in ipairs(fields) do
            local y=590-(i-1)*60
            text(160,y+14,item[1],C.muted,0.8);text(350,y+14,string.format('%.0f',val(item[2])),C.white,1)
            button(460,y,45,40,'-',guarded(function() if val('WF/LOAD')~=1 then put(item[2],math.max(item[4],val(item[2])-item[3])) end end))
            button(515,y,45,40,'+',guarded(function() if val('WF/LOAD')~=1 then put(item[2],math.min(item[5],val(item[2])+item[3])) end end))
        end
        rect(600,190,385,430,C.panel)
        local rows={{'PLANNED FUEL','WF/NF'},{'TRIP FUEL','WF/TF'},{'RESERVE FUEL','WF/CF'},{'PAYLOAD PAX','WF/PW'},{'CARGO','WF/CW'}}
        for i,r in ipairs(rows) do text(620,600-i*38,r[1]..'  '..string.format('%.0f KG',val(r[2])),C.white,0.8) end
        text(620,375,string.format('TOW CG  %.2f%% MAC',val('WF/towCG')),C.cyan,0.9)
        text(620,345,string.format('ZFW CG  %.2f%% MAC',val('WF/zfwCG')),C.white,0.8)
        text(620,315,'TARGET TOW CG',C.muted,0.7)
        button(835,294,130,32,'AUTO CG',guarded(function()
            if val('WF/LOAD')~=1 then put('WF/targetCG',-1);status='PROPORTIONAL CG / RELOAD REQUIRED' end
        end),val('WF/targetCG')<0)
        local target=val('WF/targetCG')
        local shown=target>=0 and target or math.max(12,math.min(36,val('WF/towCG')))
        local knob=625+330*(shown-12)/24
        rect(625,250,330,8,C.button);rect(625,250,math.max(0,knob-625),8,C.blue)
        rect(knob-6,239,12,30,C.cyan)
        text(620,217,string.format('TARGET %s / LIMITS %.1f..%.1f',target>=0 and string.format('%.1f',target) or 'AUTO',val('WF/cgFwd'),val('WF/cgAft')),C.white,0.7)
        text(620,197,target>=0 and val('WF/cgTargetMet')<0.5 and 'CLOSEST ACHIEVABLE ALLOCATION' or '108-SEAT PROVISIONAL MODEL',C.amber,0.65)
        hits[#hits+1]={x=615,y=230,w=350,h=55,slider='cg'}
        button(155,130,220,45,'LOAD AIRCRAFT',guarded(function() if val('WF/LOAD')==0 then commandOnce(findCommand('LOAD')) else status='LOAD ACTIVE OR ALREADY COMPLETE' end end))
        button(390,130,170,45,'CANCEL LOAD',function() if val('WF/LOAD')==1 then put('WF/LOAD',0) end end)
        local msg=get(globalPropertys('WF/loadMsg')) or ''
        text(155,90,'LOAD STATE '..val('WF/LOAD')..'  '..msg,C.amber,0.85)
    elseif page=='GROUND' then
        text(155,655,'GROUND SERVICES',C.white,1.1)
        text(155,620,'STOPPED ON GROUND / PARKING BRAKE REQUIRED',C.muted,0.8)
        for i,s in ipairs(services) do
            local x=155+((i-1)%2)*425;local y=520-math.floor((i-1)/2)*90
            button(x,y,400,65,s[1]..(val(s[2])>0.5 and ' / ON' or ' / OFF'),guarded(function() put(s[2],1-val(s[2])) end),val(s[2])>0.5)
        end
        button(155,130,400,55,'OPEN LEGACY GROUND / PUSHBACK',function() commandOnce(findCommand('COMP3'));status='GROUND PAGE ON AIRCRAFT TERMINAL' end)
    elseif page=='CHECKLIST' then
        local list=checklists[checkPage]
        text(155,655,list[1],C.white,1.1)
        for i=2,#list do
            local key=checkPage..':'..i
            button(155,610-(i-1)*46,830,38,(checked[key] and '[X]  ' or '[  ]  ')..list[i],function() checked[key]=not checked[key] end,checked[key])
        end
        button(155,100,140,40,'PREVIOUS',function() checkPage=math.max(1,checkPage-1) end)
        button(310,100,140,40,'NEXT',function() checkPage=math.min(#checklists,checkPage+1) end)
        button(820,100,165,40,'RESET CHECKS',function() checked={} end)
        text(155,70,'SIMULATOR FLOW / BASED ON BUNDLED AIRCRAFT CHECKLIST',C.muted,0.75)
    elseif page=='PERF' then
        text(155,655,'AFM PERFORMANCE CALCULATOR',C.white,1.1)
        button(155,605,180,38,'TAKEOFF',function() perfTab='T' end,perfTab=='T')
        button(350,605,180,38,'LANDING',function() perfTab='L' end,perfTab=='L')
        rect(600,235,385,365,C.panel)
        if perfTab=='T' then
            numberControl(535,'TAKEOFF MASS KG',tow,500,24000,45880,function(v) tow=v end)
            text(160,490,'TAKEOFF FLAPS',C.muted,0.8)
            button(300,470,125,40,'1+F',function() toFlap=1 end,toFlap==1)
            button(435,470,125,40,'2',function() toFlap=2 end,toFlap==2)
            text(160,430,string.format('W&B TOW CG  %.2f%% MAC',val('WF/towCG')),C.cyan,0.8)
            text(160,380,'V1/VR FROM AFM 4.10.08',C.muted,0.75)
            text(480,380,string.format('%.2f',v1Ratio),C.white,0.85)
            local ratioX=175+350*(v1Ratio-0.70)/0.30
            rect(175,340,350,8,C.button);rect(175,340,ratioX-175,8,C.blue)
            rect(ratioX-6,329,12,30,C.cyan)
            text(160,305,'0.70',C.muted,0.65);text(495,305,'1.00',C.muted,0.65)
            hits[#hits+1]={x=165,y=320,w=370,h=55,slider='ratio'}
            local result=perf.takeoff(tow,toFlap,val('WF/towCG'),v1Ratio)
            local cards={{'V1 / KT',result.v1,C.cyan},{'VR / KT',result.vr,C.white},
                {'V2 / KT',result.v2,C.white},{'THS / DEG',result.trim and string.format('%.1f',result.trim) or 'N/A',result.trim and C.green or C.amber}}
            for i,card in ipairs(cards) do
                local x=620+((i-1)%2)*180;local y=445-math.floor((i-1)/2)*155
                rect(x,y,165,135,C.button);text(x+12,y+100,card[1],C.muted,0.75)
                text(x+12,y+45,card[2],card[3],1.8)
            end
            text(620,255,'SPEEDS ROUNDED TO 1 KT',C.muted,0.65)
            text(155,235,'V1 USES THE SELECTED RATIO; VERIFY BALANCED FIELD.',C.amber,0.7)
            text(155,195,'AFM REV C: 4.10.08 / 4.10.12 / 4.10.13',C.muted,0.7)
            text(155,155,'RUNWAY / CLIMB / BRAKE LIMITS NOT CALCULATED.',C.muted,0.7)
        else
            numberControl(535,'LANDING MASS KG',ldw,500,24000,46000,function(v) ldw=v end)
            text(160,490,'LANDING FLAPS',C.muted,0.8)
            local flapNames={'0','1+F','1','2','3','FULL'}
            for i,name in ipairs(flapNames) do
                local x=155+((i-1)%3)*135;local y=435-math.floor((i-1)/3)*55
                button(x,y,125,40,name,function() ldgFlap=i end,ldgFlap==i)
            end
            local reference=perf.vref(ldw,ldgFlap)
            text(630,535,'VREF / KT',C.muted,0.85)
            text(630,435,reference,C.cyan,3.2)
            text(630,380,'NORMAL / DIRECT TABLE',C.white,0.75)
            text(630,330,ldw>41000 and 'ABOVE 41000 KG MLW' or 'WITHIN STRUCTURAL MLW',ldw>41000 and C.amber or C.green,0.75)
            text(630,280,'OTHER LIMITS STILL APPLY',C.muted,0.7)
            text(155,285,'VREF INTERPOLATED BETWEEN 2000 KG ROWS.',C.white,0.7)
            text(155,235,'AFM REV C: 4.15.03 / TABLES 4.15.2-3',C.muted,0.7)
            text(155,195,'LANDING DISTANCE: USE AFM 4.10.17 NOMOGRAMS.',C.amber,0.7)
            text(155,155,'RUNWAY / GO-AROUND LIMITS NOT CALCULATED.',C.muted,0.7)
        end
    elseif page=='SETTINGS' then
        text(155,655,'DISPLAY / DATA',C.white,1.1)
        text(155,575,'BRIGHTNESS',C.muted)
        button(410,560,80,45,'-',function() brightness=math.max(0.3,brightness-0.1) end)
        button(505,560,80,45,'+',function() brightness=math.min(1,brightness+0.1) end)
        text(155,480,'UNITS: KG / FEET / KNOTS',C.white)
        text(155,430,'AIRPORTS: '..#airports,C.cyan)
        text(155,380,'MAP SOURCE: INSTALLED X-PLANE SCENERY',C.muted,0.85)
        text(155,335,'Rebuild airport cache after changing scenery; reload aircraft.',C.muted,0.8)
        button(155,235,260,45,'RELOAD FLIGHT PLAN',reload)
    end
    text(150,24,status,C.muted,0.75)
    button(900,10,105,38,get(popup) and 'CLOSE' or 'POPOUT',function()
        put('efb/window_visible',get(popup) and 0 or 1)
    end)
end
function onMouseDown(component,x,y,b)
    if b~=1 then return false end
    -- Leave the title bar to the movable SASL subpanel. Other empty areas
    -- remain handled so clicks do not fall through to the simulator.
    if y>706 then return false end
    for i=#hits,1,-1 do
        local h=hits[i]
        if x>=h.x and x<=h.x+h.w and y>=h.y and y<=h.y+h.h then
            if h.slider then
                dragging=h.slider
                if h.slider=='cg' then setCgTarget(x) else setPerfRatio(x) end
            else h.fn() end
            return true
        end
    end
    if page=='MAP' and planning and airport and x>150 and x<995 and y>130 and y<615 then
        local nearest,best=nil,20*20
        for id,n in pairs(airport.nodes) do local u,v=point(n.lat,n.lon);local d=(u-x)^2+(v-y)^2;if d<best then nearest,best=id,d end end
        if nearest then
            if not startNode then startNode=nearest;status='SELECT DESTINATION NODE'
            else
                local path,dist=map.route(airport,startNode,nearest)
                if path then route=path;status=string.format('TAXI PLAN %.0f M / VERIFY RUNWAY CROSSINGS WITH ATC',dist)
                else status='NO DIRECTED TAXI ROUTE BETWEEN NODES' end
            end
        end
    end
    return true
end
function onMouseMove(component,x,y,b)
    if dragging and b==1 then
        if dragging=='cg' then setCgTarget(x) else setPerfRatio(x) end
        return true
    end
    return false
end
function onMouseUp(component,x,y,b)
    if dragging then dragging=nil;return true end
    return false
end
function update()
    timer=timer+math.max(0,math.min(val('frame_time'),1))
    if timer<10 then return end
    timer=0
    local best,near=40000^2,nil
    for _,a in ipairs(airports) do
        if math.abs(a.lat-val(latref))<0.5 then
            local x,y=map.project(a.lat,a.lon,val(latref),val(lonref));local d=x*x+y*y
            if d<best then best,near=d,a end
        end
    end
    if near~=selected then
        selected=near;airport=near and map.read(data..'airports/'..near.id..'.txt') or nil
        route={};startNode=nil;panX=0;panY=0
    end
end
-- Both cockpit screens and the pop-out share pilot selections in this SASL VM.
-- Data geometry remains local to each renderer; commands execute only on clicks.
local sharedKey='ssj100_efb_ui_state'
local shared=rawget(_G,sharedKey)
if not shared then shared={};rawset(_G,sharedKey,shared) end
local function syncIn()
    page=shared.page or page
    checked=shared.checked or checked
    checkPage=shared.checkPage or checkPage
    brightness=shared.brightness or brightness
    ofpPage=shared.ofpPage or ofpPage
    perfTab=shared.perfTab or perfTab
    tow=shared.tow or tow;ldw=shared.ldw or ldw
    toFlap=shared.toFlap or toFlap;ldgFlap=shared.ldgFlap or ldgFlap
    v1Ratio=shared.v1Ratio or v1Ratio
    if shared.ofp then ofp=shared.ofp end
    if shared.routeAirport==(selected and selected.id) then
        route=shared.route or route;startNode=shared.startNode
    end
    if shared.zoom then
        zoom=shared.zoom;follow=shared.follow;planning=shared.planning
        panX=shared.panX;panY=shared.panY
    end
end
local function syncOut()
    shared.page=page;shared.checked=checked;shared.checkPage=checkPage
    shared.brightness=brightness;shared.ofpPage=ofpPage
    shared.perfTab=perfTab;shared.tow=tow;shared.ldw=ldw
    shared.toFlap=toFlap;shared.ldgFlap=ldgFlap;shared.v1Ratio=v1Ratio
    shared.ofp=ofp;shared.route=route;shared.startNode=startNode
    shared.routeAirport=selected and selected.id
    shared.zoom=zoom;shared.follow=follow;shared.planning=planning
    shared.panX=panX;shared.panY=panY
end
local originalDraw,originalMouse,originalMove,originalUp=draw,onMouseDown,onMouseMove,onMouseUp
function draw() syncIn();originalDraw() end
function onMouseDown(component,x,y,b)
    syncIn()
    local handled=originalMouse(component,x,y,b)
    syncOut()
    return handled
end
function onMouseMove(component,x,y,b)
    syncIn();local handled=originalMove(component,x,y,b);syncOut();return handled
end
function onMouseUp(component,x,y,b)
    syncIn();local handled=originalUp(component,x,y,b);syncOut();return handled
end
