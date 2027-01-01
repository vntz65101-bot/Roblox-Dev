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
-- Layers are laid down on tangent frames so a low pass reveals relief and parallax.
local function relief(model,b,rng)
    local wet=b.kind=="earth" or b.kind=="jungle" or b.kind=="ocean"
    local air=b.kind~="lunar" and b.id~="eu" and b.id~="plu"
    local tint=wet and 0xadbfb3 or b.color
    for j=1,26 do
        local a=rng()*6.28
        local y=(rng()-.5)*2.4
        local base=R(0,a,0)*R(y,0,rng()*2)
        for k=1,7 do
            local bump=base*R(.055*sin(k*2+j),.048*k,0)*C(0,0,79.85)
            local h=.28+rng()*1.28
            local color=M.c(tint):Lerp(M.c(0x30333b),rng()*.72)
            local peak=box(model,bump*R(.34,.21,.32),V(1+rng()*3,2+rng()*3,h),color,Enum.Material.Rock,"w")
            peak.CastShadow=false
        end
    end
    if not air then return end
    for j=1,19 do
        local lat=(rng()-.5)*2.74
        local axis=R(0,rng()*6.28,0)*R(lat,0,0)
        for i=1,8 do
            local swirl=i*.29
            local p=axis*R(.036*cos(swirl+j),i*.059,0)*C(0,0,81.2+rng()*.47)
            local fog=ball(model,p*R(0,0,sin(swirl)*.22),V(4+8*rng(),.9+2*rng(),.61),0xfff5eb,Enum.Material.SmoothPlastic,.49+rng()*.25)
            fog.CastShadow=false
        end
    end
end
local function planet(parent,b,detail)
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
        M.flare(globe,411,b.color,.19)
        for i=1,57 do
            local cf=R(0,i*2.4,0)*R(rand()*3.14,0,0)*C(0,0,80)
            local tip=ball(model,cf,V(15,4+rand()*13,rand()*3+1),i%2==1 and b.color or 0xffd3a9,neon,.39)
            if i%3==0 then M.flare(tip,63,b.color,.35) end
        end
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
    if detail and b.land then relief(model,b,rand) end
    if not star and not cold then
        for i=1,4 do
            ball(model,C(),162+i*2.3,b.id=="earth" and 0x409dff or b.color,neon,.948+i*.01)
        end
        ball(model,C(),164,b.id=="earth" and 0x44aeff or b.color,neon,.88)
        ball(model,C(),167,0xa1d6ff,neon,.956)
    end
    return model
