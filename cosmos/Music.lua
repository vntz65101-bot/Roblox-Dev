-- Soundtrack from the Roblox Creator Store. Stream independently from gameplay.
local hub=game:GetService("SoundService")
local Content=game:GetService("ContentProvider")
local Debris=game:GetService("Debris")
local Sim=require(game:GetService("ReplicatedStorage"):WaitForChild("OrbitSim"))
local music={}
local ids={sky=9040040177,home=9046477352,dark=9040021529,fight=9045936046,birds=9116970949,
    engine=9119414091,cabin=9119409838,rumble=9112795583,entry=9118747525,
    tone=9113880400,warning=9113865831,laser=9118792735,boost=9114270776,warp=9113081793,blast=9120769331,rupture=9119783907}
local levels={sky=.21,home=.13,dark=.16,fight=.24,birds=.14,engine=0,cabin=0,rumble=0,entry=0}
local collection=Instance.new("SoundGroup")
collection.Name="Íbis" collection.Volume=.82 collection.Parent=hub
local function bus(name)
    local g=Instance.new("SoundGroup")
    g.Name=name g.Volume=1 g.Parent=collection
    return g
end
local score,hull,radio=bus("Partitura"),bus("Casco"),bus("Rádio")
local filter=Instance.new("EqualizerSoundEffect")
filter.Parent=hull
local delay=Instance.new("EchoSoundEffect")
delay.Delay=.21 delay.Feedback=.24 delay.WetLevel=-17 delay.Parent=radio
local loops,list,clips={},{},{}
local chosen,trees,muted=nil,false,false
for name,id in pairs(ids) do
    local snd=Instance.new("Sound")
    snd.Name=name snd.SoundId="rbxassetid://"..id local comms=name=="warning" or name=="tone" or name=="warp"
    snd.SoundGroup=comms and radio or levels[name] and levels[name]>0 and score or hull
    snd.Looped=levels[name]~=nil snd.Volume=0 snd.Parent=hub
    table.insert(list,snd)
    if levels[name] then loops[name]=snd else clips[name]=snd end
end
task.spawn(function() pcall(function() Content:PreloadAsync(list) end) end)
function music.mute() muted=not muted collection.Volume=muted and 0 or .82 return muted end
function music.choose(track,ambient)
    chosen=track trees=ambient
end
local lastBurst=-1
local previous,lastHorizon=false,false
local function signal(f,body)
    if not f or body.kind~="pulsar" or f.r>10 then return false end
    return Sim.signal(f)>.82
end
function music.step(dt,f,inside,body,route,aboard)
    local power=f and f.power or 0
    local vacuum=f and (1-Sim.air(body,f.r)) or 0
    local blend=1-math.exp(-4*dt)
    local pressure=inside and f and .82 or aboard and .59 or vacuum*.41
    filter.HighGain=filter.HighGain+(-19*pressure-filter.HighGain)*blend
    filter.LowGain=filter.LowGain+(3*pressure-filter.LowGain)*blend
    local background=f and (f.raiders or f.plasma>.3 or f.launch) and .39 or aboard and .57 or 1
    score.Volume=score.Volume+(background-score.Volume)*blend
    local crossed=f and f.inside~=nil
    if crossed and not lastHorizon then music.play("rupture",.17,.43) end
    lastHorizon=crossed
    local gravity=f and (body.kind=="hole" or body.kind=="quasar") and math.clamp((6-f.r)/4,0,1) or 0
    local active=signal(f,body)
    if active and not previous then music.play("tone",.084,.84) end
    previous=active
    local shock=f and not route and body.kind=="nova" and math.floor((f.t+3.75)/9) or -1
    if shock>=1 and lastBurst~=shock then music.play("rupture",.31,.65) end
    lastBurst=shock
    local air=f and f.plasma or 0
    local function adjust(k,target)
        local sound=loops[k]
        sound.PlaybackSpeed=sound.PlaybackSpeed+(target-sound.PlaybackSpeed)*math.min(1,dt*3)
    end
    adjust("engine",.76+.44*power)
    adjust("rumble",.87-.29*gravity)
    adjust("entry",.62+air*.37)
    local interior=aboard and .084 or f and (inside and .083 or .013) or 0
    for key,snd in pairs(loops) do
        local goal=(key==chosen or key=="birds" and trees) and levels[key] or 0
        if key=="engine" then goal=power*(.195-.155*vacuum+(inside and .047 or 0))
        elseif key=="entry" then goal=air*.36
        elseif key=="rumble" then goal=.175*gravity+.13*air+(f and f.launch and .12*(1-vacuum*.7) or 0)
        elseif key=="cabin" then goal=interior
        elseif f and (key=="sky" or key=="dark") then
            -- Musical phrases separated by quiet coasting. Local clock is in seconds.
            local phase=(f.t/Sim.rate)%133
            goal=goal*math.clamp((36-phase)/11,0,1)*(1-.54*gravity)
        end
        if f and (f.inside or f.wreck) then goal=key=="cabin" and .048 or key=="rumble" and .069 or 0 end
        if goal>0 and not snd.Playing and snd.IsLoaded then if snd.IsPaused then snd:Resume() else snd:Play() end end
        snd.Volume=snd.Volume+(goal-snd.Volume)*math.min(1,dt*(levels[key]==0 and 4 or .85))
        if goal==0 and snd.Volume<.004 and snd.Playing then
            if levels[key]>0 then snd:Pause() else snd:Stop() end
        end
    end
end
function music.play(key,vol,pitch)
    if muted or not clips[key] then return end
    local src=clips[key]
    if not src.IsLoaded and key=="warning" then src=clips.tone end
    if not src.IsLoaded and key=="tone" then src=clips.boost end
    local s=src:Clone()
    s.Volume=vol or .35 s.PlaybackSpeed=pitch or 1 s.Parent=hub s:Play()
    Debris:AddItem(s,key=="warning" and .49 or key=="tone" and .35 or 8)
end
return music
