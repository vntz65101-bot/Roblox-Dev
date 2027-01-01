local A=require(script.Parent:WaitForChild("Atlas"))
local Sim=require(script.Parent:WaitForChild("OrbitSim"))
local Q={}
function Q.fresh()
    return {v=1,inv={0,0,0},craft={},done={},visited={earth=true},bases={},secrets={},flags={},
        log={},diff=2,kills=0,loss=0,rank=0,home="earth",ending=0}
end
local story={
 {"earth","wreck","Voz no nevoeiro","Recupere o diário da nave caída.","ÍRIS  /  Estou recebendo um pedido de socorro do futuro. É a sua voz."},
 {"earth","build1","Luz própria","Recolha recursos e instale o reator pelo menu Base.","O diário contém coordenadas da Lua e uma data que ainda não chegou."},
 {"earth","relay","A frequência","Sintonize o observatório no alto do vale.","Há máquinas rondando a antena. Use o pulso e saia das áreas marcadas."},
 {"earth","build2","Pátio de lançamento","Construa o estaleiro perto do pouso.","O sinal abriu o projeto de uma nave de longo alcance."},
 {"earth","arena","Sentinelas","Ative o núcleo da cratera e resista às ondas.","O Arquivo não quer que você decole. Mire nos drones azuis primeiro."},
 {"earth","build3","Primeira luz","Monte a Íbis pelo menu Base.","O céu é enorme. Comece pelo mar de crateras na Lua."},
 {"luna","lunar","O outro lado","Reconstitua a triangulação na Lua.","As antenas guardam atrasos diferentes. Ligue B, depois A e por fim C."},
 {"mars","mars","O gigante de ferro","Derrube o Colosso de Mariner.","Os drones protegem o gigante. Quebre a escolta quando o escudo subir."},
 {"jove","gas","Olho da tormenta","Colete três leituras na atmosfera de Júpiter.","Abaixo das nuvens não existe chão. Mantenha a nave na faixa segura."},
 {"sgr","hole","Ponto sem volta","Registre o horizonte de Sagittarius A*.","O sinal vem de outra galáxia. Aproxime-se, estabilize e deixe a sonda trabalhar."},
 {"oasis","oasis","O coral que canta","Encontre a câmara submersa em Pelágia.","Os oceanos de Andrômeda guardam a voz de quem construiu o Arquivo."},
 {"pulse","pulsar","Farol sem costa","Sincronize três pulsos no sistema Coroa.","O feixe varre o céu. Acerte a janela de recepção."},
 {"death","nova","A última estrela","Fotografe o instante da expansão no Sino.","Cada mundo preservado pelo Arquivo custou um sol. O próximo é o nosso."},
 {"citadel","final","Catedral Zero","Inicie a batalha contra o Arquivista.","A mesma voz em todas as frequências. O Arquivista copiou você."},
 {"earth","radio","O primeiro eco","Regresse ao rádio na Terra e decida o destino do sinal.","Há duas respostas possíveis. Uma devolve as memórias. A outra corta o ciclo."},
}
Q.story=story
function Q.chapter(d)
    local f,c=d.flags,d.craft
    local passed={f.wreck,c.reactor,f.relay,c.dock,f.arena,c.ship}
    for i=1,6 do if not passed[i] then return i,story[i] end end
    for i=7,14 do if not d.done[story[i][1]] then return i,story[i] end end
    if d.ending==0 then return 15,story[15] end
    return 16,{"earth","free","Depois do silêncio","Explore o atlas. Procure caixas-pretas.","O universo continua aberto."}
end
function Q.canFly(d,b)
    return b~=nil and d.craft.ship==true
end
function Q.canBuild(d,i)
    local p=A.gear[i]
    if not p then return false,"Projeto inválido" end
    if d.craft[p[6]] then return false,"Já instalado" end
    if i==1 and not d.flags.wreck then return false,"Recupere o diário nos destroços." end
    if i==2 and not (d.flags.relay and d.craft.reactor) then return false,"Ligue o reator e sintonize o observatório." end
    if i==3 and not (d.craft.dock and d.flags.arena) then return false,"Construa o estaleiro e vença as sentinelas." end
    if i>3 and not d.craft.reactor then return false,"Instale o reator primeiro." end
    for j=1,3 do if p[2+j]>d.inv[j] then return false,"Falta "..A.materials[j] end end
    return true
