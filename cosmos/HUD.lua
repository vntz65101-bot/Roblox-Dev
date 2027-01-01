local A=require(script.Parent:WaitForChild("Atlas"))
local Sim=require(script.Parent:WaitForChild("OrbitSim"))
local Q=require(script.Parent:WaitForChild("Quest"))
local M=require(script.Parent:WaitForChild("Art"))
local UIS=game:GetService("UserInputService")
local U,P,D,V=UDim2.fromOffset,UDim2.fromScale,UDim2.new,Vector2.new
local c,new=M.c,M.new
local dark,deck,pale,soft,muted,ice,amber,red=0x060e1d,0x15293d,0xeff7ff,0xadc5d9,0x385168,0x77f6de,0xffbd69,0xff7773
local bold,reg,mono=Enum.Font.GothamBold,Enum.Font.Gotham,Enum.Font.Code
local fmt=string.format
local HUD={}
local function frame(parent,x,y,w,h,col,alpha,round)
    local f=new("Frame",parent,{Position=U(x,y),Size=U(w,h),BackgroundColor3=c(col or dark),
        BackgroundTransparency=alpha or 0,BorderSizePixel=0})
    if round then new("UICorner",f,{CornerRadius=UDim.new(0,round)}) end
    return f
end
local function full(parent,color,trans)
    local f=frame(parent,0,0,0,0,color,trans)
    f.Size=P(1,1)
    return f
