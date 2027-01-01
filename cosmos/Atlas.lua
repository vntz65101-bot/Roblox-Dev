-- LIMIAR | physics in nominal g, time compressed for piloting
local A={bodies={},ids={},galaxies={},GS=70,sea=40,extent=960}
local abs,sin,cos=math.abs,math.sin,math.cos
function A.rand(seed)
    local state=seed
    return function() state=(state*16807)%2147483647 return state/2147483647 end
end
function A.dist(x,z,a,b) return math.sqrt((x-a)^2+(z-b)^2) end
local function galaxy(name,code,tint)
    local g={name=name,code=code,color=tint,systems={},i=#A.galaxies+1}
    table.insert(A.galaxies,g)
    return g
end
local mw=galaxy("Via Láctea","MW",0x8ebcff)
local andr=galaxy("Andrômeda","M31",0xffbc79)
local tri=galaxy("Triângulo","M33",0xa99afb)
local function system(g,name)
    local s={gal=g.i,name=name,ids={},i=#g.systems+1}
    table.insert(g.systems,s)
    return s
end
-- Terrestrial palette, atmosphere, star tint, terrain and geological relief
A.biomes={
    earth={0x436b5f,0x729dc0,0xffdfa3,"Grass",1},
    dust={0xad563d,0xe19e77,0xffdaa8,"Sandstone",1.28},
    lunar={0x8c919e,0x10182e,0xd8e6ff,"Rock",.83},
    frost={0x90d8f2,0x41668e,0xabfaff,"Snow",1.17},
    ocean={0x137d94,0x5dbecd,0xffd5a0,"Sand",.81},
    ash={0x702d31,0x632739,0xff682e,"Basalt",1.54},
    jungle={0x54816b,0x386579,0x66ffd4,"LeafyGrass",1.03},
    glass={0x745396,0x413a7e,0xff93da,"Slate",1.31},
    desert={0xd99e53,0xe79664,0xfee4a1,"Sand",1.19},
}
local sites={"cipher","excavate","siege","pilgrim","hunt"}
local function add(s,id,name,kind,gravity,color,contract,note)
    local i=#A.ids+1
    local bio=A.biomes[kind]
    local b={id=id,name=name,kind=kind,g=gravity,gal=s.gal,sys=s.i,color=color or bio[1],
        seed=i*733+427,index=i,land=bio~=nil,task=contract or (bio and sites[i%5+1] or kind),
        note=note or "Setor ficcional • levantamento da expedição",system=s.name}
    A.bodies[id]=b
    table.insert(A.ids,id)
    table.insert(s.ids,id)
    return b
end
local sol=system(mw,"Sistema Solar")
add(sol,"sun","Sol","star",27.9,0xffc265,nil,"Observe a coroa a distância. Não há solo.")
add(sol,"mer","Mercúrio","lunar",.38,0x89827a,"excavate","Planeta rochoso com grandes variações térmicas.")
add(sol,"ven","Vênus","ash",.904,0xe4bd73,"cipher","Atmosfera densa de CO₂. Traje fictício de pressão.")
add(sol,"earth","Terra","earth",1,nil,"home","Vale das Antenas • origem da transmissão")
add(sol,"luna","Lua","lunar",.165,0xbdbbb1,"lunar","A face distante • campo de interferência")
add(sol,"mars","Marte","dust",.379,nil,"mars","Mariner • procure a subestação soterrada.")
add(sol,"jove","Júpiter","gas",2.53,0xd8a36e,nil,"Gigante gasoso. Somente sondas atmosféricas.")
add(sol,"eu","Europa","frost",.134,0xd5bd99,"excavate","Lua de Júpiter. Oceano provável sob o gelo.")
add(sol,"sat","Saturno","gas",1.065,0xf3d394,nil,"Os anéis são incontáveis pedaços de gelo e rocha.")
add(sol,"titan","Titã","desert",.138,0xc98939,"pilgrim","Lua sob neblina de hidrocarbonetos.")
add(sol,"ura","Urano","gas",.89,0x9ce3e9,nil,"Gigante de gelo com rotação muito inclinada.")
add(sol,"nep","Netuno","gas",1.14,0x476dec,nil,"Ventos supersônicos na alta atmosfera.")
add(sol,"plu","Plutão","frost",.063,0xc9ad99,"hunt","Planeta anão no cinturão de Kuiper.")
local regions={
 {"Sagittarius A*","Órion","Ícaro","Centelha","Véu","Cisne","Selene","Olho de Sal"},
 {"M31*","Nácar","Coroa","Fornalha","Dália","Índigo","Nômade","Mirante"},
 {"Garganta","Vigília","Vórtice","Sino","Maré","Farol","Caldeira","Nimbo"},
}
local names={"Nix","Orla","Aro","Eco","Lume","Cais","Yma","Iara","Vau","Elos","Oníria","Rima","Oásis","Vesper","Orfeu","Alva","Vitra","Eos","Solene","Arco","Noite","Brasa","Iris","Delta"}
local biomes={"earth","frost","ash","jungle","ocean","desert","glass","dust","lunar"}
for gi,g in ipairs(A.galaxies) do
    for si,name in ipairs(regions[gi]) do
        local s=system(g,name)
        local code=g.code.."-"..si
        local r=A.rand((gi*32+si)*9319)
        if si==1 then
            add(s,({"sgr","m31","abyss"})[gi],name,"hole",0,({0xffa456,0x7af5fa,0xc990ff})[gi],nil,
                gi==3 and "Buraco negro estelar fictício. Não há retorno além do horizonte." or "Buraco negro central • a órbita depende da velocidade.")
        else
            local kind=({"","star","pulsar","nova","nebula","star","station","star"})[si]
            local sun=gi==2 and si==3 and "pulse" or gi==3 and si==4 and "death" or code
            add(s,sun,name,kind,kind=="star" and 16+gi*3 or 0,
                ({star=({0xffc26d,0x98ceff,0xf2835f})[gi],pulsar=0x70f7ff,nova=0xff8058,nebula=0xea7aff,station=0x7efbe3})[kind])
        end
        local first=math.floor(r()*9)
        for j=1,(si==1 and 2 or 6) do
            local k=j==5 and "gas" or biomes[(first+4*j)%9+1]
            local id=code.."-"..j
            local label=names[(gi-1)*8+si].." "..({"I","II","III","IV","V","VI"})[j]
            local task
            if gi==2 and si==2 and j==2 then id,label,k,task="oasis","Pelágia","ocean","oasis"
            elseif gi==3 and si==2 and j==1 then id,label,k,task="citadel","Catedral Zero","glass","final" end
            add(s,id,label,k,math.floor((.18+1.47*r())*100)/100,k=="gas" and 0xe8a579 or nil,task)
        end
    end
end
-- New sectors are appended so legacy site seeds and saved IDs stay stable.
local extra={
    {1,"Lira","mag","Vigia","magnetar",0x94daff,"Sintonize o magnetômetro entre as descargas."},
    {1,"Lira","icefall","Cinza","comet",0xc2ecff,"Atravesse a cauda de íons e recolha amostras."},
    {1,"Alvorada","ember","Âmbar","giant",0xf47539,"Gigante vermelha • evite a baixa coroa."},
    {1,"Alvorada","dwarf","Sal","dwarf",0xddf2ff,"Anã branca companheira de Âmbar."},
    {2,"Poço Azul","qso","Nadir","quasar",0x8ad7ff,"Núcleo ativo • estude os jatos a distância."},
    {2,"Poço Azul","drift","Sem Sol","lunar",0x637690,"Mundo errante no frio interestelar."},
    {3,"Umbral","cloud","Berçário","nebula",0xff7299,"Levantamento do hidrogênio."},
    {3,"Umbral","belt","O Enxame","belt",0xceb699,"Atravesse o anel de fragmentos."},
}
for _,v in ipairs(extra) do
    local g=A.galaxies[v[1]]
    local s=g.systems[#g.systems]
    if s.name~=v[2] then s=system(g,v[2]) end
    add(s,v[3],v[4],v[5],v[3]=="drift" and .46 or 0,v[6],nil,v[7])
end
A.materials={"Liga","Quartzo","Célula"}
A.difficulties={"Explorador","Veterano","Abismo"}
A.gear={
 {"Reator solar","Reator da base. Fornece energia ao estaleiro.",3,2,0,"reactor"},
 {"Estaleiro","Constrói a nave e libera o acesso à órbita.",4,2,1,"dock"},
 {"Íbis • nave","Propulsor, escudo e canhão de pulso.",4,3,2,"ship"},
 {"Canhão II","Eleva o dano do pulso em terra e no espaço.",4,4,2,"gun"},
 {"Dínamo","Escudo maior e propulsão com menor intervalo.",5,2,3,"shield"},
 {"Reciclador","Dobra a autonomia do traje e amplia a reserva.",3,5,2,"tank"},
 {"Pouso avançado","Abrigo local com reposição de ar e escudo.",3,1,0,"tent"},
 {"Salto vetorial","Velocidade e impulso extra nos trajetos.",4,3,3,"boots"},
}
A.nodes={
 {0,0,"landing","Módulo de pouso"},{-41,-72,"wreck","Destroços da Íbis"},
 {181,-238,"relay","Observatório"},{-358,-315,"alpha","Antena A"},
 {348,196,"beta","Antena B"},{-236,371,"gamma","Antena C"},
 {52,-540,"arena","Cratera do Vigia"},{-483,92,"vault","Câmara de eco"},
 {489,-347,"secret","Caixa-preta"},{-35,24,"radio","Rádio de retorno"},
}
A.kinds={magnetar="Magnetar",comet="Cometa",giant="Gigante vermelha",dwarf="Anã branca",quasar="Quasar",belt="Cinturão",star="Coroa estelar",pulsar="Pulsar",gas="Atmosfera",hole="Horizonte de eventos",nova="Supernova",nebula="Nebulosa",station="Estação",earth="Biosfera",lunar="Regolito",ash="Vulcões",glass="Cristais",dust="Cânions",ocean="Arquipélago",jungle="Selva",frost="Gelo",desert="Dunas"}
function A.locations(b)
    local all={}
    local rand=A.rand(b.seed*31)
    local function push(x,z,k,label,m)
        local i=#all+1
        local it={x=math.floor(x),z=math.floor(z),kind=k,label=label,m=m,i=i}
        all[i]=it
        if not m then all[k]=it end
    end
    local turn=b.id=="earth" and 0 or rand()*6.28
    local c,s=cos(turn),sin(turn)
    for _,p in ipairs(A.nodes) do
        local scale=b.id=="earth" and 1 or .72+rand()*.42
        push((p[1]*c-p[2]*s)*scale,(p[2]*c+p[1]*s)*scale,p[3],p[4])
    end
    for i=1,78 do
        local a=i*2.39996+rand()*.45
        local d=i<=12 and 49+7*i or 140+rand()*575
        local m=(i-1)%3+1
        push(cos(a)*d,sin(a)*d,"ore",A.materials[m],m)
    end
    return all
end
-- Continuous height shared by terrain, foliage, and interaction tests.
function A.height(b,x,z)
    local a=b.seed*.001
    local m=A.biomes[b.kind][5]
    local d=math.sqrt(x*x+z*z)
    local blend=math.clamp((d-55)/117,0,1)
    local hills=math.noise(x/187,z/187,a)*62+math.noise(x/63,z/63,a+11)*14+3*sin(x/28+z/52)
    local ridge=math.max(0,(d-512)/400)
    local coast=(b.kind=="ocean" and 22 or b.kind=="earth" and 4 or -24)
    local gully=b.kind=="earth" and math.max(0,math.min(1,(x-325)/160))*38 or 0
    local feature=0
    if b.kind=="lunar" or b.id=="eu" then
        -- Recessed crater floors and raised ejecta rings, varied by cell.
        local cell=b.id=="eu" and 248 or 177
        local i,j=math.floor(x/cell),math.floor(z/cell)
        local seed=sin(i*67.87+j*178.75+a*8)
        local dx=x/cell-i-.5+.09*seed
        local dz=z/cell-j-.5+.12*cos(27*seed)
        local u=math.sqrt(dx*dx+dz*dz)/(.274+seed*.061)
        if u<1.32 then
            feature=13*math.exp(-((u-.96)/.158)^2)-21*math.max(0,1-u^2)
        end
        if b.id=="eu" then hills=hills*.52 end
    elseif b.kind=="desert" or b.kind=="dust" then
        local v=x*.052+z*.018+sin(z/78)*1.8+a*11
        feature=10*sin(v)+4*sin(v*2)-2*cos(v*3)
        if b.kind=="dust" then feature=feature+32*math.clamp((hills-8)/15,0,1) end
    elseif b.kind=="ocean" then
        feature=-7+18*math.cos(x*.014+2*math.sin(z*.022))
    elseif b.kind=="glass" or b.kind=="ash" then
        feature=19*math.sin(x*.017+z*.023+a)+21*math.abs(sin(z/33+a))
    end
    local high=55+blend*(m*hills+feature-coast-gully)+ridge*(90+88*math.noise(x/116,z/110,a))
    return math.floor(math.max(17,high)+.5)
end
function A.zoneHeight(b,points,x,z)
    local h=A.height(b,x,z)
    for i=1,10 do
        local p=points[i]
        local d=(p.x-x)^2+(p.z-z)^2
        if d<3136 then
            local w=math.clamp((math.sqrt(d)-24)/32,0,1)
            local y=p.y or math.max(47,A.height(b,p.x,p.z))
            return y+(h-y)*w*w*(3-2*w)
        end
    end
    return h
end
function A.sites(b)
    local pts=A.locations(b)
    for i,p in ipairs(pts) do
        if not p.m then p.y=(b.kind=="ocean" and p.kind=="vault") and 23 or math.max(47,A.height(b,p.x,p.z))
        else p.y=A.zoneHeight(b,pts,p.x,p.z) end
    end
    return pts
end
function A.wet(b) return b.kind=="earth" or b.kind=="ocean" or b.kind=="jungle" end
return A
