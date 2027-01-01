-- ÍBIS • the centre of the viewport belongs to the pilot.
local A=require(script.Parent:WaitForChild("Atlas"))
local S=require(script.Parent:WaitForChild("OrbitSim"))
local N=require(script.Parent:WaitForChild("Navigator"))
local Q=require(script.Parent:WaitForChild("Quest"))
local M=require(script.Parent:WaitForChild("Art"))
local V,U,D=Vector2.new,UDim2.fromOffset,UDim2.new
local fmt,pi,sin,cos=string.format,math.pi,math.sin,math.cos
local function distance(d)
    if d>=1000 then return fmt("%.1f mil u",d*.001) end
    return fmt("%.2f u",d)
end
local function align(view,x,y,z)
    view.yaw=math.atan2(-x,-z)
    view.pitch=math.atan2(y,math.sqrt(x*x+z*z))
    view.roll=0
end
local function projection(view,x,y,z)
    local cy,sy,cp,sp=cos(view.yaw),sin(view.yaw),cos(view.pitch),sin(view.pitch)
    local right=x*cy-z*sy
    local front=-x*sy-z*cy
    local up=y*cp-front*sp
    local cr,sr=cos(view.roll),sin(view.roll)
    return right*cr+up*sr,up*cr-right*sr,front*cp+y*sp
