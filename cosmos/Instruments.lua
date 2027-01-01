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
    local dim,line,ink,lit,warn=0x040c13,0x40606a,0xdceaf0,0x72efd8,0xffbe73
    local mono=Enum.Font.Code
    local deck=anchor(frame(play,0,0,297,74,dim,.19,9),.5,1,0,-12)
    stroke(deck,line,.16)
    local dial=frame(deck,9,8,58,58,0x0a222a,.16,30)
    stroke(dial,lit,.54)
    for i=0,11 do
        local a=pi*i/6
        local tick=frame(dial,28+26*sin(a),27-26*cos(a),1,i%3==0 and 5 or 2,lit,.31)
        tick.Rotation=i*30
    end
    local ring=frame(dial,14,14,30,30,nil,1,16)
    stroke(ring,line,.45)
    frame(dial,28,12,1,34,line,.4)
    frame(dial,12,28,34,1,line,.4)
    txt(dial,20,17,18,21,"▲",10,ink,mono,true)
    local beacon=frame(dial,26,26,6,6,warn,0,4)
    local pro=frame(dial,25,25,8,8,dim,1,5)
    stroke(pro,lit,.04)
    local target=txt(deck,77,5,213,19,"",14,lit,mono)
    local dist=txt(deck,77,25,213,21,"",14,ink,mono)
    local heading=txt(deck,77,48,213,19,"",13,0xa4bcc9,mono)
    local upper=anchor(frame(play,0,0,332,40,dim,.33,9),1,0,-10,9)
    local map=btn(upper,0,0,64,40,"GPS",function() atlas() end,dim,14)
    local change=btn(upper,67,0,90,40,"Cabine",function() view.cockpit=not view.cockpit end,dim,13)
    local auto=btn(upper,160,0,104,40,"ÍRIS",function() view.toggle() end,dim,14)
    local menu=btn(upper,267,0,65,40,"•••",function() settings() end,dim,16)
    for _,button in ipairs({map,change,auto,menu}) do button.BackgroundTransparency=.45 end
    local readout=anchor(frame(play,0,0,288,43,dim,.46,6),0,0,11,51)
    local loc=txt(readout,9,1,270,20,"",14,ink,mono)
    local status=txt(readout,9,21,270,19,"",13,lit,mono)
    local symbol=anchor(frame(play,0,0,22,22,nil,1),.5,.5,0,0)
    for _,x in ipairs({0,15}) do frame(symbol,x,10,7,1,ink,.3) end
    frame(symbol,10,3,1,4,ink,.3) frame(symbol,10,14,1,4,ink,.3)
    local mark=frame(play,0,0,18,18,nil,1,2)
    mark.AnchorPoint=V(.5,.5) mark.Rotation=45
    local rim=stroke(mark,warn,.05)
    local flag=txt(play,0,0,150,19,"",13,warn,mono,true)
    flag.AnchorPoint=V(.5,0)
    local click=btn(deck,0,0,297,74,"",function() view.track=not view.track end,dim)
    click.BackgroundTransparency=1
    local items={deck,upper,readout,symbol,mark,flag}
    local current,fx,fy,fz,nx,ny,nz
    local self={}
    function self.hide()
        for _,v in ipairs(items) do v.Visible=false end
        current=nil
    end
    self.hide()
    function self.update(s,f,tick,portrait)
        for _,v in ipairs(items) do v.Visible=true end
        upper.Position=D(1,-10,0,portrait and 58 or 9)
        readout.Position=U(11,portrait and 108 or 52)
        deck.Position=D(.5,0,1,portrait and -179 or -12)
        auto.Visible=not f.inside and not f.wreck and not f.descent map.Visible=not f.inside and not f.wreck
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
        local high=(f.r-1)*S.radiusKm(b)
        local label=A.bodies[goal].name
        if f.raiders then
            local a,h=N.aim(f)
            fx,fy,fz=-sin(a)*cos(h),sin(h),-cos(a)*cos(h)
            label="Interceptor"
        end
        view.label=label
        target.Text=fmt("GPS  %s%s",label,view.track and "  •" or "")
        local near=b.land and f.r<1.35
        dist.Text=near and fmt("ALT  %.1f km   %+.2f km/s",high,f.vr*S.rate*S.radiusKm(b))
            or fmt("%s   %.2f u/s",distance(range),speed)
        view.data=dist.Text
        loc.Text=f.launch and (high<12 and "Decolagem" or high<100 and "Alta atmosfera" or "Inserção orbital") or region
        local lineText=fmt("ESC %d   %s",math.ceil(tick.hp),f.power>.01 and "PROPULSÃO" or "INÉRCIA")
        local alert=f.heat>20
        if f.launch then
            lineText=fmt("T+ %02d s    %s",math.floor(f.launch),b.name)
        elseif s.mode=="route" then
            local left=math.ceil(math.max(0,s.duration-(f.elapsed or 0))/math.max(1,f.boost))
            lineText=fmt("ÍRIS  %02d:%02d   %s",math.floor(left/60),left%60,label)
        elseif f.raiders then
            alert=f.alert
            lineText=fmt("ESC %d   %s",math.ceil(tick.hp),f.alert and "DESVIE AGORA" or "Alinhe a mira")
        elseif alert then lineText=fmt("CALOR %d%%   Afaste-se",math.floor(f.heat))
        elseif f.inside or f.wreck then
            loc.Text=f.inside and "Dentro do horizonte • ficção" or "Nave avariada"
            lineText="•••   /   Resgate quando quiser"
            dist.Text="SEM TELEMETRIA"
            auto.Visible=false map.Visible=false
        elseif f.descent then lineText="Descida  •  "..math.floor(f.descent*100).."%"
        elseif f.assist=="land" then lineText="Descida assistida"
        elseif f.assist=="orbit" then lineText="Circularizando"
        elseif f.assist=="brake" then lineText="Frenagem"
        elseif f.r<10 and not b.land then
            local ok,_,label2=Q.window(b,f)
            lineText=(b.kind=="hole" or b.kind=="quasar") and fmt("%.2f Rs   Relógio ×%.2f",f.r,1/math.max(.01,f.clock))
                or (ok and "Janela aberta" or label2)
        end
        status.Text=lineText status.TextColor3=M.c(alert and 0xff8059 or lit)
        change.Text=view.cockpit and "Externa" or "Cabine"
        auto.Text=f.auto and "ÍRIS  •  ON" or "ÍRIS"
        auto.TextColor3=M.c(f.auto and lit or ink)
    end
    function self.step(w,h)
        if not current then return end
        if view.track and not current.inside and not current.wreck and not (current.descent and current.descent>.68) then align(view,fx,fy,fz) end
        local x,y,z=projection(view,fx,fy,fz)
        local function dot(obj,x1,y1,z1,r)
            local k=math.max(.001,math.sqrt(x1*x1+y1*y1))
            local a=23*math.acos(math.clamp(z1,-1,1))/pi/k
            obj.Position=U(29-r+a*x1,29-r-a*y1)
        end
        dot(beacon,x,y,z,3)
        local a,b,c=projection(view,nx,ny,nz)
        dot(pro,a,b,c,4)
        local compass=math.floor(math.deg(-view.yaw)+.5)%360
        heading.Text=fmt("%03d°   %+.0f°   %s",compass,math.deg(view.pitch),view.track and "LIBERAR" or "CENTRAR")
        local k=h*.5/math.tan(math.rad(view.fov or 68)*.5)
        local xx,yy=k*x/math.max(z,.01),-k*y/math.max(z,.01)
        if z<0 and math.abs(xx)+math.abs(yy)<1 then xx=w end
        local scale=math.max(1,math.abs(xx)/(w*.5-57),math.abs(yy)/(h*.5-102))
        local mx,my=w*.5+xx/scale,h*.5+yy/scale
        mark.Position=U(mx,my) flag.Position=U(mx,my+13)
        mark.Visible=not current.inside and not current.wreck and not current.launch and (current.raiders~=nil or not view.track or z<.97)
        local lock=current.raiders and z>.982
        flag.Visible=mark.Visible and (current.raiders~=nil or scale>1)
        flag.Text=lock and "TRAVADO" or scale>1 and (x<0 and "‹  " or "  ›") or ""
        rim.Color=M.c(lock and lit or current.raiders and 0xff7556 or warn)
        mark.Rotation=current.raiders and 0 or 45
        symbol.Visible=not current.launch
    end
    return self
end
return Dials
