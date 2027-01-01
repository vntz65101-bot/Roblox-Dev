-- ECLIPSE · VNTZ
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Store=game:GetService("ReplicatedStorage")
local Input=game:GetService("UserInputService")
local player=Players.LocalPlayer
local Orbit=require(Store:WaitForChild("Orbit"))
local Theatre=require(Store:WaitForChild("Theatre"))
local Aura=require(Store:WaitForChild("Aura"))
local ease=Orbit.ease
local cf,rot,V=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromRGB
local sin,cos,pi=math.sin,math.cos,math.pi
local min,max=math.min,math.max
local bind="VntzEclipse"
local function new(cls,parent,props)
    local instance=Instance.new(cls)
    for key,value in pairs(props) do instance[key]=value end
    instance.Parent=parent
    return instance
end
local ui=new("ScreenGui",player:WaitForChild("PlayerGui"),{Name="Eclipse",ResetOnSpawn=false,
    DisplayOrder=15,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets})
local curtain=new("Frame",ui,{Name="Fade",BackgroundColor3=rgb(11,9,24),BorderSizePixel=0,
    Size=UDim2.new(2,0,2,0),Position=UDim2.fromScale(-.5,-.5),BackgroundTransparency=1,Visible=false})
local function pill(name,anchor,pos,size,color)
    local b=new("TextButton",ui,{Name=name,Text="",AutoButtonColor=false,AnchorPoint=anchor,
        BackgroundColor3=color,Position=pos,Size=size,BorderSizePixel=0})
    new("UICorner",b,{CornerRadius=UDim.new(1,0)})
    return b
end
local button=pill("Charge",Vector2.new(.5,1),UDim2.new(.5,0,1,-18),UDim2.fromOffset(178,50),rgb(20,15,47))
local rim=new("UIStroke",button,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=2,Color=rgb(255,255,255)})
local glow=new("UIGradient",rim,{Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,rgb(78,225,255)),ColorSequenceKeypoint.new(.52,rgb(134,102,255)),
    ColorSequenceKeypoint.new(1,rgb(242,117,255))}),Rotation=18})
local disc=new("Frame",button,{Size=UDim2.fromOffset(29,29),Position=UDim2.new(0,11,.5,0),
    AnchorPoint=Vector2.new(0,.5),BorderSizePixel=0,BackgroundColor3=rgb(86,62,187)})
new("UICorner",disc,{CornerRadius=UDim.new(1,0)})
for i=1,4 do
    local v=i<3 and 19 or 11
    local ray=new("Frame",disc,{Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),
        BackgroundColor3=rgb(217,242,255),Size=UDim2.fromOffset(v,2),BorderSizePixel=0,
        Rotation=({0,90,45,135})[i]})
    new("UICorner",ray,{CornerRadius=UDim.new(1,0)})
end
local label=new("TextLabel",button,{Text="FARMAR AURA",Font=Enum.Font.GothamBold,TextSize=16,
    TextColor3=rgb(247,248,255),BackgroundTransparency=1,Position=UDim2.fromOffset(39,0),
    Size=UDim2.new(1,-48,1,0)})
local skip=pill("Skip",Vector2.new(1,0),UDim2.new(1,-16,0,11),UDim2.fromOffset(76,40),rgb(6,5,18))
skip.Text="Pular"
skip.Font=Enum.Font.GothamMedium
skip.TextColor3=rgb(240,242,255)
skip.BackgroundTransparency=.47
skip.TextSize=14
skip.Visible=false
local controls
task.spawn(function()
    local scripts=player:WaitForChild("PlayerScripts")
    local mod=scripts:FindFirstChild("PlayerModule")
    if mod then
        pcall(function() controls=require(mod):GetControls() end)
    end
end)

