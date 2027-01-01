local A=require(script.Parent:WaitForChild("Atlas"))
local M=require(script.Parent:WaitForChild("Art"))
local Sim=require(script.Parent:WaitForChild("OrbitSim"))
local G=require(script.Parent:WaitForChild("Globe"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi,min,max=math.sin,math.cos,math.pi,math.min,math.max
local box,ball,disc,ring=M.box,M.ball,M.disc,M.ring
local neon,metal=Enum.Material.Neon,Enum.Material.Metal
local P={}
-- Wide transparent and narrow white layers share anchors and the same tilt
-- that the server uses when measuring flux at the ship.
local function beam(g,start,finish,width,spread,color,alpha)
    local a=M.new("Attachment",g,{Position=start})
    local b=M.new("Attachment",g,{Position=finish})
    local k=NumberSequenceKeypoint.new
    return M.new("Beam",g,{Attachment0=a,Attachment1=b,Width0=width,Width1=spread,Segments=7,
        Color=ColorSequence.new(M.c(color)),Brightness=1.33,LightInfluence=0,LightEmission=1,
        FaceCamera=true,Transparency=NumberSequence.new({k(0,alpha),k(.37,alpha+.12*(1-alpha)),k(1,1)})})
end
P.beam=beam
local function poles(parent,b)
    local g=M.box(parent,C(),V(.1,.1,.1),0,nil,nil,1)
    local inside=ball(parent,C(),1,0xf2ffff,neon)
    local sheath=ball(parent,C(),1,b.color,neon,.81)
    local jets={}
    local field={}
    for _,sg in ipairs({-1,1}) do
        for i=1,5 do
            local n=beam(g,V(),V(0,sg*600,0),1,8,i==1 and 0xe9ffff or i<4 and 0x59cfff or 0x2b56ff,
                ({.04,.35,.68,.84,.935})[i])
            jets[#jets+1]={n,n.Attachment1,sg,i}
        end
        for j=1,10 do
            local q=beam(g,V(),V(0,sg*500,0),1,1,b.color,.79)
            field[#field+1]={q,sg,j}
        end
    end
    return function(eye,pose,r,t,f)
        local magnetic=b.kind=="magnetar"
        local x,y,z=Sim.axis(t)
        if b.kind=="quasar" then x,y,z=.1,.995,0 end
        local root=pose*R(0,math.atan2(x,z),0)*R(math.acos(y),0,0)
        g.CFrame=root
        local radius=r*(b.kind=="quasar" and .38 or .32)
        local flux=Sim.signal(f)
        local light=1+.14*flux^10
        local d=radius*light
        local up=math.min(920,r*16)
        inside.CFrame=pose sheath.CFrame=pose
        inside.Size=V(d,d,d) sheath.Size=V(d,d,d)*1.58
        for _,jet in ipairs(jets) do
            local w=jet[4]
            jet[2].Position=V(0,jet[3]*up,0)
            jet[1].Width0=d*(.22+w*w*.075)
            jet[1].Width1=d*(.42+w*w*.46)
            jet[1].Brightness=.97+flux^6*.92
        end
        for _,p in ipairs(field) do
            local q,sg,j=p[1],p[2],p[3]
            local a2=j*.62832+t*2.3
            local size=d*(1.5+.22*sin(t*4+j))
            q.Attachment0.Position=V(0,d*.4*sg,0)
            q.Attachment1.Position=V(cos(a2)*size,sg*up*(magnetic and .24 or .89),sin(a2)*size)
            q.Width0=.057*d q.Width1=.52*d
            q.CurveSize0=sg*size q.CurveSize1=sg*size
        end
    end
end
local function outpost(g)
    for _,y in ipairs({-1,1}) do
        local cf=C(0,y*16,0)
        local r=y==1 and 79 or 52
        ring(g,cf,r,5,0x405064,metal,52)
        ring(g,cf*C(0,2.54,0),r,.44,0xb0ecff,neon,52)
        for i=1,8 do
            local q=cf*R(0,i*pi/4,0)
            box(g,q*C(0,0,-r/2),V(1.2,1.2,r),0x788898,metal)
            box(g,q*C(0,0,-r),V(9,7,6),0x162437,metal)
            for j=-2,2 do box(g,q*C(j*1.36,1,-r-3.1),V(.65,1.1,.22),j%2==0 and 0xffc483 or 0x84e0ff,neon) end
        end
    end
    ball(g,C(),51,0x465670,metal)
    for i=-2,2 do disc(g,C(0,i*6,0),26-math.abs(i)*1.7,3,0x22283b,metal) end
    disc(g,C(),8,113,0xb1c7cd,metal)
    for i=1,8 do
        local q=R(0,pi/4*i,0)*C(0,0,28)
        box(g,q,V(11,8,6),0x101824,metal)
        box(g,q*C(0,3,3.2),V(10,.35,.3),0xff924e,neon)
        for _,k in ipairs({-1,1}) do
            local s=q*C(0,k*27,0)*R(.12,0,.18)
            box(g,s,V(11,29,.5),0x14284a,metal)
            for j=-2,2 do box(g,s*C(0,j*6,.3),V(11,.26,.29),0x72849a,metal) end
        end
    end
end
local function hull(parent,b)
    local g=M.group(parent,"Órbita • "..b.name)
    local rng=A.rand(b.seed)
    if b.kind=="station" then outpost(g)
    elseif b.kind=="belt" then
        for j=1,215 do
            local a=rng()*pi*2
            local w=1.5+6*rng()^3
            box(g,R(0,a,0)*C(0,6*rng()-3,125+141*rng())*R(a*13,a*3,a*8),
                V(w*1.7,w,w),b.color,Enum.Material.Rock,j%2==1 and "w" or nil)
        end
    elseif b.kind=="nebula" then
        for i=1,100 do
            local p=ball(g,C((rng()-.5)*204,(rng()-.5)*122,(rng()-.5)*93),.43,0xffebff,neon)
            M.flare(p,16+rng()*59,i%2==0 and b.color or 0x2e7bd7,.71)
        end
    elseif b.kind=="comet" then
        for i=1,19 do
            ball(g,C(rng()*49-25,rng()*47-22,rng()*56-30),rng()*48+63,0x7189a0,Enum.Material.Rock)
        end
    else
        for i=0,5 do
            local r=101+i*8+(i>3 and 5 or 0)
            local angle=b.id=="ura" and 1.32 or .31
            local q=R(-.16,0,angle)
            ring(g,q,r,({6,4,7,3,6,2})[i+1],i%2==0 and b.color or 0xf3dfb4,metal,54,.14+.071*i)
        end
    end
    local last
    return function(pose,r,t)
        local scale=math.clamp(r/80,.009,5.5)
        if not last or math.abs(last-scale)>scale*.004 then
            g:ScaleTo(scale) last=scale
        end
        g:PivotTo(pose*(b.kind=="station" and R(.47,t*.097,.21) or R(0,t*.008,0)))
    end
end
function P.new(parent,b)
    local kind=b.kind
    if kind=="hole" then return function() end end
    if kind=="magnetar" or kind=="pulsar" or kind=="quasar" then return poles(parent,b) end
    local special=kind=="station" or kind=="nebula" or kind=="belt" or kind=="comet"
    local pieces=special or (kind=="gas" and b.id~="jove" and b.id~="nep")
    local rock=pieces and hull(parent,b)
    local disk=not special and G.new(parent,b)
    local tint=b.id=="earth" and 0x3578ba or b.color
    local shells={}
    local star=kind=="star" or kind=="giant" or kind=="nova" or kind=="dwarf"
    if disk then
        for i=1,5 do
            shells[i]=ball(parent,C(),1,i<2 and 0xb6e1ff or tint,neon,.95)
        end
    end
    local core=disk and ball(parent,C(),1,tint,Enum.Material.SmoothPlastic)
    local shock={}
    if kind=="nova" then
        for i=1,3 do
            local shell=M.group(parent,"Frente de choque")
            ring(shell,C(),58,.58+i*.31,i==1 and 0xff6a36 or 0xe7c3ff,neon,50,.5)
            shock[i]=shell
        end
    end
    local plume
    if kind=="comet" then
        plume=box(parent,C(),V(.2,.2,.2),0,nil,nil,1)
        for i=1,8 do
            beam(plume,V(),V((i-4)*16,i*3,630+i*25),8,24+i*6,0x91eaff,.7+i*.025)
        end
    end
    local flares={}
    if star then
        for i=1,28 do
            local q=box(parent,C(),V(.01,.01,.01),0,nil,nil,1)
            local stream=beam(q,V(),V(15,0,0),1,2,i%3==0 and 0xffd168 or b.color,.59)
            flares[i]={q,stream}
        end
    end
    return function(eye,pose,r,t,f)
        for i,layer in ipairs(shock) do
            local cycle=(t/9+.46-.04*i)%1
            layer:ScaleTo(.05+r/58*(1+5*cycle))
            layer:PivotTo(pose*R(1.21,.14,.086*i)*R(0,.13*t,0))
        end
        if rock then rock(pose,r,t) end
        if plume then plume.CFrame=pose end
        if disk then
            local ready=disk(eye,pose.Position,r)
            local d=r*2
            core.CFrame=pose core.Size=V(d,d,d)
            core.Transparency=ready and 1 or .04
            for i,shell in ipairs(shells) do
                local extent=d*(1+(star and .018 or .0026)*i^1.38)
                shell.CFrame=pose shell.Size=V(extent,extent,extent)
                shell.Transparency=1-(star and .118 or kind=="lunar" and .011 or .088)*(1-i/6)
            end
            if star then
                local front=CFrame.lookAt(pose.Position,eye.Position)
                for i,v in ipairs(flares) do
                    local a=i*2.399+.04*t
                    local length=.1+.28*(.5+.5*sin(1.37*t+i))^2
                    v[1].CFrame=front*R(0,0,a)*C(0,r*.983,r*.05)
                    local q=v[2]
                    q.Attachment0.Position=V(-r*length*.29,0,0)
                    q.Attachment1.Position=V(r*length*.29,0,0)
                    q.Attachment0.Axis=V(.28,.96,0) q.Attachment1.Axis=V(.47,-.88,0)
                    q.Width0=r*.018 q.Width1=r*.005
                    q.CurveSize0=r*length*.55 q.CurveSize1=r*length*.55
                end
            end
        end
    end
end
return P
