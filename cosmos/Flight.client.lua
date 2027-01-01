local Players=game:GetService("Players")
local Store=game:GetService("ReplicatedStorage")
local Light=game:GetService("Lighting")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local player=Players.LocalPlayer
local pg=player:WaitForChild("PlayerGui")
local function stage(msg,hint)
    pg:SetAttribute("LimiarHint",hint or "")
    pg:SetAttribute("LimiarStage",msg or "")
end
stage("Preparando a nave","RECEBENDO O ATLAS")
local function get(n) return require(Store:WaitForChild(n)) end
local A,M=get("Atlas"),get("Art")
local Sim=get("OrbitSim")
local SimNav=get("Navigator")
local Land,Cosmos=get("Land"),get("Cosmos")
local HUD,music=get("HUD"),get("Music")
local net=Store:WaitForChild("Channel")
local function send(...) net:FireServer(...) end
local V,C,c=Vector3.new,CFrame.new,M.c
local ui=HUD.new(pg,send,music)
local s,packet,folder,land,space,controls,avatar
local collected={}
local nextUpdate=0
local insideShip=false
local lastTime=0
local bloom=M.new("BloomEffect",Light,{Name="Corona",Intensity=.32,Threshold=1.05,Size=34})
local rays=M.new("SunRaysEffect",Light,{Intensity=.046,Spread=.72})
local grade=M.new("ColorCorrectionEffect",Light,{Contrast=.09,Saturation=.04})
local flash=M.new("ColorCorrectionEffect",Light,{Name="Impulso"})
local air=M.new("Atmosphere",nil,{Density=.305,Haze=1.77,Glare=.24,Offset=.19})
local clouds=M.new("Clouds",nil,{Density=.46,Cover=.29})
local function pulse(color,v,t)
    flash.TintColor=c(color) flash.Brightness=v
    Tween:Create(flash,TweenInfo.new(t or .43),{TintColor=c(0xffffff),Brightness=0}):Play()
end
local function lighting(b,ground)
    local bio=A.biomes[b.kind]
    local sky=ground and Sim.air(b,1)>0
    local earth=ground and b.kind=="earth"
    air.Parent=sky and Light or nil
    clouds.Parent=sky and workspace.Terrain or nil
    rays.Enabled=sky
    if sky then
        air.Color=c(bio[2]):Lerp(c(0xffffff),.46) air.Decay=c(bio[3])
        clouds.Color=c(bio[3]):Lerp(c(0xffffff),.61)
        air.Haze=earth and 1.48 or 2
    end
    Light.ClockTime=earth and 16.67 or sky and 15.54+(b.seed%12)*.14 or ground and 15.9 or 16.2
    Light.Brightness=ground and 2.15 or 2.5
    Light.Ambient=c(ground and 0x666078 or 0x282838)
    Light.OutdoorAmbient=c(ground and 0x919eb9 or 0x303045)
    Light.FogStart=ground and 490 or 1500
    Light.FogEnd=ground and 2020 or 4000
    Light.FogColor=c(sky and bio[2] or 0x030510)
    if ground and not sky then
        Light.Ambient=c(0x2a2e44) Light.OutdoorAmbient=c(0x414860)
        Light.FogStart=1250 Light.FogEnd=2900
        Light.Brightness=3.35
    end
    Light.ExposureCompensation=ground and .11 or -.08
    grade.TintColor=c(ground and 0xfff5ef or 0xf2f7ff)
    grade.Brightness=0
    grade.Contrast=ground and .07 or .1
    bloom.Intensity=ground and .34 or .44
    if ground then
        workspace.Terrain.WaterColor=c(earth and 0x226880 or 0x23669f)
        workspace.Terrain.WaterTransparency=.38
        workspace.Terrain.WaterWaveSize=.28
        workspace.Terrain.WaterReflectance=.49
    end