end
function Q.job(b,d)
    if b.id=="earth" then
        local n,step=Q.chapter(d)
        if n<=6 or n==15 then return step[2],step[4] end
        return "landing","Decole no módulo de pouso."
    end
    if d.done[b.id] then return "landing","Setor pesquisado. Volte para a nave." end
    local i=d.log[b.id] or 0
    local k=b.task
    if k=="lunar" or k=="pilgrim" then
        local order=k=="lunar" and {"beta","alpha","gamma"} or {"gamma","beta","alpha"}
        return order[i+1],"Ative as antenas na ordem indicada  •  "..i.."/3"
    elseif k=="excavate" or k=="oasis" then
        return i==0 and "relay" or "vault",i==0 and "Decifre o mapa no observatório." or "Extraia a memória da câmara."
    elseif k=="cipher" then return "relay","Reconstrua a transmissão."
    elseif k=="hunt" then return "alpha","Atraia os caçadores e sobreviva."
    elseif k=="final" and i==0 then return "vault","Abra o selo da catedral."
    end
    return "arena", (k=="mars" or k=="final") and "Ative o guardião e destrua o núcleo." or "Defenda a cratera das sentinelas."
end
function Q.orbit(b)
    local kind=b.kind
    if b.land then return "Desça à superfície para explorar." end
    local msg={magnetar="Leia o campo durante a calmaria, entre 3 e 5 R.",quasar="Mapeie os jatos de 4,5 a 7 Rs.",comet="Colha íons na esteira azul, do lado +Z.",belt="Meça a densidade entre 2,3 e 3,2 R.",giant="Registre o limbo entre 3 e 4,5 R.",dwarf="Leia o espectro de 2 a 3,5 R."}
    if msg[kind] then return msg[kind] end
    if kind=="hole" then return "Colha 3 leituras entre 3,1 e 4,9 Rs."
    elseif kind=="gas" then return "Solte sondas entre 1,45 e 2,65 R."
    elseif kind=="pulsar" then return "Registre 3 feixes na janela azul."
    elseif kind=="nova" then return "Registre a frente de choque na janela."
    elseif kind=="station" then return "Derrube os interceptores da estação."
    elseif kind=="nebula" then return "Isole o padrão do gás ionizado."
    elseif kind=="star" then return "Capture o espectro de 2,2 a 3,3 R." end
    return "Registre a órbita."
end
function Q.window(b,f)
    local kind=b.kind
    if kind=="pulsar" then
        local flux=Sim.signal(f)
        return flux>.82 and f.r<=8,3,"feixe • até 8 R",flux
    elseif kind=="magnetar" then return f.t%3.2>1.2 and f.r>=3 and f.r<=5,3,"calmaria • 3–5 R"
    elseif kind=="comet" then return f.pz>1.1 and f.r<5,2,"cauda +Z • até 5 R"
    elseif kind=="quasar" then return f.r>=4.5 and f.r<=7,3,"4,5 – 7 Rs"
    elseif kind=="belt" then return f.r>=2.3 and f.r<=3.2,3,"2,3 – 3,2 R"
    elseif kind=="giant" then return f.r>=3 and f.r<=4.5,2,"3 – 4,5 R"
    elseif kind=="dwarf" then return f.r>=2 and f.r<=3.5,2,"2 – 3,5 R" end
    local cycle=9
    local p=(f.t%cycle)/cycle
    if kind=="hole" then return f.r>=3.1 and f.r<=4.9,3,"3,1 – 4,9 Rs"
    elseif kind=="gas" then return f.r>=1.45 and f.r<=2.65,3,"1,45 – 2,65 R"
    elseif kind=="star" then return f.r>=2.2 and f.r<=3.3,2,"2,2 – 3,3 R"
    elseif kind=="nova" then return p>=.55 and p<=.76,1,"55 – 76%",p
    else return true,1,"" end
end
Q.ends={
    "TRANSMISSÃO  /  As memórias cruzam o vazio. Na manhã seguinte, milhões de rádios na Terra começam a contar histórias de mundos que nunca conheceremos.",
    "SILÊNCIO  /  Você desliga o Arquivo. Nenhuma estrela será sacrificada. Pela primeira vez em séculos, Íris ouve o mar.",
    "NASCENTE  /  As caixas-pretas formam uma rede. Cada civilização guarda um fragmento da outra. O Sol nasce sem dever nada ao universo."
}
function Q.count(t) local n=0 for _,v in pairs(t) do if v then n=n+1 end end return n end
return Q