end
local Dials={}
function Dials.new(play,view,frame,btn,txt,stroke,anchor,atlas,settings)
    local dim,line,ink,lit,warn=0x050c14,0x456268,0xe1f1fa,0x78f2d6,0xffb765
    local mono=Enum.Font.Code
    local function read(f,x,y,w,h,n,col)
        local t=txt(f,x,y,w,h,"",n,col,mono)
        t.TextWrapped=false t.TextTruncate=Enum.TextTruncate.AtEnd
        return t
    end
    local deck=anchor(frame(play,0,0,252,60,dim,.25,7),.5,1,0,-9)
    deck.Name="Navegação"
    stroke(deck,line,.29)
    local dial=frame(deck,7,6,48,48,0x0a222a,.23,24)
    stroke(dial,lit,.6)
    for i=0,11 do
        local a=pi*i/6
        local tick=frame(dial,23.5+21*sin(a),23-21*cos(a),1,i%3==0 and 4 or 2,lit,.31)
        tick.Rotation=i*30
    end
    local ring=frame(dial,12,12,24,24,nil,1,12)
    stroke(ring,line,.45)
    frame(dial,23.5,9,1,30,line,.4)
    frame(dial,9,23.5,30,1,line,.4)
    txt(dial,15,13,18,21,"▲",10,ink,mono,true)
    local beacon=frame(dial,21,21,6,6,warn,0,4)
    local pro=frame(dial,20,20,8,8,dim,1,5)
    stroke(pro,lit,.04)
    local target=read(deck,64,3,182,17,14,lit)
    local dist=read(deck,64,21,182,18,13,ink)
    local heading=read(deck,64,39,182,17,12,0xb4cdda)
    local click=btn(deck,0,0,252,60,"",function() view.track=not view.track end,dim)
    click.BackgroundTransparency=1
    local upper=anchor(frame(play,0,0,263,42,dim,.28,8),1,0,-10,10)
    upper.Name="Comandos"
    stroke(upper,line,.53)
    local map=btn(upper,0,0,55,42,"GPS",function() atlas() end,dim,13)
    local change=btn(upper,56,0,77,42,"Cabine",function() view.cockpit=not view.cockpit end,dim,13)
    local auto=btn(upper,134,0,81,42,"ÍRIS",function() view.toggle() end,dim,13)
    btn(upper,216,0,47,42,"•••",function() settings() end,dim,15).BackgroundTransparency=.84
    for _,button in ipairs({map,change,auto}) do button.BackgroundTransparency=.84 end
    local stateLine=frame(upper,147,39,55,2,lit,0,1)
    local readout=anchor(frame(play,0,0,227,43,dim,.43,6),0,0,11,61)
    readout.Name="Telemetria"
    local edge=frame(readout,0,6,2,31,lit,.08,1)
    local loc=read(readout,10,2,210,19,13,ink)
    local status=read(readout,10,21,210,19,13,lit)
    local symbol=anchor(frame(play,0,0,20,20,nil,1),.5,.5,0,0)
    for _,x in ipairs({0,15}) do frame(symbol,x,10,5,1,ink,.23) end
    frame(symbol,10,3,1,4,ink,.3) frame(symbol,10,14,1,4,ink,.3)
    local mark=frame(play,0,0,12,12,nil,1,1)
    mark.AnchorPoint=V(.5,.5) mark.Rotation=45
    local rim=stroke(mark,warn,.1)
    local flag=txt(play,0,0,106,19,"",13,warn,mono,true)
    flag.AnchorPoint=V(.5,0)
    local items={deck,upper,readout,symbol,mark,flag}
    local current,fx,fy,fz,nx,ny,nz
    local self={}
    function self.hide()
        for _,v in ipairs(items) do v.Visible=false end
        current=nil
    end
    self.hide()
    function self.update(s,f,tick,portrait,top)
        upper.Visible=true readout.Visible=true deck.Visible=true
        upper.Position=D(1,-10,0,portrait and top or 10)
        readout.Position=U(11,portrait and top+52 or top)
        deck.Position=D(.5,0,1,portrait and -172 or -9)
        local compact=view.cockpit and not portrait
        deck.Size=U(compact and 62 or 252,60)
        click.Size=deck.Size
        target.Visible=not compact dist.Visible=not compact heading.Visible=not compact
        auto.Visible=not f.inside and not f.wreck and not f.descent
        map.Visible=not f.inside and not f.wreck
        stateLine.Visible=auto.Visible and f.auto==true
        local b=A.bodies[s.body]
        local goal=s.goal or s.body
        local p=N.points[s.body]
        local speed=f.speed*p.size*S.rate
        local x,y,z=N.world(s.body,f)
        local region=N.region(x,y,z)
        fx,fy,fz=N.vector(s.body,f,goal)
        local range=N.norm(fx,fy,fz)
        fx,fy,fz=N.unit(fx,fy,fz)
        nx,ny,nz=N.unit(f.vx,f.vy,f.vz)
        current=f
        local high=math.max(0,(f.r-1)*S.radiusKm(b))
        local label=A.bodies[goal].name
        if f.raiders then
            local a,h=N.aim(f)
            fx,fy,fz=-sin(a)*cos(h),sin(h),-cos(a)*cos(h)
            label="Interceptor"
        end
        view.label=label
        target.Text=fmt("GPS  %s",label)
        local near=b.land and f.r<1.35
        dist.Text=near and fmt("ALT %.1f km  %+.2f km/s",high,f.vr*S.rate*S.radiusKm(b))
            or fmt("%s   %.2f u/s",distance(range),speed)
        loc.Text=f.launch and (high<12 and "Decolagem" or high<100 and "Alta atmosfera" or "Inserção orbital") or region
        local info=fmt("ESC %d   %s",math.ceil(tick.hp),f.power>.01 and "PROPULSÃO" or "INÉRCIA")
        local alert=f.heat>20
        if f.inside or f.wreck then
            loc.Text=f.inside and "Além do horizonte • ficção" or "Nave avariada"
            info="Resgate pelo menu •••"
            dist.Text="SEM TELEMETRIA"
            alert=true
        elseif f.launch then
            info=fmt("T+ %02d s    %s",math.floor(f.launch),b.name)
        elseif s.mode=="route" then
            local left=math.ceil(math.max(0,s.duration-(f.elapsed or 0))/math.max(1,f.boost))
            info=fmt("ÍRIS  %02d:%02d   %s",math.floor(left/60),left%60,label)
        elseif f.raiders then
            alert=f.alert
            info=fmt("ESC %d   %s",math.ceil(tick.hp),f.alert and "DESVIE AGORA" or "Alinhe a mira")
        elseif alert then info=fmt("CALOR %d%%   Afaste-se",math.floor(f.heat))
        elseif f.descent then info="Descida  •  "..math.floor(f.descent*100).."%"
        elseif f.assist=="land" then info="Descida assistida"
        elseif f.assist=="orbit" then info="Circularizando"
        elseif f.assist=="brake" then info="Frenagem"
        elseif f.r<=10 and not b.land then
            local ok,_,label2=Q.window(b,f)
            if b.kind=="hole" or b.kind=="quasar" then
                alert=f.r<3
                info=fmt("%.2f Rs   %s",f.r,alert and "RISCO DE CAPTURA" or fmt("Relógio ×%.2f",1/math.max(.01,f.clock)))
                if not alert and not s.d.done[b.id] and not ok then loc.Text="Sonda   /   "..label2 end
            elseif not s.d.done[b.id] then
                info=ok and "Janela aberta" or label2
            end
        end
        view.data=dist.Text
        status.Text=info status.TextColor3=M.c(alert and 0xff865d or lit)
        edge.BackgroundColor3=status.TextColor3
        change.Text=view.cockpit and "Externa" or "Cabine"
        auto.Text=f.auto and "ÍRIS ON" or "ÍRIS"
        auto.TextColor3=M.c(f.auto and lit or ink)
    end
    function self.step(w,h)
        if not current then return end
        local lost=current.inside or current.wreck
        if view.track and not lost and not view.dragging and not (current.descent and current.descent>.68) then align(view,fx,fy,fz) end
        local x,y,z=projection(view,fx,fy,fz)
        local function dot(obj,x1,y1,z1,r)
            local k=math.sqrt(x1*x1+y1*y1)
            if k<.0001 then x1,y1,k=1,0,1 end
            local a=19*math.acos(math.clamp(z1,-1,1))/pi/k
            obj.Position=U(24-r+a*x1,24-r-a*y1)
            if obj==beacon then view.gpsX=a*x1*.018 view.gpsY=a*y1*.018 end
        end
        dot(beacon,x,y,z,3)
        local a,b,c=projection(view,nx,ny,nz)
        dot(pro,a,b,c,4)
        pro.Visible=current.speed>.00001 and not lost
        beacon.Visible=not lost
        local compass=math.floor(math.deg(-view.yaw)+.5)%360
        heading.Text=lost and "SINAL PERDIDO" or fmt("%03d°   %+.0f°   %s",compass,math.deg(view.pitch),view.track and "LIBERAR" or "CENTRAR")
        local k=h*.5/math.tan(math.rad(view.fov or 68)*.5)
        local xx,yy=k*x/math.max(z,.01),-k*y/math.max(z,.01)
        if z<0 and math.abs(xx)+math.abs(yy)<1 then xx=w end
        local scale=math.max(1,math.abs(xx)/math.max(1,w*.5-52),math.abs(yy)/math.max(1,h*.5-94))
        local mx,my=w*.5+xx/scale,h*.5+yy/scale
        mark.Position=U(mx,my) flag.Position=U(mx,my+10)
        local fighting=current.raiders~=nil
        local overShip=not view.cockpit and math.abs(xx)<h*.12 and yy>-4 and yy<h*.17
        mark.Visible=not lost and not current.launch and (fighting or (not view.track and z<.997 and not overShip))
        local lock=fighting and z>.982
        flag.Visible=mark.Visible and (lock or scale>1)
        flag.Text=lock and "TRAVADO" or scale>1 and (x<0 and "‹" or "›") or ""
        rim.Color=M.c(lock and lit or fighting and 0xff7556 or warn)
        mark.Rotation=fighting and 0 or 45
        symbol.Visible=not current.launch and not lost and (fighting or view.drive==true or view.dragging==true)
    end
    return self
end
return Dials
