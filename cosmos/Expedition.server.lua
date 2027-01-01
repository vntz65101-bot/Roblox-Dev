local Store=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local A=require(Store:WaitForChild("Atlas"))
local Q=require(Store:WaitForChild("Quest"))
local S=require(Store:WaitForChild("OrbitSim"))
local N=require(Store:WaitForChild("Navigator"))
local T=require(script.Parent:WaitForChild("Landmass"))
local net=Store:WaitForChild("Channel")
local profiles={}
local ds
pcall(function() ds=game:GetService("DataStoreService"):GetDataStore("Limiar_v1") end)
local V=Vector3.new
local min,max,abs=math.min,math.max,math.abs
local job=game.JobId~="" and game.JobId or game:GetService("HttpService"):GenerateGUID(false)
local owner=game.CreatorType==Enum.CreatorType.User and game.CreatorId or 0
local function isOwner(plr) return owner>0 and plr.UserId==owner end
local function send(p,tag,...)
    if p.plr.Parent then net:FireClient(p.plr,tag,...) end
end
local function note(p,str) send(p,"note",str) end
local function root(p)
    local c=p.plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function shield(p) return p.d.craft.shield and 175 or 110 end
local function oxygen(p) return p.d.craft.tank and 230 or 120 end
local function state(p)
    if not p.ready or not p.d then return end
    send(p,"state",{mode=p.mode,d=p.d,body=p.body,origin=p.z and p.z.o or p.pad or Vector3.zero,launch=p.pad~=nil,goal=p.goal,owner=isOwner(p.plr),
        lab=p.real~=nil,god=p.god,gravity=p.gravity,fast=p.fast,store=p.store,from=p.from,duration=p.duration,
        visit=p.visit,version=game.PlaceVersion})
end
local function copy(t)
    if type(t)~="table" then return t end
    local result={}
    for k,v in pairs(t) do result[k]=copy(v) end
    return result
end
local function save(p,exit)
    if not p.store or not p.d then return end
    if exit then
        local deadline=os.clock()+10
        while p.writing and os.clock()<deadline do task.wait(.1) end
    end
    if p.writing then return end
    p.writing=true
    local value=copy(p.real or p.d)
    local ok=false
    for retry=1,3 do
        local pass,res=pcall(function()
            return ds:UpdateAsync(p.key,function(old)
                if old and old.job~=job and (old.expires or 0)>os.time() then return nil end
                return {profile=value,job=job,expires=exit and 0 or os.time()+180}
            end)
        end)
        if pass and res then ok=true break end
        if retry<3 then task.wait(1.2*retry) end
    end
    p.writing=false
    if not ok and not exit then note(p,"Sem conexão com o save. Vou tentar novamente.") end
end
local function load(p)
    for retry=1,4 do
        local ok,res=pcall(function()
            return ds:UpdateAsync(p.key,function(old)
                if old and old.job~=job and (old.expires or 0)>os.time() then return nil end
                return {profile=old and old.profile or Q.fresh(),job=job,expires=os.time()+180}
            end)
        end)
        if ok and res then p.d=res.profile p.store=true break end
        task.wait(1.4)
    end
    if not p.d then p.d=Q.fresh() p.store=false end
    if not p.plr.Parent then save(p,true) return end
    state(p)
end
local function release(p)
    if p.z then
        p.z.users=p.z.users-1
        p.z.used=os.clock()
        if p.z.users==0 then p.z.enemies={} p.z.battle=nil end
        p.z=nil
    end
end
local function gravity(p)
    local r=root(p)
    if not r or not p.z then return end
    local hum=r.Parent:FindFirstChildOfClass("Humanoid")
    local g=p.gravity or p.z.b.g
    local force=r:FindFirstChild("GravityOffset")
    if not force then
        local a=Instance.new("Attachment")
        a.Parent=r
        force=Instance.new("VectorForce")
        force.Name="GravityOffset"
        force.Attachment0=a
        force.ApplyAtCenterOfMass=true
        force.RelativeTo=Enum.ActuatorRelativeTo.World
        force.Parent=r
    end
    if not r.Anchored and r.AssemblyMass<10000 then
        force.Force=V(0,r.AssemblyMass*workspace.Gravity*(1-g),0)
    end
    if hum then
        local pos=r.Position-p.z.o
        local deck=p.d.craft.ship and math.abs(pos.X)<8 and pos.Z>=-15 and pos.Z<21 and pos.Y<66
        hum.WalkSpeed=deck and 14 or (p.fast and 65 or p.d.craft.boots and 36 or 26)/math.max(.94,g^.19)
        hum.UseJumpPower=true
        hum.JumpPower=math.min(31,math.sqrt(2*workspace.Gravity*g*74))
    end
end
local function place(p,site)
    local r=root(p)
    if not r or not p.z then return end
    local pos=p.z.o+V(site.x,site.y+5,site.z+6)
    local cabin=site.kind=="landing" and p.d.craft.ship
    r.CFrame=CFrame.lookAt(pos,pos+V(0,0,cabin and 1 or -1))
    r.AssemblyLinearVelocity=Vector3.zero r.AssemblyAngularVelocity=Vector3.zero