end
local curtain=M.new("ScreenGui",pg,{Name="Travessia",ResetOnSpawn=false,DisplayOrder=5,ScreenInsets=Enum.ScreenInsets.None})
local vapor=M.new("Frame",curtain,{BorderSizePixel=0,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BackgroundColor3=c(0xc1d2db)})
local phase
local function atmosphere(b,low,high,veil,f)
    local key=b.id..(low and "pad" or "free")
    if key~=phase then
        lighting(b,low)
        phase=key
    end
    if low then
        air.Density=.29+.18*math.min(1,high*.65)
        Light.FogEnd=1900-1470*veil
        clouds.Cover=.38
    else
        Light.ExposureCompensation=-.21
        Light.Brightness=1.64
        Light.Ambient=c(0x344760)
        local climb=math.clamp((high-2)/101,0,1)
        local scattering=b.land and Sim.air(b,1)>0 and (1-climb)^2 or 0
        local hue=b.land and A.biomes[b.kind][2] or 0x000000
        Light.FogStart=1610-1540*scattering
        Light.FogEnd=4100-2800*scattering
        Light.FogColor=c(0x040614):Lerp(c(hue),scattering)
        Light.ExposureCompensation=-.12+.37*scattering
        Light.Brightness=2.04+.63*scattering
    end
    vapor.BackgroundColor3=c(f.wreck and 0x010306 or b.land and Sim.air(b,1)==0 and 0x645e60 or b.kind=="dust" and 0xe0ac84 or 0xbad0e3)
    vapor.BackgroundTransparency=1-(f.wreck and .91 or veil)
end
local function root()
    local ch=player.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end
local function mode()
    if not s then return end
    local ground=s.mode=="ground"
    if controls then
        if ground then controls:Enable() else controls:Disable() end
    end
end
task.spawn(function()
    local m=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",10)
    if m then
        pcall(function() controls=require(m):GetControls() mode() end)
    end
end)
local function aim(cam,r)
    local h=r.Parent:FindFirstChildOfClass("Humanoid")
    if h then
        avatar=r cam.CameraType=Enum.CameraType.Custom cam.CameraSubject=h
        cam.FieldOfView=72
        player.CameraMinZoomDistance=.5 player.CameraMaxZoomDistance=68
        local center=r.Position+V(0,2,0)
        local back=s.body=="earth" and V(8,5.9,15) or V(0,6.2,15)
        local loc=r.Position-s.origin
        if s.d.craft.ship and math.abs(loc.X)<5.43 and loc.Z>=-13.55 and loc.Z<13.7 then
            insideShip=true
            player.CameraMaxZoomDistance=.5
            cam.CFrame=CFrame.lookAt(center,center+V(0,0,9))
        else
            cam.CFrame=CFrame.lookAt(center+back,center)
        end
        cam.Focus=C(center)
    end
