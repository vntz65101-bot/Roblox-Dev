-- No screenshots or actual Roblox runtime are simulated here.
math.noise=function() return .2 end
math.clamp=function(x,a,b) assert(b>=a) return math.max(a,math.min(x,b)) end
table.clear=function(t) for k in pairs(t) do t[k]=nil end end
local mathbox={}
local mt={__index=function(o,k) if k=="Position" then return o end return mathbox[k] end}
local function v(x,y,z)
    if type(x)=="table" then return x end
    x,y,z=x or 0,y or 0,z or 0
    return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},mt)
end
mt.__add=function(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__mul=function(a,b)
    if type(b)~="number" and type(a)~="number" then return a+b end
    if type(a)=="number" then return b*a end
    return v(a.X*b,a.Y*b,a.Z*b)
end
mt.__unm=function(a) return v(-a.X,-a.Y,-a.Z) end
function mathbox:Lerp(other,k) return self+(other-self)*k end
function mathbox:PointToObjectSpace(a) return a-self end
local any=setmetatable({},{__index=function(t,k) return k end})
local function sig()
    local callbacks={}
    return {Connect=function(self,fn) table.insert(callbacks,fn) end,Wait=function() end,
        call=function(...) for _,f in ipairs(callbacks) do f(...) end end}
end
local buttons,instances,frames,labels={},{},{},{}
local actions={}
local obj={}
function obj:GetPropertyChangedSignal(key)
    self[key..'Changed']=self[key..'Changed'] or sig()
    return self[key..'Changed']
end
function obj:GetGuiObjectsAtPosition() return self.hits or {} end
function obj:IsDescendantOf(root)
    local p=self.Parent
    while p do
        if p==root then return true end
        p=p.Parent
    end
    return false
end
function obj:IsA(t) return self.ClassName==t or (t=='GuiButton' and self.ClassName=='TextButton') end
function obj:ScaleTo(n) assert(n>0) end
function obj:PivotTo(dest) assert(dest) end
function obj:Emit(n) assert(n) end
function obj:Destroy() self.Parent=nil end
function obj:ClearAllChildren() end
function obj:Play() end
function obj:Stop() end
function obj:Pause() end
function obj:Resume() end
function obj:Clone() return self end
function obj:Create() return self end
function obj:AddItem() end
function obj:WaitForChild(k) return self[k] or k end
function obj:GetAttribute(k) return self[k] end
function obj:SetAttribute(k,n) self[k]=n if self[k.."_sig"] then self[k.."_sig"].call() end end
function obj:GetAttributeChangedSignal(k) self[k.."_sig"]=sig() return self[k.."_sig"] end
function obj:RemoveDefaultLoadingScreen() end
function obj:BindToRenderStep(n,p,f) self.draw=f end
function obj:FireServer(key,...) table.insert(actions,{key,...}) end
function obj:FindFirstChild(k) return self[k] end
function obj:FindFirstChildOfClass(k) return self[k] end
function obj:WorldToViewportPoint(vv) return v(510,220,54) end
local function inst(k)
    local self=setmetatable({ClassName=k,PlaybackSpeed=1,HighGain=0,LowGain=0},{__index=obj})
    if k=="TextLabel" then table.insert(labels,self) end
    if k=="TextButton" then
        self.Activated=sig() self.InputBegan=sig() self.MouseLeave=sig()
        table.insert(buttons,self)
    end
    if k=="ScreenGui" or k=="Frame" then
        self.AbsoluteSize=v(844,390) self.AbsolutePosition=v()
        table.insert(frames,self)
    end
    instances[k]=(instances[k] or 0)+1
    return self
end
local fake={new=function(...) return {...} end}
local function mod(name)
    local path=(name=="Orbit" or name=="Stardust") and "src" or "cosmos"
    return assert(loadfile(path.."/"..name..".lua"))()
end
script={Parent=inst("Storage")}
game={IsLoaded=function() return true end}
local services={}
function game:GetService(k)
    if not services[k] then services[k]=inst(k) end
    return services[k]
end
local plr=inst("Player") plr.PlayerGui=inst("PlayerGui") plr.PlayerScripts=inst("PlayerScripts")
plr.Character=inst("Model") plr.Character.Humanoid=inst("Humanoid")
plr.Character.HumanoidRootPart=inst("Part") plr.Character.HumanoidRootPart.Parent=plr.Character
plr.Character.HumanoidRootPart.Position=v(0,58,4)
game:GetService("Players").LocalPlayer=plr
local net=inst("Channel")
game:GetService("ReplicatedStorage").Channel=net
net.OnClientEvent=sig()
local ui=game:GetService("UserInputService")
ui.InputChanged=sig() ui.InputBegan=sig() ui.InputEnded=sig() ui.WindowFocusReleased=sig()
local run=game:GetService("RunService") run.RenderStepped=sig()
local enum=setmetatable({RenderPriority={Camera={Value=1}}},{__index=function() return any end})
Vector2={new=v} Vector3={new=v,zero=v(),xAxis=v(1),zAxis=v(0,0,1)}
CFrame={new=v,Angles=v,lookAt=v,fromMatrix=v}
UDim=fake UDim2={fromOffset=v,fromScale=v,new=function(x,a,y,b) return v(a,b) end}
ColorSequenceKeypoint=fake NumberSequenceKeypoint=fake NumberSequence=fake Color3={fromRGB=v} ColorSequence=fake NumberRange=fake TweenInfo=fake
Enum=enum Instance={new=inst}
workspace={Terrain=inst("Terrain"),Gravity=70,CurrentCamera=inst("Camera")}
workspace.CurrentCamera.ViewportSize=v(844,390)
local clock=17
os.clock=function() return clock end
task={spawn=function(f,...) f(...) end,delay=function(t,f) f() end,defer=function(f) f() end,
wait=function(t) if t==4 then coroutine.yield() end end}
warn=function(k,e) error(k.." "..e) end
local bank={}
require=function(n)
    if not bank[n] then bank[n]=mod(n) end
    return bank[n]
end
local function draw()
    clock=clock+.12
    run.RenderStepped.call(.12)
    run.draw(.12)
end
local function click(t,pattern)
    for i=#buttons,1,-1 do
        local b=buttons[i]
        if b.Text==t or pattern and string.find(b.Text,t,1,true) then b.Activated.call() return end
    end
    for i=#labels,1,-1 do
        local q=labels[i]
        if q.Text==t and q.Parent.ClassName=="TextButton" then q.Parent.Activated.call() return end
    end
    error("Button missing "..t)
end
mod("Entrada.client")
local ok,e=coroutine.resume(coroutine.create(function() mod("Flight.client") end))
assert(ok,e)
assert(actions[1][1]=="ready")
local event=net.OnClientEvent.call
local A,Q,S=require("Atlas"),require("Quest"),require("OrbitSim")
local version=0
local d=Q.fresh()
local state,packet
local function scene(mode,id,admin,from)
    version=version+1
    state={mode=mode,d=d,visit=version,body=id,lab=admin,owner=true,store=true,origin=v(),version=7,from=from,duration=from and S.transit(A.bodies[from],A.bodies[id]) or nil}
    event("state",state)
    packet={visit=version,enemies={},hp=110,max=110,cap=100,air=99,dash=0,wave=0}
    if mode=="orbit" or mode=="route" then packet.f=S.new(A.bodies[id]) end
    if mode~="menu" and mode~="loading" then event("tick",packet) end
    draw() draw()
end
scene("menu","earth")
for _=1,40 do draw() end
assert(instances.UIGradient and instances.UIGradient>900,"Missing native planet map without EditableImage")
click("Som  •  on") click("Abismo") click("INICIAR",true) assert(actions[2][1]=="begin" and actions[2][2]==3)
scene("loading","earth") scene("ground","earth")
click("Diário") click("×") click("Base") click("×") click("Atlas") click("×") click("•••") click("×")
click("ADM") click("Ativar modo de teste")
scene("loading","earth",true) scene("ground","earth",true)
click("Viajar para qualquer destino") click("×")
event("cipher",{1,3,2,4}) click("1") click("3") click("2") click("4")
assert(actions[#actions][1]=="solve")
event("ending") click("×") event("credits",3) click("Continuar explorando")
packet.enemies={{id=2,x=14,y=65,z=42,ax=40,ay=54,az=12,hp=30,max=60,rad=12,boss=true}}
draw() event("strike",v(1,4,7),v(4,4,8)) event("hit")
packet.enemies={} event("detonate",v(3,59,65),true) draw()
d.flags.wreck=true event("state",state) draw()
d.inv={11,22,33} event("state",state) draw()
click("Construir",true) click("×")
d.craft.ship=true
for _,id in ipairs({"earth","mars","luna","oasis","citadel","MW-4-3","M31-6-4"}) do
    scene("ground",id)
    for i=1,16 do draw() end
end
for _,id in ipairs({"earth","mars","jove","sgr","sat","pulse","death","MW-5","MW-7","sun","M31-5","abyss"}) do
    scene("route",id,false,"earth")
    packet.f.gate=.3 packet.f.gateX=.58 packet.f.gateY=.37
    for i=1,11 do packet.f.t=state.duration*i/11 draw() end
    scene("orbit",id)
    if id=="MW-7" then packet.f.raiders=2 packet.f.enemy=125 packet.f.reload=3 event("laser",0) end
    for i=1,25 do packet.f.t=i*.8 packet.f.r=6-i*.175 draw() end
    if id=="MW-7" then event("lock") event("incoming") event("detonate") event("evade") draw() end
end
scene("orbit","earth")
click("Cabine") draw() click("Externa") draw()
click("GPS") draw() click("×") draw()
click("ÍRIS") assert(actions[#actions][1]=="pilot")
click("Frear") assert(actions[#actions][1]=="brake")
click("•••") click("Estabilizar órbita") assert(actions[#actions][1]=="hold")
packet.f.assist="land" packet.f.plasma=.45 packet.f.r=1.04 packet.f.pz=1.04
draw()
-- Deliver real concurrent pointer sequences through all connected callbacks.
local pilot
for _,o in ipairs(frames) do
    if o.Size and o.Size.X==124 and o.Size.Y==124 then pilot=o end
end
assert(pilot) pilot.AbsolutePosition=v(26,242) pilot.AbsoluteSize=v(124,124)
local thumb={UserInputType="Touch",Position=v(88,304)}
local drag={UserInputType="Touch",Position=v(610,183)}
local pinch={UserInputType="Touch",Position=v(650,221)}
ui.InputBegan.call(thumb,true)
ui.InputBegan.call(drag,false)
thumb.Position=v(88,258)
ui.InputChanged.call(thumb)
drag.Position=v(672,145)
ui.InputChanged.call(drag)
draw()
local a=actions[#actions]
assert(a[1]=="helm" and a[2][2]>.96 and a[2][4]<-.2 and a[2][5]>.15)
ui.InputBegan.call(pinch,false) pinch.Position=v(710,166) ui.InputChanged.call(pinch) draw()
a=actions[#actions]
assert(a[2][2]>.96 and a[2][3]>.22 and math.abs(a[2][6])>.08)
ui.InputEnded.call(pinch) ui.InputEnded.call(drag) ui.InputEnded.call(thumb) draw()
a=actions[#actions] assert(a[2][1]==0 and a[2][2]==0 and a[2][3]==0)
print("Thumb, camera, pinch, roll, vertical movement and release OK")
-- Validate the actual InputObjects on iPhone and verify loss of focus clears held thrust.
local function find(t,name)
    for _,o in ipairs(t) do if o.Name==name or o.Text==name then return o end end
    error("Missing "..name)
end
local screen=find(frames,"Limiar")
local deck=find(frames,"Navegação")
local played=deck.Parent
local telemetry=find(frames,"Telemetria")
for _,vp in ipairs({v(896,414),v(808,393),v(414,896)}) do
    screen.AbsoluteSize=vp
    screen.AbsoluteSizeChanged.call()
    draw()
    assert(deck.Size.X<=252 and deck.Size.Y<=60 and deck.Position.Y<0)
    assert(telemetry.Position.Y>=57)
    assert(find(frames,"Comandos").Position.Y>0)
end
screen.AbsoluteSize=v(896,414)
screen.AbsoluteSizeChanged.call()
draw()
click("Cabine") draw()
assert(deck.Size.X==62 and deck.Size.Y==60)
click("Externa") draw()
assert(deck.Size.X==252)
thumb.Position=v(88,304)
ui.InputBegan.call(thumb,true)
thumb.Position=v(88,247)
ui.InputChanged.call(thumb)
draw()
assert(actions[#actions][2][2]>.96)
ui.WindowFocusReleased.call()
a=actions[#actions]
assert(a[1]=="helm" and a[2][2]==0)
ui.InputEnded.call(thumb)
draw()
-- UI presses shouldn't steal the camera even if PlayerModule marks touch processed.
local count=#actions
plr.PlayerGui.hits={find(buttons,"GPS")}
ui.InputBegan.call(drag,true)
drag.Position=v(590,255) ui.InputChanged.call(drag) ui.InputEnded.call(drag)
draw()
assert(#actions==count)
plr.PlayerGui.hits={}
click("•••") click("Modo cinema") draw()
assert(not played.Visible)
ui.InputBegan.call(drag,true)
drag.Position=v(704,209) ui.InputChanged.call(drag) ui.InputEnded.call(drag)
draw()
assert(not played.Visible and #actions==count)
ui.InputBegan.call(drag,true) ui.InputEnded.call(drag) draw()
assert(played.Visible and #actions>count)
scene("orbit","pulse",true)
local scan
for _,b in ipairs(buttons) do if b.Text:find("Registrar",1,true) and b.Visible then scan=b end end
assert(scan and scan.Position.X<0 and scan.AnchorPoint.X==1)
assert(not find(frames,"Combate").Visible)
scene("ground","eu",true)
plr.Character.HumanoidRootPart.Position=v(4,59,-13)
draw()
assert(find(buttons,"Decolar   ↑").Visible)
assert(plr.CameraMaxZoomDistance==.5)
plr.Character.HumanoidRootPart.Position=v(0,59,27)
draw()
assert(plr.CameraMaxZoomDistance==68)
local _,door=require("Ibis").new(inst("Folder"),v(0,60.8,0),"deck")
local inside,open
for i=1,6 do inside,open=door(v(0,59,19),.1) end
assert(not inside and open==1)
inside,open=door(v(0,59,5),.1)
assert(inside and open==1)
for i=1,7 do inside,open=door(v(0,59,28),.1) end
assert(not inside and open==0)
click("ADM") click("Reentrada   /   Terra")
assert(actions[#actions][2]=="entry")
click("ADM") click("Europa   /   Vista de Júpiter")
assert(actions[#actions][3]=="eu")
click("ADM") click("Pelágia   /   Oceano de Andrômeda")
assert(actions[#actions][3]=="oasis")
print("iPhone layouts, cinema, focus, GPS, scanner, deck, lab shortcuts OK")
scene("orbit","earth",true)
state.launch=true event("state",state)
for i=0,75 do
    require("Navigator").launch(A.bodies.earth,packet.f,i)
    event("tick",packet) draw()
end
require("Navigator").enter(packet.f)
for i=1,50 do
    require("Navigator").descend(A.bodies.earth,packet.f,1)
    event("tick",packet) draw()
end
for _,button in ipairs(buttons) do assert(button.Text~="Pousar") end
scene("orbit","sgr",true) packet.f.inside=3 packet.f.r=.72 draw() draw()
for _,id in ipairs({"mag","icefall","qso","dwarf","ember","belt","drift","cloud"}) do scene("orbit",id,true) end
scene("menu","earth") click("CONTINUAR",true)
print("Client event and UI smoke OK",#actions,"requests",version,"scenes",#buttons,"buttons instantiated")
