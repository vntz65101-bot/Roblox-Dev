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
        LightInfluence=0,LightEmission=.81,Brightness=.91,Rate=count,
        Lifetime=NumberRange.new(.4,.85),Speed=NumberRange.new(speed*.3,speed),
        SpreadAngle=Vector2.new(17,17),Size=NumberSequence.new(lo,hi),
        Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-81,81),
        Transparency=NumberSequence.new({nk(0,1),nk(.24,.66),nk(.64,.79),nk(1,1)})})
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
    -- Keys in seconds. Work in torso space before the joint's bind rotation,
    -- so the broad gestures survive on R6 while R15 adds elbows and knees.
    -- time, right pitch/roll, left pitch/roll, right/left leg, back tilt, turn
    local keys={
        {0,      0,   0,   0,  0,   0,   0,  0,   0},
        {.38,   36, -11,  45, -7,  13,  -9,-12, -10},
        {.92,  100, -19,  78,-21,  15,  -8,-16, -17},
        {1.34, 144,  16, -15, 55,  23, -11,  9,  12},
        {1.89, 134,  20, -11, 41,  18, -10,  7,  10},
        {2.85,  83,  25,  10, 26,  12,  -7,  2,   5},
        {4.75,  15,  11,   0, 15,   8,  -7,  0,  -7},
        {6.56,   4,  19,  55, 23,  13, -11, -6, -13},
        {7.62,  21,  42, 118, 19,  13, -12,  7,  -9},
        {8.82,  45,  23,  68, 38,  18, -14,  2,  -4},
        {10.23, 79,  31,  19, 48,  34, -17, -8,   9},
        {11.51,122,  23, -22, 65,  52, -27, 11,  19},
        {12.92, 52,  60,  35, 74, -15,  39, 17, -16},
        {13.91,-16,  73, 117, 31,  41, -28,  9, -28},
        {14.75, 94,  13,  81, 15,  74,  28,-22, -14},
        {15.36,-30,  81, -14, 69, -19,  16, 13,  15},
        {16.37, 27,  37,  48, 44,  38, -15,  8,   5},
        {17.33,  3,  42, -16, 38,  13,  -6,  1,  -5},
        {17.79, 38,  16,  29, 21,  17,   9,-15,  -3},
        {18.22,  0,   0,   0,  0,   0,   0,  0,   0},
    }
    local function animate(base,t,charge,up,reach)
        local idx=2
        while idx<#keys and t>keys[idx][1] do idx=idx+1 end
        local a,b=keys[idx-1],keys[idx]
        local u=math.clamp((t-a[1])/(b[1]-a[1]),0,1)
        u=u*u*(3-2*u)
        local function value(i) return math.rad(a[i]+(b[i]-a[i])*u) end
        local sway=sin(t*3.06)*charge
        local bend,twist=value(8),value(9)
        local blend=pose.Waist and .42 or 1
        root.CFrame=base*rot(bend*blend,twist*blend,.033*sway)
        set("Neck",rot(.32*charge-.47*bend+.07*sway,-twist*.44,-.04*sway))
        set("Waist",rot(bend*(1-blend),twist*(1-blend),.055*sway))
        local function side(limb,sign,pitch,roll,hip)
            local cycle=sign*sin(t*3.63+sign)*(.04*charge+.085*up)
            local brace=math.max(0,math.sin(pitch))
            local elbow=.13*charge+.42*brace+.23*reach
            set(limb.."Shoulder",rot(pitch+cycle-(pose[limb.."Elbow"] and elbow*.37 or 0),
                sign*(.16*brace+.05*up),sign*roll+cycle*.66))
            set(limb.."Elbow",rot(elbow+cycle,0,0))
            set(limb.."Wrist",rot(-.13*brace,cycle,sign*.12*up))
            set(limb.."Hip",rot(hip+cycle,sign*.08*charge,sign*(.061*charge+.15*up)))
            set(limb.."Knee",rot(-.12*charge-.75*math.max(0,hip)-.34*up+cycle,0,0))
            set(limb.."Ankle",rot(.17*charge-.34*up,0,0))
        end
        side("Right",1,value(2),value(3),value(6))
        side("Left",-1,value(4),value(5),value(7))
    end
    return model,h,animate
end
local function stream(model,name,fallback)
    local hand=model:FindFirstChild(name) or model:FindFirstChild(fallback)
    if not hand then return nil end
    local y=-hand.Size.Y*.42
    local a=make("Attachment",hand,{Position=V(-.11,y,0)})
    local b=make("Attachment",hand,{Position=V(.11,y,0)})
    local trail=make("Trail",hand,{Attachment0=a,Attachment1=b,Enabled=false,
        Lifetime=.23,LightEmission=.86,LightInfluence=0,FaceCamera=true,MinLength=.03,
        Color=ColorSequence.new(rgb(135,87,255),rgb(129,215,255)),
        Transparency=NumberSequence.new(.25,1),WidthScale=NumberSequence.new(1,0)})
    local glints=emit(a,rgb(133,188,255),0,"rbxasset://textures/particles/sparkles_main.dds",3,.52,.09)
    return function(on)
        trail.Enabled=on
        glints.Rate=on and 16 or 0
    end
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
    local small=make("Attachment",body,{Position=V(0,-height*.43,0)})
    local light=make("PointLight",body,{Range=6.5,Brightness=0,Color=rgb(121,97,255),Shadows=false})
    local rim=make("Highlight",model,{Adornee=model,DepthMode=Enum.HighlightDepthMode.Occluded,
        FillTransparency=1,OutlineColor=rgb(184,210,255),OutlineTransparency=1})
    local mist=emit(small,rgb(97,38,255),42,"rbxasset://textures/particles/smoke_main.dds",8,1.73,.68)
    local specks=emit(small,rgb(156,213,255),64,"rbxasset://textures/particles/sparkles_main.dds",10,.83,.08)
    local right=stream(model,"RightHand","Right Arm")
    local left=stream(model,"LeftHand","Left Arm")
    local tracks={}
    for i=1,19 do
        tracks[i]=ribbon(body,i%2==0 and rgb(69,131,255) or rgb(173,74,255),
            i%4==0 and .23 or .083,i%4==0 and 1.1 or 2.1)
    end
    return height,function(s,pose,power,up)
        local t=s.time
        animate(pose,t,power,up,s.pull)
        body.CFrame=pose
        if right then right((t>.38 and t<2.27) or (t>10.12 and t<15.96)) end
        if left then left((t>6.75 and t<8.72) or (t>11.22 and t<15.96)) end
        light.Brightness=power*(.43+.073*sin(t*6))+.014*s.glow
        rim.OutlineTransparency=1-.43*power
        rim.FillColor=rgb(103,62,223)
        rim.FillTransparency=1-.067*power
        local energy=power*(1-.89*s.birth)*(1-up)
        mist.Rate=23*energy
        specks.Rate=32*energy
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
