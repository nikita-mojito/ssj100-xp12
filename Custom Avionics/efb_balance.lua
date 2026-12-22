-- Passenger/cargo redistribution for the provisional 108-seat SSJ balance model.
-- Total passengers, cargo and payload stay fixed. Only station allocation changes.
local M = {}
local SEATS = {15,25,25,25,18}
local ARMS = {-6.25,-2.50,1.25,3.75,6.666666667}
local HOLD_ARMS = {-5.659125964,5.513082040}
local PAX_MASS = 95.0
local FWD_MAX,AFT_MAX = 1945.0,2255.0
local cacheKey,cacheResult = nil,nil

local function baseline(count)
    local counts,masses,raw = {},{},{}
    local assigned = 0
    for i=1,5 do
        raw[i]=count*SEATS[i]/108
        counts[i]=math.floor(raw[i])
        assigned=assigned+counts[i]
    end
    local order={1,2,3,4,5}
    table.sort(order,function(a,b)
        local da,db=raw[a]-counts[a],raw[b]-counts[b]
        if math.abs(da-db)<0.000001 then return a<b end
        return da>db
    end)
    for i=1,count-assigned do counts[order[i]]=counts[order[i]]+1 end
    for i=1,5 do masses[i]=counts[i]*PAX_MASS end
    return counts,masses
end

local function cargoForIndex(cargo,requiredIndex)
    if cargo<=0 then return 0,0,0 end
    local fwd=(requiredIndex*1000-cargo*HOLD_ARMS[2])/(HOLD_ARMS[1]-HOLD_ARMS[2])
    fwd=math.max(0,math.min(FWD_MAX,math.min(cargo,fwd)))
    local aft=cargo-fwd
    if aft>AFT_MAX then
        aft=AFT_MAX
        fwd=cargo-aft
    end
    local index=(fwd*HOLD_ARMS[1]+aft*HOLD_ARMS[2])/1000
    return fwd,aft,index
end

local function passengerIndex(counts)
    local index=0
    for i=1,5 do index=index+counts[i]*PAX_MASS*ARMS[i]/1000 end
    return index
end

function M.allocate(count,cargo,targetPayloadIndex)
    local counts,masses=baseline(count)
    if not targetPayloadIndex then
        local fwd=cargo*(FWD_MAX/(FWD_MAX+AFT_MAX))
        return counts,masses,fwd,cargo-fwd,true
    end
    local key=string.format('%d/%.3f/%.8f',count,cargo,targetPayloadIndex)
    if key==cacheKey then
        local r=cacheResult
        return r[1],r[2],r[3],r[4],r[5]
    end
    local function evaluate(candidate)
        local paxIndex=passengerIndex(candidate)
        local fwd,aft,cargoIndex=cargoForIndex(cargo,targetPayloadIndex-paxIndex)
        return math.abs(paxIndex+cargoIndex-targetPayloadIndex),fwd,aft
    end
    local bestError,bestFwd,bestAft=evaluate(counts)
    -- A unit move transfers one passenger between two actual seat zones.
    -- Cargo is then solved continuously within both certified hold capacities.
    for _=1,108 do
        local moveFrom,moveTo=nil,nil
        local candidateFwd,candidateAft=bestFwd,bestAft
        for from=1,5 do
            if counts[from]>0 then
                for to=1,5 do
                    if from~=to and counts[to]<SEATS[to] then
                        counts[from]=counts[from]-1
                        counts[to]=counts[to]+1
                        local error,fwd,aft=evaluate(counts)
                        counts[to]=counts[to]-1
                        counts[from]=counts[from]+1
                        if error<bestError-0.0000001 then
                            bestError=error
                            moveFrom,moveTo=from,to
                            candidateFwd,candidateAft=fwd,aft
                        end
                    end
                end
            end
        end
        if not moveFrom then break end
        counts[moveFrom]=counts[moveFrom]-1
        counts[moveTo]=counts[moveTo]+1
        bestFwd,bestAft=candidateFwd,candidateAft
    end
    for i=1,5 do masses[i]=counts[i]*PAX_MASS end
    local result={counts,masses,bestFwd,bestAft,bestError<0.0001}
    cacheKey,cacheResult=key,result
    return result[1],result[2],result[3],result[4],result[5]
end

return M