end
local function depart(p)
    release(p)
    p.puzzle=nil p.gather={} p.foes={} p.f=nil p.recover=0 p.pad=nil p.goal=nil p.from=nil p.duration=nil
    local r=root(p)
    if r then
        r.Anchored=true
        r.CFrame=CFrame.new(0,1200+p.plr.UserId%500,0)
    end
    p.visit=p.visit+1
end
local function land(p,id)
    local b=A.bodies[id]
    if not b or not b.land then return end
    local prepared=p.z and p.z.ready and p.z.b.id==id and p.f and p.f.descent
    depart(p)
    local visit=p.visit
    local z=T.get(b,p.real~=nil)
    p.z=z z.users=z.users+1
    p.body=id p.mode="loading"
    if not prepared then state(p) end
    task.spawn(function()
        local deadline=os.clock()+32
        while (not z.ready or not root(p)) and not z.failed and os.clock()<deadline and p.visit==visit and p.plr.Parent do task.wait(.1) end
        if p.visit~=visit or not p.plr.Parent then return end
        if not root(p) or z.failed or not z.ready then
            release(p) p.mode="menu" state(p) note(p,"O setor não carregou. Tente entrar de novo.") return
        end
        local r=root(p)
        r.Anchored=true
        place(p,z.points.landing)
        if not prepared then pcall(function() p.plr:RequestStreamAroundAsync(r.Position,5) end) end
        if p.visit~=visit or not p.plr.Parent or r~=root(p) then return end
        p.d.journey=nil p.mode="ground" p.d.home=id p.d.visited[id]=true p.air=oxygen(p) p.hp=shield(p)
        p.invul=os.clock()+4
        r.Anchored=false gravity(p)
        if p.testBoss and id=="citadel" then
            p.testBoss=nil
            place(p,z.points.arena)
        end
        state(p)
    end)
end
local function arrive(p)
    local f=p.f
    if f.r>10 or f.launch then return end
    if not p.d.visited[p.body] then p.d.visited[p.body]=true state(p) end
    if A.bodies[p.body].kind=="station" and not p.d.done[p.body] and not f.raiders then
        f.raiders=3 f.enemy=104 f.duel=0 f.reload=4 f.aiming=nil
    end
end
local function plunge(f)
    f.vx=f.vx*.43 f.vy=f.vy*.43 f.vz=f.vz*.43 f.speed=f.speed*.43
end
local function orbit(p,id,automatic)
    depart(p)
    p.d.journey=nil p.body=id p.mode="orbit" p.f=S.new(A.bodies[id])
    p.hp=shield(p) p.air=oxygen(p)
    if automatic then S.pilot(A.bodies[id],p.f)
    elseif A.bodies[id].kind=="hole" or A.bodies[id].kind=="quasar" then plunge(p.f) end
    arrive(p)
    state(p)
end
local function liftOff(p)
    local pad=p.z.o
    -- Keep the launch zone streamed around the anchored character. Move the
    -- network focus only after the ship has cleared the cloud layer.
    local r=root(p)
    if r then r.Anchored=true r.CFrame=CFrame.new(pad+V(0,42,0)) end
    p.visit=p.visit+1 p.pad=pad p.puzzle=nil
    p.mode="orbit" p.f=S.new(A.bodies[p.body])
    p.f.auto=true p.f.yaw=0 p.f.pitch=0
    N.launch(A.bodies[p.body],p.f,0)
    state(p)
    note(p,"Ignição • arraste para olhar. Manche assume o voo.")
end
local function finishPad(p)
    release(p)
    p.pad=nil
    local r=root(p)
    if r then r.CFrame=CFrame.new(0,1200+p.plr.UserId%500,0) end
end
local function approach(p)
    local f,b=p.f,A.bodies[p.body]
    N.enter(f)
    if p.z and p.z.b.id~=b.id then release(p) end
    if not p.z then
        p.z=T.get(b,p.real~=nil)
        p.z.users=p.z.users+1
    end
    p.pad=p.z.o
    local r=root(p)
    if r then r.Anchored=true r.CFrame=CFrame.new(p.pad+V(0,42,0)) end
    local origin=p.pad+V(0,59,0)
    task.spawn(function() pcall(function() p.plr:RequestStreamAroundAsync(origin,8) end) end)
    state(p)
    note(p,"Entrada em "..b.name.." • puxe o manche para arremeter.")
end
local function travel(p,id,elapsed,automatic)
    local b=A.bodies[id]
    if not b or not p.real and not Q.canFly(p.d,b) then note(p,"Monte a nave primeiro.") return end
    local old=p.d.journey
    local f=p.f or S.new(A.bodies[p.body])
    local trip=old and old.tx and old.to==id and old or N.plan(p.body,f,id)
    trip.elapsed=math.clamp(elapsed or 0,0,trip.duration)
    trip.auto=automatic==true
    depart(p)
    p.from=trip.from p.duration=trip.duration p.goal=id
    p.mode="route" p.f=f p.hp=p.hp or shield(p) p.air=oxygen(p)
    f.launch=nil f.assist=nil f.auto=true f.plasma=0 f.boost=0
    f.tx=0 f.ty=0 f.lift=0 f.raiders=nil f.alert=nil f.enemy=nil
    f.samples=0 f.nextSample=nil
    p.body=N.transfer(f,trip)
    p.d.journey=trip
    state(p)
