-- Polar equations for one dominant attractor in compressed distance and time.
-- Store angular momentum, not angular velocity: coasting preserves h = r² θ'.
-- For black holes r is in Schwarzschild radii. Paczynski-Wiita pseudo-potential
-- approximates the marginally stable orbit at 3 Rs without tracing geodesics.
local S={}
local max,min,clamp=math.max,math.min,math.clamp
function S.gravity(b,r)
    if b.kind=="hole" then return 5.4/max(.025,r-1)^2 end
    return clamp(b.g*.9,.18,4.2)/max(1,r)^2
end
function S.circular(b,r) return math.sqrt(S.gravity(b,r)*r^3) end
function S.new(b)
    local r=b.kind=="hole" and 6.4 or 3.7
    return {r=r,vr=0,h=S.circular(b,r),theta=0,t=0,tx=0,ty=0,x=0,y=0,vx=0,vy=0,
        air=100,heat=0,lock=0,samples=0,clock=1,boost=0}
end
function S.hold(b,f)
    if b.kind=="hole" and f.r<3 then return false end
    f.vr=0 f.h=S.circular(b,f.r)
    return true
end
function S.step(b,f,dt)
    local hole=b.kind=="hole"
    local steps=math.ceil(dt*60)
    local d=dt/steps
    for _=1,steps do
        local r=f.r
        local a=f.air>0 and 1 or 0
        local thrust=(hole and 1.22 or .72)*a
        -- Vertical stick controls radial acceleration. Horizontal changes tangential speed.
        f.h=clamp(f.h+f.tx*thrust*r*d*.58,-21,21)
        f.vr=clamp(f.vr+(f.h*f.h/r^3-S.gravity(b,r)-f.ty*thrust)*d,-6,6)
        f.r=r+f.vr*d
        f.theta=f.theta+d*f.h/r^2
        if f.r>16 then f.r=16 f.vr=math.min(0,f.vr) end
        if f.r<=1.015 then f.r=1 return false end
        f.air=clamp(f.air+d*(1.4-3.9*(math.abs(f.tx)+math.abs(f.ty))),0,100)
        f.clock=hole and math.sqrt(max(0,1-1/f.r)) or 1
    end
    f.t=f.t+dt
    return true
end
function S.transit(a,b)
    if a.id==b.id then return 7 end
    if a.gal~=b.gal then return 28 end
    if a.sys~=b.sys then return 18 end
    return 11
end
return S
