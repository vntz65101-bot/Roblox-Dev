-- First frame. Runs even before StarterPlayerScripts and map replication.
local first=game:GetService("ReplicatedFirst")
local pg=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local run=game:GetService("RunService")
local U,S,V=UDim2.fromOffset,UDim2.fromScale,Vector2.new
local rgb=Color3.fromRGB
local ice,mint,amber=rgb(231,246,252),rgb(101,247,222),rgb(255,187,103)
local function put(cls,parent,props)
    local item=Instance.new(cls)
    for k,v in pairs(props) do item[k]=v end
    item.Parent=parent
    return item
end
local gui=put("ScreenGui",pg,{ResetOnSpawn=false,DisplayOrder=330,Name="Entrada",ScreenInsets=Enum.ScreenInsets.None})
local black=put("Frame",gui,{Size=S(1,1),BackgroundColor3=rgb(3,7,18),BorderSizePixel=0,Active=true})
local slab=put("Frame",black,{Size=S(1,1),BackgroundColor3=rgb(9,25,42),BorderSizePixel=0})
put("UIGradient",slab,{Rotation=112,Transparency=NumberSequence.new({
    NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.12),NumberSequenceKeypoint.new(1,1)})})
local base=put("Frame",slab,{Position=S(.5,.48),Size=U(360,254),AnchorPoint=V(.5,.5),BackgroundTransparency=1})
local scale=put("UIScale",base,{Scale=1})
local function label(y,t,n,c)
    return put("TextLabel",base,{BackgroundTransparency=1,Position=U(2,y),Size=U(356,n+10),
        Text=t,Font=n>20 and Enum.Font.GothamBold or Enum.Font.Code,TextSize=n,TextColor3=c})
end
local function dot(x,y,w,h,c)
    local d=put("Frame",base,{Position=U(x,y),Size=U(w,h),AnchorPoint=V(.5,.5),BackgroundColor3=c,BorderSizePixel=0})
    put("UICorner",d,{CornerRadius=UDim.new(1,0)})
    return d
end
for i=1,58 do
    local d=dot(math.random(-350,710),math.random(-176,401),2,2,ice)
    d.BackgroundTransparency=math.random()*.46+.42
end
-- The title appears on the same inclined orbital plane as the ship's insignia.
local paths={}
local radii={26,42,60}
local tails={}
local function point(a,r)
    local x,y=math.cos(a)*r,math.sin(a)*r*.6
    return 180+x*.906+y*.423,79-x*.423+y*.906
end
for i,w in ipairs({52,84,120}) do
    local colour=i==2 and amber or mint
    for j=0,27 do
        local x,y=point(j*math.pi/14,w*.5)
        dot(x,y,1.8,1.8,colour).BackgroundTransparency=.67
    end
    paths[i]=dot(180,79,4+i,4+i,colour)
    tails[i]={}
    for j=1,4 do
        local d=dot(180,79,4-j*.52,4-j*.52,colour)
        d.BackgroundTransparency=.26+j*.155
        tails[i][j]=d
    end
end
local corona=dot(180,79,42,42,amber)
corona.BackgroundTransparency=.91
dot(180,79,26,26,amber).BackgroundTransparency=.68
dot(180,79,16,16,ice)
dot(182,78,15,15,rgb(12,26,38))
dot(180,191,152,1,mint).BackgroundTransparency=.75
local glint=dot(180,191,16,2,mint)
label(151,"L I M I A R",28,ice)
local msg=label(196,"Recebendo o universo",15,mint)
local sub=label(228,"EXPEDIÇÃO   /   01",12,amber)
local elapsed,fading,phase=0,0,0
local function update()
    gui.Enabled=true
    msg.Text=pg:GetAttribute("LimiarStage") or "Recebendo o universo"
    sub.Text=pg:GetAttribute("LimiarHint") or "SINCRONIZANDO   /   ÍBIS"
    fading=0 elapsed=0 black.BackgroundTransparency=0 slab.Visible=true
end
pg:GetAttributeChangedSignal("LimiarStage"):Connect(update)
update()
first:RemoveDefaultLoadingScreen()
run.RenderStepped:Connect(function(dt)
    if not gui.Enabled then return end
    elapsed=elapsed+dt phase=phase+dt
    scale.Scale=math.min(1.65,black.AbsoluteSize.Y/297,black.AbsoluteSize.X/362)
    for i,d in ipairs(paths) do
        local t=phase*(2.5-.54*i)+i*2
        local r=radii[i]
        d.Position=U(point(t,r))
        for j,trail in ipairs(tails[i]) do trail.Position=U(point(t-j*.134,r)) end
    end
    corona.BackgroundTransparency=.88+.06*math.sin(phase*2)
    glint.Position=U(180+67*math.sin(phase*1.8),191)
    if msg.Text=="" then
        fading=fading+dt
        if fading>.13 then
            slab.Visible=false black.BackgroundTransparency=math.clamp((fading-.13)/.48,0,1)
            if fading>.62 then gui.Enabled=false end
        end
    elseif elapsed>12 then sub.Text="Aguardando o servidor…" end
end)
if not game:IsLoaded() then game.Loaded:Wait() end
if not pg:GetAttribute("LimiarStage") then msg.Text="Buscando o diário de bordo" end
