local A=require(script.Parent:WaitForChild("Atlas"))
local M=require(script.Parent:WaitForChild("Art"))
local F=require(script.Parent:WaitForChild("Field"))
local N=require(script.Parent:WaitForChild("Navigator"))
local P=require(script.Parent:WaitForChild("Phenomena"))
local Sim=require(script.Parent:WaitForChild("OrbitSim"))
local Cabin=require(script.Parent:WaitForChild("Cabin"))
local Land=require(script.Parent:WaitForChild("Land"))
local Ibis=require(script.Parent:WaitForChild("Ibis"))
local Sky=require(script.Parent:WaitForChild("Stratosphere"))
local Space={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local min,max,abs=math.min,math.max,math.abs
local box,ball=M.box,M.ball
local neon,metal=Enum.Material.Neon,Enum.Material.Metal
local function ease(a,b,t) return N.smooth((t-a)/(b-a)) end
local function skyMap(parent)
    -- The points of light are actual chart entries projected onto a shell.
    -- Keep them in the same inertial frame as the active high-detail object.
    local cache={}
    local last=0
    return function(eye,t,id,f,near)
        if t-last<.073 then return end
        last=t
        local x,y,z=N.world(id,f)
        for _,key in ipairs(A.ids) do
            local q=N.points[key]
            local dx,dy,dz=q.x-x,q.y-y,q.z-z
            local length=N.norm(dx,dy,dz)
            local b=A.bodies[key]
            local star=b.kind=="star" or b.kind=="giant" or b.kind=="nova" or b.kind=="pulsar"
            local d=2240*q.size/max(.5,length)
            local show=(not near or key~=id) and (d>.48 or star and length<115000)
            if show then
                local item=cache[key]
                if not item then
                    item=ball(parent,C(),1,star and (key=="sun" and 0xffe4be or b.color) or b.color,star and neon or Enum.Material.SmoothPlastic)
                    cache[key]=item
                end
                item.CFrame=C(eye.Position+V(dx,dy,dz)*(1120/max(.001,length)))
                local size=math.clamp(d,.83,104)
                item.Size=V(size,size,size)
                if star then item.Transparency=.65*ease(17000,124000,length) end
            elseif cache[key] then cache[key]:Destroy() cache[key]=nil end
        end
    end
end
local function galaxy(parent)
    -- Arm geometry is fixed in galactic coordinates. Fading into the halo
    -- reveals the disk behind the ship, even when no course is selected.
    local rng=A.rand(373)
    local groups={}
    for gi,d in ipairs(N.disks) do
        local g=M.group(parent,d.name)
        for i=1,202 do
            local r=(rng()^.91)*.96+.01
            local a=2.77*math.log(r)+pi*(i%2)+.46*(rng()+rng()-1)
            local h=.15*(rng()-.5)*(.96-r)
            local col=i%7==0 and 0xffddb5 or r<.22 and 0xffefdc or i%2==0 and 0x799eff or 0xb2cafa
            local q=ball(g,C(90*r*cos(a),90*h,90*r*sin(a)),.41+rng()*.71,col,neon,.21+rng()*.44)
            if i%4==0 then
                M.flare(q,15+rng()*23,i%9==0 and 0xff9883 or col,.77+.165*rng())
            end
        end
        for i=1,8 do ball(g,C(),V(i*3.3,i*1.54,i*3.3),0xffdbb1,neon,.59+.047*i) end
        groups[gi]={g=g,scale=1}
    end
    local stamp=0
    return function(eye,id,f,t)
        if t<stamp then return end
        stamp=t+.12
        local x,y,z=N.world(id,f)
        for gi,d in ipairs(N.disks) do
            local a,b,c=d.x-x,d.y-y,d.z-z
            local r=N.norm(a,b,c)
            local loc=groups[gi]
            local u=math.sqrt((a*a+c*c)/d.r^2+(b/d.h)^2)
            if u>.7 and r>1 then
                local scale=math.clamp(915*d.r/r/90,.04,4.55)
                if abs(scale-loc.scale)>loc.scale*.006 then loc.g:ScaleTo(scale) loc.scale=scale end
                local target=eye.Position+V(a,b,c)*(1320/r)
                loc.g:PivotTo(C(target)*R(gi*.124,0,gi*.082))
            else loc.g:PivotTo(C(0,-340,0)) end
        end
    end
end
local function engines(parent)
    local nozzles={}
    for _,sign in ipairs({-1,1}) do
        local obj=box(parent,C(),V(.06,.06,.06),0,nil,nil,1)
        local strands={}
        for j=1,3 do
            strands[j]=P.beam(obj,V(),V(0,0,6),1,3,({0xeaffff,0x48ccff,0x2861ff})[j],({.02,.3,.74})[j])
        end
        local smoke=M.dust(obj,0xe8e7df,1,0,1)
        smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
        smoke.EmissionDirection=Enum.NormalId.Back smoke.LightEmission=.23
        smoke.Lifetime=NumberRange.new(.43,1.04) smoke.SpreadAngle=Vector2.new(6,6)
        local flare=M.new("BillboardGui",obj,{LightInfluence=0,AlwaysOnTop=false,Active=false})
        local core=M.new("ImageLabel",flare,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),
            Image="rbxasset://textures/particles/smoke_main.dds",ImageColor3=M.c(0xffe0a6)})
        local lamp=M.new("PointLight",obj,{Range=5,Color=M.c(0x8defff),Brightness=.63,Shadows=false})
        nozzles[#nozzles+1]={obj,sign,strands,lamp,smoke,flare,core}
    end
    return function(pose,f,t,unit,ground,high,b)
        local up=f.launch and 1-ease(.004,.092,high) or f.descent and 1-ease(.2,6,high) or 0
        local p=f.power
        for _,set in ipairs(nozzles) do
            local q=set[1]
            q.CFrame=pose*C(set[2]*2.16*unit,.27*unit,4.76*unit)*R(1.48*up,0,0)
            local fumes=Sim.air(b,f.r)*p
            local exhaust=set[5]
            if set.scale~=unit then
                exhaust.Speed=NumberRange.new(12*unit,22*unit)
                exhaust.Size=NumberSequence.new(.83*unit,4.48*unit)
                set[6].Size=UDim2.fromScale(14.5*unit,1.8*unit)
                set.scale=unit
            end
            exhaust.Rate=37*fumes
            set[6].Enabled=fumes>.05
            set[7].ImageTransparency=1-.85*fumes
            set[4].Range=min(24,unit*6)
            set[4].Brightness=.24+p*1.06
            for j,beam in ipairs(set[3]) do
                local length=(.41+p*(10+2*j+1.5*sin(t*22+j)))*unit
                beam.Enabled=p>.005
                beam.Attachment1.Position=V(0,0,length)
                beam.Width0=unit*(.31+.36*j) beam.Width1=unit*(.11+.39*j)*(.5+p)
            end
        end
    end
end
local function padView(parent,b,s)
    local localWorld=M.new("Folder",parent,{Name="Plataforma"})
    local land=Land.new(localWorld,b,s.origin)
    land.refresh(s.d,true)
    for i=1,8 do land.stream(V(0,58,0),{}) end
    local m=box(localWorld,C(s.origin+V(0,56,3)),V(6,.5,5),0,nil,nil,1)
    local dust=M.dust(m,0xbbbdad,17,0,3)
    dust.Texture="rbxasset://textures/particles/smoke_main.dds"
    dust.SpreadAngle=Vector2.new(75,75) dust.LightEmission=.04
    local function drop() land.dispose() localWorld:Destroy() end
    return function(high,power,t)
        land.sky(t)
        dust.Rate=power*86*(1-ease(0,.1,high))
    end,drop
end
local function tunnel(parent)
    local lines={}
    -- An artist's interior. Keep the default daytime Roblox sky out of view.
    for i=1,6 do
        local q=i==5 and R(pi/2,0,0) or i==6 and R(-pi/2,0,0) or R(0,(i-1)*pi/2,0)
        box(parent,C(0,8200,0)*q*C(0,0,-260),V(522,522,1),0x03010b,neon)
    end
    local rand=A.rand(912)
    for i=1,82 do
        local angle=rand()*pi*2
        local q=box(parent,C(),V(.05,.05,1),i%6==0 and 0xffbd82 or 0x819bff,neon)
        lines[i]={q,angle,rand(),rand()}
    end
    return function(frame,t)
        for i,star in ipairs(lines) do
            local phase=(t*.09+star[3])%1
            local angle=star[2]+t*.28+phase*1.82
            local r=4+phase*46+star[4]*8
            star[1].CFrame=frame*C(cos(angle)*r,sin(angle)*r,-80+phase*88)*R(.7*sin(angle),-.7*cos(angle),angle)
            star[1].Size=V(.035,.035,1+phase^2*13)
            star[1].Transparency=.95-.72*sin(phase*pi)
        end
    end
end
function Space.new(parent,state,view,environment)
    local menu=state.mode=="menu"
    local ship=Ibis.new(parent,C(),menu and "menu" or "flight")
    local fire=not menu and engines(parent)
    local bridge,cockpit=nil,nil
    local center=C(0,8200,0)
    local hidden=C(0,-350,0)
    local celestial,sky,stars,disks,body,detailed,group,foe,tube
    local orient=R(0,0,0)
    local pad,disposePad,oldSize,previousId
    local smoothed,smoothedR,landing,groundTime
    local skyStep,dropAir,skyKey
    local trail={}
    local function prepareSky()
        if celestial then return end
        celestial=M.new("Folder",parent,{Name="Firmamento"})
        sky=F.new(celestial,191)
        if not menu then stars=skyMap(celestial) disks=galaxy(celestial) end
    end
    local function clearBody()
        if group then group:Destroy() group=nil end
        body=nil detailed=nil
    end
    local function spawn(b)
        if detailed==b.id then return end
        clearBody()
        group=M.new("Folder",celestial,{Name=b.name})
        detailed=b.id body=P.new(group,b)
    end
    local preview={r=2.06,px=0,py=0,pz=2.06,t=0,theta=0}
    return function(cam,t,dt,f,s)
        if not menu and not f then return end
        s=s or state
        local b=A.bodies[menu and "earth" or s.body]
        cam.CameraType=Enum.CameraType.Scriptable
        if menu then
            prepareSky() spawn(b)
            cam.CFrame=center cam.FieldOfView=57 cam.Focus=center*C(0,0,-30)
            local wide=cam.ViewportSize.X>1.25*cam.ViewportSize.Y
            local pos=wide and center*C(121,-51,-162) or center*C(16,107,-174)
            body(center,pos,105,t,preview)
            ship:PivotTo(center*C(wide and 8 or 0,(wide and 1 or 10)+.34*sin(.64*t),wide and -23 or -32)*R(.15,.58+.22*sin(.25*t),-.31))
            sky(center,92,t,nil,nil,nil,nil)
            return
        end
        local high=b.land and max(0,(f.r-1)*Sim.radiusKm(b)) or 1e6
        local low=s.launch==true and high<2.1 and b.land and not f.inside
        local veil=s.launch and (ease(.72,1.94,high)*(1-ease(2.34,6.6,high))) or 0
        if environment then environment(b,low,high,veil,f) end
        if low and not pad then
            pad,disposePad=padView(parent,b,s)
            if f.descent and not view.dragging then
                -- Orient the pad frame on the tangent below the ship while
                -- cloud cover hides the change of scale. A drag still wins.
                view.track=false view.pitch=-1.14 view.yaw=0 view.roll=0
                landing=view.pitch groundTime=t
            end
        end
        if low and landing then
            if view.dragging or abs(view.pitch-landing)>.0001 then landing=nil
            else
                landing=-1.14+.89*ease(0,7,t-groundTime)
                view.pitch=landing
            end
        end
        if not low and pad then disposePad() pad=nil disposePad=nil end
        if not low and not f.inside then prepareSky() end
        if pad then pad(high,f.power,t) end
        local position=low and C(s.origin+V(0,Ibis.height+high*310,0)) or center
        local unit=low and Ibis.scale or .071
        if oldSize~=unit then ship:ScaleTo(unit) oldSize=unit end
        local attitude=R(0,view.yaw,0)*R(view.pitch,0,0)*R(0,0,view.roll or 0)
        local blend=1-math.exp(-dt*7)
        local thrust=view.drive
        if f.launch then
            -- Rotate from vertical lift into the forward burn. The launch
            -- angle follows altitude rather than camera gestures.
            local nose=1.44*ease(.004,.092,high)*(1-ease(.35,.97,f.launch/N.ascent))
            orient=R(nose,0,.075*sin(pi*f.launch/N.ascent))
        elseif f.descent then
            local down=R(-.06,0,0)
            if not low then down=CFrame.lookAt(V(),V(-f.px,-f.py,-f.pz)) end
            orient=orient:Lerp(down,blend)
        elseif thrust then
            orient=orient:Lerp(attitude*R(0,0,-.29*(view.side or 0)),blend)
        elseif f.auto and f.speed>.01 then
            orient=orient:Lerp(CFrame.lookAt(V(),V(f.vx,f.vy,f.vz)),blend)
        end
        local cockpitMode=view.cockpit
        local speed=N.points[b.id].size*f.speed*Sim.rate
        local shake=(.042*f.power+.24*f.plasma+(f.inside and .09 or 0))*unit
        local offset=C(shake*sin(58*t),shake*cos(47*t),0)
        -- Keep the ship in front of the nearest planet projection, even
        -- when a pinch is held as the terrain changes scale.
        local effective=low and min(120,view.zoom) or min(265,view.zoom)
        local zoom=effective*unit
        local eye=position*attitude*(cockpitMode and C() or C(0,zoom*.102,zoom))*offset
        if low and eye.Position.Y<s.origin.Y+58 then
            eye=C(0,s.origin.Y+58-eye.Position.Y,0)*eye
        end
        if view.jolt then
            local a=math.clamp((t-view.jolt)/.61,0,1)
            eye=eye*R(0,0,.173*sin(a*pi*2)*(1-a))
        end
        cam.CFrame=eye cam.Focus=eye*C(0,0,-32)
        view.fov=67+3.5*f.power+6*ease(2,240,speed)
        cam.FieldOfView=view.fov
        local shipPose=position*orient
        ship:PivotTo(cockpitMode and hidden or shipPose)
        fire(cockpitMode and hidden or shipPose,f,t,unit,low,high,b)
        if cockpitMode then
            if not bridge then
                bridge=M.new("Folder",parent,{Name="Cabine"})
                cockpit=Cabin.new(bridge)
            end
            cockpit(eye*R(.007*sin(2*t),0,-.024*(view.side or 0)),view,f,t)
        elseif bridge then bridge:Destroy() bridge=nil cockpit=nil end
        if f.plasma>.01 then
            for j=1,22 do
                if not trail[j] then
                    trail[j]=box(parent,C(),V(.022,.027,3+j%6),j%4==0 and 0xffdf7c or 0xff6521,neon,nil,1)
                end
                local a=j*2.4
                trail[j].CFrame=eye*C(3.9*cos(a),2.37*sin(a),-9+(j*.83+t*10)%11)*R(.17*sin(a),-.2*cos(a),0)
                trail[j].Transparency=1-f.plasma*(.48+.27*sin(t*11+j))
            end
        elseif #trail>0 then
            for _,v in ipairs(trail) do v:Destroy() end
            trail={}
        end
        local hazy=not low and b.land and high<680 and Sim.air(b,1)>.1
        if skyStep and (not hazy or skyKey~=b.id) then dropAir() skyStep=nil end
        if hazy then
            if not skyStep then skyStep,dropAir=Sky.new(parent,b) skyKey=b.id end
            skyStep(eye,high,f,t)
        end
        if low or f.inside then
            if celestial then
                clearBody()
                celestial:Destroy() celestial=nil sky=nil stars=nil disks=nil
            end
            if f.inside then
                if not tube then tube=tunnel(parent) end
                tube(eye,f.inside)
            end
            return
        end
        local x,y,z=N.world(b.id,f)
        local _,gal=N.region(x,y,z)
        local aim=V(-f.px,-f.py,-f.pz)
        -- Interpolate network samples without dragging a camera across a
        -- reference-frame change or across the centre of a black hole.
        if previousId~=b.id or f.inside or not smoothed then smoothed=aim smoothedR=f.r end
        previousId=b.id
        smoothed=smoothed:Lerp(aim,1-math.exp(-dt*19))
        smoothedR=smoothedR+(f.r-smoothedR)*(1-math.exp(-dt*19))
        local r=max(1.00005,smoothedR)
        local radius=min(530,702/r)
        if b.kind=="pulsar" or b.kind=="magnetar" or b.kind=="station" or b.kind=="belt" then radius=min(93,radius) end
        if b.kind=="nova" then radius=min(84,radius) end
        local target=eye.Position+smoothed*(radius*r/max(.00001,smoothed.Magnitude))
        local pose=C(target)
        local ref=CFrame.lookAt(eye.Position,target)
        local near=r<44 and not f.inside
        if near then
            spawn(b)
            body(eye,pose,radius,f.t,f)
        elseif body then clearBody() end
        stars(eye,t,b.id,f,near)
        disks(eye,b.id,f,t)
        local focal=50/math.tan(math.rad(cam.FieldOfView)*.5)
        sky(eye,focal,t,b,f,gal==0 and {inside=false} or nil,ref)
        if f.raiders then
            if not foe then foe=M.drone(parent,{kind="dart"}) end
            local yaw,pitch=N.aim(f)
            local enemy=C(eye.Position)*R(0,yaw,0)*R(pitch,0,0)*C(0,0,-37-9*cos(f.duel or 0))*R(.16,pi,t*.86)
            foe:PivotTo(enemy)
            view.enemy=enemy.Position
        elseif foe then foe:Destroy() foe=nil view.enemy=nil end
    end
end
return Space
