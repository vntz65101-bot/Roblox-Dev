-- Soundtrack from the Roblox Creator Store. Stream independently from gameplay.
local hub=game:GetService("SoundService")
local Content=game:GetService("ContentProvider")
local Debris=game:GetService("Debris")
local music={}
local ids={sky=9046499987,home=9042293789,dark=1845011742,fight=1835322993,birds=9116970949,
    laser=9118792735,boost=9114270776,warp=9113081793,blast=9120769331,rupture=9119783907}
local levels={sky=.28,home=.24,dark=.25,fight=.31,birds=.19}
local collection=Instance.new("SoundGroup")
collection.Name="Íbis" collection.Volume=.82 collection.Parent=hub
local loops,list,clips={},{},{}
local chosen,trees,muted=nil,false,false
for name,id in pairs(ids) do
    local snd=Instance.new("Sound")
    snd.Name=name snd.SoundId="rbxassetid://"..id snd.SoundGroup=collection
    snd.Looped=levels[name]~=nil snd.Volume=0 snd.Parent=hub
    table.insert(list,snd)
    if levels[name] then loops[name]=snd else clips[name]=snd end
end
task.spawn(function() pcall(function() Content:PreloadAsync(list) end) end)
function music.mute() muted=not muted collection.Volume=muted and 0 or .82 return muted end
function music.choose(track,ambient)
    chosen=track trees=ambient
end
function music.step(dt)
    for key,snd in pairs(loops) do
        local goal=(key==chosen or key=="birds" and trees) and levels[key] or 0
        if goal>0 and not snd.Playing and snd.IsLoaded then snd:Play() end
        snd.Volume=snd.Volume+(goal-snd.Volume)*math.min(1,dt*2.1)
        if goal==0 and snd.Volume<.004 and snd.Playing then snd:Stop() end
    end
end
function music.play(key,vol,pitch)
    if muted or not clips[key] then return end
    local s=clips[key]:Clone()
    s.Volume=vol or .35 s.PlaybackSpeed=pitch or 1 s.Parent=hub s:Play()
    Debris:AddItem(s,8)
end
return music