end
local function stroke(f,color,tr)
    return new("UIStroke",f,{Thickness=1,Color=c(color),Transparency=tr or .52,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function txt(f,x,y,w,h,v,n,col,font,mid)
    return new("TextLabel",f,{Size=U(w,h),Position=U(x,y),BackgroundTransparency=1,Font=font or reg,
        TextColor3=c(col or pale),TextSize=n,Text=v,TextWrapped=true,
        TextXAlignment=mid and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left})
end
local function style(b,color,ink)
    b.TextColor3=c(ink or (color==ice or color==amber) and dark or pale)
    b.BackgroundColor3=c(color or deck)
end
local function btn(parent,x,y,w,h,v,call,col,n)
    local b=new("TextButton",parent,{Position=U(x,y),Size=U(w,h),Font=bold,TextSize=n or 14,
        BorderSizePixel=0,Text=v,TextWrapped=true,AutoButtonColor=true})
    new("UICorner",b,{CornerRadius=UDim.new(0,9)})
    stroke(b,pale,.85)
    style(b,col)
    if call then b.Activated:Connect(call) end
    return b
end
local function anchor(f,ax,ay,x,y)
    f.AnchorPoint=V(ax,ay) f.Position=D(ax,x,ay,y)
    return f
end
local function bar(f,x,y,w,col)
    local a=frame(f,x,y,w,4,muted,.12,2)
    local b=full(a,col,0)
    new("UICorner",b,{CornerRadius=UDim.new(0,2)})
    return function(v,t)
        b.Size=P(math.clamp(v,0,1),1)
        b.BackgroundColor3=c(t or (v<.22 and red or col))
    end
end
local function gradient(node)
    local k=NumberSequenceKeypoint.new
    new("UIGradient",node,{Transparency=NumberSequence.new({k(0,.02),k(.35,.16),k(.78,.91),k(1,1)})})
end
local function count(d)
    return fmt("%d liga    /    %d quartzo    /    %d células",d.inv[1],d.inv[2],d.inv[3])
end
function HUD.new(pg,send,music)
    local gui=new("ScreenGui",pg,{Name="Limiar",ResetOnSpawn=false,DisplayOrder=8,
        ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local root=full(gui,nil,1)
    local sc=new("UIScale",root,{Scale=1})
    local self={}
    local s,b,d,target,action,focus,now,flight
    local diff=2
    local hasSound=true
    local portrait=false
    local page,back,atlas,admin,workshop,book,close,settings
    local held={}
    local function reset() table.clear(held) end
    local function press(o,op)
        if o.UserInputType==Enum.UserInputType.Touch or o.UserInputType==Enum.UserInputType.MouseButton1 then held[o]=op end
    end
    local function hold(obj,op)
        obj.InputBegan:Connect(function(o) press(o,op) end)
        obj.MouseLeave:Connect(function()
            for key,k in pairs(held) do
                if k==op and key.UserInputType==Enum.UserInputType.MouseButton1 then held[key]=nil end
            end
        end)
    end
    local menu=full(root,nil,1)
    menu.Visible=false
    local shade=full(menu,dark,0) gradient(shade)
    local intro=anchor(frame(menu,0,0,350,312,nil,1),0,.5,48,14)
    frame(intro,1,7,23,2,amber)
    txt(intro,34,0,310,17,"P R O G R A M A    /    Í B I S",13,amber,mono)
    txt(intro,-3,21,350,68,"L I M I A R",56,pale,bold)
    local premise=txt(intro,1,91,336,47,"O rádio captou um pedido de socorro.\nA voz é sua. A data é de amanhã.",16,soft,reg)
    local reason=txt(intro,1,149,344,18,"",13,ice,mono)
    local options={}
    local function choose(i)
        diff=i
        reason.Text=({"01    /    Dano menor e quatro sinais","02    /    Dano padrão e cinco sinais","03    /    Dano elevado e seis sinais"})[i]
        for j,v in ipairs(options) do style(v,i==j and pale or deck,i==j and dark or soft) end
    end
    for i,v in ipairs(A.difficulties) do
        options[i]=btn(intro,(i-1)*114,177,107,39,v,function() choose(i) end)
    end
    local start=btn(intro,0,226,335,49,"INICIAR EXPEDIÇÃO    →",function() send("begin",diff) end,ice,16)
    local save=txt(intro,1,283,348,20,"",13,soft,mono)
    local orbitTag=anchor(frame(menu,0,0,211,51,dark,.34,8),1,.5,-23,98)
    frame(orbitTag,0,8,2,34,ice)
    txt(orbitTag,13,5,193,21,"TERRA    /    SOL  03",14,pale,bold)
    txt(orbitTag,13,25,195,21,"ÍBIS   •   ÓRBITA DE ESPERA",12,ice,mono)
    local menuButtons=anchor(frame(menu,0,0,202,43,nil,1),1,1,-17,-18)
    local labStart=btn(menuButtons,0,0,99,42,"ADM",function() send("admin","open") end,amber)
    local sound
    sound=btn(menuButtons,107,0,95,42,"Som  •  on",function()
        hasSound=not music.mute()
        sound.Text=hasSound and "Som  •  on" or "Som  •  off"
    end)
    local play=full(root,nil,1)
    play.Visible=false
    local HUDbar=frame(play,10,49,251,96,dark,.15,12)
    stroke(HUDbar,soft,.78)
    local title=txt(HUDbar,12,5,230,21,"",14,ice,bold)
    local quest=txt(HUDbar,12,26,230,37,"",14,pale)
    local vitals=txt(HUDbar,12,62,232,20,"",13,soft,mono)
    local hp=bar(HUDbar,12,84,105,ice)
    local reserve=bar(HUDbar,125,84,113,amber)
    local nav=anchor(frame(play,0,0,322,42,nil,1),1,0,-10,12)
    local aBtn=btn(nav,0,0,56,41,"ADM",function() admin() end,amber,13)
    local depot=btn(nav,63,0,66,41,"Base",function() workshop() end)
    btn(nav,136,0,65,41,"Atlas",function() atlas() end)
    btn(nav,208,0,63,41,"Diário",function() book() end)
    btn(nav,278,0,44,41,"•••",function() settings() end)
    local info=anchor(frame(play,0,0,218,44,dark,.19,9),1,0,-10,61)
    local location=txt(info,4,3,210,19,"",14,pale,bold,true)
    local sub=txt(info,3,21,212,18,"",13,ice,mono,true)
    local mark=frame(play,0,0,162,31,dark,.15,8)
    mark.AnchorPoint=V(.5,1)
    stroke(mark,amber,.35)
    local marker=txt(mark,1,0,160,31,"",13,amber,bold,true)
    local fire=anchor(btn(play,0,0,96,52,"PULSO",nil,0x9d4139,15),1,1,-20,-124)
    hold(fire,"fire")
    local dash=anchor(btn(play,0,0,94,44,"Esquivar",function() send("dash") end,deck),1,1,-122,-70)
    local function use()
        if action=="build" then workshop()
        elseif action=="atlas" then atlas()
        elseif action=="fast" then send("fast")
        elseif action then
            if s.mode=="orbit" and b.land then self.view.track=true end
            send("use",target)
        end
    end
    local take=anchor(btn(play,0,0,202,50,"",use,ice,15),.5,1,0,-22)
    local stabilizer=anchor(btn(play,0,0,130,48,"Estabilizar",function() send("hold") end,deck),1,1,-19,-23)
    local pilot=anchor(frame(play,0,0,124,124,dark,.62,62),0,1,33,-29)
    stroke(pilot,ice,.42)
    local inner=frame(pilot,21,21,82,82,dark,1,41)
    stroke(inner,soft,.73)
    local stick=frame(pilot,38,38,48,48,ice,.29,24)
    stroke(stick,ice,.16)
    local view={yaw=0,pitch=0,zoom=56,cockpit=false}
    self.view=view
    local lastTouch=0
    local function wake()
        lastTouch=os.clock()
        if s and (s.mode=="orbit" or s.mode=="route") then play.Visible=true end
    end
    UIS.InputBegan:Connect(wake)
    local joy,look,pinch,lastX,lastY,span
    local jx,jy=0,0
    local function release()
        joy=nil look=nil pinch=nil jx=0 jy=0 stick.Position=U(38,38)
    end
    local cockpit=anchor(btn(play,0,0,76,36,"Cabine",function()
        view.cockpit=not view.cockpit
    end,deck,13),1,0,-12,116)
    local center=anchor(btn(play,0,0,80,36,"Mirar",function()
        view.track=not view.track
    end,deck,13),1,0,-94,116)
    local auto=anchor(btn(play,0,0,92,36,"Piloto",function() send("pilot") end,deck,13),1,0,-182,116)
    local brake=anchor(btn(play,0,0,89,40,"Frear",function() send("brake") end,deck,13),1,1,-19,-78)
    local function move(p)
        local dx=(p.X-pilot.AbsolutePosition.X-pilot.AbsoluteSize.X*.5)/(45*sc.Scale)
        local dy=(p.Y-pilot.AbsolutePosition.Y-pilot.AbsoluteSize.Y*.5)/(45*sc.Scale)
        local n=math.sqrt(dx*dx+dy*dy)
        jx=dx/math.max(1,n) jy=dy/math.max(1,n)
        if n<.11 then jx=0 jy=0 end
        stick.Position=U(38+jx*43,38+jy*43)
    end
    local function controlsOn() return play.Visible and pilot.Visible and not overlay.Visible end
    UIS.InputBegan:Connect(function(o,processed)
        if not controlsOn() then return end
        local typ=o.UserInputType
        if typ~=Enum.UserInputType.Touch and typ~=Enum.UserInputType.MouseButton1 and typ~=Enum.UserInputType.MouseButton2 then return end
        local p=o.Position
        local q=pilot.AbsolutePosition
        if not joy and p.X>=q.X-23 and p.X<q.X+pilot.AbsoluteSize.X+23 and p.Y>=q.Y-23 then
            joy=o move(p)
        elseif not processed and not look then
            look=o lastX=p.X lastY=p.Y
        elseif look and typ==Enum.UserInputType.Touch and not processed then
            pinch=o span=(look.Position-p).Magnitude
        end
    end)
    UIS.InputChanged:Connect(function(o)
        if not pilot.Visible or overlay.Visible or not s or s.mode=="loading" then return end
        local p=o.Position
        if o==joy or joy and joy.UserInputType~=Enum.UserInputType.Touch and o.UserInputType==Enum.UserInputType.MouseMovement then
            move(p)
        elseif look and pinch and (o==look or o==pinch) then
            local n=(look.Position-pinch.Position).Magnitude
            view.zoom=math.clamp(view.zoom*math.exp((span-n)*.012/sc.Scale),21,1760)
            span=n lastX=look.Position.X lastY=look.Position.Y
        elseif look and (o==look or o.UserInputType==Enum.UserInputType.MouseMovement) then
            local k=.006/sc.Scale
            view.yaw=(view.yaw-(p.X-lastX)*k+math.pi)%(2*math.pi)-math.pi
            view.pitch=math.clamp(view.pitch-(p.Y-lastY)*k,-1.56,1.56)
            lastX=p.X lastY=p.Y view.track=false
        elseif o.UserInputType==Enum.UserInputType.MouseWheel then view.zoom=math.clamp(view.zoom*math.exp(-p.Z*.21),21,1760) end
    end)
    UIS.InputEnded:Connect(function(o)
        if o==joy then joy=nil jx=0 jy=0 stick.Position=U(38,38) end
        if o==look then look=nil pinch=nil elseif o==pinch then pinch=nil end
    end)
    UIS.WindowFocusReleased:Connect(release)
    local flightInfo=anchor(frame(play,0,0,286,44,dark,.25,8),.5,1,0,-82)
    local caption=txt(flightInfo,5,0,276,38,"",14,pale,mono,true)
    local progress=bar(flightInfo,6,38,274,ice)
    local overlay=full(root,dark,.32)
    overlay.Visible=false overlay.Active=true
    local panel=anchor(frame(overlay,0,0,478,330,dark,.025,16),.5,.5,0,10)
    panel.Active=true stroke(panel,ice,.6)
    local heading=txt(panel,19,9,353,34,"",20,pale,bold)
    local desc=txt(panel,19,43,426,27,"",14,ice,mono)
    btn(panel,415,10,48,41,"×",function() close() end,deck,23)
    local list=new("ScrollingFrame",panel,{BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,
        ScrollBarImageColor3=c(ice),Position=U(14,78),Size=D(1,-26,1,-90),CanvasSize=U(0,0),
        ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true})
    local toast=anchor(frame(root,0,0,390,44,dark,.04,9),.5,0,0,47)
    stroke(toast,ice,.6)
    toast.ZIndex=10 toast.Visible=false
    local message=txt(toast,8,1,374,42,"",14,pale,bold,true)
    local untilTime=0
    function self.note(msg,duration)
        message.Text=msg toast.Visible=true untilTime=os.clock()+(duration or 2.65)
        toast.Position=overlay.Visible and D(.5,0,.5,-30) or D(.5,0,0,portrait and 177 or 49)
    end
    local function layout()
        local vp=gui.AbsoluteSize
        if vp.Y==0 or vp.X==0 then return end
        portrait=vp.X<vp.Y*1.25
        local k=math.min(vp.X/(portrait and 494 or 766),vp.Y/390,1.94)
        sc.Scale=k
        local w,h=vp.X/k,vp.Y/k
        root.Size=U(w,h)
        local top=math.max(48,48/k)
        intro.Position=D(0,portrait and (w-335)/2 or w*.061,.5,portrait and 56 or 16)
        menuButtons.Position=D(1,-17,1,portrait and -28 or -16)
        orbitTag.Visible=not portrait
        shade.BackgroundTransparency=portrait and .04 or .09
        nav.Position=D(1,-10,0,portrait and top or 12)
        HUDbar.Position=U(10,portrait and top+50 or top)
        info.Position=D(1,-10,0,portrait and top+50 or 61)
        panel.Size=U(478,math.min(h-top-8,portrait and 564 or 383))
        panel.Position=D(.5,0,.5,(top-8)/2)
        dash.Position=D(1,-122,1,portrait and -137 or -70)
        fire.Position=D(1,-20,1,portrait and -138 or -124)
        take.Position=D(.5,0,1,0-(portrait and 209 or 22))
        flightInfo.Position=D(.5,0,1,portrait and -272 or -82)
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    local yy=0
    close=function()
        page=nil overlay.Visible=false reset()
    end
    local function open(name,head,subtitle)
        if not s then return end
        release() page=name overlay.Visible=true heading.Text=head desc.Text=subtitle or ""
        list:ClearAllChildren() yy=2 list.CanvasPosition=V(0,0)
        toast.Visible=false reset()
    end
    local function nextRow(h)
        local y=yy yy=yy+h+7 list.CanvasSize=U(0,yy+3) return y
    end
    local function row(label,body,call,accent)
        local h=body and 60 or 46
        local r=btn(list,2,nextRow(h),437,h,"",call,deck)
        local labelNode=txt(r,14,3,392,body and 24 or 40,label,15,accent or pale,bold)
        if body then txt(r,14,25,392,32,body,13,soft,reg) end
        if call then txt(r,406,1,25,h-2,"›",24,accent or ice,bold,true) end
        return labelNode
    end
    local function para(v,height,color)
        return txt(list,10,nextRow(height),416,height,v,15,color or pale,reg)
    end
    local function navRow(label,call)
        btn(list,2,nextRow(44),437,44,label,call,ice)
    end
    workshop=function()
        if s.mode~="ground" then self.note("A oficina precisa de solo firme.") return end
        open("build","Base  /  Oficina",count(d))
        for i,p in ipairs(A.gear) do
            local ok,why=Q.canBuild(d,i)
            local label=d.craft[p[6]] and "Instalado" or ok and "Construir" or "Bloqueado"
            row(p[1].."    ·    "..label,fmt("%d liga   %d quartzo   %d células    /    %s",p[3],p[4],p[5],p[2]),function()
                if ok then send("build",i) close() else self.note(why) end
            end,ok and ice or soft)
        end
        para("As estruturas ficam à sua frente. Deixe espaço entre elas. Um posto repõe o oxigênio por perto.",59)
    end
    local function destination(id,returnTo)
        local world=A.bodies[id]
        local g=A.galaxies[world.gal]
        open("atlas",world.name,g.name.."   /   "..world.system)
        row(A.kinds[world.kind]..(world.land and fmt("    ·    %.3f g",world.g) or "    ·    Voo orbital"),world.note,nil,amber)
        para(Q.orbit(world),37)
        if s.lab then
            navRow("ADM    /    Ir agora",function() send("admin","fly",id) close() end)
            if s.mode=="orbit" and id~=s.body then
                row("Testar viagem completa",nil,function() send("go",id) close() end)
            end
        elseif id==s.body then
            navRow(s.mode=="orbit" and world.land and "Pousar" or "Você está aqui",function()
                if s.mode=="orbit" and world.land then view.track=true send("use") end
                close()
            end)
        elseif s.mode=="orbit" and Q.canFly(d,world) then
            navRow("Viajar    /    "..math.floor(Sim.transit(b,world)/60).." min    →    "..world.name,function() send("go",id) close() end)
        else
            para(not d.craft.ship and "Monte a Íbis no menu Base." or s.mode~="orbit" and "Decole antes de traçar uma rota." or
                world.gal==2 and "Registre Sagittarius A* para liberar a travessia." or "Complete Pelágia e o pulsar Coroa para abrir a rota.",42,amber)
        end
        if s.mode=="orbit" and id~=s.body and (s.lab or Q.canFly(d,world)) then
            row("ÍRIS   /   Piloto automático",world.land and "Conduzir a viagem e pousar." or "Conduzir a viagem e ajustar a órbita.",function()
                send("go",id,true) close()
            end,ice)
        end
        row("‹    Voltar",nil,returnTo or function() atlas() end)
    end
    atlas=function(gi,si)
        local g=gi and A.galaxies[gi]
        local sys=si and g.systems[si]
        open("atlas",sys and sys.name or g and g.name or "Atlas celeste",
            fmt("%d destinos   /   %d visitados   /   %d registros",#A.ids,Q.count(d.visited),d.rank))
        if sys then
            row("‹    "..g.name,nil,function() atlas(gi) end)
            for _,id in ipairs(sys.ids) do
                local w=A.bodies[id]
                row(w.name..(id==s.body and "    /    Aqui" or d.done[id] and "    /    Feito" or ""),
                    A.kinds[w.kind]..(w.land and fmt("   •   %.3f g",w.g) or "   •   Em órbita"),
                    function() destination(id,function() atlas(gi,si) end) end,id==s.body and amber or pale)
            end
        elseif g then
            row("‹    Todas as galáxias",nil,function() atlas() end)
            for i,sector in ipairs(g.systems) do
                row(sector.name.."    /    "..#sector.ids.." destinos",nil,function() atlas(gi,i) end)
            end
        else
            local n,step=Q.chapter(d)
            if n<16 then
                row("Missão    →    "..A.bodies[step[1]].name,step[4],function() destination(step[1]) end,amber)
            end
            for i,gal in ipairs(A.galaxies) do
                row(gal.code.."   /   "..gal.name.."    ·    "..#gal.systems.." sistemas",nil,function() atlas(i) end)
            end
            if s.lab then row("ADM   /   Ir a Sagittarius A*",nil,function() destination("sgr") end,amber) end
            row("Voltar à Terra",nil,function() destination("earth") end)
        end
    end
    book=function()
        local n,step=Q.chapter(d)
        open("book",step[3],fmt("Missão %02d    /    %s    /    %s",math.min(n,15),A.bodies[step[1]].name,A.difficulties[d.diff]))
        para(step[5],59,amber)
        row(step[4],b.name.."   /   "..b.note,function() destination(step[1]) end)
        if s.mode=="ground" then
            row("Marcar caixa-preta",d.secrets[b.id] and "Já encontrada." or "Junte três memórias para abrir a terceira escolha.",function() focus="secret" close() end)
            row("Marcar retorno ao pouso",nil,function() focus="landing" close() end)
            row("Seguir o objetivo da missão",nil,function() focus=nil close() end)
            for i,v in ipairs(A.materials) do
                row("Procurar "..v.."    /    "..d.inv[i],nil,function() focus=i close() end)
            end
        else
            para("Arraste a câmera. Empurre o manche para acelerar na direção da mira. Frear reduz a velocidade. Estabilizar tenta circularizar a órbita.",63)
            para("Em um buraco negro, 1 Rs é o horizonte. Abaixo de 3 Rs você perde o piloto automático. Afaste-se enquanto há tempo.",65,amber)
        end
        para(fmt("%d abates    /    %d resgates    /    %d memórias",d.kills,d.loss,Q.count(d.secrets)),34)
        if d.ending>0 then para(Q.ends[d.ending],90) end
    end
    settings=function()
        open("prefs","Expedição",s.lab and "ADM   /   Simulação" or s.store and "Salvamento automático" or "Sem salvamento nesta sessão")
        row(hasSound and "Som   /   ligado" or "Som   /   desligado",nil,function() hasSound=not music.mute() settings() end)
        if s.mode=="ground" then
            row("Resgate até a nave","Volte ao pouso deste planeta. Recarga de 22 s.",function() close() send("return") end)
        end
        row("Como jogar",nil,function()
            open("help","Como jogar","GUIA DA ÍBIS")
            para("Siga a marca dourada e toque no botão verde perto do alvo. Abra o Diário para procurar cristais e caixas-pretas.",65)
            para("Use Base para construir. Ao terminar a nave, volte ao módulo de pouso na Terra para decolar.",55)
            para("Segure Pulso perto dos inimigos. Saia dos círculos vermelhos. Esquivar dá imunidade breve. A escolta protege o chefe.",66)
            para("Abra o Atlas em órbita para viajar. Passe pelos anéis de coleta. Use Mirar, manche e Estabilizar para fazer leituras.",64)
            para("WASD   /   E interagir   /   F disparar   /   Q esquivar   /   R estabilizar   /   M atlas   /   B base",54,ice)
        end)
        row("Voltar ao menu","Retoma a viagem ou o último pouso. ADM descarta os testes.",function() send("menu") close() end,amber)
    end
    admin=function()
        if not s.owner then return end
        if not s.lab then
            open("entry","Painel ADM","SOMENTE O CRIADOR")
            para("O laboratório abre uma cópia temporária do seu progresso. Ao sair, a campanha volta ao último pouso.",64)
            navRow("Ativar modo de teste",function() close() send("admin","open") end)
            return
        end
        open("adm","ADM  /  Laboratório","Sessão temporária    •    campanha preservada")
        local function cmd(label,key,value)
            row(label,nil,function() close() send("admin",key,value) end)
        end
        navRow("Viajar para qualquer destino",function() atlas() end)
        cmd("Buraco negro    /    Sagittarius A*","fly","sgr")
        cmd("Testar supernova    /    Sino","fly","death")
        cmd("Equipar nave e melhorias","kit")
        cmd("Receber 999 de cada recurso","items")
        cmd("Invulnerável    /    "..(s.god and "Sim" or "Não"),"god")
        cmd("Corrida rápida    /    "..(s.fast and "Sim" or "Não"),"fast")
        cmd("Alternar gravidade   /   "..(s.gravity and fmt("%.3f g",s.gravity) or "Natural"),"g")
        cmd("Dificuldade    /    "..A.difficulties[d.diff],"diff")
        if s.mode=="ground" then cmd("Ir ao objetivo atual","jump") end
        cmd("Testar o Arquivista","boss")
        cmd("Reiniciar só a simulação","fresh")
        cmd("Sair do ADM e restaurar campanha","close")
    end
    local keys={W="up",S="down",A="left",D="right",F="fire"}
    UIS.InputBegan:Connect(function(o,processed)
        if processed or not play.Visible or overlay.Visible or not s then return end
        local k=o.KeyCode.Name
        if keys[k] then held[o]=keys[k]
        elseif k=="E" then use()
        elseif k=="Q" then send("dash")
        elseif k=="B" then workshop()
        elseif k=="M" then atlas()
        elseif k=="R" then send("hold") end
    end)
    UIS.InputEnded:Connect(function(o) held[o]=nil end)
    UIS.WindowFocusReleased:Connect(reset)
    local lastFire,lastSteer=0,0
    local dx,dy=0,0
    function self.input(t)
        if view.track and flight then
            view.yaw=math.atan2(flight.px,flight.pz)
            local limb=flight.assist=="land" and math.clamp((1.91-flight.r)/.89,0,1)*1.18 or 0
            view.pitch=math.clamp(math.asin(math.clamp(-flight.py/flight.r,-1,1))+limb,-1.56,1.56)
        end
        if now and t>=untilTime then toast.Visible=false end
        now=t
        if s and (s.mode=="orbit" or s.mode=="route") then
            local urgent=flight and (flight.raiders or flight.heat>20 or flight.r<1.12 and flight.assist~="land")
            if urgent or overlay.Visible or joy or next(held) then lastTouch=t end
            play.Visible=t-lastTouch<5
        end
        if not s or not play.Visible then return end
        local x,y,f=0,0,false
        if not overlay.Visible then
            for _,key in pairs(held) do
                if key=="fire" then f=true
                elseif key=="left" then x=x-1
                elseif key=="right" then x=x+1
                elseif key=="up" then y=y-1
                elseif key=="down" then y=y+1 end
            end
        end
        if f and t>=lastFire and fire.Visible then lastFire=t+.083 send("fire") end
        if s.mode~="ground" then
            x=math.clamp(x,-1,1) y=math.clamp(y,-1,1)
            x=math.clamp(x+jx,-1,1) y=math.clamp(y+jy,-1,1)
            if s.mode=="orbit" then
                y=-y
            end
            if dx~=x or dy~=y or (x~=0 or y~=0) and t-lastSteer>=.13 then
                if s.mode=="orbit" then send("bearing",view.yaw,view.pitch) end
                dx=x dy=y lastSteer=t send("steer",x,y)
            end
        end
    end
    function self.ask(seq)
        open("cipher","Decodificador","Memorize a ordem dos "..#seq.." sinais.")
        local entered={}
        local banner=txt(list,2,nextRow(69),437,68,table.concat(seq,"   "),34,amber,bold,true)
        local y=nextRow(70)
        local ready=false
        for i=1,4 do
            btn(list,3+(i-1)*110,y,100,64,tostring(i),function()
                if not ready then return end
                table.insert(entered,i)
                banner.Text=table.concat(entered,"   ")
                if #entered==#seq then ready=false close() send("solve",entered) end
            end,deck,24)
        end
        local hint=para("Aguarde até os números sumirem.",34)
        task.delay(2.7,function()
            if page~="cipher" or not banner.Parent then return end
            banner.Text="—" banner.TextColor3=c(ice) ready=true
            hint.Text="Repita a sequência nos botões."
            desc.Text="Ou volte ao terminal para tentar de novo."
        end)
    end
    function self.ending()
        open("ending","O primeiro eco","TRANSMISSÃO   /   UMA ESCOLHA")
        row("Transmitir ao passado","Devolva ao mundo a memória do Arquivo.",function() close() send("end",1) end)
        row("Cortar o sinal","Interrompa o ciclo das estrelas.",function() close() send("end",2) end)
        if Q.count(d.secrets)>=3 then
            row("Uma nova rede","Divida o Arquivo entre os mundos.",function() close() send("end",3) end,amber)
        else row("Sinal incompleto","Junte três caixas-pretas antes de decidir.") end
    end
    function self.credits(i)
        open("credits","L I M I A R","FIM DA TRANSMISSÃO    /    "..i.." DE 3")
        para(Q.ends[i],96,amber)
        para("ÍRIS   /   Obrigada por responder, comandante.",40)
        navRow("Continuar explorando",close)
    end
    function self.sync(state,changed)
        local previous=s
        s=state d=s.d b=A.bodies[s.body]
        local mode=s.mode
        if changed then
            action=nil focus=nil close() mark.Visible=false take.Visible=false
            toast.Visible=false flightInfo.Visible=false
            dx=0 dy=0
        end
        menu.Visible=(mode=="menu")
        play.Visible=(mode=="ground" or mode=="orbit" or mode=="route")
        if menu.Visible then
            local n,step=Q.chapter(d)
            if changed then choose(d.diff) end
            labStart.Visible=s.owner
            start.Text=n>1 and "CONTINUAR    →" or "INICIAR EXPEDIÇÃO    →"
            premise.Text=n>1 and fmt("%02d   /   %s\n%s",math.min(n,15),step[3],A.bodies[d.home].name) or
                "O rádio captou um pedido de socorro.\nA voz é sua. A data é de amanhã."
            save.Text=s.store and "AUTO-SAVE    •    "..A.bodies[d.home].name.."    /    V."..s.version or "AVISO   /   SEM SAVE NESTA SESSÃO"
            if d.journey then
                start.Text="RETOMAR VIAGEM    →"
                premise.Text="Em trânsito    /    "..A.bodies[d.journey.to].name
            end
            save.TextColor3=c(s.store and soft or red)
        end
        HUDbar.Visible=mode=="ground" or mode=="orbit"
        depot.Visible=mode=="ground"
        aBtn.Visible=s.owner style(aBtn,s.lab and amber or deck)
        sound.Text=hasSound and "Som  •  on" or "Som  •  off"
        pilot.Visible=mode=="orbit" or mode=="route"
        stabilizer.Visible=mode=="orbit"
        auto.Visible=pilot.Visible
        brake.Visible=mode=="orbit"
        cockpit.Visible=pilot.Visible center.Visible=mode=="orbit"
        if changed then
            lastTouch=os.clock() release() self.wasAuto=false flight=nil view.yaw=0 view.pitch=0 view.track=false
            if mode=="orbit" then self.note("Arraste para olhar  •  pinça para afastar  •  Piloto para ÍRIS",3.4) end
        end
        fire.Visible=mode=="ground" dash.Visible=mode=="ground"
        if previous and not previous.lab and s.lab and mode~="loading" then admin() end
        if previous and previous.mode=="loading" and s.lab and mode=="ground" and self.showAdm then
            admin() self.showAdm=false
        end
        if mode=="loading" and s.lab and previous and not previous.lab then self.showAdm=true end
    end
    -- Each waypoint is a server-defined site. No teleport is performed here.
    local function guide(pts,pos,collected)
        local key,msg=Q.job(b,d)
        local need=tonumber(string.match(key or "","^build(%d+)"))
        local ore=nil
        local point=pts[key]
        local can=false
        if need then
            can=Q.canBuild(d,need)
            if can then msg="Abra Base e construa "..A.gear[need][1].."."
            else
                for i=1,3 do
                    local cost=A.gear[need][i+2]
                    if d.inv[i]<cost then
                        ore=i msg=fmt("%s   ·   %s %d/%d",A.gear[need][1],A.materials[i],d.inv[i],cost)
                        break
                    end
                end
            end
        end
        if focus then
            ore=type(focus)=="number" and focus or nil
            point=pts[focus]
            msg=ore and "Buscando "..A.materials[ore] or "Destino • "..point.label
        end
        local n,step=Q.chapter(d)
        title.Text=(n<16 and fmt("%02d   /   ",n) or "")..((b.id=="earth" or step[1]==b.id) and step[3] or b.name)
        if n<16 and key=="landing" and d.craft.ship and b.id~=step[1] and not focus then msg="Decole para "..A.bodies[step[1]].name.."." end
        local distance,near,best=math.huge,nil,math.huge
        for i,p in ipairs(pts) do
            if not collected[i] then
                local diff=(pos-Vector3.new(p.x,p.y,p.z)).Magnitude
                if ore and ore==p.m and diff<distance then point=p distance=diff end
                if diff<(p.kind=="vault" and 27 or 21) then
                    local priority=(p.kind==key or p.kind==focus or p.m and p.m==ore) and 0 or p.m and 30 or
                        p.kind=="secret" and 41 or p.kind=="landing" and 52 or nil
                    if priority and priority+diff<best then best=priority+diff near=p end
                end
            end
        end
        if point then
            distance=(pos-Vector3.new(point.x,point.y,point.z)).Magnitude
            if focus and distance<16 then focus=nil end
        end
        action=nil target=nil
        if near then
            action="use" target=near.i
            take.Text=near.m and "Coletar  ·  "..near.label or near.kind=="landing" and (d.craft.ship and "Decolar   ↑" or "Recarregar") or
                near.kind=="arena" and "Iniciar combate" or near.kind=="wreck" and "Recuperar diário" or "Ativar  ·  "..near.label
        end
        if near and near.kind=="landing" and not d.craft.ship and not focus then action=nil end
        if can and (not near or near.kind=="landing") then action="build" take.Text="Construir  ·  "..A.gear[need][1] end
        take.Visible=action~=nil
        quest.Text=msg
        return point,distance
    end
    local point,dist
    function self.marker(cam)
        if not point or not s or s.mode~="ground" or overlay.Visible or dist<17 then mark.Visible=false return end
        local p=cam:WorldToViewportPoint(s.origin+Vector3.new(point.x,point.y+9,point.z))
        local w,h=root.AbsoluteSize.X/sc.Scale,root.AbsoluteSize.Y/sc.Scale
        local x=p.X/cam.ViewportSize.X*w
        local y=p.Y/cam.ViewportSize.Y*h
        local off=p.Z<=0 or x<0 or x>w
        local left=x<w/2
        local arrow=""
        if off then
            local v=cam.CFrame:PointToObjectSpace(s.origin+Vector3.new(point.x,point.y,point.z))
            left=v.X<0
            x=left and 86 or w-86 y=h*.49
            arrow=left and "◀ " or "▶ "
        end
        mark.Position=U(math.clamp(x,86,w-86),math.clamp(y,portrait and 230 or 180,h-97))
        marker.Text=arrow..point.label.."   "..math.floor(dist).." m"
        mark.Visible=true
    end
    function self.draw(packet,land,pos,collected)
        if not s then return end
        local tk=packet
        local f=tk.f
        flight=f
        if f then
            auto.Text=f.auto and "ÍRIS   •   ON" or "Piloto"
            style(auto,f.auto and ice or deck)
            if f.auto and not self.wasAuto and s.mode=="orbit" then view.track=true end
            self.wasAuto=f.auto
        end
        center.Text=view.track and "Livre" or "Mirar"
        cockpit.Text=view.cockpit and "Externa" or "Cabine"
        local dashReady=tk.dash<=0
        dash.Text=dashReady and "Esquivar" or fmt("%.1f s",tk.dash)
        hp(tk.hp/tk.max)
        location.Text=(s.lab and "ADM   /   " or "")..b.name
        if s.mode=="ground" and land and pos then
            reserve(tk.air/tk.cap)
            sub.Text=fmt("%.3f g  /  %s",s.gravity or b.g,A.kinds[b.kind])
            vitals.Text=fmt("ESC  %d / %d    O₂  %d%%",math.ceil(tk.hp),tk.max,math.ceil(100*tk.air/tk.cap))
            point,dist=guide(land.pts,pos,collected)
            if #tk.enemies>0 then
                local e=tk.enemies[1]
                local r=(pos-Vector3.new(e.x,e.y,e.z)).Magnitude
                if r<245 then
                    title.Text=e.boss and (b.id=="citadel" and "O Arquivista" or "Colosso de Mariner") or "Onda "..tk.wave.."   /   "..#tk.enemies.." alvos"
                    quest.Text=e.boss and fmt("Núcleo  %d%%   •   %s",math.ceil(100*e.hp/e.max),#tk.enemies>1 and "Derrube a escolta" or "Use Pulso")
                        or "Segure Pulso. Fuja da área vermelha."
                    if action=="use" and (target==land.pts.arena.i or b.task=="hunt" and target==land.pts.alpha.i) then take.Visible=false action=nil end
                end
            end
        elseif f then
            point=nil target=nil take.Visible=true flightInfo.Visible=true
            HUDbar.Visible=s.mode=="orbit" and (not b.land or f.assist~=nil)
            local y=portrait and 202 or 116
            cockpit.Position=D(1,-12,0,y) center.Position=D(1,-94,0,y) auto.Position=D(1,-182,0,y)
            reserve(f.air/100)
            vitals.Text=fmt("ESC  %d    MOTOR  %d%%",math.ceil(tk.hp),math.floor(f.air))
            fire.Visible=f.raiders~=nil dash.Visible=fire.Visible
            if s.mode=="route" then
                local w=f.t/s.duration
                local cross=b.gal~=A.bodies[s.from].gal
                title.Text=s.from==s.body and "Lançamento" or "Rota   /   "..b.name
                quest.Text=s.from==s.body and "Do vale até a órbita." or "Em trânsito"
                sub.Text=A.galaxies[b.gal].name
                local msg=s.from==s.body and (w<.4 and "Subindo" or "Inserção orbital") or
                    w<.19 and "Saindo da órbita" or w>.84 and "Aproximação" or
                    cross and (w<.35 and "Saindo da galáxia" or w<.66 and "Vazio intergaláctico" or "Entrada na galáxia") or
                    (s.duration>=600 and "Espaço interestelar" or "Cruzeiro")
                local eta=math.ceil(math.max(0,s.duration-f.t)/math.max(1,f.boost))
                if f.gate then msg="Anel de coleta" end
                caption.Text=fmt("%s   /   %02d:%02d",msg,math.floor(eta/60),eta%60)
                progress(w,ice)
                take.Visible=s.lab action=s.lab and "fast" or nil take.Text=f.boost==0 and "Tempo   ×1   ›" or f.boost==4 and "Tempo   ×4   ›" or "Tempo   ×16   ›"
            else
                local ok,total,label,phase=Q.window(b,f)
                title.Text=A.kinds[b.kind]
                local unit=b.kind=="hole" and " Rs" or " R"
                sub.Text=fmt("%.2f%s    /    %+.2f R/s",f.r,unit,f.vr*Sim.rate)
                local done=d.done[b.id]
                quest.Text=done and "Dados registrados. Abra o Atlas." or Q.orbit(b)
                action="use"
                take.Text=b.land and "Pousar" or "Registrar   "..math.min(total,f.samples).."/"..total
                if f.raiders then
                    take.Visible=false action=nil
                    caption.Text=f.alert and "ATAQUE   /   Esquive no impacto!" or "Interceptores restantes   "..f.raiders
                    progress(f.t%3.8/3.8,red)
                elseif b.land or done then
                    local _,nextStep=Q.chapter(d)
                    caption.Text=fmt("Vel. %.2f R/s   •   %s",f.speed*Sim.rate,f.assist=="land" and "Descendo" or f.assist=="orbit" and "Circularizando" or f.power>.01 and "Empuxo" or "Inércia")
                    if f.assist=="land" then take.Text="Cancelar pouso" end
                    progress(1,ice)
                    if not b.land then action="atlas" take.Text="Abrir Atlas" end
                elseif phase then
                    caption.Text=ok and "Janela aberta   /   Registre!" or fmt("Fase %d%%   /   Alvo %s",math.floor(phase*100),label)
                    progress(phase,ok and ice or amber)
                elseif label~="" then
                    local danger=b.kind=="hole" and f.r<3
                    caption.Text=danger and "PERIGO   /   Afaste-se!" or ok and "Estabilize e registre" or "Ajuste a órbita   /   "..label
                    if b.kind=="hole" then caption.Text=caption.Text..fmt("\nRelógio externo ×%.2f",1/math.max(.01,f.clock)) end
                    progress(f.r/8,danger and red or ok and ice or amber)
                else caption.Text="Sonda em posição" progress(1,ice) end
                if f.heat>12 then quest.Text=fmt("Calor  %d%%   /   Afaste-se!",math.floor(f.heat)) end
                style(take,(b.land or done or ok) and ice or amber)
            end
        end
        if s.mode~="orbit" then style(take,ice) end
        if pilot.Visible then
            take.BackgroundTransparency=.18 stabilizer.BackgroundTransparency=.34
            brake.BackgroundTransparency=.34
            if not portrait then dash.Position=D(1,-122,1,-78) end
        else take.BackgroundTransparency=0 end
    end
    return self
end
return HUD
