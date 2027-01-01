-- Run with Lua 5.3+ or texlua from the repository root.
-- This is a headless session with mocked Roblox services, time and world geometry.
local clock=1
local function signal()
    return {Connect=function(self,f) self.fire=f end}
end
local function id(_,k) return k end
local A=dofile("cosmos/Atlas.lua")
local function vector(x,y,z)
    local mt={}
    mt.__add=function(a,b) return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
    mt.__sub=function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
    mt.__mul=function(a,b) return vector(a.X*b,a.Y*b,a.Z*b) end
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt)
end
local V={new=vector,zero=vector(0,0,0)}
local function cf(v,y,z)
    return {Position=type(v)=="number" and vector(v,y,z) or v,LookVector=vector(0,0,-1)}
end
math.clamp=function(n,a,b) return math.max(a,math.min(n,b)) end
math.noise=function() return 0 end
local signalIn=signal()
local signals={OnServerEvent=signalIn}
local services={RunService={Heartbeat=signal()},Players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end},
    ReplicatedStorage={WaitForChild=function(_,name) if name=="Channel" then return signals end return name end}}
local ds={}
function ds:UpdateAsync(k,f) self[k]=f(self[k]) return self[k] end
services.DataStoreService={GetDataStore=function() return ds end}
local game={CreatorId=11,CreatorType="user",JobId="test",PlaceVersion=1,GetService=function(_,k) return services[k] end,BindToClose=function() end}
local terrain={slots={}}
function terrain.get(b,lab)
    local key=b.id..(lab and "_lab" or "")
    if not terrain[key] then
        local z={o=V.zero,b=b,points=A.sites(b),users=0,enemies={},ready=true}
        terrain[key]=z table.insert(terrain.slots,z)
    end
    return terrain[key]
end
local modules={Atlas=A,Landmass=terrain}
local env=setmetatable({game=game,script={Parent={WaitForChild=id}},require=function(k) return assert(modules[k],k) end,
   Vector3=V,CFrame={new=cf,lookAt=cf},Instance={new=function() return {} end},workspace={Gravity=70},
   task={spawn=function(f,...) return f(...) end,wait=function() return nil end},Enum={CreatorType={User="user",Group="group"},ActuatorRelativeTo={World=1}},
   os={clock=function() return clock end,time=os.time}},{__index=_G})
