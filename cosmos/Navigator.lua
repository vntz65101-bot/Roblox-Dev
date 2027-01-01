-- Inertial atlas. All inter-sector coordinates, offsets and velocities remain
-- Lua doubles. Vector3 is used only by the client after projection near the camera.
local A=require(script.Parent:WaitForChild("Atlas"))
local S=require(script.Parent:WaitForChild("OrbitSim"))
local N={points={},systems={},disks={},ascent=75}
local sqrt,abs,cos,sin,min,max=math.sqrt,math.abs,math.cos,math.sin,math.min,math.max
local function norm(x,y,z) return sqrt(x*x+y*y+z*z) end
N.norm=norm
local function smooth(f) f=math.clamp(f,0,1) return f*f*(3-2*f) end
N.smooth=smooth
local function unit(x,y,z)
    local d=max(.0000001,norm(x,y,z))
    return x/d,y/d,z/d
end
N.unit=unit
local galaxies={{-23100,0,0,47000,8600},{-18000,3850,-302000,59000,11000},{221000,-19230,-154000,32800,6900}}
local solar={
    sun={-226,6,171,5},mer={-204,2,117,.54},ven={-94,-6,156,.94},earth={0,0,0,1},
    luna={0,1.07,-60,.38},mars={128,-8,237,.66},jove={-639,13,-281,3.45},eu={-583,15,-286,.43},
    sat={-952,-42,725,3.1},titan={-915,-39,651,.49},ura={433,68,1282,1.9},
    nep={1410,23,-874,1.86},plu={623,260,-1734,.36}}
local sizes={station=1.2,pulsar=.58,magnetar=.63,gas=2.75,star=3.35,hole=3.4,
    quasar=4.3,dwarf=.64,giant=6,comet=.32,nova=3.3,nebula=7,belt=1.6}
for gi,g in ipairs(A.galaxies) do
    local disk=galaxies[gi]
    local dx,dy,dz=disk[1],disk[2],disk[3]
    N.disks[gi]={x=dx,y=dy,z=dz,r=disk[4],h=disk[5],name=g.name}
    for si,system in ipairs(g.systems) do
        local isSol=gi==1 and si==1
        local a=si*2.4+gi
        local radius=system.ids[1]==({"sgr","m31","abyss"})[gi] and 0 or disk[4]*(.25+.058*si)
        local x,y,z=dx+radius*cos(a),dy+sin(a*2)*radius*.064,dz+radius*sin(a)
        if isSol then x,y,z=-226,6,171 end
        local sys={x=x,y=y,z=z,r=isSol and 2340 or 1550,name=system.name,gal=gi,index=si}
        table.insert(N.systems,sys)
        for j,id in ipairs(system.ids) do
            local b=A.bodies[id]
            local info=solar[id]
            local phase=b.seed*1.024
            local orbit=(j-1)*(180+18*cos(phase))
            if id=="drift" then orbit=4120 end
            local d={x=x+orbit*sin(phase),y=y+orbit*.07*cos(phase*5),z=z+orbit*cos(phase),
                size=sizes[b.kind] or .8+.28*sin(phase),id=id,sys=sys}
            if info then d.x,d.y,d.z,d.size=info[1],info[2],info[3],info[4] end
            N.points[id]=d
        end
    end
end
-- Distances shrink smoothly in the rendering projection, never in the saved state.
function N.world(id,f)
    local b=N.points[id]
    return b.x+f.px*b.size,b.y+f.py*b.size,b.z+f.pz*b.size
end
function N.vector(id,f,to)
    local x,y,z=N.world(id,f)
    local q=N.points[to]
    return q.x-x,q.y-y,q.z-z
end
function N.nearest(x,y,z)
    local best,near=math.huge,nil
    for _,id in ipairs(A.ids) do
        local d=N.points[id]
        local d2=(x-d.x)^2+(y-d.y)^2+(z-d.z)^2
        if d2<best then best=d2 near=id end
    end
    return near,sqrt(best)
end
function N.region(x,y,z)
    local group,gal,relative
    for gi,g in ipairs(N.disks) do
        local r=sqrt(((x-g.x)^2+(z-g.z)^2)/g.r^2+((y-g.y)/g.h)^2)
        if r<=1 then gal=gi relative=r break end
    end
    if not gal then return "Vazio intergaláctico",0 end
    for _,s in ipairs(N.systems) do
        if gal==s.gal and norm(x-s.x,y-s.y,z-s.z)<s.r then group=s break end
    end
    return group and group.name or (relative>.84 and "Halo • " or "Entre estrelas • ")..N.disks[gal].name,gal,group and group.index
