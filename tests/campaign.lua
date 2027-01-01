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
local S=loadUnit("OrbitSim")
modules.OrbitSim=S
local Q,N=loadUnit("Quest"),loadUnit("Navigator")
modules.Quest=Q modules.Navigator=N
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
assert(f.r<6.4)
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
    local a=A.sites(A.bodies[p.state.body]).arena
    for i=1,500 do
        walk(a,46*math.sin(i*.33))
        step(1)
        if p.tick.wave==0 then return end
        op("fire")
    end
    error("Stuck in battle "..p.state.body.." "..(p.note or ""))
end
op("ready") op("ready",nil,nil,other)
assert(p.state.mode=="menu" and p.state.owner and not other.state.owner)
op("admin","open",nil,other) assert(other.state.mode=="menu" and not other.state.lab)
op("admin","open") assert(p.state.lab and p.state.mode=="ground" and p.state.god)
op("admin","kit") assert(p.state.d.craft.ship)
op("admin","diff") assert(p.state.d.diff==3)
op("admin","fly","sgr") assert(p.state.body=="sgr" and p.state.mode=="orbit")
op("pilot") step(1) assert(p.tick.f.auto)
op("helm",{.4,0,0,0,0,0}) step(1) assert(not p.tick.f.auto)
op("go","luna",true) step(5) assert(p.tick.f.auto)
op("fast") op("fast") step(378)
assert(p.state.mode=="orbit" and p.tick.f.assist=="land")
step(2200) assert(p.state.mode=="ground" and p.state.body=="luna")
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
    use("landing") assert(p.state.launch and p.state.mode=="orbit")
    op("fast") step(1) assert(p.tick.f.boost==0 and p.tick.f.r<1.00001)
    step(125) assert(p.tick.f.launch and p.tick.f.r>1 and p.tick.f.r<1.01)
    step(625) assert(p.state.mode=="orbit" and not p.tick.f.launch and p.tick.f.r>1.05)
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
    step(10*p.state.duration+2-elapsed) assert(p.state.mode=="orbit" and p.state.body==id_,id_)
    if land then
        local f=p.tick.f
        for i=1,600 do
            f=p.tick.f
            if f.descent then break end
            op("helm",{0,1,0,math.atan2(f.px,f.pz),math.asin(-f.py/f.r),0})
            step(1)
        end
        assert(f.descent,"Manual approach "..id_)
        step(490) assert(p.state.mode=="ground")
    end
end
local function scan(n)
    op("pilot") step(2000) assert(Q.window(A.bodies[p.state.body],p.tick.f))
    for i=1,n do op("use") step(85) end
end
launch() go("luna",true)
use("beta") use("alpha") use("gamma") chapter(8)
launch() go("mars",true) use("arena") battle() chapter(9)
launch() go("jove") scan(3,53) chapter(10)
go("sgr") scan(3,53) chapter(11)
go("oasis",true) use("relay") op("solve",p.cipher) use("vault") chapter(12)
launch() go("pulse")
for i=1,1000 do step(1) if Q.window(A.bodies.pulse,p.tick.f) then op("use") end end
chapter(13) go("death")
for i=1,1600 do step(1) if Q.window(A.bodies.death,p.tick.f) then op("use") end end
chapter(14) go("citadel",true) use("vault") op("solve",p.cipher)
use("arena") battle() chapter(15)
launch() go("earth",true) use("radio") op("end",3) chapter(15) op("end",1) chapter(16)
op("menu") assert(ds.p_11.profile.ending==1) op("begin",2) chapter(16)
print("15 chapters, 2 bosses, puzzle, probes, ending lock and resume OK")
-- Verify simulator independence, real control packets, horizon without respawn,
-- intergalactic coasting, interruptible transfers and no orbit reset on descent.
op("admin","open")
op("admin","kit")
op("admin","fly","sgr")
step(1)
local visit=p.state.visit
local radius=p.tick.f.r
local n=0
while not p.tick.f.inside and n<1800 do
    step(1) n=n+1
    assert(p.tick.f.r<=radius+.0001,"unexpected outward motion")
    radius=p.tick.f.r
end
assert(p.tick.f.inside and p.state.visit==visit)
op("helm",{0,1,0,0,0,0}) op("go","luna") step(140)
assert(p.tick.f.r<1 and p.state.visit==visit and p.state.body=="sgr","horizon respawn")
print("Infall: horizon at",n/10,"s; no forced respawn")
op("recover")
assert(p.state.mode=="ground")
op("admin","edge") step(1)
local function region()
    local x,y,z=N.world(p.state.body,p.tick.f)
    return N.region(x,y,z)
