-- A single gesture belongs to exactly one control until that pointer lifts.
local UIS=game:GetService("UserInputService")
local H={}
local pi=math.pi
local function angle(x) return (x+pi)%(2*pi)-pi end
function H.bind(gui,pilot,stick,scale,view,canFly,wake,send)
    local joy,look,other,span,twist,mid,baseX,baseY,ox,oy
    local tapX,tapY,tapAt
    span=0
    local jx,jy,vertical=0,0,0
    local nextSend,lastX,lastY,lastZ,lastYaw,lastPitch=0,0,0,0,0,0
    local input={}
    local function move(p)
        local x,y=(p.X-ox)/(43*scale.Scale),(p.Y-oy)/(43*scale.Scale)
        local m=math.sqrt(x*x+y*y)
        jx=x/math.max(1,m) jy=-y/math.max(1,m)
        if m<.09 then jx=0 jy=0 end
        stick.Position=UDim2.fromOffset(38+jx*42,38-jy*42)
    end
    local function isControl(p)
        -- A UI-consumed touch can be the Roblox movement area. Exclude only
        -- actual buttons, not transparent Frames or the hidden default stick.
        local ok,hits=pcall(function() return gui.Parent:GetGuiObjectsAtPosition(p.X,p.Y) end)
        if ok then
            for _,v in ipairs(hits) do
                if v:IsDescendantOf(gui) and (v:IsA("GuiButton") or v:IsA("TextBox") or v:IsA("ScrollingFrame")) then return true end
            end
        end
        return false
    end
    local function pair()
        local p,q=look.Position,other.Position
        local x,y=q.X-p.X,q.Y-p.Y
        return math.sqrt(x*x+y*y),math.atan2(y,x),(p.Y+q.Y)*.5
    end
    local touch,mouse=Enum.UserInputType.Touch,Enum.UserInputType.MouseMovement
    local function began(o,processed)
        if not canFly() then return end
        local typ=o.UserInputType
        if typ~=touch and typ~=Enum.UserInputType.MouseButton1 and typ~=Enum.UserInputType.MouseButton2 then return end
        local p=o.Position
        local q=pilot.AbsolutePosition
        local sx,sy=pilot.AbsoluteSize.X,pilot.AbsoluteSize.Y
        if not view.clean and isControl(p) then return end
        if pilot.Visible and not view.clean and not joy and p.X>=q.X-22 and p.X<q.X+sx+24 and p.Y>=q.Y-24 and p.Y<=q.Y+sy+32 then
            joy=o ox=q.X+sx*.5 oy=q.Y+sy*.5
            -- Let the thumb rest slightly off-center without firing an engine.
            if (p.X-ox)^2+(p.Y-oy)^2<(30*scale.Scale)^2 then ox=p.X oy=p.Y end
            stick.BackgroundTransparency=.39
            move(p)
        elseif not processed or typ==touch then
            if not look then
                look=o baseX=p.X baseY=p.Y view.dragging=true
                tapX,tapY,tapAt=p.X,p.Y,view.clean and os.clock() or nil
            elseif typ==touch and look.UserInputType==touch and not other and o~=look then
                other=o span,twist,mid=pair() tapAt=nil
            end
        end
    end
    local function changed(o)
        if not canFly() then return end
        local p=o.Position
        if o==joy or (joy and joy.UserInputType~=touch and o.UserInputType==mouse) then move(p)
        elseif other and look and (o==look or o==other) then
            local d,a,y=pair()
            view.zoom=math.clamp(view.zoom*math.exp((span-d)*.011/scale.Scale),22,265)
            if math.min(d,span)>25 then view.roll=angle(view.roll-angle(a-twist)) end
            if not view.clean then
                vertical=math.clamp(vertical+(mid-y)/math.max(1,.15*gui.AbsoluteSize.Y),-1,1)
            end
            if math.abs(vertical)<.045 then vertical=0 end
            span,twist,mid=d,a,y
            baseX,baseY=look.Position.X,look.Position.Y
            view.track=false
        elseif look and (o==look or (look.UserInputType~=touch and o.UserInputType==mouse)) then
            if tapAt and (tapX-p.X)^2+(tapY-p.Y)^2>(8*scale.Scale)^2 then tapAt=nil end
            local k=.0056/scale.Scale
            local dx,dy=(p.X-baseX)*k,(p.Y-baseY)*k
            view.yaw=angle(view.yaw-dx*math.cos(view.roll)-dy*math.sin(view.roll))
            view.pitch=angle(view.pitch-dy*math.cos(view.roll)+dx*math.sin(view.roll))
            baseX=p.X baseY=p.Y view.track=false
        elseif o.UserInputType==Enum.UserInputType.MouseWheel then
            view.zoom=math.clamp(view.zoom*math.exp(-p.Z*.21),22,265)
        else return end
    end
    local function releaseJoy()
        joy=nil jx=0 jy=0
        stick.Position=UDim2.fromOffset(38,38)
        stick.BackgroundTransparency=.76
    end
    local function ended(o)
        if o==joy then releaseJoy() end
        if o==look or o==other then
            if o==look and view.clean and tapAt and os.clock()-tapAt<.36 then wake() end
            tapAt=nil
            if o==look then look=other end
            view.dragging=look~=nil
            other=nil vertical=0
            if look then baseX=look.Position.X baseY=look.Position.Y end
        end
    end
    function input.reset()
        if lastX~=0 or lastY~=0 or lastZ~=0 then
            send("helm",{0,0,0,view.yaw,view.pitch,view.roll})
        end
        releaseJoy()
        look=nil other=nil vertical=0 tapAt=nil
        view.dragging=false view.drive=false view.side=0 view.thrust=0
        nextSend=0 lastX=0 lastY=0 lastZ=0
    end
    function input.busy() return joy or look end
    function input.step(t,x,y,z,aim)
        x=math.clamp(x+jx,-1,1) y=math.clamp(y+jy,-1,1) z=math.clamp(z+vertical,-1,1)
        local moving=x~=0 or y~=0 or z~=0
        if math.abs(x)>.2 or math.abs(z)>.2 then view.track=false end
        local stop=not moving and (lastX~=0 or lastY~=0 or lastZ~=0)
        if stop or t>=nextSend and (aim or moving or lastYaw~=view.yaw or lastPitch~=view.pitch) then
            send("helm",{x,y,z,view.yaw,view.pitch,view.roll})
            nextSend=t+.09 lastX=x lastY=y lastZ=z lastYaw=view.yaw lastPitch=view.pitch
        end
        view.drive=moving view.side=x view.thrust=y
    end
    UIS.InputBegan:Connect(began)
    UIS.InputChanged:Connect(changed)
    UIS.InputEnded:Connect(ended)
    UIS.WindowFocusReleased:Connect(input.reset)
    return input
end
return H
