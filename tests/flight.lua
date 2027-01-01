-- Flight-path regression tests. Run from the root with texlua tests/flight.lua.
local A=dofile("cosmos/Atlas.lua")
local S=dofile("cosmos/OrbitSim.lua")
math.clamp=math.clamp or function(x,a,b) return math.max(a,math.min(x,b)) end
local modules={Atlas=A,OrbitSim=S}
local env=setmetatable({script={Parent={WaitForChild=function(_,k) return k end}},
    require=function(k) return assert(modules[k],k) end},{__index=_G})
local N=assert(loadfile("cosmos/Navigator.lua","t",env))()
local earth=A.bodies.earth
local function close(a,b) assert(math.abs(a-b)<1e-7,tostring(a).." ~= "..tostring(b)) end
local function course(id,x,y,z,u,v,w)
    local f=S.new(A.bodies[id])
    f.px,f.py,f.pz=x,y,z
    f.vx,f.vy,f.vz=u,v,w
    N.rebase(f,id,id)
    return f
end
-- Handing over the controls must not kick the ship several km above the pad.
for _,t in ipairs({0,4,12,19,30,75}) do
    local f=S.new(earth)
    N.launch(earth,f,t)
    local speed=f.speed
    local y=f.py
    N.handover(earth,f)
    close(N.norm(f.vx,f.vy,f.vz),speed)
    close(f.py,y)
    f.yaw=0 f.pitch=0 f.ty=1 f.launch=nil
    assert(S.step(earth,f,.1*S.rate))
    assert(math.abs(f.py-y)<.0063 and f.r>=1)
end
-- An eccentric orbit with periapsis above the terrain should stay in flight.
assert(not N.approach(earth,course("earth",0,0,1.037,1,0,-.025)))
assert(N.approach(earth,course("earth",0,0,1.037,.21,0,-.025)))
local f=course("earth",0,0,1.041,.21,0,-.045)
N.enter(f)
local prev=f.r
for i=1,480 do
    local landed=N.descend(earth,f,.1)
    close(N.norm(f.px,f.py,f.pz),f.r)
    assert(f.r<=prev and f.r>=1 and f.pz>.96 and f.px>0)
    prev=f.r
    if i<480 then assert(not landed) end
end
assert(N.descend(earth,f,.1))
close(f.speed,0)
close(f.r,1)
print("Continuous handover, orbital flyby and braking descent OK")
-- Do not bounce or fly through a compact object at either integration rate.
for _,id in ipairs({"sgr","m31","abyss","qso"}) do
    local b=A.bodies[id]
    local ship=course(id,0,0,1.02,0,0,-900)
    assert(not S.step(b,ship,1/240))
    close(ship.pz,1)
    local fast=course(id,0,0,3,0,0,-800)
    local near,alive=N.cruise(id,fast,.1)
    assert(near==id and not alive)
    close(fast.pz,1)
    local orbit=S.new(b)
    for i=1,120 do assert(S.step(b,orbit,.032)) end
    assert(math.abs(orbit.r-6.4)<1e-5)
    local fall=course(id,0,0,5,0,0,0)
    for i=1,2000 do
        local old=fall.r
        local ok=S.step(b,fall,.05*S.rate*S.timeScale(b,fall))
        assert(fall.r<=old and fall.pz>0)
        if not ok then break end
    end
    close(fall.r,1)
end
print("All compact bodies: circular coast, gravity from rest, near-root horizon interception OK")
-- The destination is deliberately placed behind the source.
for _,from in ipairs({"earth","sgr","jove"}) do
    local p=N.points[from]
    for _,to in ipairs(A.ids) do
        if to~=from then
            local q=N.points[to]
            local ux,uy,uz=N.unit(p.x-q.x,p.y-q.y,p.z-q.z)
            local r=from=="earth" and 1.066 or 6.4
            local ship=course(from,ux*r,uy*r,uz*r,0,0,0)
            local trip=N.plan(from,ship,to)
            for j=0,48 do
                trip.elapsed=trip.arc[10]*j/48
                local active=N.transfer(ship,trip)
                local x,y,z=N.world(active,ship)
                assert(ship.r>1 and N.norm(x-p.x,y-p.y,z-p.z)>=p.size*r-1e-7,from.." through origin toward "..to)
            end
            trip.elapsed=trip.duration
            local final,arrived=N.transfer(ship,trip)
            assert(final==to and arrived and ship.r>1)
        end
    end
end
print("528 opposite-side departures and arrivals OK")