local function loadUnit(name) return assert(loadfile("cosmos/"..name..".lua","t",env))() end
local Q,S=loadUnit("Quest"),loadUnit("OrbitSim")
modules.Quest=Q modules.OrbitSim=S
local counts={systems=0,land=0,hole=0}
local seen={}
for i,g in ipairs(A.galaxies) do
    for j,sys in ipairs(g.systems) do
        counts.systems=counts.systems+1
        for _,id_ in ipairs(sys.ids) do
            local b=A.bodies[id_]
            assert(b.gal==i and b.sys==j and not seen[id_] and A.kinds[b.kind])
            seen[id_]=true
            if b.land then
                counts.land=counts.land+1
                local sites=A.sites(b)
                assert(#sites==88 and sites.landing.y==55)
                assert(sites[Q.job(b,Q.fresh())])
            elseif b.kind=="hole" then counts.hole=counts.hole+1 end
            local f=S.new(b) local r=f.r
            for tick=1,50 do assert(S.step(b,f,.1)) end
            assert(math.abs(f.r-r)<1e-5,"circular orbit "..id_)
        end
    end
end
assert(Q.count(seen)==#A.ids)
print("Atlas",#A.galaxies,counts.systems,#A.ids,counts.land,counts.hole)
local hole=A.bodies.sgr
local f=S.new(hole)
assert(S.gravity(hole,2)>S.gravity(hole,4))
f.ty=1
for i=1,20 do S.step(hole,f,.1) end
assert(Q.window(hole,f))
assert(S.hold(hole,f))
f.ty=0
assert(S.step(hole,f,.5) and f.clock<1)
f.vx=0 f.vy=0 f.vz=0 f.assist=nil
local alive=true
for i=1,90 do alive=S.step(hole,f,.1) if not alive then break end end
assert(not alive and not S.hold(hole,f))
for _,id_ in ipairs({"jove","sun","sgr","pulse"}) do
    local body=A.bodies[id_] local nav=S.new(body)
    assert(S.pilot(body,nav))
    for n=1,940 do assert(S.step(body,nav,.032)) end
    assert(math.abs(nav.r-nav.target)<.001)
end
local earth=A.bodies.earth
local fly=S.new(earth)
fly.yaw=0 fly.pitch=.52 fly.ty=-1
for _=1,40 do S.step(earth,fly,.1) end
fly.ty=0
local vmax=fly.speed
for _=1,120 do S.step(earth,fly,.1) end
assert(fly.r>30 and fly.py<0 and fly.speed>vmax*.91 and fly.vr>0)
assert(S.air(earth,1.04)>S.air(earth,1.15) and S.air(A.bodies.luna,1.01)==0)
for _,id_ in ipairs(A.ids) do
    local b=A.bodies[id_]
    if b.land then
        local path=S.new(b)
        path.assist="land"
        local landed=false
        for n=1,460 do
            local ok,result=S.step(b,path,.1)
            assert(ok,b.name.." descent")
            if result=="land" then landed=true break end
        end
        assert(landed,b.name)
    end
end
print("Orbits, escape, 3D thrust, drag, all assisted landings and horizon OK")
loadUnit("Expedition.server")
local function player(id_)
    local hum={MoveDirection=V.zero}
    local char={FindFirstChildOfClass=function() return hum end}
    local r=setmetatable({Parent=char,AssemblyMass=10,Position=V.zero,FindFirstChild=function() return nil end},
        {__newindex=function(o,k,v) if k=="CFrame" then o.Position=v.Position o.cf=v else rawset(o,k,v) end end,
         __index=function(o,k) if k=="CFrame" then return o.cf end end})
    char.WaitForChild=function() return r end char.FindFirstChild=char.WaitForChild
    local p={Character=char,UserId=id_,CharacterAdded=signal(),Parent=true,RequestStreamAroundAsync=function() end,r=r}
    services.Players.PlayerAdded.fire(p)
    return p
end
function signals:FireClient(p,tag,a)
    p[tag]=a
    if tag=="state" and a.mode=="loading" then p.loadCount=(p.loadCount or 0)+1 end
end
local p=player(11)
local other=player(22)
local function op(key,a,b,plr)
    clock=clock+.16
    signalIn.fire(plr or p,key,a,b)
end
local function step(n)
    for i=1,n do clock=clock+.1 services.RunService.Heartbeat.fire(.1) end
end
local function chapter(n)
    local i,quest=Q.chapter(p.state.d)
    assert(i==n,quest[3].." expected "..n.." got "..i.." "..(p.note or ""))
end
local function walk(point,x)
    p.r.Position=vector(point.x+(x or 0),point.y+3,point.z)
    p.r.CFrame=cf(p.r.Position)
end
local function use(k)
    local pt=assert(A.sites(A.bodies[p.state.body])[k],k)
    walk(pt) op("use",pt.i)
end
local function battle()
    for i=1,220 do
        step(1)
        if p.tick.wave==0 then return end
        op("fire")
    end
    error("Stuck in battle")
end
op("ready") op("ready",nil,nil,other)
assert(p.state.mode=="menu" and p.state.owner and not other.state.owner)
op("admin","open",nil,other) assert(other.state.mode=="menu" and not other.state.lab)
op("admin","open") assert(p.state.lab and p.state.mode=="ground" and p.state.god)
op("admin","kit") assert(p.state.d.craft.ship)
op("admin","diff") assert(p.state.d.diff==3)
op("admin","fly","sgr") assert(p.state.body=="sgr" and p.state.mode=="orbit")
op("pilot") step(1) assert(p.tick.f.auto)
op("steer",.4,0) step(1) assert(not p.tick.f.auto)
op("go","luna",true) step(5) assert(p.tick.f.auto)
op("fast") op("fast") step(380)
assert(p.state.mode=="orbit" and p.tick.f.assist=="land")
step(580) assert(p.state.mode=="ground" and p.state.body=="luna")
op("admin","boss") assert(p.state.body=="citadel" and p.state.mode=="ground")
op("admin","close") assert(p.state.body=="earth" and not p.state.lab and not p.state.d.craft.ship)
op("menu") assert(p.state.mode=="menu" and ds.p_11.profile.diff==2)
op("begin",1) assert(p.state.mode=="ground" and p.state.d.diff==1 and p.loadCount>=4)
print("Menu, loads, return, owner validation and lab isolation OK")
chapter(1) use("wreck") chapter(2)
for i=11,22 do use(i) end
walk(A.sites(A.bodies.earth).landing)
op("build",1) chapter(3)
use("relay") assert(#p.cipher==4) op("solve",p.cipher) chapter(4)
walk(A.sites(A.bodies.earth).landing,28)
op("build",2) chapter(5)
use("arena") battle() chapter(6)
op("build",3) chapter(7)
local function launch()
    use("landing") assert(p.state.mode=="route") op("fast") step(1) assert(p.tick.f.boost==0) step(750) assert(p.state.mode=="orbit")
end
local function go(id_,land)
    op("go",id_) assert(p.state.mode=="route",id_)
    local elapsed=0
    if id_=="oasis" then
        step(1330)
        op("menu") assert(p.state.d.journey.elapsed>132)
        op("begin",1) assert(p.state.mode=="route" and p.state.d.journey.to==id_)
        elapsed=1330
    end
    step(10*p.state.duration+1-elapsed) assert(p.state.mode=="orbit" and p.state.body==id_)
    if land then op("use") step(580) assert(p.state.mode=="ground") end
end
local function scan(n,steps)
    for i=1,steps do op("steer",0,1) step(1) end
    op("steer",0,0) op("hold") step(54) assert(Q.window(A.bodies[p.state.body],p.tick.f))
    for i=1,n do op("use") step(55) end
end
launch() go("luna",true)
use("beta") use("alpha") use("gamma") chapter(8)
launch() go("mars",true) use("arena") battle() chapter(9)
launch() go("jove") scan(3,53) chapter(10)
go("sgr") scan(3,53) chapter(11)
go("oasis",true) use("relay") op("solve",p.cipher) use("vault") chapter(12)
launch() go("pulse")
for i=1,460 do step(1) if Q.window(A.bodies.pulse,p.tick.f) then op("use") end end
chapter(13) go("death")
for i=1,290 do step(1) if Q.window(A.bodies.death,p.tick.f) then op("use") end end
chapter(14) go("citadel",true) use("vault") op("solve",p.cipher)
use("arena") battle() chapter(15)
launch() go("earth",true) use("radio") op("end",3) chapter(15) op("end",1) chapter(16)
op("menu") assert(ds.p_11.profile.ending==1) op("begin",2) chapter(16)
print("15 chapters, 2 bosses, puzzle, probes, ending lock and resume OK")
