local A=require(script.Parent:WaitForChild("Atlas"))
local M=require(script.Parent:WaitForChild("Art"))
local F=require(script.Parent:WaitForChild("Field"))
local Space={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local box,ball,disc,ring=M.box,M.ball,M.disc,M.ring
local neon,metal=Enum.Material.Neon,Enum.Material.Metal
local function ease(a,b,t)
    local f=math.clamp((t-a)/(b-a),0,1)
    return f*f*(3-2*f)
end
local function planet(parent,b)
    local model=M.group(parent,b.name)
    local rgb=M.c(b.color)
    local rand=A.rand(b.seed)
    local kind=b.kind
    local star=kind=="star" or kind=="pulsar" or kind=="nova"
    local gas=kind=="gas"
    local cold=kind=="frost" or kind=="lunar"
    local base=b.id=="earth" and M.c(0x1959a3) or rgb
    if kind=="station" then
        for j=1,3 do
            disc(model,C(0,j*12-19,0),11,11,0x394567,metal)
            ring(model,C(0,j*12-19,0),17*j,3,0x677692,metal,30)
            ring(model,C(0,j*12-18,0),17*j+2,.63,0x62eef3,neon,30)
        end
        for i=1,7 do box(model,R(0,i*2*pi/7,0)*C(0,18,26),V(2,3,51),0xbbccd6,metal) end
        return model
    end
    if kind=="nebula" then
        for j=1,54 do
            local n=ball(model,C(rand()*165-82,rand()*90-45,rand()*86-43),.37,0xffffff,neon)
            M.flare(n,rand()*79+32,j%2==0 and b.color or 0x6b83ff,.49)
        end
        return model
    end
    local globe=ball(model,C(),160,base,star and neon or Enum.Material.SmoothPlastic)
    if star then
        M.flare(globe,411,b.color,.09)
        for i=1,4 do ball(model,C(),160+i*6,b.color,neon,.76+i*.049) end
        if kind=="pulsar" then
            for _,sign in ipairs({-1,1}) do
                local p=R(0,0,.45)*C(0,sign*195,0)
                disc(model,p,4,358,0xf9feff,neon,.14)
                disc(model,p,12,361,b.color,neon,.63)
                disc(model,p,25,361,b.color,neon,.85)
            end
        end
    elseif gas then
        for i=-19,19 do
            local y=i*4
            local color=rgb:Lerp(M.c(i%3==0 and 0x482639 or 0xfff6b4),rand()*.39)
            local radius=math.sqrt(80^2-y*y)
            ball(model,C(0,y,0),V(radius*2+1.95,6,radius*2+1.95),color)
        end
        if b.id=="jove" then ball(model,C(0,-19,77),V(27,10,5),0xc76036) end
        if b.id~="jove" then
            for i=1,4 do
                ring(model,R(.21,0,b.id=="ura" and 1.21 or .27),103+i*9,i==3 and 2 or 8,
                    i==1 and b.color or 0xfcd8b7,Enum.Material.SmoothPlastic,64,.24+.074*i)
            end
        end
    else
        -- Patch clusters, bent around the sphere using local tangent frames.
        local ocean=b.id=="earth" or kind=="ocean" or kind=="jungle"
        for j=1,18 do
            local a,y=rand()*pi*2,(rand()-.5)*2.61
            for k=1,7 do
                local cf=R(0,a+(rand()-.5)*.85,0)*R(y+(rand()-.5)*.53,0,0)*C(0,0,79.05)*R(0,0,rand()*pi)
                local pigment=ocean and M.c(k%2==0 and 0x668c5d or 0x608553) or rgb:Lerp(M.c(0x372c41),rand()*.36)
                ball(model,cf,V(10+rand()*18,7+rand()*14,3.64),pigment)
            end
        end
        if not cold then
            for i=1,48 do
                local a=rand()*6.28
                local cf=R(0,a,0)*R((rand()-.5)*2.8,0,0)*C(0,0,81)*R(0,0,.25*sin(i))
                ball(model,cf,V(14+rand()*20,1+rand()*4,1.92),0xf3e9d4,Enum.Material.SmoothPlastic,.42)
            end
        end
        if ocean then
            for _,q in ipairs({-1,1}) do ball(model,C(0,q*76,0),V(67,11,67),0xe8f8ff) end
        end
    end
    if not star and not cold then
        ball(model,C(),164,b.id=="earth" and 0x44aeff or b.color,neon,.88)
        ball(model,C(),167,0xa1d6ff,neon,.956)
    end
    return model
end
function Space.new(parent,state)
    local menu=state.mode=="menu"
    local route=state.mode=="route"
    local b=A.bodies[menu and "earth" or state.body]
    local start=route and A.bodies[state.from]
    local launch=route and state.from==state.body
    local cross=route and start.gal~=b.gal
    local deep=route and state.duration>=18
    local sky=F.new(parent,b.seed+191)
    local ship=M.ship(parent,C(),true)
    local body=b.kind~="hole" and planet(parent,b) or nil
    local depart=route and not launch and start.kind~="hole" and planet(parent,start) or nil
    local enemy=nil
    local gate=M.group(parent,"Coletor")
    if route then ring(gate,R(pi/2,0,0),6,.32,0x75faff,neon,28) end
    local flash=ball(parent,C(),2.5,0xffe6ac,neon)
    M.flare(flash,39,0xffcb8e,.12)
    local stars={}
    local random=A.rand(3954)
    if route then
        for i=1,100 do
            local a=random()*pi*2
            stars[i]={box(parent,C(),V(.08,.08,6),i%3==0 and 0xc5d2ff or 0x6fcfff,neon),a,random()*58+16,random()}
        end
    end
    local near=3.7
    local sx,sy,theta=0,0,0
    return function(cam,t,dt,f)
        if not menu and not f then return end
        local time=f and f.t or t
        local w=route and math.clamp(time/state.duration,0,1) or 0
        local speed=route and ease(.05,.35,w)*(1-ease(.68,.96,w)) or 0
        local blend=math.min(1,dt*9)
        local dx=f and (route and f.x or f.tx*.41) or 0
        local dy=f and (route and f.y or f.ty*.4) or 0
        sx=sx+(dx-sx)*blend sy=sy+(dy-sy)*blend
        theta=theta+((f and f.theta or 0)-theta)*blend
        local eye=C(0,4250,0)*R(0,0,.028*sin(t*.49)+sx*.05)
        cam.CameraType=Enum.CameraType.Scriptable
        cam.CFrame=eye cam.FieldOfView=menu and 57 or 64+speed*17
        cam.Focus=eye*C(0,0,-34)
        local focal=50/math.tan(math.rad(cam.FieldOfView)*.5)
        local gal
        if cross then
            local level=math.abs(.5-w)*2
            gal={factor=math.clamp((level-.09)*2.2,0,1.85),alpha=ease(.12,.27,w)*(1-ease(.75,.87,w)),
                tilt=w<.5 and -.39 or .41,x=11*sin(w*6),y=8}
        end
        if menu then gal={factor=.67,alpha=.59,tilt=-.54,x=-45,y=8} end
        sky(eye,focal,t,(not menu and not route) and b or nil,f,gal)
        local shipcf
        if menu then
            local wide=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)>1.25
            shipcf=eye*C(wide and 8 or 0,(wide and 1 or 10)+sin(t*.7)*.53,wide and -23 or -31)*R(.15,.58+math.sin(t*.26)*.23,-.31)
        else
            local scale=math.min(1,cam.ViewportSize.X/cam.ViewportSize.Y)
            shipcf=eye*C(sx*11*scale,-6.15-sy*5.3+.15*sin(t*2),-24)*R(.12-dy*.18,-dx*.25,-dx*.46)
        end
        ship:PivotTo(shipcf)
        flash.CFrame=eye*C(-113,47+math.sin(t*.2)*6,-138)
        if f and f.raiders then
            if not enemy then enemy=M.drone(parent,{kind="dart"}) end
            enemy:PivotTo(eye*C(13*sin(t*1.7),1+6*cos(t),-45)*R(0,pi,t))
        elseif enemy then enemy:Destroy() enemy=nil end
        if route then
            if depart then
                if w<.32 then
                    local a=ease(0,.32,w)
                    depart:PivotTo(eye*C(-13-540*a,-27,-252-203*a)*R(.2,time*.12,0))
                else depart:Destroy() depart=nil end
            end
            if f.gate then
                local z=24+111*f.gate
                gate:PivotTo(eye*C(f.gateX*11,-6-f.gateY*5.3,-z)*R(0,0,t))
            else gate:PivotTo(eye*C(0,0,160)) end
            for _,v in ipairs(stars) do
                local p=v[1]
                local len=((v[4]+time*.74)%1)
                p.CFrame=eye*C(v[3]*cos(v[2]),v[3]*sin(v[2]),-159+len*153)
                p.Transparency=1-speed*.85
            end
        end
        if not body then return end
        local pose
        if menu then
            pose=cam.ViewportSize.X>1.25*cam.ViewportSize.Y and eye*C(112,-48,-150) or eye*C(22,99,-177)
        elseif launch then pose=eye*C(0,-83*(1-w)+4*w,-64-232*ease(0,1,w))
        elseif route then
            local u=ease(deep and .64 or .29,1,w)
            pose=eye*C((1-u)*837,4,-296-(1-u)*175)
        else
            near=near+(f.r-near)*blend
            pose=eye*C(0,4,-80*near)
        end
        local tilt=b.kind=="pulsar" and time*1.65 or .17
        body:PivotTo(pose*R(0,0,tilt)*R(.12,theta+time*.044,0))
    end
end
return Space
