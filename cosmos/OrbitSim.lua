-- Local inertial frame. One coordinate unit is a body radius, or Rs for holes.
-- Time and engine power are compressed. A single attractor dominates each sector.
local S={rate=.062}
local sqrt,min,max=math.sqrt,math.min,math.max
local function norm(x,y,z) return sqrt(x*x+y*y+z*z) end
local radii={earth=6371,luna=1737,mars=3390,mer=2440,ven=6052,jove=69911,sat=58232,ura=25362,
    nep=24622,eu=1561,titan=2575,plu=1188,sun=696340}
local function mu(b)
    -- GM/R^3 in units of the Earth's dynamical time.
    return b.g>0 and b.g*6371/(radii[b.id] or (b.kind=="star" and 696340 or 6371)) or .36
end
function S.radiusKm(b) return radii[b.id] or 6371 end
-- Approach a compact object progressively. The local simulation clock
-- matches cruise at 8 Rs and doubles near the horizon for manual flights.
function S.timeScale(b,f)
    if f.auto or (b.kind~="hole" and b.kind~="quasar") then return 1 end
    local t=math.clamp((8-f.r)/3,0,1)
    return 1+t*t*(3-2*t)
end
-- First intersection of a finite displacement with a sphere. Return the
-- near root, even when BOTH ends of a step lie outside the object.
function S.contact(x,y,z,dx,dy,dz,radius)
    local c=x*x+y*y+z*z-radius*radius
    local dot=x*dx+y*dy+z*dz
    if c<0 then return 0 end
    if dot>=0 then return nil end
    local disc=dot*dot-(dx*dx+dy*dy+dz*dz)*c
    if disc<0 then return nil end
    local entry=c/(sqrt(disc)-dot)
    if entry<=1 then return entry end
    return nil
end
function S.gravity(b,r)
    if b.kind=="hole" or b.kind=="quasar" then return 5.4/max(.025,r-1)^2 end -- Paczynski-Wiita
    return mu(b)/max(1,r)^2
end
function S.circular(b,r) return sqrt(S.gravity(b,r)*r^3) end
function S.new(b)
    local r=(b.kind=="hole" or b.kind=="quasar") and 6.4 or b.kind=="station" and 2.6 or 3.7
    local h=S.circular(b,r)
    return {r=r,vr=0,h=h,theta=0,t=0,tx=0,ty=0,x=0,y=0,px=0,py=0,pz=r,vx=h/r,vy=0,vz=0,
        speed=h/r,air=100,heat=0,samples=0,clock=1,boost=0,power=0,plasma=0}
end
function S.hold(b,f)
    if (b.kind=="hole" or b.kind=="quasar") and f.r<3 then return false end
    f.assist="orbit" f.tx=0 f.ty=0
    return true
end
function S.pilot(b,f)
    if (b.kind=="hole" or b.kind=="quasar") and f.r<3 then return false end
    f.tx=0 f.ty=0
    f.auto=true
    f.target=({hole=4.1,quasar=5.4,gas=2.05,star=2.76,comet=2.2,belt=2.65,dwarf=2.85,giant=3.7,magnetar=3.6,pulsar=3.25})[b.kind] or 3.7
    f.assist=b.land and "land" or "guide"
    return true
end
function S.air(b,r)
    if b.kind=="lunar" or b.id=="eu" or b.id=="plu" or not b.land and b.kind~="gas" then return 0 end
    return math.exp(-max(0,r-1)/(b.kind=="gas" and .028 or .0021))
