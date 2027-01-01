-- Local cloud banks and limb light for the climb through the atmosphere.
-- Camera-relative at orbital scale. Created only during a near-surface pass.
local M=require(script.Parent:WaitForChild("Art"))
local A=require(script.Parent:WaitForChild("Atlas"))
local S=require(script.Parent:WaitForChild("OrbitSim"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local function curve(a,b,v)
    local u=math.clamp((v-a)/(b-a),0,1)
    return u*u*(3-2*u)
end
local function sprite(p,w,h,tint,alpha)
    local plane=M.new("BillboardGui",p,{Size=UDim2.fromScale(w,h),LightInfluence=0,AlwaysOnTop=false,Active=false})
    return M.new("ImageLabel",plane,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),
        Image="rbxasset://textures/particles/smoke_main.dds",ImageColor3=M.c(tint),ImageTransparency=alpha})
end
local function node(g,pose)
    return M.box(g,pose,V(.07,.07,.07),0,nil,nil,1)
end
local Sky={}
function Sky.new(parent,b)
    local folder=M.new("Folder",parent,{Name="Linha de Kármán"})
    local rng=A.rand(b.seed*7)
    local bank=M.group(folder,"Mar de nuvens")
    local puffs,arcs={},{}
    local hue=b.kind=="dust" and 0xe69d6e or b.kind=="ash" and 0xc1664c or 0xbbdaff
    local polar=b.id=="earth" or b.kind=="frost" or b.kind=="ocean"
    for i=1,13 do
        local a=i*2.39996
        local r=87+228*rng()
        local x,z=sin(a)*r,cos(a)*r
        local y=-.00078*r*r+16*rng()
        for j=1,6 do
            local w=(j==1 and 295 or 57+rng()*121)
            local shift=(rng()-.5)*105
            local q=node(bank,C(x+shift,y+(j-3)*7,z+math.cos(j*4)*44))
            local ink=(j==1 and 0x627da3 or j<=3 and hue or i%5==0 and 0xffdab4 or 0xfff8ef)
            puffs[#puffs+1]={sprite(q,w,w*(j==1 and .4 or .37+rng()*.41),ink,1),.39+.37*rng()}
        end
    end
    -- A second layer lies between the observer and the projected surface.
    -- The higher, thinner clouds remain visible when looking straight down.
    local cirrus=M.group(folder,"Cirros")
    local wisps={}
    for i=1,42 do
        local a=i*2.39996
        local radius=math.sqrt((i-.5)/42)*78
        local leaf=node(cirrus,C(radius*sin(a),-rng()*7,radius*cos(a)))
        local w=9+rng()*32
        local img=sprite(leaf,w,w*(.24+.6*rng()),i%7==0 and 0xb9cadf or hue,1)
        img.Rotation=28+math.cos(a)*17+rng()*14
        wisps[i]={img,.13+.42*rng()}
    end
    local halo=M.group(folder,"Cortina polar")
    if polar then
        local k=NumberSequenceKeypoint.new
        for j=1,38 do
            local a=-1.13+j*.048
            local x,z=sin(a),-cos(a)
            local r=335+46*sin(a*7.45)
            local y=-12+14*sin(a*4)
            local q=node(halo,C(r*x,y,r*z))
            local p=M.new("Attachment",q,{Position=V()})
            local e=M.new("Attachment",q,{Position=V(-19*x,27+23*rng(),-19*z)})
            local arc=M.new("Beam",q,{Attachment0=p,Attachment1=e,Width0=29,Width1=34,
                Color=ColorSequence.new(M.c(0x40ffa8),M.c(j%5==0 and 0xdb77ff or 0x378aff)),Segments=8,
                FaceCamera=true,LightEmission=1,LightInfluence=0,
                Transparency=NumberSequence.new({k(0,1),k(.19,.83),k(.65,.94),k(1,1)})})
            arcs[j]=arc
        end
    end
    local sun=node(folder,C())
    local glows={sprite(sun,300,300,0xff9751,1),sprite(sun,110,110,0xffedcd,1),
        sprite(sun,418,7,0xffdd9e,1),sprite(sun,7,118,0xffecce,1)}
    local fade,haze=0,0
    local last=-1
    local function step(eye,high,f,t)
        if t-last<.034 then return end
        last=t
        local tangent=C(eye.Position)*R(math.atan2(f.pz,f.py),0,-math.asin(math.clamp(f.px/f.r,-1,1)))
        local height=math.min(125,math.log(1+high*.14)*43)
        local a=1-curve(25,108,high)
        if math.abs(fade-a)>.017 or a==0 and fade~=0 then
            fade=a
            for _,v in ipairs(puffs) do v[1].ImageTransparency=1-v[2]*a end
        end
        if a>0 then bank:PivotTo(tangent*C(0,-height,0)*R(0,t*.006,0)) end
        local thin=(1-curve(160,495,high))*curve(2,7,high)
        if math.abs(thin-haze)>.017 or thin==0 and haze~=0 then
            haze=thin
            for _,v in ipairs(wisps) do v[1].ImageTransparency=1-thin*v[2] end
        end
        if thin>0 then
            local altitude=math.min(73,19+math.log(1+high*.018)*27)
            cirrus:PivotTo(tangent*C(5*sin(.093*t),-altitude,9*sin(.14*t))*R(0,t*.023,0))
        end
        local strength=curve(65,170,high)*(1-curve(300,680,high))
        if polar then
            halo:PivotTo(tangent*C(0,-math.sqrt(2*high/S.radiusKm(b))*329,0))
            for j,arc in ipairs(arcs) do
                arc.Enabled=strength>.005
                if arc.Enabled then arc.Brightness=strength*(.52+.31*sin(t*1.29+j*.53)) end
            end
        end
        -- Sun glints behind the upper clouds, then fades into the charted stars.
        sun.CFrame=tangent*C(-257,94-height*.59,-715)
        local gain=1-curve(64,188,high)
        for j,img in ipairs(glows) do img.ImageTransparency=1-gain*(j==1 and .57 or .95) end
    end
    return step,function() folder:Destroy() end
end
return Sky
