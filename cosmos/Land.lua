local A=require(script.Parent:WaitForChild("Atlas"))
local Ibis=require(script.Parent:WaitForChild("Ibis"))
local P=require(script.Parent:WaitForChild("Phenomena"))
local art=require(script.Parent:WaitForChild("Art"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local box,ball,disc,ring=art.box,art.ball,art.disc,art.ring
local neon,metal,rock=Enum.Material.Neon,Enum.Material.Metal,Enum.Material.Rock
local pi,sin,cos=math.pi,math.sin,math.cos
local ink,milk,gold,blue=0x243446,0xe8dfc3,0xffb047,0x66ffea
local function outpost(g,cf,kind)
    disc(g,cf,10,.65,ink,metal)
    if kind=="reactor" then
        for j=0,3 do
            local p=cf*R(0,j*pi/2,0)*C(0,4,5)*R(-.56,0,0)
            box(g,p,V(6,.6,4),0x1c638c,metal)
            for n=-2,2 do box(g,p*C(n, .31,0),V(.06,.04,4),0x97d8f1,neon) end
        end
        disc(g,cf*C(0,6,0),2,12,ink,metal)
        for j=1,4 do disc(g,cf*C(0,6+j,0),2.2,.36,blue,neon) end
    elseif kind=="dock" then
        for _,s in ipairs({-1,1}) do
            box(g,cf*C(s*7,9,0),V(2,18,7),milk,metal)
            box(g,cf*C(s*7,12,3.6),V(1.7,7,.2),gold,neon)
        end
        box(g,cf*C(0,18,0),V(17,1,7),ink,metal)
        art.ship(g,cf*C(0,5,0),false)
    else
        disc(g,cf*C(0,3.1,0),6,6.1,milk,metal)
        disc(g,cf*C(0,4.3,0),6.14,2,0x153750,Enum.Material.Glass)
        disc(g,cf*C(0,6.6,0),7,.77,ink,metal)
        box(g,cf*C(0,2.7,5.9),V(4,5,.4),ink,metal)
        box(g,cf*C(0,5.6,6.2),V(4,.32,.32),blue,neon)
        disc(g,cf*C(-4,10,0),.14,12,gold,metal)
    end
end
local function point(g,p,b,cf)
    local k=p.kind
    if p.m then
        local c=({0xffac55,0x6afaff,0xe490ff})[p.m]
        ball(g,cf,V(6,4,5),0x344257,rock)
        for j=1,3 do
            box(g,cf*R(0,j*2,0)*C(1,2,0)*R(.34,.64,.26),V(1.2,2+j*.87,1.3),j==1 and milk or c,neon)
        end
        return
    end
    if k=="landing" then
        disc(g,cf*C(0,.2,0),16,.32,ink,metal)
        ring(g,cf*C(0,.46,0),13,.29,gold,neon)
        for _,s in ipairs({-1,1}) do
            box(g,cf*C(s*16,2,12),V(.54,6,1.4),ink,metal)
            box(g,cf*C(s*16,5,12),V(.69,1,1.52),blue,neon)
        end
        outpost(g,cf*C(30,0,13),"tent")
        for i=1,28 do
            local rim=cf*R(0,i*pi/14,0)*C(0,.54,14.6)
            box(g,rim,V(.22,.06,i%7==0 and 1.94 or .81),i%7==0 and blue or milk,metal)
        end
        for _,sg in ipairs({-1,1}) do
            local pole=cf*C(27*sg,0,-20)
            for _,u in ipairs({-1,1}) do box(g,pole*C(1.6*u,17,0),V(.52,35,.52),ink,metal) end
            for j=1,9 do
                box(g,pole*C(0,3.7*j,0),V(3.8,.52,1.2),j%3==1 and gold or milk,metal)
                box(g,pole*C(0,3.7*j-1.8,0)*R(0,0,.72*(-1)^j),V(.3,4.9,.36),ink,metal)
            end
            box(g,pole*C(0,35,0),V(3,.33,2),blue,neon)
            disc(g,pole*C(0,37.9,0),.12,6,ink,metal)
            ball(g,pole*C(0,41,0),.46,0xff4f23,neon)
        end
    elseif k=="wreck" then
        art.ship(g,cf*C(0,1,0)*R(.31,1.4,-.71),false)
        local fire=ball(g,cf*C(-3,2,0),2.1,gold,neon)
        art.new("Smoke",fire,{Size=8,RiseVelocity=8,Opacity=.36,Color=art.c(0x574437)})
        for j=1,8 do box(g,cf*R(0,j*2,0)*C(0,.8,4+j)*R(.2,j,.31),V(2,.8,5),ink,metal) end
    elseif k=="arena" then
        ring(g,cf*C(0,.42,0),21,.5,gold,neon)
        for i=1,8 do
            local pole=cf*R(0,i*pi*.25,0)*C(0,0,27)
            box(g,pole*C(0,11,0),V(4,28,3),ink,metal)
            box(g,pole*C(0,21,-1.6),V(1.4,6,.34),gold,neon)
        end
        local eye=ball(g,cf*C(0,5,0),5,0xff624e,neon)
        art.dust(eye,gold,8,20,1)
        if b.task=="final" then
            for i=1,16 do
                local t=cf*R(0,i*pi/8,0)*C(0,0,171)
                box(g,t*C(0,102,0)*R(-.28,0,0),V(26,371,24),0x191b30,metal,"w")
                box(g,t*C(0,146,-16),V(2,311,2),0xff99df,neon)
            end
        end
    elseif k=="secret" or k=="vault" then
        -- Walkable rock gallery with a wide opening. The signal is visible at the mouth.
        for j=1,7 do
            local t=cf*C(0,0,-j*3.3)
            local roof=box(g,t*C(0,12,0)*R(.07,0,.13*sin(j)),V(25,4,5),ink,rock)
            roof.CanQuery=true roof.CanCollide=true
            for _,s in ipairs({-1,1}) do
                local wall=box(g,t*C(s*10.6,5,0)*R(0,.1,.1*s),V(4,14,4),b.color,rock)
                wall.CanQuery=true wall.CanCollide=true
                box(g,t*C(s*6.7,1.4,0)*R(0,.4,-s*.37),V(.51,3+sin(j),.63),blue,neon)
            end

        end
        box(g,cf*C(0,2,0)*R(.64,0,.75),V(4,4,4),blue,neon)
    else
        local h=k=="radio" and 8 or k=="relay" and 33 or 17
        disc(g,cf,6,1,ink,metal)
        disc(g,cf*C(0,h*.48,0),1.37,h,ink,metal)
        disc(g,cf*C(0,h*.9,0),1.62,1.3,blue,neon)
        local top=cf*C(0,h,0)*R(.89,0,.35)
        disc(g,top,h*.41,.84,milk,metal)
        ring(g,top*C(0,.48,0),h*.39,.34,blue,neon,18)
        disc(g,top*C(0,h*.14,0),.28,h*.35,ink,metal)
        ball(g,top*C(0,h*.32,0),1.73,gold,neon)
    end
    if k~="landing" then
        box(g,cf*C(0,2,4),V(2,4,1.4),ink,metal)
        box(g,cf*C(0,3,4.76),V(1.6,1,.18),blue,neon)
    end
end
local function vista(g,b,origin)
    local rng=A.rand(b.seed)
    local c=A.biomes[b.kind][3]
    local horizon=origin*C(-173,306,-1030)*R(1.42,b.id=="earth" and .11 or rng()*.67,.39)
    if b.id=="earth" or b.kind=="glass" then
    -- Broken transit megastructure marking the direction of the first expedition.
    ring(g,horizon,428,27,ink,metal,57,0,5.77)
    ring(g,horizon,411,4,c,neon,63,0,5.77)
    ring(g,horizon,461,5,ink,metal,53,0,5.38)
    for i=1,31 do
        local a=horizon*R(0,i*.18,0)*C(0,0,-432)
        box(g,a,V(17,42,66),0x415360,metal)
        box(g,a*C(0,-24,0),V(8,4,43),c,neon)
    end
    else
        for j=1,18 do
            local ridge=origin*R(0,j*2.39,0)*C(0,160,-882-rng()*370)
            local h=195+rng()*491
            if j%3~=1 then box(g,ridge*R(-.1,rng()*3,.12),V(188,h,185),b.color,rock,"w") end
            if b.kind=="ash" then
                box(g,ridge*C(0,h*.42,0),V(34,14,54),0xff6728,neon)
            end
        end
    end
    for i=1,54 do
        local a=origin*R(0,2*pi*i/54,0)*C(0,0,-1120-rng()*370)
        local size=(130+rng()^1.8*488)*((i<5 or i>49) and .39 or 1)
        box(g,a*R(.15,rng()*5,rng()*.25),V(340,size*1.8,380),0x526073,rock,"w")
        if i%3==0 and (b.kind=="earth" or b.kind=="frost") then
            box(g,a*C(0,size*.83,0)*R(.15,.2,.1),V(96,size*.34,108),0xcedeeb,Enum.Material.Snow,"w")
        end
    end
    -- Project the parent world at celestial distance, behind the cliffs.
    -- The exit faces +Z. Keep the sky fixed at infinity as the pilot walks.
    local primary=({luna="earth",eu="jove",titan="sat",earth="luna"})[b.id]
    if not primary then
        local system=A.galaxies[b.gal].systems[b.sys]
        for _,id in ipairs(system.ids) do
            if A.bodies[id].kind=="gas" then primary=id break end
        end
    end
    if not primary then
        local moon=origin*C(707,463,-1210)
        ball(g,moon,88,0xcdbfb8,Enum.Material.SmoothPlastic)
    end
    if b.kind=="lunar" or b.id=="eu" or b.id=="plu" then
        local dome=art.group(g,"Penumbra")
        for i=1,6 do
            local orient=i==5 and R(pi/2,0,0) or i==6 and R(-pi/2,0,0) or R(0,(i-1)*pi/2,0)
            for _,x in ipairs({-860,860}) do for _,y in ipairs({-860,860}) do
                box(dome,orient*C(x,y,-1720),V(1722,1722,1),0x030514,neon)
            end end
        end
        for i=1,208 do
            local a=rng()*2*pi
            local h=rng()
            local d=1420*math.sqrt(1-h*h)
            ball(dome,C(cos(a)*d,h*1420,sin(a)*d),1+rng()^3*3,0xd0e6ff,neon,.38)
        end
        dome:PivotTo(origin*C(0,78,0))
        -- Allow sunlight onto the surface despite the sky shell.
        if dome.GetChildren then
            for _,p in ipairs(dome:GetChildren()) do p.CastShadow=false end
        end
    end
    local flags={ground=true}
    local size=b.id=="earth" and 21 or b.id=="eu" and 166 or b.id=="luna" and 117 or b.id=="titan" and 132 or 82+rng()*63
    local vector=V(b.id=="earth" and -407 or 286,b.id=="earth" and 509 or 469,962)
    local target=primary and P.new(g,A.bodies[primary])
    local last=-1
    return function(t)
        if not target or t-last<.05 then return end
        last=t
        local eye=workspace.CurrentCamera.CFrame
        if eye then target(eye,C(eye.Position+vector),size,t,flags) end
    end
end

-- A local fauna layer for the biospheres, and plumes on active worlds.
local function weather(parent,root,b,points)
    local rng=A.rand(b.seed+6187)
    local flyers,vents={},{}
    local life=b.kind=="jungle" or b.kind=="ocean" or b.kind=="earth" and b.id~="earth"
    local hot=b.kind=="ash"
    if life then
        for j=1,5 do
            local g=art.group(parent,"Raia do céu")
            local body=ball(g,C(),V(4.1,2.8,10.4),0x253558,Enum.Material.SmoothPlastic)
            local left,right
            for _,s in ipairs({-1,1}) do
                local wing=box(g,C(s*5,0,0),V(8,.57,6),s==1 and 0x347587 or 0x2d697b,metal,"w")
                if s==1 then right=wing else left=wing end
                ball(g,C(s*1.62,.1,-2.4),.67,blue,neon)
            end
            box(g,C(0,-.04,7)*R(.2,0,0),V(.27,.41,8),0x66b4b4,metal)
            flyers[j]={g,left,right,rng()*6,body}
        end
    elseif hot or b.kind=="frost" then
        for i=1,10 do
            local a=i*2.39996
            local x,z=cos(a)*(93+i*21),sin(a)*(109+i*19)
            local y=A.zoneHeight(b,points,x,z)
            local q=root*C(x,y,z)
            local vent=disc(parent,q,3.83,1.45,hot and 0xff6327 or 0x7ee2fd,neon)
            for k=1,7 do
                box(parent,q*R(0,k*.898,0)*C(0,1,-5.3)*R(-.38,.29,0),V(5,3+rng()*6,4),b.color,rock,"w")
            end
            local plume=art.dust(vent,hot and 0xf67b43 or 0xe7ffff,53,0,8)
            plume.Texture="rbxasset://textures/particles/smoke_main.dds"
            plume.EmissionDirection=Enum.NormalId.Right
            plume.SpreadAngle=Vector2.new(9,9)
            plume.Size=NumberSequence.new(3,22)
            plume.LightEmission=.29
            vents[i]={plume,i*1.91}
        end
    end
    local nextTime=0
    return function(t)
        if t<nextTime then return end
        nextTime=t+.043
        for j,v in ipairs(flyers) do
            local a=t*.112+j*.16
            local u=root*C(sin(a)*(172+j*11),144+9*sin(a*4+j),cos(a)*181+j*8)*R(.04*cos(a*4+j),a-pi*.5,-.23)
            local flap=.33*sin(2.65*t+v[4])
            v[1]:PivotTo(u)
            v[2].CFrame=u*C(-1.73,0,0)*R(0,.26,-flap)*C(-3.65,0,0)
            v[3].CFrame=u*C(1.73,0,0)*R(0,-.26,flap)*C(3.65,0,0)
        end
        for _,v in ipairs(vents) do v[1].Rate=math.max(0,sin(t*.77+v[2]))^5*27 end
    end
end
local function tile(parent,b,pts,origin,ix,iz)
    local g=art.new("Folder",parent,{Name="Bioma"})
    local rand=A.rand(b.seed+((ix+30)*87+iz+30)*17881)
    local biome=b.kind
    for j=1,18 do
        local x,z=(ix+rand())*128,(iz+rand())*128
        local y=A.zoneHeight(b,pts,x,z)
        local free=math.abs(x)<944 and math.abs(z)<944 and (not A.wet(b) or y>41)
        for n=1,10 do if A.dist(pts[n].x,pts[n].z,x,z)<(n==1 and 33 or 15) then free=false break end end
        local scale=.45+rand()*1.28
        local t=origin*C(x,y-.5,z)*R(0,rand()*6.28,0)
        if free then
            if (biome=="earth" or biome=="jungle" or biome=="ocean") and j<12 and y<98 then
                local h=scale*(biome=="jungle" and 24 or 13)
                disc(g,t*C(0,h*.4,0),scale*.85,h,0x584338,Enum.Material.Wood)
                if biome=="earth" then
                    for k=1,3 do
                        local w=(11-1.9*k)*scale
                        ball(g,t*C(.27*sin(k),h*(.32+.24*k),0),V(w,h*.63,w),
                            ({0x163931,0x285747,0x477357})[k],Enum.Material.Grass)
                    end
                else
                    for k=1,4 do
                        ball(g,t*R(0,k*1.7,0)*C(h*.23,h*.91,0)*R(0,0,-.23),
                            V(h*.85,h*.25,h*.36),k%2==0 and 0x147665 or 0x4b9862,Enum.Material.Grass)
                    end
                end
            elseif (biome=="glass" or biome=="frost" or biome=="ash") and j<8 then
                local a=t*R(.28,.44,.23)
                box(g,a,V(6,29,6)*scale,b.color,rock)
                box(g,a*C(0,14*scale,0),V(5,6,5)*scale,A.biomes[biome][3],neon,"w",.19)
            else
                local h=scale*(j%5==0 and 8 or 2.8)
                box(g,t*R(.26,.5,.22),V(h*1.5,h,h*1.27),j%2==0 and b.color or 0x656368,rock)
            end
        end
    end
    return g
end
local Land={}
function Land.new(parent,b,o)
    local root=C(o)
    local pts=A.sites(b)
    local nodes,tiles,units={}, {}, {}
    local astronomy=vista(parent,b,root)
    local life=weather(parent,root,b,pts)
    for _,item in ipairs(pts) do
        local model=art.group(parent,"Ponto")
        nodes[item.i]=model
        point(model,item,b,root*C(item.x,item.y,item.z))
    end
    local ship,door
    local bases={}
    local self={pts=pts}
    function self.refresh(d,airborne)
        if not airborne and d.craft.ship and not ship then ship,door=Ibis.new(parent,root*C(0,Ibis.height,0),"deck") end
        for i,m in ipairs(d.bases) do
            if m.id==b.id and not bases[i] then
                bases[i]=art.group(parent,"Posto")
                outpost(bases[i],root*C(m.x,m.y,m.z),m.type)
            end
        end
    end
    function self.stream(pos,collected)
        local x,z=math.floor(pos.X/128),math.floor(pos.Z/128)
        local added=0
        for r=0,2 do
            for i=x-r,x+r do for j=z-r,z+r do
                local key=i..":"..j
                if not tiles[key] and added<2 then
                    tiles[key]={x=i,z=j,model=tile(parent,b,pts,root,i,j)} added=added+1
                end
            end end
        end
        for k,it in pairs(tiles) do
            if math.abs(it.x-x)>2 or math.abs(it.z-z)>2 then it.model:Destroy() tiles[k]=nil end
        end
        for i,n in ipairs(nodes) do
            if pts[i].m then
                local show=not collected[i] and A.dist(pts[i].x,pts[i].z,pos.X,pos.Z)<295
                n.Parent=show and parent or nil
            end
        end
    end
    function self.sky(t)
        astronomy(t) life(t)
    end
    function self.update(pos,enemies,t,dt)
        self.sky(t)
        if door then self.aboard,self.open=door(pos,dt) end
        local active={}
        for _,e in ipairs(enemies) do
            active[e.id]=true
            local a=units[e.id]
            local p=o+V(e.x,e.y+math.sin(t*2+e.id)*2,e.z)
            if not a then
                a={mesh=art.drone(parent,e),pos=p}
                units[e.id]=a
            end
            a.pos=a.pos:Lerp(p,math.min(1,dt*10))
            a.mesh:PivotTo(CFrame.lookAt(a.pos,o+pos)*R(0,0,t*(e.boss and .41 or .95)))
            if e.ax and not a.mark then
                local q=root*C(e.ax,e.ay+.57,e.az)
                a.mark=disc(parent,q,e.rad,.19,0xff3445,neon,.65)
                a.pillar=box(parent,q*C(0,6,0),V(.36,12,.36),0xff622b,neon,.29)
            elseif a.mark and not e.ax then a.mark:Destroy() a.pillar:Destroy() a.mark=nil end
            if a.mark then a.mark.Transparency=.43+.22*math.sin(t*19) end
        end
        for k,a in pairs(units) do
            if not active[k] then
                a.mesh:Destroy()
                if a.mark then a.mark:Destroy() a.pillar:Destroy() end
                units[k]=nil
            end
        end
    end
    function self.dispose() for _,v in ipairs(nodes) do v:Destroy() end end
    return self
end
return Land
