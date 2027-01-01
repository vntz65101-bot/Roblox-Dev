-- Rendering lives on the local client. A 100-stud vertical plane at the
-- camera's focal distance lets us use the same layout at any aspect ratio.
local Orbit = require(script.Parent:WaitForChild("Orbit"))
local Glass = require(script.Parent:WaitForChild("Glass"))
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
    ice={rgb(89,157,255),1.35,"",0,.87,true},
    white={rgb(255,239,255),1.93,"",0,.95},
    pink={rgb(251,43,229),1.15,"",0,.82,true},
    indigo={rgb(88,54,255),1.12,"",0,.89,true},
    plasma={rgb(165,148,255),1.13,"",0,.34},
    azure={rgb(48,49,205),.98,"",0,.32},
    ultra={rgb(145,21,226),1.03,"",0,.33},
    mistBlue={rgb(34,84,253),1.34,SMOKE,0,.72,true},
    mistViolet={rgb(154,59,251),1.29,SMOKE,0,.70,true},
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

local function nightSky(parent,rand)
    local screen=part(parent,"DeepSky")
    screen.Size=V(558,252,.06)
    local gui=new("SurfaceGui",screen,{Face=Enum.NormalId.Back,LightInfluence=0,
        SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(3100,1400),
        Brightness=1,Enabled=false,AlwaysOnTop=false})
    local sky=new("Frame",gui,{BorderSizePixel=0,Size=UDim2.fromScale(1,1),BackgroundColor3=rgb(1,1,8)})
    local function cloud(x,y,d,c,transparency)
        new("ImageLabel",sky,{AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,
            Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(d*(.55+rand()*.63),d),
            Image=SMOKE,Rotation=rand()*360,ImageColor3=c,ImageTransparency=transparency})
    end
    local tones={rgb(25,14,106),rgb(8,29,184),rgb(25,81,244),rgb(73,42,181),rgb(48,153,255)}
    for i=1,164 do
        local a=(rand()-.5)*2450
        local y=706-.43*a+107*sin(a*.005+1.2)+(rand()+rand()-1)*215
        local d=i<=52 and 200+rand()*417 or 54+rand()*203
        local color=tones[i<=52 and i%2+1 or i%5+1]
        if i%7==0 then color=rgb(0,2,16) end
        cloud(1550+a,y,d,color,.09+.35*rand())
    end
    for i=1,570 do
        local w=2.1+rand()^4*3.28
        local x,y=rand()*3100,rand()*1400
        if w>4.8 then cloud(x,y,28,rgb(109,83,255),.28) end
        new("Frame",sky,{BorderSizePixel=0,Position=UDim2.fromOffset(x,y),
            Size=UDim2.fromOffset(w,w),BackgroundColor3=i%3==0 and rgb(114,165,255) or rgb(238,223,255),
            BackgroundTransparency=.045+rand()*.52})
    end
    return function(s,cam,focal)
        local on=s.night>.71
        screen.Transparency=1-s.night
        if s.night>.001 then
            screen.CFrame=cam*CF(4*sin(s.time*.6),4*cos(s.time*.4),-focal*1.8)*angles(0,0,.019*s.time)
        end
        if gui.Enabled~=on then gui.Enabled=on end
        if on then
            sky.BackgroundTransparency=1-s.night
            gui.Brightness=ease(.71,1,s.night)*(1.4-1.04*s.tunnel+.34*s.blast+.09*s.glow)
        end
    end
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
local function strata(parent,rand)
    local chips={}
    for i=1,43 do
        local d=.29+rand()^2*1.85
        local rock=part(parent,"Obsidian")
        rock.Size=V(d,d*(.26+.69*rand()),d*.74)
        rock.Material=Enum.Material.Slate
        rock.Color=i%4==0 and rgb(126,126,178) or rgb(52,51,76)
        chips[i]={node=rock,angle=rand()*pi*2,phase=rand(),side=rand()>.5 and 1 or -1,
            distance=14+rand()*41,speed=rand()*.15+.22}
    end
    return function(s,cam,focal)
        for i,chip in ipairs(chips) do
            local f=((s.time-7.5)*chip.speed+chip.phase)%1
            local a=chip.angle+f*6.8
            local mix=s.pull*min(1,f*9,(1-f)*7)
            local rock=chip.node
            if mix>.002 then
                local x=(chip.side*(.15+chip.distance)+sin(a)*13)*(1-f)+s.cx
                local y=-43*(1-f)+sin(a)*11*f+s.cy
                local depth=.32+.61*f
                rock.CFrame=cam*CF(x*depth,y*depth,-focal*depth)*angles(a,i*f*1.45,2*a)
            end
            rock.Transparency=1-mix
        end
    end
