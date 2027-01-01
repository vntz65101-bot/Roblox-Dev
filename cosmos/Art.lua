-- Geometry kit. No Toolbox scripts, remote code or external meshes.
local M={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local mat=Enum.Material
local smooth,neon,metal=mat.SmoothPlastic,mat.Neon,mat.Metal
local palette={}
local function color(n)
    if type(n)~="number" then return n end
    if not palette[n] then
        palette[n]=Color3.fromRGB(math.floor(n/65536),math.floor(n/256)%256,n%256)
    end
    return palette[n]
end
M.c=color
function M.new(name,parent,t)
    local x=Instance.new(name)
    for k,v in pairs(t or {}) do x[k]=v end
    x.Parent=parent
    return x
end
function M.group(p,name)
    return M.new("Model",p,{Name=name,WorldPivot=C()})
end
local function block(parent,cf,size,col,m,shape,alpha)
    local b=Instance.new(shape=="w" and "WedgePart" or "Part")
    b.Anchored=true b.CanTouch=false b.CanCollide=false b.CanQuery=false
    b.CastShadow=(m~=neon and (alpha or 0)<.1)
    if shape and shape~="w" then b.Shape=shape end
    b.Material=m or smooth b.Size=size b.Color=color(col) b.CFrame=cf
    b.Transparency=alpha or 0
    b.Parent=parent
    return b
end
M.box=block
local function ball(p,cf,d,col,m,alpha)
    if type(d)=="number" then return block(p,cf,V(d,d,d),col,m,Enum.PartType.Ball,alpha) end
    local part=block(p,cf,d,col,m,nil,alpha)
    M.new("SpecialMesh",part,{MeshType=Enum.MeshType.Sphere})
    return part
end
M.ball=ball
local function disc(p,cf,r,h,col,m,alpha)
    return block(p,cf*R(0,0,pi/2),V(h,r*2,r*2),col,m,Enum.PartType.Cylinder,alpha)
end
M.disc=disc
function M.bar(p,a,b,w,col,m,alpha)
    return block(p,CFrame.lookAt((a+b)*.5,b),V(w,w,(a-b).Magnitude),col,m,nil,alpha)
end
function M.ring(p,cf,r,w,col,m,n,alpha,arc)
    n=n or 36
    local step=(arc or pi*2)/n
    for i=1,n do
        local a=(i-.5)*step
        block(p,cf*R(0,a,0)*C(0,0,-r),V(2*r*math.tan(step/2)+.028,w,w),col,m,nil,alpha)
    end
end
function M.flare(obj,d,col,alpha)
    local ui=M.new("BillboardGui",obj,{LightInfluence=0,Size=UDim2.fromScale(d,d),AlwaysOnTop=false})
    M.new("ImageLabel",ui,{Image="rbxasset://textures/particles/smoke_main.dds",ImageColor3=color(col),
        ImageTransparency=alpha or .21,Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
end
function M.dust(parent,col,speed,count,size)
    local k=NumberSequenceKeypoint.new
    return M.new("ParticleEmitter",parent,{Texture="rbxasset://textures/particles/sparkles_main.dds",
        LightInfluence=0,LightEmission=.77,Rate=count,Lifetime=NumberRange.new(1.1,2.6),
        Size=NumberSequence.new(size,.09),Speed=NumberRange.new(speed*.5,speed),
        SpreadAngle=Vector2.new(42,42),Color=ColorSequence.new(color(col)),
        Transparency=NumberSequence.new({k(0,1),k(.3,.23),k(1,1)})})
end
function M.ship(parent,cf,engines)
    local g=M.group(parent,"ÍBIS • 01")
    local white,dark,red,heat=0xe1ddd0,0x162131,0xe35632,0x6cfbff
    local function slab(x,y,z,w,h,l,col,m,pitch,roll,yaw)
        return block(g,C(x,y,z)*R(pitch or 0,yaw or 0,roll or 0),V(w,h,l),col,m or metal)
    end
    slab(0,.06,.74,2.47,1.53,7,dark)
    slab(0,.16,-3.75,2.34,1.24,4.69,white,nil,.133)
    slab(0,.82,-2.36,1.77,1,3.1,0x174462,Enum.Material.Glass,.22)
    slab(0,1.22,-2.31,.13,.13,3.26,dark,nil,.22)
    slab(0,1.02,.34,2.12,.59,2.83,white,nil,-.1)
    slab(0,1.28,.52,.62,.11,2.73,red,nil,-.1)
    slab(0,.01,-6.09,1.65,.46,.5,dark)
    for _,sg in ipairs({-1,1}) do
        slab(sg*1.19,.2,-1.87,.27,.54,5.7,red,nil,.09)
        slab(sg*3,-.14,.37,3.55,.39,4.06,white,nil,0,.09*sg,-sg*.49)
        slab(sg*4.89,.08,2.07,2.75,.27,2.23,dark,nil,0,.12*sg,-sg*.41)
        slab(sg*5.92,.36,2.9,.46,.54,2.88,red,nil,0,0,sg*.1)
        slab(sg*5.96,.52,1.39,.31,.19,.49,heat,neon)
        local x=sg*2.16
        slab(x,.26,1.17,1.4,1.55,5.64,dark)
        slab(x,.83,1.13,1.53,.72,4.89,white,nil,-.056)
        slab(x,1.18,1.19,.32,.09,4.34,red,nil,-.056)
        slab(x+sg*.47,1.62,2.49,.22,2.03,2.03,white,nil,-.37,-sg*.33)
        slab(x+sg*.72,2.26,2.84,.24,.34,2.08,red,nil,-.37,-sg*.33)
        for j=1,4 do slab(x+sg*.79,.53,j*.49,.12,.37,.28,0x394556) end
        local exhaust=C(x,.27,4.02)*R(pi/2,0,0)
        -- Wing roots, ceramic tiles, hot nozzle petals and running lights.
        local wing=C(sg*3.68,.13,.41)*R(0,-sg*.53,sg*.096)
        block(g,wing*R(.07,0,0),V(3.88,.36,4.72),white,metal,"w")
        for k=1,4 do
            block(g,wing*C(sg*(.23+k*.29),.14,.94),V(.024,.06,1.66),dark,metal)
        end
        slab(sg*4.62,.34,2.16,2.64,.13,.14,dark,nil,0,.1*sg,-.43*sg)
        slab(sg*5.92,.44,3.86,.33,.13,.62,sg==1 and 0x68fbc4 or 0xff4730,neon)
        for k=0,11 do
            local lip=exhaust*R(0,k*pi/6,0)*C(0,.41,.781)*R(-.2,0,0)
            block(g,lip,V(.33,.71,.1),k%2==1 and 0x8a99ab or 0x5f6b7c,metal)
        end
        disc(g,exhaust,.86,1.12,0x35465b,metal)
        disc(g,exhaust*C(0,.59,0),.65,.12,dark,metal)
        local lamp=disc(g,exhaust*C(0,.69,0),.51,.16,heat,neon)
        disc(g,exhaust*C(0,.78,0),.29,.09,0xe2ffff,neon)
        if engines then
            M.flare(lamp,3.7,heat)
            local tail=ball(g,C(x,.27,5.71),V(.79,.79,3.3),0x5bdafa,neon,.28)
            M.new("Trail",tail,{Attachment0=M.new("Attachment",tail,{Position=V(.31,0,0)}),
                Attachment1=M.new("Attachment",tail,{Position=V(-.31,0,0)}),FaceCamera=true,
                Lifetime=.26,Transparency=NumberSequence.new(.12,1),Color=ColorSequence.new(color(heat),color(0x3449ff))})
        end
        slab(sg*1.5,-1.02,1,.34,1.27,.43,0x273340)
        slab(sg*1.5,-1.65,1,1,.21,2,0x243444)
    end
    for j=1,4 do slab(0,.89,1.39+j*.56,1.71,.21,.27,0x455363) end
    slab(0,.14,4.24,1.86,.29,.06,heat,neon)
    g:PivotTo(cf)
    return g
end
function M.drone(parent,e)
    local boss=e.boss
    local g=M.group(parent,"Carcereiro")
    local k=boss and 5.2 or 1
    local col=boss and 0xff7842 or e.kind=="dart" and 0xff427b or 0x5adfff
    ball(g,C(),3.8*k,0x243144,metal)
    local lens=ball(g,C(0,0,-1.54*k),1.92*k,col,neon)
    M.flare(lens,4.7*k,col,.33)
    for i=1,(boss and 8 or 4) do
        local cf=R(0,0,i*2*pi/(boss and 8 or 4)+.77)*C(0,2.66*k,0)
        block(g,cf*R(-.29,0,0),V(1.2,3.32,2.25)*k,0x182335,metal,"w")
        block(g,cf*C(0,1.63*k,0),V(.81,.27,1.95)*k,col,neon)
    end
    if boss then
        M.ring(g,C(0,0,2)*R(1.57,0,0),28,.64,col,neon,42)
        for i=1,12 do
            block(g,R(0,0,pi*i/6)*C(0,29,2),V(4,11,3),0x443145,metal)
        end
    end
    return g
end
return M
