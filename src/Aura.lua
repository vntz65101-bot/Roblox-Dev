-- The real character stays in the place. The double is local and disposable.
local Aura={}
local V,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local rgb=Color3.fromRGB
local function make(class,parent,props)
    local node=Instance.new(class)
    for key,value in pairs(props) do node[key]=value end
    node.Parent=parent
    return node
end
local function anchor(parent)
    return make("Part",parent,{Name="Charge",Anchored=true,Transparency=1,
        CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Size=V(.1,.1,.1)})
end
local function emit(parent,color,count,texture,speed,lo,hi)
    local nk=NumberSequenceKeypoint.new
    return make("ParticleEmitter",parent,{Color=ColorSequence.new(color),Texture=texture,
        LightInfluence=0,LightEmission=1,Brightness=1.9,Rate=count,
        Lifetime=NumberRange.new(.4,.85),Speed=NumberRange.new(speed*.3,speed),
        SpreadAngle=Vector2.new(17,17),Size=NumberSequence.new(lo,hi),
        Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-81,81),
        Transparency=NumberSequence.new({nk(0,1),nk(.24,.35),nk(.64,.51),nk(1,1)})})
end
local function double(parent,source)
    local old=source.Archivable
    source.Archivable=true
    local ok,model=pcall(function() return source:Clone() end)
    source.Archivable=old
    if not ok or not model then error("Avatar indisponível") end
    local root=model:FindFirstChild("HumanoidRootPart")
    local hum=model:FindFirstChildOfClass("Humanoid")
    if not root or not hum then model:Destroy() error("Avatar incompleto") end
    local pose={}
    model.Name="VNTZ"
    hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    hum.AutoRotate=false
    hum.EvaluateStateMachine=false
    for _,object in ipairs(model:GetDescendants()) do
        if object:IsA("LuaSourceContainer") or object:IsA("Sound") or object:IsA("Animator")
            or object:IsA("Tool") or object:IsA("BillboardGui") or object:IsA("ForceField") then
            object:Destroy()
        elseif object:IsA("BasePart") then
            object.Anchored=object==root
            object.CanCollide=false
            object.CanTouch=false
            object.CanQuery=false
            object.LocalTransparencyModifier=0
        elseif object:IsA("Motor6D") then
            object.Transform=CFrame.identity
            local key=object.Name:gsub(" ","")
            pose[key]={object,object.C0.Position,object.C0.Rotation}
        end
    end
    root.Anchored=true
    model.Parent=parent
    local function set(key,angle)
        local joint=pose[key]
        if joint then joint[1].C0=cf(joint[2])*angle*joint[3] end
    end
    local h=hum.HipHeight+root.Size.Y*.5
    if hum.RigType==Enum.HumanoidRigType.R6 then
        local leg=model:FindFirstChild("Left Leg")
        h=h+(leg and leg.Size.Y or 2)
    end
    local function animate(base,t,charge,up,reach)
        root.CFrame=base
        set("Neck",rot(.34*charge+.16*up,.07*sin(t)*charge,0))
        set("Waist",rot(-.12*charge+.18*reach,.06*sin(t*2),0))
        for _,side in ipairs({-1,1}) do
            local limb=side==1 and "Right" or "Left"
            local flare=(.46+.057*sin(t*3))*charge+.64*up
            set(limb.."Shoulder",rot(.22*charge+.33*reach,side*.15*charge,side*flare))
            set(limb.."Elbow",rot(.26*charge+.17*up,0,0))
            set(limb.."Hip",rot(side*.15*charge+(side==1 and .49 or -.18)*up,0,side*.09*up))
            set(limb.."Knee",rot(-(side==1 and .63 or .25)*up,0,0))
        end
    end
    return model,h,animate
end
local function ribbon(body,tint,width,bright)
    local a=make("Attachment",body,{})
    local b=make("Attachment",body,{})
    local key=NumberSequenceKeypoint.new
    local beam=make("Beam",body,{FaceCamera=true,Attachment0=a,Attachment1=b,Enabled=false,
        Segments=19,Color=ColorSequence.new(tint,rgb(240,227,255)),Width0=width,Width1=.013,
        Brightness=bright,LightInfluence=0,LightEmission=1,
        Transparency=NumberSequence.new({key(0,1),key(.19,.11),key(.72,.23),key(1,1)})})
    return function(a0,span,r,y,h,energy)
        beam.Enabled=energy>.01
        if energy<=.01 then return end
        local function point(angle,offset)
            local p=V(r*cos(angle),y+offset,r*sin(angle))
            local tangent=V(-r*sin(angle),h/span,r*cos(angle))
            return CFrame.fromMatrix(p,tangent.Unit,V(cos(angle),0,sin(angle)))
        end
        a.CFrame=point(a0,0)
        b.CFrame=point(a0+span,h)
        local length=r*4/3*math.tan(span*.25)
        beam.CurveSize0=length
        beam.CurveSize1=length
        beam.Width0=width*energy
    end
end
function Aura.new(parent,source)
    local model,height,animate=double(parent,source)
    local body=anchor(parent)
    local small=make("Attachment",body,{Position=V(0,-height*.85,0)})
    local light=make("PointLight",body,{Range=14,Brightness=0,Color=rgb(121,97,255),Shadows=false})
    local rim=make("Highlight",model,{Adornee=model,DepthMode=Enum.HighlightDepthMode.Occluded,
        FillTransparency=1,OutlineColor=rgb(184,210,255),OutlineTransparency=1})
    local mist=emit(small,rgb(97,38,255),42,"rbxasset://textures/particles/smoke_main.dds",11,2.5,1.2)
    local specks=emit(small,rgb(156,213,255),64,"rbxasset://textures/particles/sparkles_main.dds",14,1.3,.13)
    local tracks={}
    for i=1,19 do
        tracks[i]=ribbon(body,i%2==0 and rgb(69,131,255) or rgb(173,74,255),
            i%4==0 and .23 or .083,i%4==0 and 1.1 or 2.1)
    end
    return height,function(s,pose,power,up)
        local t=s.time
        animate(pose,t,power,up,s.pull)
        body.CFrame=pose
        light.Brightness=power*(1+.26*sin(t*6))+.07*s.glow
        rim.OutlineTransparency=1-.75*power
        rim.FillColor=rgb(103,62,223)
        rim.FillTransparency=1-.16*power
        local energy=power*(1-.72*s.birth+.52*up)
        mist.Rate=31*energy
        specks.Rate=74*energy
        for i,track in ipairs(tracks) do
            local f=(t*(.67+i*.008)+i*.382)%1
            if i<=14 then
                track(i*2.399+t*(2.1+i*.16),1.85,1.42+f*.59+sin(t*3+i)*.17,
                    -height+f*4.75,1.36,energy*sin(f*pi))
            else
                track(i*1.2566-t*2.6,1.67,2.7+.2*sin(t*3),-height+.1,.06,energy)
            end
        end
    end
end
return Aura