end
local function pickTrack()
    local b=A.bodies[s.body]
    local ground=s.mode=="ground"
    local combat=packet and ((packet.f and packet.f.raiders) or #packet.enemies>0)
    local danger=s.mode=="orbit" and (b.kind=="hole" or b.kind=="nova")
    music.choose(combat and "fight" or danger and "dark" or ground and "home" or "sky",ground and (b.kind=="earth" or b.kind=="jungle"))
end
local function update(state)
    local changed=not s or s.visit~=state.visit or s.mode~=state.mode
    if s and s.body~=state.body then packet=nil end
    s=state
    local b=A.bodies[s.body]
    if changed then
        mode()
        phase=nil vapor.BackgroundTransparency=1
        if land then land.dispose() end
        if folder then folder:Destroy() end
        packet=nil avatar=nil land=nil space=nil collected={} insideShip=false
        folder=M.new("Folder",workspace,{Name="VistaLocal"})
        if s.mode=="loading" then
            stage("Preparando "..b.name,"TERRENO   /   MÓDULO DE POUSO")
        elseif s.mode=="ground" then
            lighting(b,true)
            land=Land.new(folder,b,s.origin)
            local r=root()
            if r then aim(workspace.CurrentCamera,r) end
            land.stream(V(0,59,0),collected)
            nextUpdate=0
        else
            lighting(b,false)
            space=Cosmos.new(folder,s,ui.view,atmosphere)
            if s.mode=="menu" then space(workspace.CurrentCamera,os.clock(),1/60,nil)
            elseif s.launch then music.play("boost",.18,.66)
            elseif s.mode=="route" then music.play("warp",.14,.72) end
        end
        pickTrack()
    end
    if land then land.refresh(s.d) end
    ui.sync(s,changed)
    if changed and s.mode~="loading" then
        task.defer(function()
            Run.RenderStepped:Wait()
            if s.visit==state.visit and s.mode==state.mode then
                stage("")
            end
        end)
    end
end
local function streak(a,b,col,width)
    if not folder or (a-b).Magnitude<.1 then return end
    local ln=M.bar(folder,a,b,width,col,Enum.Material.Neon)
    local sphere=M.ball(folder,C(b),1.25,col,Enum.Material.Neon)
    Tween:Create(ln,TweenInfo.new(.18),{Transparency=1}):Play()
    Tween:Create(sphere,TweenInfo.new(.28),{Size=V(7,7,7),Transparency=1}):Play()
    Debris:AddItem(ln,.21) Debris:AddItem(sphere,.29)
end
local function breakup(pos,big)
    local size=big and 2.8 or 1
    local ember=M.ball(folder,C(pos),.71,0xffc288,Enum.Material.Neon)
    local light=M.new("PointLight",ember,{Range=28*size,Color=c(0xff9259),Brightness=4})
    local dust=M.dust(ember,0xff9544,33*size,0,.6*size)
    dust.SpreadAngle=Vector2.new(180,180)
    dust.Lifetime=NumberRange.new(.28,1.14)
    dust:Emit(big and 62 or 25)
    Tween:Create(ember,TweenInfo.new(.49),{Transparency=1,Size=V(9,9,9)*size}):Play()
    Tween:Create(light,TweenInfo.new(.65),{Brightness=0}):Play()
    Debris:AddItem(ember,1.4)
    for j=1,7 do
        local d=V(math.sin(j*5.39),math.sin(j*2.27),math.cos(j*5.39))*size
        local shard=M.box(folder,C(pos),V(.28,.19,.58)*size,0x5b4b46,Enum.Material.Metal)
        Tween:Create(shard,TweenInfo.new(.78+.05*j),{Transparency=1,CFrame=C(pos+d*(5+j))*CFrame.Angles(j,2*j,j*.67)}):Play()
        Debris:AddItem(shard,1.3)
    end
end
local function event(tag,a,v)
    if tag=="state" then update(a)
    elseif tag=="note" then ui.note(a)
    elseif not s then return
    elseif tag=="tick" and a.visit==s.visit then
        packet=a lastTime=os.clock()
        pickTrack()
    elseif tag=="dash" then
        local r=root()
        if r then r.AssemblyLinearVelocity=a*(s.d.craft.boots and 124 or 92)+V(0,12,0) end
        pulse(0xa3ecff,.15,.21) music.play("boost",.28,1.35)
    elseif tag=="detonate" then
        local position=a and s.origin+a or ui.view.enemy
        if position then breakup(position,v) end
        music.play("blast",a and .34 or .14,.81)
    elseif tag=="lock" then music.play("warning",.082,.93)
    elseif tag=="incoming" and ui.view.enemy then
        local eye=workspace.CurrentCamera.CFrame
        streak(ui.view.enemy,eye*V(1.5,-1.1,-2),0xff7235,.103)
        music.play("blast",.087,1.35)
    elseif tag=="evade" then ui.view.jolt=os.clock() music.play("boost",.14,1.34)
    elseif tag=="hit" then pulse(0xff7365,-.08,.32) music.play("rupture",.22,1.43)
    elseif tag=="strike" and land then
        streak(s.origin+a,s.origin+v,0xff542a,.58) music.play("blast",.17,1.44)
    elseif tag=="laser" then
        if a==0 then
            local eye=workspace.CurrentCamera.CFrame
            streak(eye*V(1,-1.2,-3),v and ui.view.enemy or eye*V(0,0,-82),v and 0x76eeff or 0xff8047,.09)
        elseif land then
            local who=Players:GetPlayerByUserId(a)
            local ch=who and who.Character
            local hand=ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm") or ch:FindFirstChild("HumanoidRootPart"))
            if hand then streak(hand.Position,s.origin+v,0x62fff4,.28) end
        end
        music.play("laser",.19,1.02+.06*math.sin(os.clock()*8))
    elseif tag=="complete" then
        pulse(0x9fffe0,.21,.7) music.play("boost",.29,.79)
    elseif tag=="loot" then collected[a]=os.clock()+v
    elseif tag=="cipher" then ui.ask(a)
    elseif tag=="ending" then ui.ending()
    elseif tag=="credits" then ui.credits(a) end
end
local function fail(err)
    warn("LIMIAR",err)
    stage("")
    ui.note("Falha de visualização. Abra o menu ou entre novamente.",6)
end
net.OnClientEvent:Connect(function(...)
    local ok,err=pcall(event,...)
    if not ok then fail(err) end
end)
Run:BindToRenderStep("Ibis",Enum.RenderPriority.Camera.Value+1,function(dt)
    local cam,t=workspace.CurrentCamera,os.clock()
    ui.input(t) music.step(dt,packet and packet.f,ui.view.cockpit,s and A.bodies[s.body],s and s.mode=="route",insideShip)
    if not cam or not s then return end
    if space then
        local f=packet and packet.f
        -- Extrapolate short gaps between authoritative packets for the moving star field.
        if f then
            local delta=math.clamp(t-lastTime,0,.12)*Sim.rate*math.max(1,f.boost or 0)
            local stamp=f.t
            local g=f.plasma
            local nova=s.mode=="orbit" and A.bodies[s.body].kind=="nova" and math.exp(-((stamp%9-5.4)/.57)^2) or 0
            grade.TintColor=c(0xf2f7ff):Lerp(c(0xff9854),g*.72)
            local b=A.bodies[s.body]
            local flux=b.kind=="pulsar" and Sim.signal(f)^14 or 0
            grade.Brightness=g*.09+nova*.21+flux*.055
            if f.inside then grade.TintColor=c(0xffb497) end
            bloom.Intensity=.31+g*.48+nova*.91
            local preview={}
            for k,v in pairs(f) do preview[k]=v end
            preview.t=stamp+delta*(s.mode=="orbit" and not f.inside and Sim.timeScale(b,f) or 1)
            if f.inside then preview.inside=f.inside+delta/Sim.rate end
            if f.launch and not f.descent then SimNav.launch(b,preview,f.launch+delta/Sim.rate)
            elseif f.descent then SimNav.descend(b,preview,delta/Sim.rate) end
            space(cam,t,dt,preview,s)
        elseif s.mode=="menu" then space(cam,t,dt,nil) end
    end
    if not packet then return end
    local r=root()
    local pos=r and r.Position-s.origin
    if land and r then
        if avatar~=r then aim(cam,r) end
        land.update(pos,packet.enemies,t,dt)
        if land.aboard and not insideShip then
            insideShip=true
            player.CameraMaxZoomDistance=.5
            music.play("tone",.064,1.32)
        elseif insideShip and not land.aboard then
            insideShip=false
            player.CameraMaxZoomDistance=68
            music.play("tone",.063,1.55)
        end
        ui.marker(cam)
    end
    if t>nextUpdate then
        nextUpdate=t+.084
        if land and pos then
            for id,deadline in pairs(collected) do if deadline<t then collected[id]=nil end end
            land.stream(pos,collected)
        end
        ui.draw(packet,land,pos,collected)
    end
end)
stage("Buscando o diário de bordo","PERFIL   /   SERVIDOR")
repeat send("ready") task.wait(4) until s
