-- Rendering lives on the local client. A 100-stud vertical plane at the
-- camera's focal distance lets us use the same layout at any aspect ratio.
local Orbit = require(script.Parent:WaitForChild("Orbit"))

local Dust = require(script.Parent:WaitForChild("Stardust"))
local V, CF, angles = Vector3.new,CFrame.new,CFrame.Angles
local rgb, sin, cos, pi = Color3.fromRGB,math.sin,math.cos,math.pi
local min,max,abs,ease = math.min,math.max,math.abs,Orbit.ease
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local function new(class,parent,props)
    local node=Instance.new(class)
    for k,v in pairs(props or {}) do node[k]=v end
    node.Parent=parent
    return node
end
local function part(parent,name)
    return new("Part",parent,{Name=name,Anchored=true,CanCollide=false,CanTouch=false,
        CanQuery=false,CastShadow=false,Transparency=1,Size=V(.1,.1,.1),
        Material=Enum.Material.Neon,Color=rgb(0,0,0)})
end
-- Colour, brightness, texture, texture repeat, total opacity, fade at tips.
local palette={
    pearl={rgb(203,206,255),1.36,"",0,.95,true},
    dust={rgb(186,184,255),1.32,"",0,.85,true},
    ice={rgb(255,191,108),1.35,"",0,.87,true},
    white={rgb(255,239,255),1.93,"",0,.95},
    pink={rgb(255,129,54),1.15,"",0,.82,true},
    indigo={rgb(195,65,29),1.12,"",0,.89,true},
    plasma={rgb(165,148,255),1.13,"",0,.34},
    azure={rgb(199,84,39),.98,"",0,.32},
    ultra={rgb(145,21,226),1.03,"",0,.33},
    mistBlue={rgb(34,84,253),1.34,"",0,.29,true},
    mistViolet={rgb(154,59,251),1.29,"",0,.24,true},
    cloudIce={rgb(84,155,255),1.24,SMOKE,0,.73,true},
    pearlFog={rgb(213,192,255),1.64,SMOKE,0,.84,true},
    flare={rgb(198,185,255),1.82,"",0,.99,true},
    star={rgb(177,132,253),1.44,SMOKE,0,.76,true}
}
local levels={{},{}}
local function opacity(a,tip)
    local ix=math.floor(math.clamp(a,0,1)*48+.5)
    local list=levels[tip and 2 or 1]
    if not list[ix] then
        local v=1-ix/48
        local key=NumberSequenceKeypoint.new
        list[ix]=tip and NumberSequence.new({key(0,1),key(.26,v),key(.69,v),key(1,1)})
            or NumberSequence.new(v)
    end
    return list[ix]
end
for _,style in pairs(palette) do style.sequence=ColorSequence.new(style[1]) end
local function basis(x,y,z,u,v)
    local n=math.sqrt(u*u+v*v)
    local axis=n<.00001 and Vector3.xAxis or V(u/n,v/n,0)
    return CFrame.fromMatrix(V(x,y,z),axis,Vector3.zAxis),n/3
