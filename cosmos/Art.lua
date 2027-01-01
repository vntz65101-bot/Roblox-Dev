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
    local I=require(script.Parent:WaitForChild("Ibis"))
    return I.new(parent,cf,engines==true and "menu" or engines)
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