-- One clock for sound and light. Each voice is owned by the scene folder,
-- so skip, respawn and replay also dispose of the echoes.
local function audio(parent)
    local function voice(id,speed,low,mid,high)
        local sound=new("Sound",parent,{SoundId="rbxasset://sounds/"..id,PlaybackSpeed=speed,Volume=0})
        new("EqualizerSoundEffect",sound,{LowGain=low,MidGain=mid,HighGain=high})
        return sound
    end
    local function bed(rate,low,mid,high)
        local sound=voice("action_falling.ogg",rate,low,mid,high)
        sound.Looped=true
        sound:Play()
        return sound
    end
    local drone=bed(.52,5,-5,-24)
    local air=bed(1.12,-8,-3,-7)
    local wave=bed(.79,7,-4,-19)
    local tones={}
    for i=1,4 do
        local v=voice("electronicpingshort.wav",.33,0,-2,-10)
        new("ReverbSoundEffect",v,{DecayTime=2.6,Density=.85,Diffusion=.96,WetLevel=-12,DryLevel=-5})
        tones[i]=v
    end
    -- Semitone offsets relative to the first note. Sparse ascending harmonics
    -- for the charge, a lower answer at the fold, two high glass accents.
    local cues={{.42,0,.085},{1.26,7,.086},{2.18,12,.11},{3.8,15,.054},
        {5.18,19,.049},{6.61,7,.063},{7.74,0,.073},{9.55,-5,.059},
        {12.73,0,.051},{15.17,-12,.116},{16.09,24,.075},{16.28,19,.05},{17.32,12,.04}}
    local k=1
    return function(s)
        local t=s.time
        local function window(a,b,c,d)
            return ease(a,b,t)*(1-ease(c,d,t))
        end
        local charge=window(.03,1.26,1.35,2.51)
        local pull=window(6.04,12.73,13.21,13.95)
        local vacuum=window(13.32,14.32,14.4,14.87)
        local blast=window(15.05,15.19,15.31,16.93)
        local decay=ease(15.08,16.46,t)
        drone.PlaybackSpeed=.58-.22*pull+.11*charge-.12*decay
        drone.Volume=.17*charge+.1*window(1.3,2.37,11.97,13.91)+.22*pull
        air.PlaybackSpeed=.79+.43*s.fold+.41*vacuum-.52*decay
        air.Volume=.065*charge+.073*window(2.1,5.4,6.6,8.24)+.084*pull+.18*vacuum+
            .104*blast+.048*window(16.89,17.27,17.42,18.32)
        wave.PlaybackSpeed=1.07-.78*ease(15.06,15.74,t)
        wave.Volume=.34*blast+.067*window(7.1,7.61,7.66,8.56)
        while cues[k] and t>=cues[k][1] do
            local cue=cues[k]
            local note=tones[(k-1)%4+1]
            if t-cue[1]<.13 and note.IsLoaded then
                note.PlaybackSpeed=.34*2^(cue[2]/12)
                note.Volume=cue[3]
                note:Play()
            end
            k=k+1
        end
    end
end

local active
local fields={"Brightness","Ambient","OutdoorAmbient","ClockTime","EnvironmentDiffuseScale","EnvironmentSpecularScale"}
local function finish()
    local run=active
    if not run then return end
    active=nil
    Run:UnbindFromRenderStep(bind)
    button.Visible=true
    skip.Visible=false
    curtain.Visible=false
    if run.controls then pcall(function() run.controls:Enable() end) end
    for k,v in pairs(run.light) do Lighting[k]=v end
    if run.folder then run.folder:Destroy() end
    if run.bloom then run.bloom:Destroy() end
    if run.grade then run.grade:Destroy() end
    if workspace.CurrentCamera==run.cam then
        local cam=run.cam
        cam.FieldOfView=run.fov
        cam.CFrame=run.pose
        cam.Focus=run.focus
        if run.subject and run.subject.Parent then cam.CameraSubject=run.subject end
        cam.CameraType=run.mode
    end
end