end
-- Velocity Verlet. Gravity uses both ends of each substep. No velocity damping in vacuum.
function S.step(b,f,dt)
    local steps=max(1,math.ceil(dt*240))
    local d=dt/steps
    local hole=b.kind=="hole" or b.kind=="quasar"
    for _=1,steps do
        local r=f.r
        local x,y,z=f.px/r,f.py/r,f.pz/r
        local u,v,w=f.vx,f.vy,f.vz
        local speed=norm(u,v,w)
        local radial=x*u+y*v+z*w
        local k=S.gravity(b,r)
        local density=S.air(b,r)
        local drag=density*speed*1.35
        local thrust=hole and 1.63 or max(1.4,mu(b)*1.54)
        local ax,ay,az=0,0,0
        if f.assist=="land" then
            local down=min(.49,sqrt(max(0,r-1)*.36),.018+(r-1)*1.17)
            ax,ay,az=x*k-(u+down*x)*5,y*k-(v+down*y)*5,z*k-(w+down*z)*5
            thrust=max(3.6,mu(b)+1.8)
        elseif f.assist=="orbit" or f.assist=="guide" then
            if hole and r<3 then f.assist=nil f.auto=nil end
            local a,c,e=u-radial*x,v-radial*y,w-radial*z
            if norm(a,c,e)<.0001 then
                a,c,e=z,0,-x
                if norm(a,c,e)<.0001 then a,c,e=1,0,0 end
            end
            local factor=sqrt(k*r)/norm(a,c,e)
            ax,ay,az=(a*factor-u)*8,(c*factor-v)*8,(e*factor-w)*8
            thrust=2.8
            if f.assist=="guide" then
                local correction=math.clamp((f.target-r)*.68,-.18,.18)*8
                ax=ax+x*correction ay=ay+y*correction az=az+z*correction
            elseif norm(ax,ay,az)<.001 then f.assist=nil end
        elseif f.assist=="brake" then
            ax,ay,az=-u*6,-v*6,-w*6
            thrust=1.6
            if speed<.025 then f.assist=nil end
        elseif f.yaw then
            local cy,sy=math.cos(f.yaw),math.sin(f.yaw)
            local cp,sp=math.cos(f.pitch),math.sin(f.pitch)
            local roll,lift=f.roll or 0,f.lift or 0
            local side=f.tx*math.cos(roll)-lift*math.sin(roll)
            local high=lift*math.cos(roll)+f.tx*math.sin(roll)
            local flat=cp*f.ty-sp*high
            ax,ay,az=(cy*side-sy*flat)*thrust,(sp*f.ty+cp*high)*thrust,(-sy*side-cy*flat)*thrust
        else
            ax,ay,az=(f.tx*z-f.ty*x)*thrust,-f.ty*y*thrust,(-f.tx*x-f.ty*z)*thrust
        end
        -- A held inward burn on final approach cancels transverse drift.
        -- Coasting or flying tangentially still allows a flyby.
        if (b.land or hole and f.yaw) and not f.assist and r<(hole and 7 or 3.75) and ax*x+ay*y+az*z<-.88*thrust then
            local strength=hole and .92 or 1.97
            ax=ax-(u-x*radial)*strength ay=ay-(v-y*radial)*strength az=az-(w-z*radial)*strength
        end
        local power=norm(ax,ay,az)
        local ratio=min(1,thrust/max(.00001,power))
        if f.air<=0 and not f.assist then ratio=0 end
        -- Continue the pad's vertical thrust while the pilot steers. The
        -- reserve is separate from attitude thrusters and tapers off.
        local reserve=0
        if f.reserve then
            if not b.land or f.assist or r>1.04 or ax*x+ay*y+az*z<-.55*thrust then
                f.reserve=nil
            else
                reserve=(k+.13)*min(1,f.reserve/.065)
                f.reserve=f.reserve>d and f.reserve-d or nil
            end
        end
        f.power=min(1,(power*ratio+reserve)/thrust)
        f.air=math.clamp(f.air+d*(1.8-4.2*f.power),0,100)
        local radialAcc=reserve-k*.5
        u=u+d*(ax*ratio-u*drag+x*radialAcc)
        v=v+d*(ay*ratio-v*drag+y*radialAcc)
        w=w+d*(az*ratio-w*drag+z*radialAcc)
        local hit=S.contact(f.px,f.py,f.pz,u*d,v*d,w*d,1)
        local span=d*(hit or 1)
        f.px=f.px+u*span f.py=f.py+v*span f.pz=f.pz+w*span
        f.r=norm(f.px,f.py,f.pz)
        if hit then
            f.vx,f.vy,f.vz=u,v,w
            f.speed=norm(u,v,w)
            f.vr=(f.px*u+f.py*v+f.pz*w)/max(f.r,1e-8)
            f.r=1 f.clock=hole and 0 or 1
            if b.land and f.speed<.38 then return true,"land" end
            return false
        end
        local g=S.gravity(b,f.r)*.5*d/f.r
        f.vx=u-g*f.px f.vy=v-g*f.py f.vz=w-g*f.pz
        f.plasma=min(1,sqrt(density)*speed^3*2.3)
    end
    f.t=f.t+dt
    f.speed=norm(f.vx,f.vy,f.vz)
    f.vr=(f.px*f.vx+f.py*f.vy+f.pz*f.vz)/f.r
    f.h=f.r*sqrt(max(0,f.speed^2-f.vr^2))
    f.theta=math.atan2(f.px,f.pz)
    f.clock=hole and sqrt(max(0,1-1/f.r)) or 1
    return true
end
function S.transit(a,b)
    if a.id==b.id then return 75 end
    if a.gal~=b.gal then return 1200 end
    if a.sys~=b.sys then return 600 end
    if (a.id=="earth" and b.id=="luna") or (a.id=="luna" and b.id=="earth") then return 180 end
    return 360
end
-- Axis is shared with the visible sweeping cones. Time is slowed for play.
function S.axis(t)
    local a=t*math.pi*2/1.58
    return math.sin(a)*.916515139,.4,math.cos(a)*.916515139
end
function S.signal(f)
    local a,b,c=S.axis(f.t)
    return math.abs((a*f.px+b*f.py+c*f.pz)/math.max(.001,f.r))
end
return S
