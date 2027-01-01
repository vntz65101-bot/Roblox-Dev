-- Projected disk with an atmosphere, a limb darkening law and a terminator.
-- The same procedural shader feeds an optional EditableImage and a renderer
-- built entirely out of gradients when Mesh & Image APIs are unavailable.
local coast=require(script.Parent:WaitForChild("Coast"))
local M=require(script.Parent:WaitForChild("Art"))
local V,C=Vector3.new,CFrame.new
local sin,cos,sqrt,abs,max,min,floor=math.sin,math.cos,math.sqrt,math.abs,math.max,math.min,math.floor
local noise,clamp=math.noise,math.clamp
local G={}
local function earth(x,y,z)
    local row=coast[clamp(1+floor(180+math.deg(math.asin(clamp(y,-1,1)))*2),1,360)]
    local lon=(360+math.deg(math.atan2(x,z))*2-42)%720
    for i=1,#row,2 do
        if lon<row[i] then return false end
        if lon<=row[i+1] then return true end
    end
    return false
end
local function rgb(hex) return floor(hex/65536),floor(hex/256)%256,hex%256 end
local function sample(b,x,y)
    local r2=x*x+y*y
    if r2>1.001 then return 0,0,0,0 end
    local z=sqrt(max(0,1-r2))
    local k=b.kind
    local seed=b.seed*.001
    local h=noise(x*5+seed,y*5,z*5)+.44*noise(x*15,y*15+seed,z*15)
    local m=noise(x*38+seed,y*33,z*38)*.53+.32*noise(x*97,y*95,z*97)
    local d=h+.4*m
    if k=="star" or k=="giant" or k=="dwarf" or k=="nova" then
        local granules=(.84+d*.24+m*.35)*(.52+.48*z^.48)
        local spot=clamp(-.46-h,0,.48)
        local cold=b.color%256>175
        local r,g,a=rgb(b.color)
        return (cold and 185 or 272)*(granules-spot), (g*.78+31)*(granules-spot)^2,
            (cold and 255 or a*.66+3)*granules^2,255
    end
    local r,g,bl=rgb(b.color)
    local wet=k=="earth" or k=="ocean" or k=="jungle"
    local atmo=k~="lunar" and b.id~="plu" and b.id~="eu"
    local land=true
    if k=="gas" then
        local storm=((x+.32)/.23)^2+((y+.26)/.107)^2
        local a=y+.042*h+.017*m
        if b.id=="jove" then a=a+.07*sin(storm*4)*math.exp(-.78*storm) end
        local u=.57+.21*sin(25*a+seed)+.15*sin(69*a+5*h)+.12*cos(178*a)+.3*m
        if b.id=="jove" and storm<1 then
            u=.65+.11*sin(storm*22)+.26*m
            r,g,bl=239*u,104*u,61*u
        else
            r,g,bl=r*(.58+.65*u),g*(.32+1.12*u),bl*(.2+1.25*u)
        end
    else
        if wet then
            if b.id=="earth" then land=earth(x,y,z) else land=d>(k=="ocean" and .4 or .03) end
            if not land then r,g,bl=8+6*d,50+14*h,95+33*h
            else
                local arid=clamp(.3+1.6*h+.52*m+.21*sin(10*y),0,1)
                r,g,bl=46+151*arid,87+71*arid,62+39*arid
            end
            if abs(y)+m*.064>.88 then r,g,bl=208,226,241 end
        else
            local v=.84+.49*d+.36*m
            r,g,bl=r*v,g*v,bl*v
            if k=="ash" and abs(d)<.021 then r,g,bl=238,97,21 end
        end
        if atmo then
            local a=x+.14*sin(11*y+seed+h)+m*.038
            local c=noise(6*a,11*y,4*z+seed)+.33*noise(a*24,33*y,21*z)+.77*m
            local cloud=clamp((c+.05)*1.54,0,.97)*(wet and 1 or .44)
            r,g,bl=r+(248-r)*cloud,g+(249-g)*cloud,bl+(255-bl)*cloud
        end
    end
    local sun=.802*x+.31*y+.5*z
    local day=.042+max(0,sun)^.58
    local dusk=math.exp(-abs(sun)*15)*.24
    local limb=(1-z)^2.9
    local scatter=atmo and clamp(.09+.24*(1-z)+limb*.98,0,1) or 0
    if k=="gas" then scatter=scatter*.27 end
    local scale=(1-scatter)*day
    local red,green,blue=wet and 83 or r,wet and 163 or g,wet and 239 or bl
    local glow=scatter*(.09+min(1,max(0,sun+.29)*1.7))
    local lights=land and b.id=="earth" and sun<0 and m>.41 and 143 or 0
    return r*scale+red*glow+lights+56*dusk,g*scale+green*glow+.62*lights+21*dusk,bl*scale+blue*glow+lights*.21,255
