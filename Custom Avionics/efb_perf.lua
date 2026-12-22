-- RRJ-95B AFM Revision C performance tables.
-- VR/V2: 4.10.12, PDF pages 325-326 (figures 4.10.16/17).
-- THS: 4.10.13, PDF page 327 (tables 4.10.1/2).
-- VREF: 4.15.03, PDF pages 429-430 (Normal and Direct tables are identical).
-- Values are interpolated only inside the published ranges, never extrapolated.
local M={}
local CG={12,15,18,21,24,27,30,33,36}
local TRIM_MASS={28000,30000,32000,34000,36000,38000,40000,42000,44000,45880}
local TRIM={
    {
        {-1.9,-1.3,-0.7,-0.2,0.5,0.9,nil,nil,nil},
        {-2.4,-1.7,-1.1,-0.4,0.3,0.9,0.9,0.9,0.9},
        {-2.7,-2.0,-1.3,-0.6,0.1,0.8,0.9,0.9,0.9},
        {-3.1,-2.4,-1.6,-0.9,-0.2,0.7,0.9,0.9,0.9},
        {-3.3,-2.6,-1.9,-1.1,-0.4,0.4,0.9,0.9,0.9},
        {-3.6,-2.9,-2.1,-1.3,-0.5,0.3,0.9,0.9,0.9},
        {-4.0,-3.2,-2.5,-1.6,-0.7,0.2,0.9,0.9,0.9},
        {-4.2,-3.5,-2.7,-1.8,-1.0,0.0,0.9,0.9,0.9},
        {-4.5,-3.8,-2.9,-2.0,-1.2,-0.3,0.7,0.9,0.9},
        {-4.7,-3.9,-3.1,-2.3,-1.4,-0.5,0.4,0.9,0.9}
    },
    {
        {-2.4,-1.9,-1.2,-0.5,0.1,0.7,nil,nil,nil},
        {-2.9,-2.2,-1.5,-0.8,-0.1,0.5,0.9,0.9,0.9},
        {-3.2,-2.6,-1.9,-1.2,-0.4,0.3,0.9,0.9,0.9},
        {-3.6,-2.9,-2.2,-1.4,-0.6,0.1,0.8,0.9,0.9},
        {-3.8,-3.1,-2.4,-1.6,-0.8,0.0,0.7,0.9,0.9},
        {-4.2,-3.4,-2.7,-1.9,-1.1,-0.3,0.5,0.9,0.9},
        {-4.5,-3.7,-2.9,-2.1,-1.3,-0.4,0.4,0.9,0.9},
        {-4.7,-3.9,-3.1,-2.3,-1.5,-0.6,0.3,0.9,0.9},
        {-5.0,-4.2,-3.4,-2.6,-1.8,-0.8,0.1,0.9,0.9},
        {-5.0,-4.4,-3.6,-2.8,-1.9,-1.1,-0.1,0.8,0.9}
    }
}
local VREF_MASS={24000,26000,28000,30000,32000,34000,36000,38000,40000,42000,44000,46000}
-- Columns: FLAPS 0, 1+F, 1, 2, 3, FULL.
local VREF={
    {152,132,118,116,114,112},{158,138,122,118,118,115},
    {164,143,127,122,123,119},{170,148,131,127,127,123},
    {176,152,136,131,131,128},{181,156,140,135,135,131},
    {187,161,144,139,139,135},{192,165,148,142,143,139},
    {198,169,152,146,147,143},{203,173,156,150,150,146},
    {208,176,160,153,154,150},{212,180,164,157,157,153}
}

local function round(value) return math.floor(value+0.5) end
local function mix(a,b,f) return a+(b-a)*f end
local function bracket(values,value)
    if value<values[1] or value>values[#values] then return nil end
    for i=1,#values-1 do
        if value<=values[i+1] then return i,(value-values[i])/(values[i+1]-values[i]) end
    end
    return #values,0
end

local function trimAtMass(row,cg)
    local i,f=bracket(CG,cg)
    if not i then return nil end
    local a,b=row[i],row[math.min(i+1,#CG)]
    if not a or not b then return nil end
    return mix(a,b,f)
end

function M.trim(mass,flaps,cg)
    if flaps~=1 and flaps~=2 then return nil end
    local i,f=bracket(TRIM_MASS,mass)
    if not i then return nil end
    local rows=TRIM[flaps]
    local a=trimAtMass(rows[i],cg)
    local b=trimAtMass(rows[math.min(i+1,#rows)],cg)
    if not a or not b then return nil end
    return math.floor(mix(a,b,f)*10+0.5)/10
end

function M.takeoff(mass,flaps,cg,v1Ratio)
    if mass<24000 or mass>45880 or (flaps~=1 and flaps~=2) then return nil end
    local vr,v2
    if flaps==1 then
        local f=math.max(0,(mass-30666.6667)/(46000-30666.6667))
        vr=126+30*f
        v2=vr+2
    else
        local f=math.max(0,(mass-37500)/(46000-37500))
        vr=125+14*f
        v2=129+13.5*f
    end
    local ratio=math.max(0.70,math.min(1.0,v1Ratio or 1.0))
    return {v1=round(vr*ratio),vr=round(vr),v2=round(v2),trim=M.trim(mass,flaps,cg)}
end

function M.vref(mass,flaps)
    if flaps<1 or flaps>6 or flaps~=math.floor(flaps) then return nil end
    local i,f=bracket(VREF_MASS,mass)
    if not i then return nil end
    local a,b=VREF[i][flaps],VREF[math.min(i+1,#VREF)][flaps]
    return round(mix(a,b,f))
end

return M