local function start(run)
    local cam=run.cam
    local folder=new("Folder",workspace,{Name="EclipseLocal"})
    run.folder=folder
    local height,perform=Aura.new(folder,run.character)
    -- Stage on the same grid but clear of the player's actual body.
    local side=run.root.Position.X>0 and -1 or 1
    local origin=cf(side*52,0,0)*rot(0,side==1 and pi or 0,0)
    local draw=Theatre.new(folder,origin)
    local sound=audio(folder)
    local bloom=new("BloomEffect",cam,{Intensity=.18,Size=35,Threshold=1.07})
    run.bloom=bloom
    local grade=new("ColorCorrectionEffect",cam,{TintColor=rgb(255,255,255)})
    run.grade=grade
    if controls then
        run.controls=controls
        pcall(function() controls:Disable() end)
    end
    cam.CameraType=Enum.CameraType.Scriptable
    local lit=run.light
    local time,slow,quality=0,0,1
    local function render(delta)
        if not run.root.Parent or run.hum.Health<=0 or workspace.CurrentCamera~=cam then
            finish()
            return
        end
        time=time+math.min(delta,.1)
        if time>=Orbit.duration then finish() return end
        if time>1.9 and time<15 then
            slow=math.clamp(slow+(delta>.044 and 1 or -.45),0,35)
            if slow>27 then quality=.73 end
        end
        local s=Orbit.at(time)
        local night=s.night
        local out=ease(16.95,17.88,time)
        local turn=ease(.47,2.51,time)
        local charge=ease(.12,1.14,time)*(1-ease(16.98,17.97,time))
        local up=s.lift*(1-out)
        local wide=math.clamp(cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y),.44,2.55)
        local offset=min(1,wide/1.88)
        local zoom=math.clamp(height/3,.81,1.32)
        local crouch=ease(.12,.79,time)*(1-ease(.86,1.32,time))
        local cast=ease(.88,1.36,time)*(1-ease(1.47,2.89,time))
        local recoil=ease(14.94,15.44,time)*(1-ease(15.52,16.87,time))
        local dist=(10.9+turn*13.35-.72*cast-s.pull*.94+s.tunnel*3.1+recoil*2.18)*zoom
        local pitch=.063+turn*(.223+.038*s.fold)+.086*up
        local yaw=(1-turn)*2.86+.062*sin(time*.78)
        local x=-offset*(turn*5.76+.23*sin(time*.73))*(1-up*.64)*zoom
        -- Translate the stage and camera together. Interpolating an unlifted
        -- body against a rising camera used to put the player below the frame.
        local rise=up*36*zoom
        local y=(2.82+.22*sin(time*.91)-.36*cast)*zoom+rise
        local kick=s.shake
        local shot=origin*rot(0,yaw,0)*cf(x+kick*sin(time*31),y+kick*sin(time*23),dist)*
            rot(pitch,0,.004*sin(time*1.27)+.013*kick*sin(time*17))
        local back=ease(18.46,18.64,time)
        curtain.Visible=time>18.04
        if curtain.Visible then
            curtain.BackgroundTransparency=1-ease(18.04,18.44,time)+ease(18.66,19.12,time)
        end
        local fov=54+turn*3+cast*2.65+s.tunnel*5-s.pull*3+recoil*6
        cam.FieldOfView=fov+(run.fov-fov)*back
        cam.CFrame=shot:Lerp(run.pose,back)
        cam.Focus=cam.CFrame*cf(0,0,-dist)
        local focal=50/math.tan(math.rad(fov)*.5)
        local hover=(.16*charge+.68*cast+.1*sin(3.01*time)*charge-.13*crouch)*zoom
        local rest=origin*cf(0,height+hover+rise,0)*rot(-.054*charge,.09*sin(time),0)
        local approach=ease(11.71,14.81,time)*(1-ease(15.28,17.33,time))
        local reach=(.4+6.6*approach-3*recoil)*zoom
        local ax=(3.88-1.92*approach+.42*sin(time*2))*offset*zoom
        local ay=(-4.72+2.78*approach+.46*sin(time*2)-recoil)*zoom
        local floating=shot*cf(ax,ay,-dist-reach)*
            rot(-pitch-.12+.23*recoil,.29*sin(time*.97),.19*sin(time*1.82)-.28*approach)
        perform(s,rest:Lerp(floating,up),charge,up)
        Lighting.Brightness=lit.Brightness*(1-night)
        Lighting.Ambient=lit.Ambient:Lerp(rgb(25,24,55),night)
        Lighting.OutdoorAmbient=lit.OutdoorAmbient:Lerp(rgb(33,33,61),night)
        Lighting.EnvironmentDiffuseScale=lit.EnvironmentDiffuseScale*(1-night)
        Lighting.EnvironmentSpecularScale=lit.EnvironmentSpecularScale*(1-night)
        Lighting.ClockTime=lit.ClockTime*(1-night)
        grade.TintColor=rgb(255,255,255):Lerp(rgb(215,222,255),night)
        grade.Contrast=.039*night
        grade.Saturation=.11*night
        grade.Brightness=.017*s.glow+.012*s.blast
        bloom.Intensity=.12+.27*night+.064*s.glow-.15*s.blast
        bloom.Threshold=1.12-.19*night+.09*s.blast
        draw(s,shot,focal,quality,max(.64,min(1,wide/1.33)))
        sound(s)
    end
    Run:BindToRenderStep(bind,Enum.RenderPriority.Camera.Value+1,function(dt)
        if active~=run then return end
        local ok,err=pcall(render,dt)
        if not ok then
            warn("Eclipse",err)
            finish()
        end
    end)
end
local function activate()
    if active then return end
    local character=player.Character
    local root=character and character:FindFirstChild("HumanoidRootPart")
    local hum=character and character:FindFirstChildOfClass("Humanoid")
    local cam=workspace.CurrentCamera
    if not root or not hum or hum.Health<=0 or not cam then return end
    local run={character=character,root=root,hum=hum,cam=cam,mode=cam.CameraType,
        pose=cam.CFrame,focus=cam.Focus,subject=cam.CameraSubject,fov=cam.FieldOfView,light={}}
    for _,field in ipairs(fields) do run.light[field]=Lighting[field] end
    active=run
    button.Visible=false
    skip.Visible=true
    local ok,err=pcall(start,run)
    if not ok then
        warn("Eclipse",err)
        finish()
    end
end
button.Activated:Connect(activate)
skip.Activated:Connect(finish)
player.CharacterRemoving:Connect(finish)
script.Destroying:Connect(finish)
Input.InputBegan:Connect(function(input,handled)
    if handled or Input:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.Q or input.KeyCode==Enum.KeyCode.ButtonY then
        if active then finish() else activate() end
    end
end)
Run.Heartbeat:Connect(function(dt)
    if not active then
        glow.Rotation=(glow.Rotation+dt*31)%360
        disc.Rotation=(disc.Rotation+dt*19)%360
    end
end)