end
local function assign(f,id,x,y,z,vx,vy,vz)
    local p=N.points[id]
    f.px,f.py,f.pz=(x-p.x)/p.size,(y-p.y)/p.size,(z-p.z)/p.size
    local k=1/(S.rate*p.size)
    f.vx,f.vy,f.vz=vx*k,vy*k,vz*k
    f.r=max(1e-8,norm(f.px,f.py,f.pz))
    f.speed=norm(f.vx,f.vy,f.vz)
    f.vr=(f.vx*f.px+f.vy*f.py+f.vz*f.pz)/f.r
    f.theta=math.atan2(f.px,f.pz)
    f.clock=(A.bodies[id].kind=="hole" or A.bodies[id].kind=="quasar") and sqrt(max(0,1-1/f.r)) or 1
end
function N.rebase(f,old,new)
    local x,y,z=N.world(old,f)
    local k=N.points[old].size*S.rate
    assign(f,new,x,y,z,f.vx*k,f.vy*k,f.vz*k)
    f.samples=0 f.nextSample=nil f.raiders=nil f.enemy=nil f.alert=nil f.shots=nil f.checked=nil
end
function N.launch(b,f,t)
    local q=math.clamp((t-1.6)/(N.ascent-1.6),0,1)
    local h=math.min(.072,420/S.radiusKm(b))
    local height=h*q^3.65*(1+3.65*(1-q))
    local climb=h*3.65*4.65*q^2.65*(1-q)/(N.ascent-1.6)
    local r=1+height
    local speed=sqrt(S.gravity(b,r)*r)*smooth((q-.64)/.36)
    -- Rotate the local vertical into the forward path during orbital insertion.
    local u=math.clamp((q-.64)/.36,0,1)
    local a=S.rate*(N.ascent-1.6)*.36*sqrt(S.gravity(b,1+h)/(1+h))*(u^3-.5*u^4)
    f.px=0 f.py=r*cos(a) f.pz=-r*sin(a)
    f.vx=0 f.vy=climb/S.rate*cos(a)-speed*sin(a) f.vz=-climb/S.rate*sin(a)-speed*cos(a)
    f.r=r f.vr=climb/S.rate f.speed=norm(f.vx,f.vy,f.vz)
    f.power=math.clamp(t/1.6,0,1)*(1-.78*smooth((q-.8)/.2))
    f.launch=t f.t=t*S.rate f.theta=0 f.plasma=0
    if t>=N.ascent then f.launch=nil f.auto=false f.power=0 end
end
-- An optional, interruptible transfer. The same position is used by the
-- instruments, starfield, pilot, manual takeover, and the saved flight.
function N.plan(from,f,to)
    local ox,oy,oz=N.world(from,f)
    local w=N.points[to]
    local rx,ry,rz=unit(ox-w.x,oy-w.y,oz-w.z)
    local h=A.bodies[to].kind=="hole" and 6.4 or 3.7
    local tx,ty,tz=w.x+rx*w.size*h,w.y+ry*w.size*h,w.z+rz*w.size*h
    local distance=norm(tx-ox,ty-oy,tz-oz)
    local scale=max(5,min(48,2*f.r))*N.points[from].size
    local dx,dy,dz=unit(f.px,f.py,f.pz)
    local duration=S.transit(A.bodies[from],A.bodies[to])
    local _,gal=N.region(ox,oy,oz)
    if gal~=A.bodies[to].gal then duration=1200
    elseif from==to then duration=distance>2000 and 600 or 180 end
    return {ox=ox,oy=oy,oz=oz,tx=tx,ty=ty,tz=tz,dx=dx*scale,dy=dy*scale,dz=dz*scale,
            duration=duration,from=from,to=to,elapsed=0,auto=true}
end
local function route(trip,t)
    local u=math.clamp(t/trip.duration,0,1)
    local p=u*u*u*(10-15*u+6*u*u)
    local hump=math.min(1,u*8)
    local lift=smooth(hump)*(1-p)
    local side=sin(math.pi*u)^4
    local span=min(4950,norm(trip.ox-trip.tx,trip.oy-trip.ty,trip.oz-trip.tz)*.08)
    return trip.ox+(trip.tx-trip.ox)*p+trip.dx*lift,
        trip.oy+(trip.ty-trip.oy)*p+trip.dy*lift+span*side,
        trip.oz+(trip.tz-trip.oz)*p+trip.dz*lift
end
function N.transfer(f,trip)
    local x,y,z=route(trip,trip.elapsed)
    local x2,y2,z2=route(trip,trip.elapsed+.05)
    local near=N.nearest(x,y,z)
    local arrived=trip.elapsed>=trip.duration
    if arrived then near=trip.to end
    assign(f,near,x,y,z,(x2-x)*20,(y2-y)*20,(z2-z)*20)
    f.power=.14+.55*math.abs(math.cos(math.pi*trip.elapsed/trip.duration))^3
    f.elapsed=trip.elapsed
    if arrived then
        local ax,ay,az=unit(f.pz,0,-f.px)
        if norm(ax,ay,az)<.5 then ax,ay,az=1,0,0 end
        local speed=sqrt(S.gravity(A.bodies[near],f.r)*f.r)
        f.vx=ax*speed f.vy=ay*speed f.vz=az*speed f.speed=speed f.vr=0
        f.elapsed=nil f.auto=false f.power=0
    end
    return near,arrived
