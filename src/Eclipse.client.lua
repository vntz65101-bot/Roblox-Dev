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

-- Creator Store audio. The two score cues are APM Music, effects are
-- Pro Sound Effects. Times are in scene seconds, including fade windows.
local cues={
    -- id, label, start, fade-in end, fade-out start, stop, gain, speed, offset
    {1845011742,"Black Hole",0,.64,11.2,14.56,.31,1,5},
    {9114270776,"Electric Whoosh",.68,.72,1.9,2.27,.22,.8,0},
    {9047413126,"Tension Builder",2.08,2.29,12.98,14.39,.32,.96,0},
    {9113081793,"Reverse Whoosh",8.04,9.62,13.87,14.72,.29,.97,0},
    {9120769331,"Sonic Boom",15.025,15.06,15.61,16.92,.46,1.03,0},
    {9119783907,"Space Explosion",15.12,15.24,15.87,18.68,.24,1,0},
    {9114890176,"Shattering Glass",16.14,16.17,17.34,18.91,.21,1.07,0},
}
local tracks={}
for i,cue in ipairs(cues) do
    tracks[i]=new("Sound",ui,{Name=cue[2],SoundId="rbxassetid://"..cue[1],
        Volume=0,PlaybackSpeed=cue[8],Looped=false})
end
-- Preload as soon as the button exists. Loading never holds the camera.
task.spawn(function()
    pcall(function() game:GetService("ContentProvider"):PreloadAsync(tracks) end)
end)
local function stopScore()
    for _,sound in ipairs(tracks) do
        sound.Volume=0
        sound:Stop()
    end
end
local function audio()
    local started={}
    return function(s)
        local t=s.time
        for i,cue in ipairs(cues) do
            local sound=tracks[i]
            local begin,finish=cue[3],cue[6]
            if t>=begin and t<finish then
                if not started[i] and sound.IsLoaded then
                    -- A late download joins at the matching sample, never
                    -- replaying the attack of an event that has already passed.
                    local pos=cue[9]+(t-begin)*cue[8]
                    if pos<sound.TimeLength then
                        sound.TimePosition=pos
                        sound:Play()
                        started[i]=true
                    end
                end
                if started[i] then
                    local gain=cue[7]*ease(begin,cue[4],t)*(1-ease(cue[5],finish,t))
                    if i==1 and started[3] then gain=gain*(1-.48*ease(2.08,3.1,t)) end
                    sound.Volume=gain
                end
            elseif started[i] then
                sound.Volume=0
                sound:Stop()
                started[i]=nil
            end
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
    stopScore()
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
    local sound=audio()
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
