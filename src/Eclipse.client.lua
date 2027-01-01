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

-- A layered wind bed and two short accents. No downloaded music or sound packs.
local function audio(parent)
    local function effect(id,speed)
        return new("Sound",parent,{SoundId="rbxasset://sounds/"..id,PlaybackSpeed=speed,Volume=0})
    end
    local wind=effect("action_falling.ogg",.46)
    wind.Looped=true
    local impact=effect("action_jump_land.mp3",.37)
    local surge=effect("impact_water.mp3",.41)
    new("ReverbSoundEffect",impact,{DecayTime=3,WetLevel=-3})
    new("ReverbSoundEffect",surge,{DecayTime=4,WetLevel=-2})
    wind:Play()
    local hits={.22,2.17,7.54,13.87,15.03,16.17,17.22}
    local id=1
    return function(s)
        wind.Volume=math.clamp(.11*s.birth+.22*s.pull+.26*s.blast,0,.59)*s.night
        wind.PlaybackSpeed=.45+s.fold*.28+s.pull*.32+s.tunnel*.86
        if hits[id] and s.time>=hits[id] then
            impact.Volume=(id==5 and .66 or .36)
            impact.PlaybackSpeed=id==6 and 1.45 or .36
            impact:Play()
            if id==5 or id==3 then surge.Volume=.29 surge:Play() end
            id=id+1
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
        local out=ease(17.03,18.32,time)
        local turn=ease(.38,2.56,time)
        local charge=ease(.08,.96,time)*(1-ease(16.96,17.79,time))
        local up=s.lift*(1-out)
        local wide=math.clamp(cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y),.44,2.55)
        local offset=min(1,wide/1.54)
        local zoom=math.clamp(height/3,.85,1.3)
        local dist=(9.6+turn*11.25-s.pull*2.25+s.tunnel*4.1-s.blast*1.7)*zoom
        local pitch=.049+turn*(.205+.041*s.fold)+.105*up
        local yaw=(1-turn)*2.78+.067*sin(time*.7)
        local x=-offset*(turn*3.16+.32*sin(time*.73))*(1-up*.64)
        local y=(2.66+.41*sin(time*.91)+up*36)*zoom
        local kick=s.shake
        local shot=origin*rot(0,yaw,0)*cf(x+kick*sin(time*31),y+kick*sin(time*23),dist)*
            rot(pitch,0,.005*sin(time*1.27)+.019*kick*sin(time*17))
        local back=ease(18.46,18.64,time)
        curtain.Visible=time>18.04
        if curtain.Visible then
            curtain.BackgroundTransparency=1-ease(18.04,18.44,time)+ease(18.66,19.12,time)
        end
        local fov=54+turn*3+s.tunnel*6-s.pull*4+s.blast*8
        cam.FieldOfView=fov+(run.fov-fov)*back
        cam.CFrame=shot:Lerp(run.pose,back)
        cam.Focus=cam.CFrame*cf(0,0,-dist)
        local focal=50/math.tan(math.rad(fov)*.5)
        local hover=charge*(.64+.14*sin(3.01*time))
        local rest=origin*cf(0,height+hover,0)*rot(-.065*charge,.12*sin(time),0)
        local reach=1+3*s.collapse+3*s.blast
        local floating=shot*cf((1.42+.72*sin(time))*offset,-3.98+.53*sin(time*2),-dist-reach)*
            rot(-pitch-.15,.34*sin(time),.13*sin(time*1.72))
        perform(s,rest:Lerp(floating,up),charge,up)
        Lighting.Brightness=lit.Brightness*(1-night)
        Lighting.Ambient=lit.Ambient:Lerp(rgb(10,9,27),night)
        Lighting.OutdoorAmbient=lit.OutdoorAmbient:Lerp(rgb(12,11,28),night)
        Lighting.EnvironmentDiffuseScale=lit.EnvironmentDiffuseScale*(1-night)
        Lighting.EnvironmentSpecularScale=lit.EnvironmentSpecularScale*(1-night)
        Lighting.ClockTime=lit.ClockTime*(1-night)
        grade.TintColor=rgb(255,255,255):Lerp(rgb(215,222,255),night)
        grade.Contrast=.064*night
        grade.Saturation=.11*night
        grade.Brightness=.052*s.glow+.041*s.blast
        bloom.Intensity=.18+.43*night+.16*s.glow
        bloom.Threshold=1.13-.36*night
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