end
local function poolFor(parent)
    local pool,used,last={},0,0
    local function allocate()
        local a,b=new("Attachment",parent),new("Attachment",parent)
        local beam=new("Beam",parent,{Enabled=false,FaceCamera=true,Attachment0=a,Attachment1=b,
            LightInfluence=0,LightEmission=1,TextureSpeed=0})
        pool[#pool+1]={a=a,b=b,beam=beam}
    end
    local function draw(kind,alpha,w,W,z,x,y,u,v,X,Y,U,D,n)
        if w<.006 then return end
        used=used+1
        if used>#pool then allocate() end
        local line=pool[used]
        local mat=palette[kind]
        local beam=line.beam
        if line.kind~=kind then
            line.kind=kind
            beam.Color=mat.sequence
            beam.Brightness=mat[2]
            beam.Texture=mat[3]
            beam.TextureMode=Enum.TextureMode.Stretch
            beam.TextureLength=1
        end
        if line.n~=n then beam.Segments=n line.n=n end
        local fade=opacity(alpha*mat[5],mat[6])
        if line.fade~=fade then beam.Transparency=fade line.fade=fade end
        local a,qa=basis(x,y,z,u,v)
        local b,qb=basis(X,Y,z,U,D)
        line.a.CFrame=a
        line.b.CFrame=b
        beam.Width0=w
        beam.Width1=W
        beam.CurveSize0=qa
        beam.CurveSize1=qb
        if used>last then beam.Enabled=true end
    end
    local function frame(s,bank,quality)
        used=0
        Orbit.draw(s,bank,draw,quality)
        for i=used+1,last do pool[i].beam.Enabled=false end
        last=used
    end
    local function warm(target)
        for _=#pool+1,min(target,#pool+17) do allocate() end
    end
    return frame,warm
end

-- Opaque sky faces lie outside the projection volume. Point stars sit on
-- a sphere, so there is no rectangular nebula moving with the camera.
local function skyDome(parent)
    local M=require(script.Parent:WaitForChild("Art"))
    local model=M.group(parent,"Zênite")
    local rng=Orbit.stream(1945039)
    for i=1,6 do
        local q=i==5 and angles(pi/2,0,0) or i==6 and angles(-pi/2,0,0) or angles(0,(i-1)*pi/2,0)
        local wall=M.box(model,q*CF(0,0,-995),V(2001,2001,1),0x010205,Enum.Material.Neon)
        wall.CastShadow=false
    end
    local function point(x,y,z,d,color,tr)
        M.ball(model,CF(x,y,z),d,color,Enum.Material.Neon,tr)
    end
    for i=1,485 do
        local h=2*rng()-1
        local a=rng()*pi*2
        local rd=897*math.sqrt(1-h*h)
        local diameter=.64+1.99*rng()^5
        point(cos(a)*rd,h*897,sin(a)*rd,diameter,i%9==0 and 0xfcd3ae or i%3==0 and 0xb5ceff or 0xd8dded,.17+rng()*.53)
    end
    local band=M.group(parent,"Disco local")
    for i=1,354 do
        local a=rng()*2*pi
        local h=(rng()+rng()+rng()-1.5)*.31+.06*sin(3*a)
        local p=angles(.3,0,-.34)*angles(0,a,0)*angles(h,0,0)*CF(0,0,-906)
        M.ball(band,p,.65+1.4*rng(),i%5==0 and 0xedd1ac or 0xbcd3ff,Enum.Material.Neon,.52+rng()*.37)
    end
    local last,was,bandLast=nil,true,nil
    return function(cam,inside)
        local p=cam.Position
        if not last or (p-last).Magnitude>9 then
            model:PivotTo(CF(p)) last=p
        end
        if inside~=was or inside and not band.Parent then
            band.Parent=inside and parent or nil was=inside
        end
        if inside and bandLast~=last then band:PivotTo(CF(last)) bandLast=last end
    end,band
end
-- The burst is coloured gas in projection, with a short hot core and a
-- much longer expanding cloud. Alpha compositing puts a ceiling on highlights.
local function supernova(parent,random)
    local panel=part(parent,"Afterglow")
    local gui=new("SurfaceGui",panel,{Face=Enum.NormalId.Back,LightInfluence=0,
        SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(1152,1152),
        Brightness=1,Enabled=false,AlwaysOnTop=false})
    local groups={}
    local shades={rgb(46,27,215),rgb(127,27,229),rgb(194,39,252),rgb(224,88,227),
        rgb(238,149,241),rgb(139,58,235),rgb(236,68,217)}
    local anchor=Vector2.new(.5,.5)
    for band=1,3 do
        local cloud=new("Frame",gui,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=band})
        groups[band]=cloud
        for j=1,44 do
            local a=j*2.39996+.25*random()
            local r=(.35+.65*random())*(534-band*98)
            if j%4==0 then r=r*random() end
            local x,y=576+r*cos(a),576+r*sin(a)*.95
            local d=125+random()*197
            local shade=band==1 and 1+j%2 or 3+j%5
            new("ImageLabel",cloud,{BackgroundTransparency=1,Image=SMOKE,AnchorPoint=anchor,
                Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(d,d*(.67+.55*random())),
                ImageTransparency=.045+random()*.29,ImageColor3=shades[shade],
                Rotation=360*random(),ZIndex=band})
        end
    end
    local spark=new("ParticleEmitter",panel,{Texture=SPARK,Color=ColorSequence.new(rgb(194,172,255)),
        LightInfluence=0,LightEmission=.82,Brightness=1.12,Enabled=false,Rate=0,
        Lifetime=NumberRange.new(.44,.97),Size=NumberSequence.new(1.57,.19),
        Speed=NumberRange.new(27,98),SpreadAngle=Vector2.new(180,180),Transparency=NumberSequence.new(.18,1)})
    local fired=false
    return function(s,cam,focal)
        local t=s.time
        gui.Enabled=s.blast>.002
        if not gui.Enabled then return end
        local u=ease(14.89,16.42,t)
        local scale=1.13
        local d=(4+162*u^.38)*scale
        panel.Size=V(d,d,.05)
        panel.CFrame=cam*CF(s.cx*scale,s.cy*scale,-focal*scale)
        gui.Brightness=s.blast*(1.22+.68*math.exp(-((t-15.38)/.165)^2))
        for i,group in ipairs(groups) do group.Rotation=(i-2.34)*(t-15)*18 end
        if not fired and t>=15.11 then fired=true spark:Emit(55) end
    end