end
function Space.new(parent,state,view)
    local menu=state.mode=="menu"
    local route=state.mode=="route"
    local b=A.bodies[menu and "earth" or state.body]
    local start=route and A.bodies[state.from]
    local launch=route and state.from==state.body
    local cross=route and start.gal~=b.gal
    local deep=route and state.duration>=600
    local sky=F.new(parent,b.seed+191)
    local ship=M.ship(parent,C(),menu)
    local unit=menu and 1 or .065
    if not menu then ship:ScaleTo(unit) end
    local body=b.kind~="hole" and planet(parent,b,not route) or nil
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
    local free=not menu and not route
    local bridge=M.group(parent,"Ponte")
    local nozzle={}
    local exhaust=M.group(parent,"Exaustão")
    if not menu then
        for _,sign in ipairs({1,-1}) do
            local rib=C(sign*3.36,.3,-4.7)*R(0,0,-sign*.36)
            box(bridge,rib,V(.29,6,.43),0x111e30,metal)
            box(bridge,rib*C(-sign*.15,0,.17),V(.034,5,.09),0x67f9ff,neon)
            box(bridge,C(sign*2.8,-2.72,-4.2)*R(-.25,0,sign*.28),V(3.8,1.95,2),0x172233,metal)
            for i=1,10 do
                box(bridge,C(sign*(1.65+i*.19),-2.36+.055*i,-3.21),V(.11,.11,.06),i>7 and 0xff9b46 or 0x7ae8ff,neon)
            end
            local beam=ball(exhaust,C(sign*2.16,.27,6),V(1,1,4),0x45ceff,neon,.23)
            table.insert(nozzle,{beam,sign})
        end
        box(bridge,C(0,-3,-4.7),V(5,1.4,1.5),0x0e1625,metal)
        for j=-7,7 do box(bridge,C(.112*j,-2.19,-4.66),V(.051,j==0 and .33 or .11,.06),0x7afaf2,neon) end
    end
    local center=C(0,4250,0)
    local nav,orient=nil,center
    local rel=V(0,0,-296)
    local mote={}
    if free then
        for i=1,52 do
            mote[i]={ball(parent,C(),random()*.063+.02,0x9bc7ff,neon,.5),random()*100,random()*100,random()*100}
        end
    end
    local shock={}
    if b.kind=="nova" and free then
        for i=1,3 do
            local q=M.group(parent,"Onda de choque")
            local tint=({0xff6128,0xffbd62,0x8d83ff})[i]
            for j=1,50 do
                local a=math.pi*2*j/50
                local p=ball(q,R(0,0,a)*C(0,50+random()*3,random()*10),V(9,random()*4+1,2),tint,neon,.24)
                M.flare(p,16,tint,.33)
            end
            shock[i]=q
        end
    end
    local flames={}
    if free and b.land then
        for i=1,26 do
            flames[i]=box(parent,C(),V(.08,.08,5+random()*10),i%3==0 and 0xffdd85 or 0xff5628,neon,nil,1)
        end
    end
    local sx,sy=0,0
    return function(cam,t,dt,f)
        if not menu and not f then return end
        local time=f and f.t or t
        local w=route and math.clamp(time/state.duration,0,1) or 0
        local speed=route and ease(.05,.35,w)*(1-ease(.68,.96,w)) or 0
        local blend=math.min(1,dt*9)
        local dx=f and (route and f.x or f.tx*.41) or 0
        local dy=f and (route and f.y or f.ty*.4) or 0
        sx=sx+(dx-sx)*blend sy=sy+(dy-sy)*blend
        local power=f and (route and (f.boost>0 and .88 or .11) or f.power) or 0
        local viewRot=R(0,view.yaw,0)*R(view.pitch,0,0)
        local shake=f and (.018*power+.081*f.plasma+.032*speed)*.22 or 0
        local base=center
        if route then base=center*C(sx*11,-sy*5.3,0) end
        local look=base*viewRot
        if route then look=look*R(.07,0,0) end
        local eye=menu and center or look*C(0,view.cockpit and 0 or view.zoom*unit*.21,view.cockpit and 0 or view.zoom*unit)
        eye=eye*C(shake*sin(53*t),shake*cos(62*t),0)*R(0,0,-sx*.05)
        cam.CameraType=Enum.CameraType.Scriptable
        cam.CFrame=eye cam.FieldOfView=menu and 57 or 68+speed*13+power*4
        cam.Focus=eye*C(0,0,-34)
        local focal=50/math.tan(math.rad(cam.FieldOfView)*.5)
        if free then
            local target=V(-f.px,-f.py,-f.pz)
            local l=math.min(1,dt*16)
            if not nav or not nav.started then rel=target nav={started=true} else rel=rel:Lerp(target,l) end
            local length=math.max(1.003,rel.Magnitude)
            local size=b.kind=="station" and 85 or b.kind=="nova" and 94 or 560
            local scale=math.min(size,695/math.max(1,length))
            local pos=rel*scale
            if length<1.19 and (pos-(eye.Position-center.Position)).Magnitude<scale*1.036 then
                eye=look*C(0,1,0)
                cam.CFrame=eye
            end
            local bodyFrame=center*C(pos)
            local ref=CFrame.lookAt(eye.Position,bodyFrame.Position)
            nav.aim=ref nav.pose=bodyFrame nav.scale=scale
            local far=scale/80
            if body and math.abs(far-(nav.lastScale or 1))>.003 then
                body:ScaleTo(math.max(.005,far)) nav.lastScale=far
            end
            for _,p in ipairs(mote) do
                p[1].CFrame=center*C((p[2]-f.px*80)%100-50,(p[3]-f.py*80)%100-50,(p[4]-f.pz*80)%100-50)
            end
            for i,p in ipairs(flames) do
                local a=i*2.39996
                local radius=2.9+sin(t*19+i)
                p.CFrame=look*C(cos(a)*radius,sin(a)*radius,-14+((t*61+i*3)%18))*R(.16*sin(a),.16*cos(a),0)
                p.Transparency=1-math.max(f.plasma,f.assist=="land" and math.max(0,1-(f.r-1)*3)*.32 or 0)*(.48+.34*sin(t*32+i))
            end
            for i,q in ipairs(shock) do
                local cycle=(time/9+.49-i*.035)%1
                q:ScaleTo(.38+cycle*8.4)
                q:PivotTo(bodyFrame*R(.41*(i-2),.19*sin(i),time*.21)*C(0,0,cycle*102))
            end
        end
        local gal
        if cross then
            local level=math.abs(.5-w)*2
            gal={factor=math.clamp((level-.09)*2.2,0,1.85),alpha=ease(.12,.27,w)*(1-ease(.75,.87,w)),
                tilt=-.39+.8*ease(.44,.56,w),x=11*sin(w*6),y=8}
        end
        if menu then gal={factor=.67,alpha=.59,tilt=-.54,x=-45,y=8} end
        sky(eye,focal,t,free and b or nil,f,gal,free and nav.aim or nil)
        local shipcf
        if menu then
            local wide=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)>1.25
            shipcf=eye*C(wide and 8 or 0,(wide and 1 or 10)+sin(t*.7)*.53,wide and -23 or -31)*R(.15,.58+math.sin(t*.26)*.23,-.31)
        else
            if power>.01 or route then orient=orient:Lerp(look*R(-dy*.31,-dx*.28,-dx*.59),blend) end
            shipcf=orient
        end
        local hidden=C(0,2140,0)
        local outside=not view.cockpit or menu
        ship:PivotTo(outside and shipcf or hidden)
        if not menu then
            bridge:PivotTo(outside and hidden or eye)
            exhaust:PivotTo(outside and shipcf or hidden)
            for _,p in ipairs(nozzle) do
                local length=1.3+power*(10+sin(t*46)) 
                p[1].Size=V(.92,.92,length)*unit
                p[1].CFrame=(outside and shipcf or hidden)*C(V(2.16*p[2],.27,4.78+length*.5)*unit)
            end
        end
        flash.CFrame=center*C(-113,47+math.sin(t*.2)*6,-138)
        if f and f.raiders then
            if not enemy then enemy=M.drone(parent,{kind="dart"}) end
            enemy:PivotTo(eye*C(13*sin(t*1.7),1+6*cos(t),-45)*R(0,pi,t))
        elseif enemy then enemy:Destroy() enemy=nil end
        if route then
            if depart then
                if w<.32 then
                    local a=ease(0,.32,w)
                    depart:ScaleTo(.009+.991*(1-a)^3)
                    depart:PivotTo(center*C(-13-349*a,-27,-296-283*a)*R(.2,time*.002,0))
                else depart:Destroy() depart=nil end
            end
            if f.gate then
                local z=24+111*f.gate
                gate:PivotTo(center*C(f.gateX*11,-f.gateY*5.3,24-z)*R(0,0,t))
            else gate:PivotTo(hidden) end
            for _,v in ipairs(stars) do
                local p=v[1]
                local len=((v[4]+time*.17)%1)
                p.CFrame=center*C(v[3]*cos(v[2]),v[3]*sin(v[2]),-159+len*153)
                p.Transparency=1-speed*(f.boost>0 and .51 or .035)
            end
        end
        if not body then return end
        local pose
        if menu then
            pose=cam.ViewportSize.X>1.25*cam.ViewportSize.Y and eye*C(112,-48,-150) or eye*C(22,99,-177)
        elseif launch then
            local a=ease(.04,1,w)
            local radius=530-450*a
            body:ScaleTo(radius/80)
            pose=center*R(-1.39*(1-a),0,0)*C(0,0,-radius*(1.05+2.65*a))
        elseif route then
            local u=ease(deep and .74 or .56,1,w)
            body:ScaleTo(.018+.982*u^3)
            pose=center*C((1-u)*34,0,-296-(1-u)*396)
        else
            pose=nav.pose
        end
        local tilt=b.kind=="pulsar" and time*1.65 or .17
        body:PivotTo(pose*R(0,0,tilt)*R(.12,time*.0038,0))
    end
end
return Space