end
-- Away from a local well a fictional long-range motor ramps up under
-- sustained thrust. Releasing it never clamps velocity or recalls a ship.
function N.cruise(id,f,dt)
    local p=N.points[id]
    local x,y,z=N.world(id,f)
    local k=p.size*S.rate
    local u,v,w=f.vx*k,f.vy*k,f.vz*k
    local cy,sy=cos(f.yaw or 0),sin(f.yaw or 0)
    local cp,sp=cos(f.pitch or 0),sin(f.pitch or 0)
    local cr,sr=cos(f.roll or 0),sin(f.roll or 0)
    local side,high=cr*f.tx-sr*(f.lift or 0),sr*f.tx+cr*(f.lift or 0)
    local flat=cp*f.ty-high*sp
    local a,b,c=cy*side-sy*flat,sp*f.ty+cp*high,-sy*side-cy*flat
    local n=norm(a,b,c)
    f.power=min(1,n)
    local d=f.r*p.size
    local speed=norm(u,v,w)
    local accel=min(4.6,.021+.00058*d+.036*speed)
    local boost=max(0,1-(speed/360)^2)
    if f.assist=="brake" then
        local q=max(0,1-dt*(.22+.14/max(.0001,speed)))
        u,v,w=u*q,v*q,w*q
        f.power=1
        if q==0 then f.assist=nil end
    elseif n>.01 then
        local thrust=accel*dt/max(1,n)
        if a*u+b*v+c*w>0 then thrust=thrust*boost end
        u=u+a*thrust v=v+b*thrust w=w+c*thrust
    end
    local grav=S.gravity(A.bodies[id],f.r)*k*S.rate*dt/f.r
    u=u-f.px*grav v=v-f.py*grav w=w-f.pz*grav
    local vx,vy,vz=u*dt,v*dt,w*dt
    local near,dist=N.nearest(x+vx,y+vy,z+vz)
    if dist<speed*dt+9 or d<speed*dt+9 then
        -- Swept collision check. A fast crossing can miss the end-point sphere.
        local best,hit=2,nil
        local len2=max(.000000001,vx*vx+vy*vy+vz*vz)
        for _,key in ipairs(A.ids) do
            local m=N.points[key]
            local tx,ty,tz=x-m.x,y-m.y,z-m.z
            local dot=tx*vx+ty*vy+tz*vz
            local entry=m.size*(A.bodies[key].land and 1.042 or 1)
            local disc=dot*dot-len2*(tx*tx+ty*ty+tz*tz-entry*entry)
            if dot<0 and disc>=0 then
                local t=max(0,(-dot-sqrt(disc))/len2)
                if t<=1 and t<best then hit=key best=t end
            end
        end
        if hit then
            if hit~=id then N.rebase(f,id,hit) end
            assign(f,hit,x+best*vx,y+best*vy,z+best*vz,u,v,w)
            return hit,false
        end
    end
    if near~=id then N.rebase(f,id,near) end
    assign(f,near,x+vx,y+vy,z+vz,u,v,w)
    f.t=f.t+dt*S.rate f.air=min(100,f.air+dt*.2) f.plasma=0
    return near,true
end
-- Aerobraking / landing jets use the current surface normal. The player can
-- abort by pointing out and applying thrust. No translation back to orbit.
function N.enter(f)
    f.descent=0 f.auto=false f.assist=nil f.launch=nil
    f.startH=max(.00001,f.r-1)
    f.nx,f.ny,f.nz=unit(f.px,f.py,f.pz)
    f.wind=math.clamp(f.speed*.5,.22,1)
end
function N.descend(b,f,dt)
    local before=f.r
    f.descent=min(1,f.descent+dt/48)
    local t=f.descent
    f.r=1+f.startH*(1-t)^3.1
    f.px,f.py,f.pz=f.nx*f.r,f.ny*f.r,f.nz*f.r
    f.vr=(f.r-before)/max(.00001,dt*S.rate)
    f.vx,f.vy,f.vz=f.nx*f.vr,f.ny*f.vr,f.nz*f.vr
    f.speed=abs(f.vr) f.power=.08+.8*smooth((t-.63)/.35)
    f.plasma=b.kind~="lunar" and f.wind*sin(math.pi*min(1,t*1.69))^2 or 0
    f.t=f.t+dt*S.rate
    return t>=1
end
function N.aim(f)
    local a=(f.duel or 0)*(.44+.06*(f.raiders or 0))
    return .87*sin(a)+.28*sin(2.3*a),.4*sin(1.59*a+.9)
end
function N.lock(f)
    local x,y=N.aim(f)
    local pitch=f.pitch or 0
    local dot=cos(pitch)*cos(y)*cos((f.yaw or 0)-x)+sin(pitch)*sin(y)
    return dot>.982
end
return N