end
local _,g=region()
assert(g==1,g)
step(250)
_,g=region()
assert(g==0,g)
print("Milky Way edge -> intergalactic void OK")
op("admin","fly","pulse") op("go","luna",true) step(400)
local ox,oy,oz=N.world(p.state.body,p.tick.f)
op("helm",{0,1,0,1,.42,0}) step(1)
local x,y,z=N.world(p.state.body,p.tick.f)
assert(p.state.mode=="orbit" and not p.tick.f.auto and not p.state.d.journey)
assert(N.norm(x-ox,y-oy,z-oz)<100,"takeover jumped")
op("helm",{0/0,1,0,0,0,0}) step(1) assert(p.tick.f.tx==0)
op("admin","fly","earth") op("admin","launch") step(79)
op("helm",{0,1,0,0,1.29,0}) step(1)
assert(not p.tick.f.launch and not p.tick.f.auto and p.tick.f.r<1.06)
print("Manual handover, packet validation, takeover during ascent OK")
local f2=S.new(A.bodies.earth)
f2.px,f2.py,f2.pz=0,0,85
f2.vx,f2.vy,f2.vz=0,0,-260/S.rate
local id,hit=N.cruise("earth",f2,.4)
assert(id=="earth" and not hit and f2.r>=1 and f2.r<1.043)
N.enter(f2)
local prev=f2.r
for i=1,481 do
    N.descend(A.bodies.earth,f2,.1)
    assert(f2.r<=prev and f2.r>=1)
    prev=f2.r
end
assert(f2.r==1)
print("High-speed Earth interception, monotonic descent and touchdown OK")
op("admin","entry",nil,other)
assert(not other.state.lab and other.state.mode=="menu")
op("admin","entry") step(1)
assert(p.state.mode=="orbit" and p.state.body=="earth" and not p.tick.f.descent and p.tick.f.vr<0)
step(60)
assert(p.tick.f.descent and p.tick.f.pz>1 and p.state.launch)
local start=p.tick.f.r
op("helm",{0,-1,0,0,0,0}) step(1)
assert(not p.tick.f.descent and p.tick.f.vr>0 and p.tick.f.r>start)
op("admin","entry") step(1)
local loads=p.loadCount
local lastHeight=1.095
local descending=false
for i=1,610 do
    step(1)
    if p.state.mode=="ground" then break end
    assert(p.tick.f.r<=lastHeight and p.tick.f.pz>.99)
    lastHeight=p.tick.f.r
    if p.tick.f.descent then descending=true end
end
assert(descending and p.state.mode=="ground" and p.state.body=="earth" and p.loadCount==loads)
assert(p.r.Position.Z==6 and p.r.Position.Y<65)
print("Lab reentry: restricted, manual go-around and direct touchdown without loading screen OK")
op("admin","fly","MW-7") step(1)
local enemyhp=p.tick.f.enemy
op("helm",{0,0,0,3,0,0}) op("fire") step(1)
assert(p.tick.f.enemy==enemyhp)
local yaw,pitch=N.aim(p.tick.f)
op("helm",{0,0,0,yaw,pitch,0}) op("fire") step(1)
assert(p.tick.f.enemy<enemyhp)
print("Off-axis shots miss; centred shots hit")
op("admin","close") chapter(16)
op("admin","open") op("admin","launch")
step(751)
assert(p.state.mode=="orbit" and not p.state.launch)
local already,system,vacuum=false,false,false
for i=1,8200 do
    op("helm",{0,1,0,0,0,0}) step(1)
    local f=p.tick.f
    assert(not f.wreck and not f.inside and not f.descent,"unexpected interception")
    if i%10==0 then
        local label,gi,si=region()
        if label=="Sistema Solar" then already=true end
        if gi==1 and not si then system=true end
        if gi==0 then vacuum=true print("From Earth, steady manual forward thrust reached void after",i/10,"s") break end
    end
end
assert(already and system and vacuum)
local f=p.tick.f
local before=f.speed*N.points[p.state.body].size
op("helm",{0,0,0,1.6,.2,0}) step(50)
assert(math.abs(before-p.tick.f.speed*N.points[p.state.body].size)<.001)
print("Forward flight out of the galaxy, then free look without losing inertia OK")
