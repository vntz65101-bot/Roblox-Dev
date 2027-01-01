local M=require(script.Parent:WaitForChild("Art"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local box,disc,ring=M.box,M.disc,M.ring
local metal,neon=Enum.Material.Metal,Enum.Material.Neon
local ink,slate,ceramic,lit,amber=0x0b121a,0x25313e,0x677480,0x79e3e2,0xff9c50
local Cabin={}
local function display(g,q,title,tint)
    box(g,q,V(1.94,1.12,.2),ink,metal)
    local panel=box(g,q*C(0,0,.11),V(1.76,.95,.048),0x041016,metal)
    local gui=M.new("SurfaceGui",panel,{Face=Enum.NormalId.Back,LightInfluence=0,
        SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(372,196),Brightness=1.24,Active=false})
    local function label(y,h,v,size,color)
        return M.new("TextLabel",gui,{Position=UDim2.fromOffset(12,y),Size=UDim2.fromOffset(348,h),
            Font=Enum.Font.Code,Text=v,TextSize=size,TextColor3=M.c(color),
            BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
    end
    label(0,39,title,23,tint)
    local a=label(38,72,"",34,0xe9fafa)
    local b=label(107,64,"",24,tint)
    local line=M.new("Frame",gui,{Position=UDim2.fromOffset(12,179),Size=UDim2.fromOffset(346,5),
        BackgroundColor3=M.c(tint),BorderSizePixel=0})
    return function(one,two,v)
        a.Text=one b.Text=two line.Size=UDim2.fromOffset(346*math.clamp(v,0,1),5)
    end
end
function Cabin.new(parent)
    local g=M.group(parent,"Ponte de comando")
    for _,sg in ipairs({-1,1}) do
        local q=C(4.05*sg,.21,-4.67)*R(-.13,0,-.36*sg)
        box(g,q,V(.45,7,.49),ink,metal)
        box(g,q*C(-.2*sg,0,.23),V(.08,6.82,.084),ceramic,metal)
        for i=-4,4 do
            box(g,q*C(.05,i*.68,.25),V(.27,.14,.09),slate,metal)
        end
        box(g,C(sg*5.2,0,-1.42)*R(0,.43*sg,0),V(.45,6.8,.4),slate,metal)
        local side=C(sg*3.35,-2.37,-3.52)*R(-.4,-sg*.47,sg*.14)
        box(g,side,V(2.53,1.48,1.48),ink,metal)
        for i=-3,3 do
            local point=side*C(i*.284,.31,.75)
            box(g,point,V(.18,.22,.1),i%3==0 and amber or lit,neon)
            for j=1,3 do box(g,point*C(0,-.21*j,0),V(.17,.11,.14),j==1 and ceramic or slate,metal) end
        end
        box(g,C(sg*4.2,2.96,-3.9)*R(0,0,sg*.14),V(6.4,.67,1.4),ink,metal)
        for i=1,5 do
            box(g,C(sg*(1.47+i*.36),2.42+i*.05,-3.34),V(.19,.056,.11),i==1 and amber or ceramic,metal)
        end
        local dial=C(3.05*sg,-1.68,-4.02)*R(-.14,-sg*.4,0)
        disc(g,dial*R(math.pi*.5,0,0),.49,.22,ink,metal)
        ring(g,dial*C(0,0,.145)*R(math.pi*.5,0,0),.397,.033,lit,neon,26)
        for j=0,10 do
            box(g,dial*R(0,0,j*.46-.69)*C(0,.315,.17),V(.032,.1,.04),j>8 and amber or lit,neon)
        end
    end
    box(g,C(0,3.19,-4.9),V(8,.66,.81),ink,metal)
    box(g,C(0,-3.09,-4.39)*R(-.23,0,0),V(7,2.28,1.45),slate,metal)
    box(g,C(0,-1.93,-4.68)*R(-.15,0,0),V(5.74,.18,1.29),ink,metal)
    local left=display(g,C(-1.55,-1.83,-4.05)*R(-.29,.16,0),"01   SISTEMAS",amber)
    local right=display(g,C(1.55,-1.83,-4.05)*R(-.29,-.16,0),"02   GPS",lit)
    local middle=C(0,-1.84,-4.07)*R(-.26,0,0)
    box(g,middle,V(1.05,1.01,.2),ink,metal)
    ring(g,middle*C(0,0,.129)*R(math.pi*.5,0,0),.38,.016,lit,neon,32)
    box(g,middle*C(0,0,.156),V(.06,.06,.013),ceramic,neon)
    local beacon=box(g,middle*C(0,0,.16),V(.064,.064,.02),amber,neon)
    local cap=box(g,C(0,2.8,-4.4),V(.29,.06,.46),lit,neon)
    M.new("PointLight",cap,{Range=9,Color=M.c(0x88c8e1),Brightness=.6,Shadows=false})
    local last=0
    return function(pose,view,f,t)
        g:PivotTo(pose)
        beacon.Transparency=(f.inside or f.wreck) and 1 or 0
        beacon.CFrame=pose*middle*C(view.gpsX or 0,view.gpsY or 0,.165)
        if t-last>.12 then
            last=t
            left(string.format("MOTOR %03d%%",math.floor(f.power*100)),string.format("TÉRMICO  %02d%%",math.floor(f.heat)),f.power)
            right(view.label or "ÍBIS",view.data or "",f.air*.01)
        end
    end
end
return Cabin
