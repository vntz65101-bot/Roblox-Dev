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
local paths={}
for i,w in ipairs({52,84,120}) do
    local r=dot(180,79,w,w,ice)
    r.BackgroundTransparency=1
    put("UIStroke",r,{Thickness=1,Color=mint,Transparency=.48+i*.13})
    paths[i]=dot(180,79,4+i,4+i,i==2 and amber or mint)
end
dot(180,79,24,24,amber).BackgroundTransparency=.78
dot(180,79,13,13,ice)
label(151,"L I M I A R",28,ice)
local msg=label(196,"Recebendo o universo",15,mint)
local sub=label(228,"EXPEDIÇÃO   /   01",12,amber)
local elapsed,fading=0,0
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
    elapsed=elapsed+dt
    scale.Scale=math.min(1.65,black.AbsoluteSize.Y/297,black.AbsoluteSize.X/362)
    for i,d in ipairs(paths) do
        local t=elapsed*(2.5-.54*i)+i*2
        local r=({26,42,60})[i]
        d.Position=U(180+math.cos(t)*r,79+math.sin(t)*r)
    end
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