end
G.sample=sample
local function byte(x) return clamp(floor(x+.5),0,255) end
local function gradient(ui,b,y,n)
    local nn=6
    local r=1-2*(y+.5)/n
    local edge=sqrt(max(0,1-r*r))
    for ix=0,nn-1 do
        local x=.5+edge*(ix/nn-.5)
        local band=M.new("Frame",ui,{BackgroundColor3=M.c(0xffffff),BorderSizePixel=0,
            Position=UDim2.fromScale(x,y/n),Size=UDim2.new(edge/nn,1,1/n,1)})
        local colors={}
        for j=0,18 do
            local u=edge*(2*(ix+j/18)/nn-1)
            local red,g,b2=sample(b,u,r)
            colors[j+1]=ColorSequenceKeypoint.new(j/18,Color3.fromRGB(byte(red),byte(g),byte(b2)))
        end
        M.new("UIGradient",band,{Color=ColorSequence.new(colors)})
    end
end
local function image(parent)
    local resource
    local ok=pcall(function()
        if not buffer or not Content then return end
        local a=game:GetService("AssetService")
        resource=a:CreateEditableImage({Size=Vector2.new(384,384)})
        if not resource then return end
        M.new("ImageLabel",parent,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ImageContent=Content.fromObject(resource)})
    end)
    if not ok then
        if resource then resource:Destroy() end
        return nil
    end
    return resource
end
function G.new(parent,b)
    local panel=M.box(parent,C(),V(1,1,.05),0x01040a,nil,nil,1)
    panel.Name="Fotosfera"
    local gui=M.new("SurfaceGui",panel,{Face=Enum.NormalId.Back,LightInfluence=0,
        SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(768,768),
        Brightness=1.12,Enabled=false,AlwaysOnTop=false,Active=false})
    local resource=image(gui)
    local n=resource and 384 or 132
    local y=0
    local buf=resource and buffer.create(n*n*4)
    local function paint()
        local stop=min(n,y+(resource and 13 or 7))
        while y<stop do
            if resource then
                for j=0,n-1 do
                    local x,v=2*(j+.5)/n-1,1-2*(y+.5)/n
                    if x*x+v*v<1 then
                        local r,g,a=sample(b,x,v)
                        buffer.writeu32(buf,(y*n+j)*4,4278190080+byte(r)+256*byte(g)+65536*byte(a))
                    end
                end
            else gradient(gui,b,y,n) end
            y=y+1
        end
        if y==n then
            if resource then resource:WritePixelsBuffer(Vector2.new(0,0),Vector2.new(n,n),buf) buf=nil end
            gui.Enabled=true
        end
    end
    if resource then panel.Destroying:Connect(function() resource:Destroy() end) end
    return function(eye,center,radius)
        if y<n then paint() end
        -- Angular radius is asin(R / distance). Projection stays camera-local
        -- even during an orbit around a body thousands of units from origin.
        local length=(center-eye.Position).Magnitude
        local slope=1/sqrt(max(.005,(length/radius)^2-1))
        local depth=min(length*.9,697,874/slope)
        local size=max(.025,2*slope*depth)
        panel.Size=V(size,size,.04)
        panel.CFrame=CFrame.lookAt(eye.Position,center)*C(0,0,-depth)
        return y>=n
    end
end
return G