end
-- The observer sees the lensed far side of the disk as well as the near side.
-- Its apparent radius follows the orbit. There is no trigger to create one.
local F={}
function F.new(parent,seed)
    local sky,band=skyDome(parent)
    if parent.Destroying then parent.Destroying:Connect(function() band:Destroy() end) end
    local field,render,bank,core,nova,cloud
    local dust
    return function(cam,focal,time,b,f,gal,aim)
        local hole=b and (b.kind=="hole" or b.kind=="quasar")
        local burst=b and b.kind=="nova"
        local t=f and f.t or 0
        local cycle=(t%9)/9
        local s=Orbit.at(12)
        s.time=time s.cx=0 s.cy=0 s.night=1 s.glow=0
        s.tunnel=hole and math.clamp((2.2-f.r)*.67,0,.83) or 0
        s.blast=burst and ease(.46,.64,cycle)*(1-ease(.69,.94,cycle)) or 0
        sky(cam,not gal or gal.inside==true)
        local eye=cam
        cam=aim or cam
        if gal and gal.factor then
            if not dust then dust=Dust.new(parent,Orbit.stream(seed+134)) end
            local phase=Orbit.at(5)
            phase.time=time*.095
            phase.theta=gal.tilt phase.cx=gal.x phase.cy=gal.y
            phase.grow=gal.factor phase.fold=.31 phase.birth=gal.alpha
            dust(phase,gal.aim or cam,focal)
        end
        if not hole and not burst or f and f.r>48 then
            if field then
                field:Destroy() core:Destroy() field=nil core=nil
                if cloud then cloud:Destroy() cloud=nil nova=nil end
            end
            return
        end
        if not field then
            bank=Orbit.seed()
            field=part(parent,"Curvatura")
            render=poolFor(field)
            core=part(parent,"Singularidade")
            core.Shape=Enum.PartType.Cylinder
            if burst then cloud=Instance.new("Folder") cloud.Parent=parent nova=supernova(cloud,Orbit.stream(17361)) end
        end
        local inside=f and f.inside
        local center=cam*CF(0,0,-focal)
        if inside then center=eye*CF(0,0,-focal) end
        field.CFrame=center
        s.fold=1 s.birth=0 s.disk=hole and 1 or 0
        s.radius=hole and math.clamp(focal*1.31/math.sqrt(math.max(.03,f.r*f.r-1)),1,84) or 0
        s.theta=-.17+.15*sin(f.theta)
        if hole then
            core.Size=V(.17,2*s.radius,2*s.radius)
            core.CFrame=center*CF(s.cx,s.cy,0)*angles(0,pi/2,0)
            core.Transparency=0
        else
            s.time=14.89+math.clamp((cycle-.48)*3.4,0,1.55)
            nova(s,cam,focal)
        end
        if inside then
            core.Transparency=1
            s.tunnel=1 s.radius=0 s.disk=0 s.time=19+inside*.22
        end
        render(s,bank,.53)
    end
end
return F
