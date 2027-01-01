-- One transparent canvas lives between the distant nebula and the light curves.
-- Stars are placed once. Two groups move at different angular velocities.
local Dust={count=2240}
local sin,cos,pi=math.sin,math.cos,math.pi
local function clamp(x) return math.max(0,math.min(1,x)) end
function Dust.arm(f)
    return -3.24*math.log(f)+.12*sin(14*f)+.18*sin(5*f)
end
function Dust.layout(s)
    local spin=.55*s.time+1.24*s.grow+1.32*s.fold+.85*s.disk+1.88*s.collapse
    local radius=(7+56*s.grow+39*s.fold)*(1-.89*s.collapse)
    local aspect=.806-.647*s.fold+.022*sin(1.45*s.time)*(1-s.fold)
    local light=s.birth*(1-.5*s.disk)*(1-s.collapse)
    return spin,radius,aspect,light
end
-- Returns physical data independent of any Roblox instance, for projection tests.
function Dust.sample(i,rng)
    local ghost=i%5==0
    local side=(i%2)*pi
    local f=.065+.92*rng()^.88
    local fork=(i%13<3) and 1 or 0
    local scatter=(rng()+rng()+rng()-1.5)
    local a=Dust.arm(f)+side+scatter*(.23+.26*f)+fork*(.53+.22*sin(16*f))
    if ghost then
        a=2*pi*rng()
        f=.09+.91*rng()
    end
    -- Break the arms into bright star-forming knots and quieter gaps.
    local energy=(.76+.16*cos(39*f+side)+.08*sin(77*f))*(ghost and .72 or 1)
    local fade=clamp((1.04-f)*4.2)*clamp((f-.038)*10)
    local brightness=(.55+.45*rng())*energy*fade
    local shade=rng()+.13*sin(18*f+side)
    local tone=shade<.17 and 1 or (shade<.37 and 2 or (shade<.58 and 3 or 4))
    local w=1.92+2.78*rng()^2
    local len=w+(.5+f)*(ghost and 12 or 17)*rng()^2.2
    local d=a+pi*.5+.2+scatter*.21
    return f*cos(a),f*sin(a),w,len,d,tone,brightness,ghost
end
function Dust.new(parent,rng)
    local sheet=Instance.new("Part")
    sheet.Name="Stardust"
    sheet.Anchored=true
    sheet.CanCollide=false
    sheet.CanTouch=false
    sheet.CanQuery=false
    sheet.CastShadow=false
    sheet.Transparency=1
    sheet.Parent=parent
    local gui=Instance.new("SurfaceGui")
    gui.Face=Enum.NormalId.Back
    gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
    gui.CanvasSize=Vector2.new(1440,1440)
    gui.LightInfluence=0
    gui.AlwaysOnTop=false
    gui.Enabled=false
    gui.Parent=sheet
    local function group()
        local g=Instance.new("Frame")
        g.Size=UDim2.fromScale(1,1)
        g.BackgroundTransparency=1
        g.Parent=gui
        return g
    end
    local arms,drift=group(),group()
    local rgb=Color3.fromRGB
    local colors={rgb(173,122,255),rgb(111,191,255),rgb(175,176,255),rgb(248,242,255)}
    local anchor=Vector2.new(.5,.5)
    local built=0
    local function populate(stop)
        for i=built+1,stop do
            local x,y,w,l,a,id,power,ghost=Dust.sample(i,rng)
            local star=Instance.new("Frame")
            star.AnchorPoint=anchor
            star.Position=UDim2.fromOffset(720+x*704,720-y*704)
            star.Size=UDim2.fromOffset(l,w)
            star.Rotation=-math.deg(a)
            star.BorderSizePixel=0
            star.BackgroundColor3=colors[id]
            star.BackgroundTransparency=1-power
            star.Parent=ghost and drift or arms
        end
        built=stop
    end
    return function(s,cam,focal)
        if built<Dust.count then populate(math.min(built+68,Dust.count)) end
        local spin,radius,aspect,light=Dust.layout(s)
        local on=light>.015
        if gui.Enabled~=on then gui.Enabled=on end
        if not on then return end
        local depth=1.11
        local diameter=radius*2*depth*720/704
        sheet.Size=Vector3.new(diameter,diameter*aspect,.05)
        sheet.CFrame=cam*CFrame.new(s.cx*depth,s.cy*depth,-focal*depth)*CFrame.Angles(0,0,s.theta)
        arms.Rotation=-math.deg(spin)
        drift.Rotation=-math.deg(.48*spin)
        gui.Brightness=(1.78+.44*s.fold)*light
    end
end
return Dust