end

-- Ground arcs stay in world space, so the camera sees actual perspective.
local function fissures(parent,origin,rand)
    local base=part(parent,"Faults")
    base.CFrame=origin
    local spokes={}
    local function path(start,angle,n,stride,delay,split)
        local prev=new("Attachment",base,{Position=start})
        for j=1,n do
            angle=angle+(rand()-.5)*.95
            local p=prev.Position+V(sin(angle),0,-cos(angle))*stride*(.47+rand())
            local goal=new("Attachment",base,{Position=p})
            local function thread(w,color)
                return new("Beam",base,{Attachment0=prev,Attachment1=goal,Width0=w,Width1=w*.8,
                    Color=ColorSequence.new(color),Brightness=1.38,LightEmission=1,LightInfluence=0,
                    FaceCamera=true,Enabled=false,Segments=1})
            end
            local w=(split and .062 or .032)*(1-j/(n*1.34))
            spokes[#spokes+1]={thread(w,rgb(201,191,255)),thread(w*5,rgb(94,39,255)),delay+j*.071}
            if split and j==3 then path(p,angle+(rand()>.5 and .94 or -.94),5,stride*.6,delay+.21,false) end
            prev=goal
        end
    end
    for i=1,10 do
        path(V(0,.071,0),i*pi*.2,9,3.3,rand()*.84,true)
    end
    return function(s)
        local decay=1-ease(10.7,12.62,s.time)
        local first=ease(.25,.7,s.time)*(1-ease(1.02,1.8,s.time))
        for _,f in ipairs(spokes) do
            local t=s.time-f[3]
            local a=decay*ease(6.12,6.38,t)*(.8+.19*sin(t*4.8))+first*max(0,1-f[3])
            local enabled=a>.006
            if f[1].Enabled~=enabled then f[1].Enabled=enabled f[2].Enabled=enabled end
            if enabled then
                f[1].Transparency=opacity(a)
                f[2].Transparency=opacity(a*.21)
            end
        end
    end
end
local Theatre={}
function Theatre.new(parent,origin)
    local rand=Orbit.stream(73571)
    local bank=Orbit.seed()
    local plane=part(parent,"OrbitPlane")
    local core=part(parent,"Horizon")
    core.Shape=Enum.PartType.Cylinder
    local frame,warm=poolFor(plane)
    local sky=nightSky(parent,rand)
    local dust=Dust.new(parent,Orbit.stream(98981))
    local fracture=Glass.new(parent,rand)
    local rocks=strata(parent,rand)
    local floor=fissures(parent,origin,rand)
    -- A local matte covers the white tiles only at night. Fissures sit above it.
    local matte=part(parent,"LunarFloor")
    matte.Material=Enum.Material.SmoothPlastic
    matte.Size=V(765,.05,765)
    matte.CFrame=CF(0,-.006,0)
    matte.Color=rgb(52,54,76)
    local lightRig=part(parent,"Bounce")
    local light=new("PointLight",lightRig,{Color=rgb(147,122,255),Brightness=0,Range=31,Shadows=false})
    local nova=supernova(parent,Orbit.stream(93156))
    local function tick(s,cam,focal,quality,fit)
        local t=s.time
        sky(s,cam,focal)
        focal=focal/fit
        dust(s,cam,focal)
        local center=cam*CF(0,0,-focal)
        plane.CFrame=center
        if t<6.6 then warm(690) end
        local d=s.radius*2
        if d>.04 then
            core.Size=V(.18,d,d)
            core.CFrame=center*CF(s.cx,s.cy,0)*angles(0,pi/2,0)
            core.Transparency=0
        else core.Transparency=1 end
        frame(s,bank,quality)
        floor(s)
        matte.Transparency=1-ease(.04,.85,s.night)
        lightRig.CFrame=origin*CF(-3,4.2,-5-3*s.fold)
        light.Brightness=s.night*(.64+.09*sin(t*2.5)+s.glow*.18)
        rocks(s,cam,focal)
        nova(s,cam,focal)
        if t>12 then fracture(s,cam,focal*fit) end
    end
    return tick
end
return Theatre
