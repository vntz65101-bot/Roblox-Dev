local A=require(script.Parent:WaitForChild("Atlas"))
local Q=require(script.Parent:WaitForChild("Quest"))
local M=require(script.Parent:WaitForChild("Art"))
local UIS=game:GetService("UserInputService")
local U,P,D,V=UDim2.fromOffset,UDim2.fromScale,UDim2.new,Vector2.new
local c,new=M.c,M.new
local dark,deck,pale,soft,muted,ice,amber,red=0x060e1d,0x15293d,0xeff7ff,0xadc5d9,0x385168,0x77f6de,0xffbd69,0xff7773
local bold,reg,mono=Enum.Font.GothamBold,Enum.Font.Gotham,Enum.Font.Code
local fmt=string.format
local Helm=require(script.Parent:WaitForChild("Helm"))
local Instruments=require(script.Parent:WaitForChild("Instruments"))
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
    local safeTop=60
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
    local signal=frame(intro,1,7,23,2,amber)
    local halo=frame(intro,0,222,335,1,ice,.66)
    local function enamel(item,tint,base)
        new("UIGradient",item,{Color=ColorSequence.new(c(tint),c(base)),Rotation=19})
    end
    txt(intro,34,0,310,17,"P R O G R A M A    /    Í B I S",13,amber,mono)
    txt(intro,-3,21,350,68,"L I M I A R",56,pale,bold)
    local premise=txt(intro,1,91,336,47,"O rádio captou um pedido de socorro.\nA voz é sua. A data é de amanhã.",16,soft,reg)
    local reason=txt(intro,1,149,344,18,"",13,ice,mono)
    local options={}
    local function choose(i)
        diff=i
        reason.Text=({"01    /    Dano menor e quatro sinais","02    /    Dano padrão e cinco sinais","03    /    Dano elevado e seis sinais"})[i]
        for j,v in ipairs(options) do style(v,i==j and pale or deck,i==j and dark or soft)
            v.BackgroundTransparency=i==j and .05 or .35 end
    end
    for i,v in ipairs(A.difficulties) do
        options[i]=btn(intro,(i-1)*114,177,107,39,v,function() choose(i) end)
    end
    local start=btn(intro,0,226,335,49,"INICIAR EXPEDIÇÃO    →",function() send("begin",diff) end,ice,16)
    enamel(start,0xffffff,0xa8e6ff)
    local save=txt(intro,1,283,348,20,"",13,soft,mono)
    local orbitTag=anchor(frame(menu,0,0,211,51,dark,.34,8),1,.5,-23,98)
    frame(orbitTag,0,8,2,34,ice)
    stroke(orbitTag,ice,.75)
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
    frame(HUDbar,0,12,2,36,ice,.1,1)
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
            send("use",target)
        end
    end
    local take=anchor(btn(play,0,0,202,50,"",use,ice,15),.5,1,0,-22)
    local pilot=anchor(frame(play,0,0,124,124,dark,.75,62),0,1,26,-24)
    stroke(pilot,ice,.59)
    pilot.Name="Manche"
    for j=0,3 do
        local a=j*math.pi/2
        frame(pilot,61+56*math.sin(a),59-56*math.cos(a),2,6,ice,.35,1).Rotation=90*j
    end
    local inner=frame(pilot,21,21,82,82,dark,1,41)
    stroke(inner,soft,.73)
    local stick=frame(pilot,38,38,48,48,0x7fdbd6,.76,24)
    stroke(stick,ice,.28)
    frame(stick,21,21,6,6,pale,.18,3)
    local view={yaw=0,pitch=0,roll=0,zoom=51,cockpit=false,track=false}
    self.view=view
    local overlay=full(root,dark,.32)
    overlay.Visible=false overlay.Active=true
    local function wake()
        view.clean=false
        if s and (s.mode=="orbit" or s.mode=="route") then play.Visible=true end
    end
    local function canFly()
        return s and (s.mode=="orbit" or s.mode=="route") and (play.Visible or view.clean) and not overlay.Visible
    end
    local helm=Helm.bind(gui,pilot,stick,sc,view,canFly,wake,send)
    local function release() helm.reset() view.drive=false end
    view.toggle=function() send("pilot") end
    local dial=Instruments.new(play,view,frame,btn,txt,stroke,anchor,function() atlas() end,function() settings() end)
    local brake=anchor(btn(play,0,0,83,43,"Frear",function() send("brake") end,dark,14),1,1,-14,-17)
    brake.BackgroundTransparency=.4
    local timeBtn=anchor(btn(play,0,0,61,37,"×1",function() send("fast") end,dark,13),1,0,-14,56)
    local quick=anchor(btn(play,0,0,64,37,"ADM",function() admin() end,dark,13),1,0,-81,56)
    quick.TextColor3=c(amber)
    timeBtn.BackgroundTransparency=.37 quick.BackgroundTransparency=.37
    local flightInfo=frame(play,11,106,227,29,dark,.36,6)
    flightInfo.Name="Combate"
    local caption=txt(flightInfo,8,0,212,24,"",13,pale,mono,false)
    local progress=bar(flightInfo,6,24,215,ice)
    -- Phase belongs to the scanner. Keep the full flight path unobstructed.
    local scan=frame(take,7,35,122,4,nil,1)
    local phaseBar=bar(scan,0,0,122,ice)
    scan.Visible=false
    local panel=anchor(frame(overlay,0,0,478,330,dark,.025,16),.5,.5,0,10)
    panel.Active=true stroke(panel,ice,.6)
    local heading=txt(panel,19,9,353,34,"",20,pale,bold)
    local desc=txt(panel,19,43,426,27,"",14,ice,mono)
    btn(panel,415,10,48,41,"×",function() close() end,deck,23)
    local list=new("ScrollingFrame",panel,{BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,
        ScrollBarImageColor3=c(ice),Position=U(14,78),Size=D(1,-26,1,-90),CanvasSize=U(0,0),
        ScrollingDirection=Enum.ScrollingDirection.Y,ClipsDescendants=true})
    local toast=anchor(frame(root,0,0,334,41,dark,.12,7),.5,0,0,55)
    stroke(toast,ice,.6)
    toast.ZIndex=10 toast.Visible=false
    local message=txt(toast,8,0,318,41,"",13,pale,bold,true)
    local untilTime=0
    function self.note(msg,duration)
        if view.clean or toast.Visible and message.Text==msg and os.clock()<untilTime then return end
        message.Text=msg toast.Visible=true untilTime=os.clock()+(duration or 2.65)
        if overlay.Visible then
            toast.Position=D(.5,0,.5,-30)
        elseif portrait then
            toast.Position=D(.5,0,0,safeTop+154)
        elseif s and s.mode=="ground" then
            toast.Position=D(.5,0,1,-85)
        else
            -- Docked between telemetry and the lab toggles, away from the craft.
            toast.Position=D(.5,28,0,safeTop)
        end
    end
    local function layout()
        local vp=gui.AbsoluteSize
        if vp.Y==0 or vp.X==0 then return end
        if helm.busy() then release() end
        portrait=vp.X<vp.Y*1.25
        local k=math.min(vp.X/(portrait and 494 or 766),vp.Y/390,1.94)
        sc.Scale=k
        local w,h=vp.X/k,vp.Y/k
        root.Size=U(w,h)
        local top=math.max(57,57/k)
        safeTop=top
        intro.Position=D(0,portrait and (w-335)/2 or w*.061,.5,portrait and math.min(56,math.max(0,h/2-237)) or math.max(19,top+156-h/2))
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
        flightInfo.Position=U(11,safeTop+(portrait and 98 or 46))
        if canFly() then take.AnchorPoint=V(1,1) take.Position=D(1,-14,1,-71) end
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
        if s.lab then navRow("ADM    /    Ir agora",function() send("admin","fly",id) close() end) end
        if s.mode=="orbit" then
            navRow("Marcar no GPS • controle manual",function() send("mark",id) close() end)
            if id~=s.body or flight and flight.r>10 then
                row("ÍRIS   /   Viagem assistida",world.land and "Conduzir a viagem e pousar." or "Conduzir a viagem e ajustar a órbita.",function()
                    send("go",id,true) close()
                end,ice)
                row("ÍRIS   /   Deixar em órbita","Qualquer movimento do manche interrompe a rota.",function()
                    send("go",id,false) close()
                end)
            elseif world.land then
                para("Aponte para o planeta e avance. Os motores de pouso entram na aproximação.",44,ice)
            end
        else
            para(s.mode=="route" and "Use o manche para assumir o voo antes de trocar o destino." or "Decole para marcar o destino no GPS.",46,amber)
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
            row("Pulsar   /   Coroa",nil,function() destination("pulse") end,ice)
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
        if s.mode=="orbit" or s.mode=="route" then
            if flight and (flight.inside or flight.wreck) then
                navRow("Resgate • voltar ao último solo",function() close() send("recover") end)
            elseif s.mode=="orbit" then
                row("Estabilizar órbita","Use a menos de 12 raios do astro.",function() close() send("hold") end)
            end
            row("Diário e objetivos",nil,function() book() end)
            row("Repor horizonte","Zera a rolagem da câmera sem mudar a velocidade.",function() view.roll=0 close() end)
            row("Modo cinema","Arraste para olhar e faça pinça para o zoom. Um toque restaura os instrumentos.",function() close() view.clean=true play.Visible=false toast.Visible=false end)
            row("Controles de voo","Arraste para olhar. Analógico para acelerar, dar ré ou deslizar.",nil)
            para("Dois dedos para zoom, giro e subida ou descida. Toque no radar para centrar o GPS. O anel indica a velocidade e o ponto dourado indica o alvo.",83)
        end
        row(hasSound and "Som   /   ligado" or "Som   /   desligado",nil,function() hasSound=not music.mute() settings() end)
        if s.mode=="ground" then
            row("Resgate até a nave","Volte ao pouso deste planeta. Recarga de 22 s.",function() close() send("return") end)
        end
        row("Como jogar",nil,function()
            open("help","Como jogar","GUIA DA ÍBIS")
            para("Siga a marca dourada e toque no botão verde perto do alvo. Abra o Diário para procurar cristais e caixas-pretas.",65)
            para("Use Base para construir. Ao terminar a nave, volte ao módulo de pouso na Terra para decolar.",55)
            para("Segure Pulso perto dos inimigos. Saia dos círculos vermelhos. Esquivar dá imunidade breve. A escolta protege o chefe.",66)
            para("Abra o Atlas em órbita para viajar. Toque no radar para mirar. Para estabilizar use •••.",64)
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
        cmd("Decolagem   /   Terra","launch")
        cmd("Reentrada   /   Terra","entry")
        cmd("Europa   /   Vista de Júpiter","fly","eu")
        cmd("Pelágia   /   Oceano de Andrômeda","fly","oasis")
        cmd("Pulsar   /   Coroa","fly","pulse")
        cmd("Sair da Via Láctea   /   Borda","edge")
        cmd("Batalha orbital   /   Selene","fly","MW-7")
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
    local keys={W="up",S="down",A="left",D="right",F="fire",Space="climb",LeftControl="sink"}
    UIS.InputBegan:Connect(function(o,processed)
        if view.clean then
            if o.UserInputType==Enum.UserInputType.Keyboard then wake() end
            return
        end
        if processed or not play.Visible or overlay.Visible or not s then return end
        local k=o.KeyCode and o.KeyCode.Name
        if keys[k] then held[o]=keys[k]
        elseif k=="E" then use()
        elseif k=="Q" then send("dash")
        elseif k=="B" then workshop()
        elseif k=="M" then atlas()
        elseif k=="R" then send("hold") end
    end)
    UIS.InputEnded:Connect(function(o) held[o]=nil end)
    UIS.WindowFocusReleased:Connect(reset)
    local lastFire=0
    function self.input(t)
        if now and t>=untilTime then toast.Visible=false end
        now=t
        if not s then return end
        if menu.Visible then
            local phase=.5+.5*math.sin(t*1.7)
            signal.BackgroundTransparency=.04+.38*phase
            halo.BackgroundTransparency=.42+.48*phase
        end
        if view.clean then
            play.Visible=false
            if flight then dial.step(root.AbsoluteSize.X/sc.Scale,root.AbsoluteSize.Y/sc.Scale) end
            if flight and (flight.wreck or flight.inside) then wake() else return end
        end
        if not play.Visible then return end
        local x,y,z,f=0,0,0,false
        if not overlay.Visible then
            for _,key in pairs(held) do
                if key=="fire" then f=true
                elseif key=="left" then x=x-1
                elseif key=="right" then x=x+1
                elseif key=="up" then y=y+1
                elseif key=="down" then y=y-1
                elseif key=="climb" then z=z+1
                elseif key=="sink" then z=z-1 end
            end
        end
        if s.mode=="route" or s.mode=="orbit" then
            helm.step(t,x,y,z,flight and flight.raiders~=nil)
            dial.step(root.AbsoluteSize.X/sc.Scale,root.AbsoluteSize.Y/sc.Scale)
        end
        if f and t>=lastFire and fire.Visible then lastFire=t+.115 send("fire") end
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
            toast.Visible=false flightInfo.Visible=false scan.Visible=false
            view.clean=false
        end
        menu.Visible=(mode=="menu")
        play.Visible=not view.clean and (mode=="ground" or mode=="orbit" or mode=="route")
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
        local flying=mode=="orbit" or mode=="route"
        HUDbar.Visible=mode=="ground" info.Visible=mode=="ground" nav.Visible=mode=="ground"
        depot.Visible=mode=="ground"
        aBtn.Visible=s.owner style(aBtn,s.lab and amber or deck)
        sound.Text=hasSound and "Som  •  on" or "Som  •  off"
        pilot.Visible=flying brake.Visible=flying
        timeBtn.Visible=flying and s.lab quick.Visible=flying and s.owner
        if changed then
            flight=nil
            dial.hide()
            local keep=flying and previous and (previous.mode=="route" or previous.mode=="orbit") and
                (mode~=previous.mode or previous.body==s.body and not s.lab)
            if not keep then
                release() view.yaw=0 view.pitch=s.launch and -.26 or 0 view.roll=0 view.track=(mode=="orbit" and (b.kind=="hole" or b.kind=="quasar")) view.zoom=51
            end
        end
        fire.Visible=mode=="ground" dash.Visible=mode=="ground"
        if not flying then
            style(take,ice)
            scan.Visible=false
            take.Size=U(202,50) take.AnchorPoint=V(.5,1) take.Position=D(.5,0,1,portrait and -209 or -22)
            take.TextSize=15 take.BackgroundTransparency=0
            dash.Position=D(1,-122,1,portrait and -137 or -70)
            fire.Position=D(1,-20,1,portrait and -138 or -124)
        end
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
        if d.craft.ship and math.abs(pos.X)<=5 and pos.Z>=-14 and pos.Z<=12 then
            near=pts.landing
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
    local point,dist=nil,0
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
            point=nil target=nil action=nil
            dial.update(s,f,tk,portrait,safeTop)
            timeBtn.Text=fmt("×%d",math.max(1,f.boost))
            timeBtn.Position=D(1,-14,0,portrait and safeTop+52 or safeTop)
            quick.Position=D(1,-81,0,portrait and safeTop+52 or safeTop)
            local active=s.mode=="orbit" and not f.launch and f.r<=10
            take.Visible=active and not b.land and not f.raiders and not f.inside and not f.wreck and not d.done[b.id]
            brake.Visible=not f.inside and not f.wreck and not f.descent
            pilot.Visible=not f.inside and not f.wreck
            flightInfo.Visible=false
            scan.Visible=false
            take.Size=U(136,45) take.TextSize=13 take.BackgroundTransparency=.17
            take.AnchorPoint=V(1,1) take.Position=D(1,-14,1,-71)
            fire.Visible=f.raiders~=nil dash.Visible=fire.Visible
            dash.Position=D(1,-14,1,-70) fire.Position=D(1,-14,1,-123)
            if f.raiders then
                flightInfo.Visible=true
                caption.Text=fmt("Alvos %d   /   Blindagem %d",f.raiders,f.enemy or 0)
                progress(math.min(1,(f.reload or 4)/4),f.alert and red or ice)

            elseif take.Visible then
                local ok,total,_,phase=Q.window(b,f)
                action="use"
                do
                    take.Text=fmt("Registrar   %d/%d",f.samples,total)
                    style(take,ok and ice or deck)
                    if phase then
                        scan.Visible=true
                        phaseBar(phase,ok and dark or amber)
                    end
                end
            end
        end
    end
    return self
end
return HUD