end
local function cancel(p)
    local f=p.f
    local wasAuto=f.auto or f.assist
    if f.launch then
        -- Lift reserve for safe handover close to the launch rail.
        N.handover(A.bodies[p.body],f)
        f.launch=nil
    end
    if p.mode=="route" then
        f.boost=0
        p.d.journey=nil p.mode="orbit" p.from=nil p.duration=nil p.visit=p.visit+1
        state(p)
    end
    f.auto=false f.assist=nil f.tx=0 f.ty=0 f.lift=0
    if wasAuto then note(p,"Controle manual") end
end
local function payout(p,n,msg)
    local d=p.d
    d.inv[1]=d.inv[1]+n d.inv[2]=d.inv[2]+n d.inv[3]=d.inv[3]+math.ceil(n/2)
    note(p,msg.."   +"..n.." liga   +"..n.." quartzo   +"..math.ceil(n/2).." células")
    state(p)
end
local function complete(p)
    local id=p.body
    if p.d.done[id] then return end
    p.d.done[id]=true p.d.rank=p.d.rank+1
    payout(p,3,"Registro salvo • "..A.bodies[id].name)
    send(p,"complete",id)
end
local function damage(p,n)
    local now=os.clock()
    if p.god or now<p.invul then return end
    p.hp=p.hp-n*({.55,1,1.55})[p.d.diff]
    send(p,"hit")
    if p.hp<=0 then
        p.d.loss=p.d.loss+1
        p.hp=shield(p) p.air=oxygen(p) p.invul=now+5
        if p.mode=="ground" and p.z then place(p,p.z.points.landing) p.puzzle=nil
        elseif p.f then
            p.f.wreck=true p.f.auto=false p.f.assist=nil p.f.power=0
            p.f.raiders=nil p.f.alert=nil
            state(p) note(p,"Nave avariada • escolha Resgate no menu.") return
        end
        note(p,"Resgate de emergência • equipamento preservado")
        state(p)
    end
end
local function at(p)
    local r=root(p)
    if not r or not p.z then return nil end
    return r.Position-p.z.o
end
local function close(p,site,dist)
    local pos=at(p)
    return pos and (pos-V(site.x,site.y,site.z)).Magnitude<dist
end
local function enemy(z,site,i,count,boss)
    local a=i*6.283/count
    local x=site.x+math.cos(a)*(boss and 0 or 47)
    local zz=site.z+math.sin(a)*(boss and 0 or 47)
    z.serial=(z.serial or 0)+1
    local hp=boss and (z.b.id=="citadel" and 1460 or 890) or (i%2==0 and 78 or 95)
    table.insert(z.enemies,{id=z.serial,x=x,z=zz,y=site.y+(boss and 34 or 12),hp=hp,max=hp,boss=boss,
        t=1.5+i*.41,kind=boss and "sentinel" or i%2==0 and "dart" or "eye",phase=1})
end
local function startFight(p,site)
    local z=p.z
    if z.battle then note(p,"Combate em curso • ajude a equipe!") return end
    local boss=z.b.task=="mars" or z.b.task=="final"
    z.battle={site=site,wave=1,boss=boss,seen={}}
    if boss then enemy(z,site,1,1,true)
    else for i=1,3 do enemy(z,site,i,3,false) end end
    note(p,boss and "Mire no núcleo. Quando mudar de fase, vença os drones." or "Proteja o sinal • duas ondas")
