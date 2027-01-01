-- Rendering lives on the local client. A 100-stud vertical plane at the
-- camera's focal distance lets us use the same layout at any aspect ratio.
local Orbit = require(script.Parent:WaitForChild("Orbit"))
local Glass = require(script.Parent:WaitForChild("Glass"))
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
    mistBlue={rgb(35,87,255),1.24,SMOKE,5,.77,true},
    mistViolet={rgb(162,61,255),1.35,SMOKE,6,.75,true},
    cluster={rgb(225,218,255),1.93,SPARK,3.1,.88,true},
    flare={rgb(198,185,255),1.82,"",0,.99,true},
    star={rgb(187,145,255),2.3,SMOKE,0,.94,true}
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
            beam.TextureMode=mat[4]>0 and Enum.TextureMode.Wrap or Enum.TextureMode.Stretch
            beam.TextureLength=max(mat[4],1)
            beam.TextureSpeed=mat[4]>0 and .56 or 0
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
    local tones={rgb(35,13,107),rgb(16,37,150),rgb(28,100,241),rgb(89,43,206),rgb(46,164,255)}
    for i=1,138 do
        local a=(rand()-.5)*2450
        local y=674-.38*a+155*sin(a*.006+1.1)+(rand()+rand()-1)*284
        local d=i<=52 and 330+rand()*425 or 65+rand()*246
        local color=tones[i<=52 and i%2+1 or i%5+1]
        if i%7==0 then color=rgb(0,2,16) end
        cloud(1550+a,y,d,color,.21+.51*rand())
    end
    for i=1,570 do
        local w=1+rand()^5*2.45
        local x,y=rand()*3100,rand()*1400
        if w>3 then cloud(x,y,28,rgb(109,83,255),.28) end
        new("Frame",sky,{BorderSizePixel=0,Position=UDim2.fromOffset(x,y),
            Size=UDim2.fromOffset(w,w),BackgroundColor3=i%3==0 and rgb(114,165,255) or rgb(238,223,255),
            BackgroundTransparency=.10+rand()*.69})
    end
    return function(s,cam,focal)
        local on=s.night>.015
        if gui.Enabled~=on then gui.Enabled=on end
        if on then
            screen.CFrame=cam*CF(4*sin(s.time*.6),4*cos(s.time*.4),-focal*1.8)*angles(0,0,.029*s.time)
            sky.BackgroundTransparency=1-min(1,s.night*1.37)
            gui.Brightness=s.night*(1-.62*s.tunnel+1.17*s.blast+.13*s.glow)
        end
    end
end

local function sparks(parent,texture,color,lo,hi,speed,life,count)
    local nk=NumberSequenceKeypoint.new
    local node=new("ParticleEmitter",parent,{
        Texture=texture,Color=ColorSequence.new(color),LightInfluence=0,LightEmission=1,Brightness=1.7,
        Enabled=false,Rate=0,Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-80,80),
        Lifetime=NumberRange.new(life*.68,life),Size=NumberSequence.new(lo,hi),
        Speed=NumberRange.new(speed*.39,speed),SpreadAngle=Vector2.new(180,180),
        Transparency=NumberSequence.new({nk(0,.44),nk(.27,.20),nk(1,1)})})
    return function() node:Emit(count) end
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
                    Color=ColorSequence.new(color),Brightness=2.14,LightEmission=1,LightInfluence=0,
                    FaceCamera=true,Enabled=false,Segments=1})
            end
            local w=(split and .062 or .032)*(1-j/(n*1.34))
            spokes[#spokes+1]={thread(w,rgb(201,191,255)),thread(w*5,rgb(94,39,255)),delay+j*.071}
            if split and j==3 then path(p,angle+(rand()>.5 and .94 or -.94),5,stride*.6,delay+.21,false) end
            prev=goal
        end
    end
    for i=1,10 do
        path(V(0,.036,0),i*pi*.2,9,3.3,rand()*.84,true)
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
    local fracture=Glass.new(parent,rand)
    local rocks=strata(parent,rand)
    local floor=fissures(parent,origin,rand)
    local lightRig=part(parent,"Bounce")
    local light=new("PointLight",lightRig,{Color=rgb(147,122,255),Brightness=0,Range=31,Shadows=false})
    local epicentre=part(parent,"Supernova")
    local shock={
        sparks(epicentre,SMOKE,rgb(83,45,255),15,40,57,1.24,87),
        sparks(epicentre,SMOKE,rgb(255,62,213),12,32,35,1.16,50),
        sparks(epicentre,SPARK,rgb(145,194,255),4,.8,80,1.5,135),
    }
    local fired=false
    local function tick(s,cam,focal,quality,fit)
        local t=s.time
        sky(s,cam,focal)
        focal=focal/fit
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
        lightRig.CFrame=origin*CF(0,5,-7-3*s.fold)
        light.Brightness=s.night*(1.29+.33*sin(t*2.5)+s.glow*1.19)
        rocks(s,cam,focal)
        if not fired and t>=15.07 then
            fired=true
            epicentre.CFrame=center*CF(s.cx,s.cy,7)
            for _,burst in ipairs(shock) do burst() end
        end
        if t>12 then fracture(s,cam,focal*fit) end
    end
    return tick
end
return Theatre
