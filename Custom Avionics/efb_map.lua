-- Pure Lua 5.1 map geometry and directed taxi routing. Distances are metres.
local M = {}
function M.project(lat,lon,lat0,lon0)
    local delta=(lon-lon0+180)%360-180
    return delta*111195*math.cos(math.rad(lat0)),(lat-lat0)*111195
end
function M.read(path)
    local f=io.open(path,'r')
    if not f then return nil end
    local a={nodes={},edges={},runways={},adj={},lines={}}
    for line in f:lines() do
        local t={} for s in line:gmatch('%S+') do t[#t+1]=s end
        if t[1]=='P' or t[1]=='T' then
            a.lines[#a.lines+1]={tonumber(t[2]),tonumber(t[3]),tonumber(t[4]),tonumber(t[5]),t[1]}
        elseif t[1]=='N' then
            a.nodes[t[2]]={lat=tonumber(t[3]),lon=tonumber(t[4])}
        elseif t[1]=='R' then
            a.runways[#a.runways+1]={tonumber(t[2]),tonumber(t[3]),tonumber(t[4]),tonumber(t[5]),t[6]}
        elseif t[1]=='E' then
            a.edges[#a.edges+1]={from=t[2],to=t[3],oneway=t[4]=='oneway',kind=t[5],name=table.concat(t,' ',6)}
        end
    end
    f:close()
    for _,e in ipairs(a.edges) do
        local p,q=a.nodes[e.from],a.nodes[e.to]
        if p and q then
            local x,y=M.project(p.lat,p.lon,q.lat,q.lon)
            e.cost=math.sqrt(x*x+y*y)
            a.adj[e.from]=a.adj[e.from] or {}
            a.adj[e.from][#a.adj[e.from]+1]={node=e.to,edge=e}
            if not e.oneway then
                a.adj[e.to]=a.adj[e.to] or {}
                a.adj[e.to][#a.adj[e.to]+1]={node=e.from,edge=e}
            end
        end
    end
    return a
end
function M.route(a,start,goal)
    local dist,prev,done={[start]=0},{},{}
    while true do
        local u,best=nil,math.huge
        for n,d in pairs(dist) do if not done[n] and d<best then u,best=n,d end end
        if not u then return nil end
        if u==goal then break end
        done[u]=true
        for _,v in ipairs(a.adj[u] or {}) do
            local d=best+v.edge.cost
            if not dist[v.node] or d<dist[v.node] then
                dist[v.node]=d; prev[v.node]={node=u,edge=v.edge}
            end
        end
    end
    local result={}
    local n=goal
    while n~=start do
        table.insert(result,1,prev[n].edge); n=prev[n].node
    end
    return result,dist[goal]
end
-- Liang-Barsky clipping keeps airport geometry inside the map viewport.
function M.clip(x1,y1,x2,y2,l,b,r,t)
    local dx,dy=x2-x1,y2-y1
    local lo,hi=0,1
    local p,q={-dx,dx,-dy,dy},{x1-l,r-x1,y1-b,t-y1}
    for i=1,4 do
        if p[i]==0 then if q[i]<0 then return nil end
        else
            local u=q[i]/p[i]
            if p[i]<0 then lo=math.max(lo,u) else hi=math.min(hi,u) end
            if lo>hi then return nil end
        end
    end
    return x1+lo*dx,y1+lo*dy,x1+hi*dx,y1+hi*dy
end
return M