end
local function fire(p,now)
    if now<p.cool then return end
    p.cool=now+(p.d.craft.gun and .17 or .24)
    local dmg=p.d.craft.gun and 26 or 16
    if p.mode=="orbit" and p.f.raiders and not p.f.wreck then
        local f=p.f
        local hit=N.lock(f)
        send(p,"laser",0,hit)
        if not hit then return end
        f.enemy=f.enemy-dmg
        if f.enemy<=0 then
            f.raiders=f.raiders-1 p.d.kills=p.d.kills+1
            send(p,"detonate")
            if f.raiders<=0 then f.raiders=nil f.enemy=nil f.alert=nil complete(p)
            else
                f.enemy=(113+31*(3-f.raiders))*(.8+.14*p.d.diff)
                f.duel=f.duel+2.33 f.reload=2.8 f.alert=false
            end
        end
        return
    end
    if p.mode~="ground" then return end
    local pos=at(p)
    if not pos then return end
    local z=p.z
    local best,rng=nil,172
    for i,e in ipairs(z.enemies) do
        local dist=(pos-V(e.x,e.y,e.z)).Magnitude
        if dist<rng and not (e.boss and #z.enemies>1) then best=i rng=dist end
    end
    if not best then
        if now>p.notice then note(p,"Nenhum alvo a 172 m.") p.notice=now+2 end
        return
    end
    local target=z.enemies[best]
    target.hp=target.hp-dmg
    z.battle.seen[p]=true
    for _,q in pairs(profiles) do if q.z==z then send(q,"laser",p.plr.UserId,V(target.x,target.y,target.z)) end end
    if target.hp<=0 then
        for _,q in pairs(profiles) do if q.z==z and not q.f then send(q,"detonate",V(target.x,target.y,target.z),target.boss) end end
        table.remove(z.enemies,best)
        p.d.kills=p.d.kills+1 p.d.inv[1]=p.d.inv[1]+1 state(p)
    elseif target.boss and target.phase<3 and target.hp<target.max*(1-target.phase*.33) then
        target.phase=target.phase+1
        for i=1,3 do enemy(z,z.battle.site,i,3,false) end
    end
end
local function battle(z,dt)
    local f=z.battle
    if not f then return end
    local nearby={}
    for _,p in pairs(profiles) do
        if p.z==z and p.mode=="ground" and close(p,f.site,202) then
            table.insert(nearby,p) f.seen[p]=true
        end
    end
    if #z.enemies==0 then
        if not f.boss and f.wave==1 then
            f.wave=2
            for i=1,5 do enemy(z,f.site,i,5,false) end
        else
            for p in pairs(f.seen) do
                if p.z==z then
                    if z.b.id=="earth" then p.d.flags.arena=true payout(p,3,"Defesa concluída")
                    elseif z.b.task~="final" or p.d.log[p.body]==1 then complete(p) end
                end
            end
            z.battle=nil
        end
        return
    end
    if #nearby==0 then return end
    for _,e in ipairs(z.enemies) do
        local p=nearby[1+e.id%#nearby]
        local pos=at(p)
        if pos then
            e.t=e.t-dt
            local charge=(e.boss and 1.24 or 1.06)-.09*(p.d.diff-1)
            if not e.ax and e.t<=charge then
                e.ax=pos.X e.az=pos.Z
                e.ay=A.zoneHeight(z.b,z.points,e.ax,e.az)
                e.rad=e.boss and 20+e.phase*2 or e.kind=="dart" and 10 or 14
            end
            if e.t<=0 then
                for _,q in ipairs(nearby) do
                    local v=at(q)
                    if v and A.dist(e.ax,e.az,v.X,v.Z)<e.rad and v.Y-e.ay<16 then
                        damage(q,e.boss and (35+e.phase*7) or 21)
                    end
                    send(q,"strike",V(e.x,e.y,e.z),V(e.ax,e.ay+1,e.az))
                end
                e.ax=nil e.az=nil e.t=(e.boss and (3.12-e.phase*.47) or (3.05+.23*(e.id%5)))*(1.12-.1*p.d.diff)
            elseif not e.ax and e.boss then
                local arc=os.clock()*.44
                local size=13+e.phase*6
                e.x=f.site.x+math.cos(arc)*size
                e.z=f.site.z+math.sin(arc)*size
                e.y=f.site.y+32+8*math.sin(arc*3)
            elseif not e.ax and not e.boss then
                local a=e.id*2.4+os.clock()*.32
                local d=math.min(1,dt*.61)
                e.x=e.x+(pos.X+math.cos(a)*36-e.x)*d
                e.z=e.z+(pos.Z+math.sin(a)*36-e.z)*d
                e.y=A.zoneHeight(z.b,z.points,e.x,e.z)+13
            end
        end
    end
end
local function puzzle(p,kind)
    local seq={}
    for i=1,3+p.d.diff do seq[i]=math.random(1,4) end
    p.puzzle={kind=kind,seq=seq,expires=os.clock()+90}
    send(p,"cipher",seq)
end
local function solve(p,seq)
    local m=p.puzzle
    if not m or type(seq)~="table" or m.expires<os.clock() then return end
    p.puzzle=nil
    for i,n in ipairs(m.seq) do
        if n~=seq[i] then note(p,"Sequência incorreta. Tente de novo.") return end
    end
    if m.kind=="relay" and p.body=="earth" then
        p.d.flags.relay=true payout(p,2,"Projeto do estaleiro recebido")
    elseif m.kind=="secret" then
        p.d.secrets[p.body]=true payout(p,4,"Caixa-preta recuperada")
    elseif m.kind=="vault" or A.bodies[p.body].task=="excavate" or p.body=="oasis" then
        p.d.log[p.body]=1 note(p,"Coordenadas decifradas") state(p)
    else complete(p) end
end
local function groundUse(p,id,now)
    local d,z=p.d,p.z
    local it=type(id)=="number" and z.points[id] or nil
    if not it or not close(p,it,it.kind=="vault" and 27 or 21) then return end
    local k=it.kind
    if it.m then
        if (p.gather[id] or 0)>now then return end
        p.gather[id]=now+110
        d.inv[it.m]=d.inv[it.m]+2
        send(p,"loot",id,110)
        note(p,"+2  "..it.label) state(p) return
    end
    if k=="landing" then
        p.air=oxygen(p) p.hp=shield(p)
        if d.craft.ship then liftOff(p) else note(p,"Escudo restaurado. Construa a Íbis para decolar.") end
        return
    elseif k=="secret" then
        if not d.secrets[p.body] then puzzle(p,k) else note(p,"Memória já recolhida.") end
        return
    end
    local taskName=Q.job(z.b,d)
    if k~=taskName then note(p,"Siga o marcador do objetivo atual.") return end
    if k=="wreck" then d.flags.wreck=true payout(p,1,"Diário recuperado")
    elseif k=="radio" then send(p,"ending")
    elseif k=="arena" or z.b.task=="hunt" then startFight(p,it)
    elseif k=="relay" or (k=="vault" and p.body=="citadel") then puzzle(p,k)
    elseif k=="vault" then complete(p)
    else
        d.log[p.body]=(d.log[p.body] or 0)+1
        if d.log[p.body]>=3 then complete(p) else payout(p,1,"Frequência alinhada") end
    end
end
local function build(p,i)
    if type(i)~="number" or not A.gear[i] then return end
    local d=p.d
    local ok,reason=Q.canBuild(d,i)
    if not ok then note(p,reason) return end
    local r=root(p)
    if not r then return end
    local plan=A.gear[i]
    local key=plan[6]
    if i<=3 and p.body~="earth" then note(p,"Projeto disponível na Terra.") return end
    if i==1 or i==2 or i==7 then
        if #d.bases>=40 then note(p,"Limite de instalações atingido.") return end
        local pos=r.Position-p.z.o+r.CFrame.LookVector*18
        if abs(pos.X)<27 and abs(pos.Z)<26 then
            -- Keep the landing pad and ramp clear of player structures.
            pos=pos+V(pos.X<=0 and -31 or 31,0,0)
        end
        local y=A.zoneHeight(p.z.b,p.z.points,pos.X,pos.Z)
        if (A.wet(p.z.b) and y<A.sea) or math.abs(pos.X)>900 or math.abs(pos.Z)>900 then note(p,"Procure solo seco e firme.") return end
        for _,m in ipairs(d.bases) do
            if m.id==p.body and A.dist(pos.X,pos.Z,m.x,m.z)<16 then note(p,"Afaste-se da outra instalação.") return end
        end
        table.insert(d.bases,{x=math.floor(pos.X),y=y,z=math.floor(pos.Z),id=p.body,type=key})
    end
    for j=1,3 do d.inv[j]=d.inv[j]-plan[j+2] end
    if i~=7 then d.craft[key]=true end
    p.air=oxygen(p) p.hp=shield(p)
    state(p) note(p,plan[1].." • pronto")
end
local function lab(p,action,param)
    if not isOwner(p.plr) then return end
    if action=="open" and not p.real then
        p.real=p.d p.d=copy(p.d) p.god=true p.fast=true
        if p.f then p.f.boost=0 end
        if p.mode=="menu" or p.mode=="ground" then land(p,p.d.home) else state(p) end
        note(p,"ADM ativado • progresso temporário")
        return
    end
    if not p.real then return end
    if action=="close" then
        p.d=p.real p.real=nil p.god=nil p.fast=nil p.gravity=nil p.f=nil
        if p.d.journey then
            p.body=p.d.journey.from
            travel(p,p.d.journey.to,p.d.journey.elapsed,p.d.journey.auto)
        else land(p,p.d.home) end
        return
    elseif action=="diff" then p.d.diff=p.d.diff%3+1
    elseif action=="items" then p.d.inv={999,999,999}
    elseif action=="god" then p.god=not p.god p.hp=shield(p)
    elseif action=="fast" then p.fast=not p.fast
    elseif action=="g" then
        local choices={.165,.379,1,2.53}
        p.gi=((p.gi or 0)+1)%5
        p.gravity=choices[p.gi]
    elseif action=="jump" and p.z and p.mode=="ground" then
        local k=Q.job(p.z.b,p.d)
        place(p,p.z.points[k] or p.z.points.landing)
    elseif action=="launch" then
        p.d.craft.ship=true
        if p.mode=="ground" and p.body=="earth" then liftOff(p) return end
        land(p,"earth") note(p,"Terra • decole na plataforma.") return
    elseif action=="entry" then
        -- Start in free flight, before the descent trigger, with no lateral motion.
        p.d.craft.ship=true
        orbit(p,"earth")
        local f=p.f
        f.pz=1.094 f.r=f.pz f.vx=0 f.vz=-.07 f.speed=.07 f.vr=-.07 f.h=0
        p.goal="earth" state(p) return
    elseif action=="edge" then
        p.d.craft.ship=true
        orbit(p,"earth")
        local f=p.f
        local x,y,z=0,0,-38600
        local id=N.nearest(x,y,z)
        f.px=x f.py=y f.pz=z f.vx=0 f.vy=0 f.vz=-137/S.rate
        N.rebase(f,"earth",id)
        p.body=id p.goal="m31" state(p) return
    elseif action=="boss" then
        p.d.craft.ship=true p.d.craft.gun=true
        p.d.log.citadel=1 p.d.done.citadel=nil p.testBoss=true
        land(p,"citadel") return
    elseif action=="fly" and type(param)=="string" and A.bodies[param] then
        p.d.craft.ship=true
        if A.bodies[param].land then land(p,param) else orbit(p,param) end
        return
    elseif action=="kit" then
        for i=1,8 do if i~=7 then p.d.craft[A.gear[i][6]]=true end end
        p.d.flags={wreck=true,relay=true,arena=true}
        p.d.inv={999,999,999}
    elseif action=="fresh" then p.d=Q.fresh() land(p,"earth") return end
    gravity(p) state(p)
end
local function sample(p)
    local b,f=A.bodies[p.body],p.f
    if f.r>11 or f.launch then note(p,"Aproxime-se do astro primeiro.") return end
    if b.land or f.inside or f.wreck then return end
    if p.d.done[p.body] then note(p,"Dados já catalogados.") return end
    if b.kind=="nebula" then puzzle(p,"gas") return end
    if f.raiders then return end
    local good,total=Q.window(b,f)
    if not good then note(p,"Fora da janela de leitura") return end
    if f.t<(f.nextSample or 0) then return end
    f.nextSample=f.t+(b.kind=="pulsar" and .57 or .48)
    f.samples=f.samples+1
    if f.samples>=total then complete(p)
    else note(p,"Dados da sonda  •  "..f.samples.."/"..total) end
end
local function command(plr,op,a,b)
    local p=profiles[plr]
    if not p or type(op)~="string" then return end
    local now=os.clock()
    if op=="ready" then
        if not p.ready or now-p.ready>3 then p.ready=now state(p) end
        return
    end
    if not p.d or not p.ready then return end
    if now-p.counter>1 then p.counter=now p.events=0 end
    p.events=p.events+1
    if p.events>42 then return end
    if op=="helm" and p.f then
        if type(a)~="table" then return end
        for i,limit in ipairs({1,1,1,3.15,3.15,3.15}) do
            if type(a[i])~="number" or not (abs(a[i])<=limit) then return end
        end
        local f=p.f
        if f.inside or f.wreck then return end
        if f.descent then
            local radial=-math.sin(a[4])*math.cos(a[5])*f.nx+math.sin(a[5])*f.ny-math.cos(a[4])*math.cos(a[5])*f.nz
            if a[2]<-.61 or f.descent<.65 and a[2]>.55 and radial>.58 then
                f.descent=nil f.plasma=0 f.assist=nil f.vr=.46
                f.vx,f.vy,f.vz=.46*f.nx,.46*f.ny,.46*f.nz
                note(p,"Arremetida • controle manual")
            end
            return
        end
        if abs(a[1])+abs(a[2])+abs(a[3])>.001 then cancel(p) end
        f.tx,f.ty,f.lift,f.yaw,f.pitch,f.roll=a[1],a[2],a[3],a[4],a[5],a[6]
        p.lastSteer=now
        return
    elseif op=="fire" then fire(p,now) return end
    if now<p.action then return end
    p.action=now+.13
    if op=="admin" and p.mode~="loading" then lab(p,a,b) return end
    if op=="menu" and p.mode~="menu" then
        depart(p)
        if p.real then p.d=p.real p.real=nil p.testBoss=nil end
        p.god=nil p.gravity=nil p.fast=nil
        p.mode="menu" p.body=p.d.home
        state(p) task.spawn(save,p,false) return
    end
    if p.mode=="menu" then
        if op=="begin" then
            if type(a)=="number" and A.difficulties[a] then p.d.diff=a end
            local trip=p.d.journey
            if trip and A.bodies[trip.from] and Q.canFly(p.d,A.bodies[trip.to]) then
                p.body=trip.from
                travel(p,trip.to,trip.elapsed,trip.auto)
            else land(p,p.d.home) end
        end
        return
    end
    if p.f then
        local f=p.f
        if op=="fast" and p.real then
            f.boost=f.boost==0 and 4 or f.boost==4 and 16 or 0
            return
        elseif f.inside or f.wreck then
            if op=="recover" then land(p,p.d.home) end
            return
        elseif f.descent then return
        elseif op=="pilot" then
            if f.auto or f.assist then cancel(p)
            elseif (A.bodies[p.body].kind=="hole" or A.bodies[p.body].kind=="quasar") and f.r<3 then
                note(p,"Abaixo de 3 Rs • controle manual")
            elseif p.goal and (p.goal~=p.body or f.r>10) then travel(p,p.goal,0,true)
            elseif f.r>10 then note(p,"Marque um destino no Atlas.")
            elseif S.pilot(A.bodies[p.body],f) then note(p,"ÍRIS • aproximação assistida") end
            return
        elseif op=="brake" then cancel(p) f.assist="brake" return end
    end
    if op=="solve" then solve(p,a) return end
    if p.mode=="ground" then
        if op=="use" then groundUse(p,a,now)
        elseif op=="build" then build(p,a)
        elseif op=="end" and Q.chapter(p.d)==15 and p.body=="earth" and close(p,p.z.points.radio,25)
            and type(a)=="number" and Q.ends[a] and (a<3 or Q.count(p.d.secrets)>=3) then
            p.d.ending=a state(p) send(p,"credits",a) task.spawn(save,p,false)
        elseif op=="dash" and now>=p.dash then
            local r=root(p) local h=r and r.Parent:FindFirstChildOfClass("Humanoid")
            if not h then return end
            local dir=h.MoveDirection.Magnitude>.1 and h.MoveDirection or r.CFrame.LookVector
            p.dash=now+(p.d.craft.shield and 1.8 or 3.25)
            p.invul=now+.47
            r.AssemblyLinearVelocity=dir*(p.d.craft.boots and 124 or 92)+V(0,12,0)
            send(p,"dash",dir)
        elseif op=="return" and now>=p.recover then
            p.recover=now+22 place(p,p.z.points.landing)
        end
    elseif p.mode=="orbit" then
        local f=p.f
        if (op=="go" or op=="mark") and type(a)=="string" and A.bodies[a] then
            if op=="mark" then
                p.goal=a state(p) note(p,"GPS • "..A.bodies[a].name) return
            end
            if f.launch then note(p,"Espere a inserção orbital ou assuma o manche.") return end
            if (A.bodies[p.body].kind=="hole" or A.bodies[p.body].kind=="quasar") and f.r<3 then note(p,"Abaixo de 3 Rs • controle manual") return end
            if a~=p.body or f.r>10 then travel(p,a,0,b==true) end
        elseif op=="hold" and f.r<12 and not f.launch then
            f.auto=false
            if S.hold(A.bodies[p.body],f) then note(p,"Circularizando") else note(p,"Órbita instável") end
        elseif op=="use" then sample(p)
        elseif op=="dash" and now>=p.dash then
            p.dash=now+3 p.invul=now+.72 send(p,"evade")
        end
    end
end
net.OnServerEvent:Connect(command)
local function tick(p,dt,now)
    if not p.d or not p.ready or p.mode=="loading" or p.mode=="menu" then return end
    local f,z=p.f,p.z
    if f and now-p.lastSteer>.52 then f.tx=0 f.ty=0 f.lift=0 end
    if f then
        local id=p.body
        local b=A.bodies[id]
        local duration=dt*max(1,f.boost)
        local alive,result=true,nil
        if p.mode=="route" then
            local trip=p.d.journey
            p.d.journey.elapsed=min(trip.duration,trip.elapsed+duration)
            f.t=f.t+duration*S.rate
            local near,arrived=N.transfer(f,trip)
            p.body=near
            if arrived then
                p.mode="orbit" p.visit=p.visit+1 p.d.journey=nil p.from=nil p.duration=nil
                f.boost=0
                if trip.auto then S.pilot(A.bodies[near],f)
                elseif A.bodies[near].kind=="hole" or A.bodies[near].kind=="quasar" then plunge(f) end
                state(p)
            elseif near~=id then state(p) end
        elseif f.inside or f.wreck then
            f.t=f.t+duration*S.rate
            if f.inside then
                f.inside=f.inside+duration
                f.r=1/(1+f.inside*.092)
                f.px,f.py,f.pz=f.nx*f.r,f.ny*f.r,f.nz*f.r
            end
        elseif f.descent then
            if N.descend(b,f,duration) then land(p,p.body) return end
        elseif f.launch then
            N.launch(b,f,f.launch+duration)
            if not f.launch then
                f.boost=0 note(p,"Órbita livre • arraste para olhar, manche para acelerar.")
            end
        else
            local remaining=duration
            while remaining>.00001 do
                local step=min(.1,remaining)
                remaining=remaining-step
                b=A.bodies[p.body]
                if (f.r>8 and (not f.assist or f.assist=="brake")) or f.speed*S.rate>6 then
                    p.body,alive=N.cruise(p.body,f,step)
                else
                    alive,result=S.step(b,f,step*S.rate*S.timeScale(b,f))
                end
                if not alive or result or N.approach(A.bodies[p.body],f) then break end
            end
            b=A.bodies[p.body]
            if b.land and (result=="land" or not alive or N.approach(b,f)) then
                approach(p)
            elseif not alive then
                local hole=b.kind=="hole" or b.kind=="quasar"
                f.assist=nil f.auto=false f.power=0 f.boost=0 f.clock=0 f.plasma=0 f.heat=0
                f.nx,f.ny,f.nz=N.unit(f.px,f.py,f.pz)
                f.px,f.py,f.pz=f.nx,f.ny,f.nz
                f.r=1 f.vx=0 f.vy=0 f.vz=0 f.speed=0 f.vr=0
                if hole then
                    f.inside=0
                    note(p,"Horizonte cruzado • transmissão perdida")
                else
                    f.wreck=true p.d.loss=p.d.loss+1
                    note(p,"Sinal perdido • escolha Resgate no menu da nave.")
                end
                state(p)
            end
            if p.body~=id then state(p) end
        end
        b=A.bodies[p.body]
        if p.pad and not f.descent and (f.r-1)*S.radiusKm(b)>5 then finishPad(p) state(p) end
        if p.mode=="orbit" and not f.wreck and not f.inside and not f.descent and not f.launch then
            arrive(p)
            local hot=f.plasma>.62 or ((b.kind=="star" or b.kind=="giant") and f.r<2.22) or (b.kind=="gas" and f.r<1.46) or
                 (b.kind=="magnetar" and f.r<4 and f.t%3.2<.68)
            f.heat=math.clamp(f.heat+dt*(hot and 33 or -18),0,100)
            if f.heat>=95 then damage(p,dt*15) end
            if f.raiders and f.r>12 then f.raiders=nil f.alert=nil f.enemy=nil end
            if f.raiders then
                f.duel=f.duel+dt
                f.reload=f.reload-dt
                local urgency=(3-f.raiders)*.12+.12*(p.d.diff-1)
                f.alert=f.reload<1.32-urgency
                if f.alert and not f.aiming then
                    f.aiming=true
                    send(p,"lock")
                end
                if f.reload<=0 then
                    f.reload=3.95-.32*p.d.diff-.31*(3-f.raiders)
                    f.aiming=nil
                    send(p,"incoming")
                    if now<p.invul or abs(f.tx)>.62 or abs(f.lift or 0)>.62 then note(p,"Disparo desviado")
                    else damage(p,32) end
                end
            end
        end
        if p.f~=f then return end
    elseif z then
        local pos=at(p)
        if not pos then return end
        if pos.Y<4 or abs(pos.X)>932 or abs(pos.Z)>932 then
            place(p,z.points.landing) note(p,"Retorno ao perímetro seguro")
        end
        local refill=A.dist(pos.X,pos.Z,0,0)<28
        for _,m in ipairs(p.d.bases) do
            if m.id==p.body and A.dist(pos.X,pos.Z,m.x,m.z)<24 then refill=true end
        end
        local drain=(p.body~="earth" or pos.Y<A.sea-1) and (.6+.19*p.d.diff) or 0
        p.air=math.clamp(p.air+dt*(refill and 38 or -drain),0,oxygen(p))
        if p.air==0 then damage(p,dt*12) end
        if not z.battle or refill then p.hp=min(shield(p),p.hp+dt*8) end
        if now>p.forceTime then gravity(p) p.forceTime=now+.8 end
    end
    send(p,"tick",{visit=p.visit,hp=p.hp,max=shield(p),air=p.air,cap=oxygen(p),dash=max(0,p.dash-now),f=f,
        enemies=not f and z and z.enemies or {},wave=z and z.battle and z.battle.wave or 0})
end
local budget=0
Run.Heartbeat:Connect(function(dt)
    budget=budget+dt
    if budget<.094 then return end
    local step=math.min(.24,budget) budget=0
    local now=os.clock()
    for _,z in ipairs(T.slots) do if z.users>0 and z.battle then battle(z,step) end end
    for _,p in pairs(profiles) do tick(p,step,now) end
end)
local function add(plr)
    if profiles[plr] then return end
    local p={plr=plr,key="p_"..plr.UserId,mode="menu",body="earth",visit=0,
        cool=0,invul=0,dash=0,notice=0,action=0,counter=0,events=0,forceTime=0,lastSteer=0}
    profiles[plr]=p
    local function spawnChar(character)
        local r=character:WaitForChild("HumanoidRootPart",12)
        if not r then return end
        r.Anchored=true
        if p.mode=="ground" then
            place(p,p.z.points.landing) r.Anchored=false gravity(p)
            p.hp=shield(p) p.air=oxygen(p)
        elseif p.mode=="loading" then
            land(p,p.body)
        else
            r.CFrame=CFrame.new(0,1200+plr.UserId%500,0)
        end
        state(p)
    end
    plr.CharacterAdded:Connect(spawnChar)
    if plr.Character then task.spawn(spawnChar,plr.Character) end
    task.spawn(load,p)
end
Players.PlayerAdded:Connect(add)
for _,plr in ipairs(Players:GetPlayers()) do add(plr) end
local closing=0
Players.PlayerRemoving:Connect(function(plr)
    local p=profiles[plr]
    if p then
        profiles[plr]=nil release(p)
        closing=closing+1 save(p,true) closing=closing-1
    end
end)
game:BindToClose(function()
    for _,p in pairs(profiles) do
        closing=closing+1
        task.spawn(function() save(p,true) closing=closing-1 end)
    end
    local t=os.clock()
    while closing>0 and os.clock()-t<26 do task.wait(.1) end
end)
if game.CreatorType==Enum.CreatorType.Group then
    task.spawn(function()
        local ok,g=pcall(function() return game:GetService("GroupService"):GetGroupInfoAsync(game.CreatorId) end)
        if ok and g.Owner then
            owner=g.Owner.Id
            for _,p in pairs(profiles) do state(p) end
        end
    end)
end
task.spawn(function() T.get(A.bodies.earth) end)
while task.wait(55) do
    for _,p in pairs(profiles) do task.spawn(save,p,false) end
end
