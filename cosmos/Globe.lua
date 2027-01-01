-- Projected disk with an atmosphere, a limb darkening law and a terminator.
-- A permanent solid relief, a native gradient map, and optional high resolution
-- pixels are independent. No Mesh & Image API permissions needed for the map.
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
        local _,g,a=rgb(b.color)
        return (cold and 185 or 272)*(granules-spot), (g*.78+31)*(granules-spot)^2,
            (cold and 255 or a*.66+3)*granules^2,255
    end
    local r,g,bl=rgb(b.color)
    local wet=k=="earth" or k=="ocean" or k=="jungle"
    local atmo=k~="lunar" and b.id~="plu" and b.id~="eu"
    local land=true
    local glint=0
    local cloud=0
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
            if not land then
                local shine=clamp(1-((x-.44)^2+(y-.17)^2)*3.4,0,1)^7
                glint=shine*clamp(.64+1.4*m,0,1)
                r,g,bl=7+6*d+139*glint,46+15*h+149*glint,105+44*h+145*glint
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
            cloud=clamp((c+.065)*1.68,0,.98)*(wet and 1 or .44)
            if wet then
                -- A curved circulation over the southern ocean, with a clear eye.
                local dx,dy=x+.035,y+.43
                local dist=sqrt(dx*dx+dy*dy)
                if dist<.265 then
                    local arm=math.atan2(dy,dx)*3-31*dist
                    cloud=max(cloud,clamp((.84+.52*sin(arm)+m)*(.265-dist)*4.8,0,.96))
                    cloud=cloud*clamp((dist-.008)*155,0,1)
                end
            end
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
    -- Warm clusters and faint connecting strands, partially obscured by weather.
    local lights=0
    if land and b.id=="earth" and sun<.015 and abs(y)<.82 then
        local area=noise(x*22+9,y*25,z*31)
        local city=clamp((area-.145)*3.4,0,1)
        local detail=noise(x*171,y*153,z*123)
        local line=clamp(1-abs(m+.43*h)*51,0,1)
        local lamps=city*(.14+clamp(.19+detail*2.7,0,1)^3)+.28*line
        lights=194*lamps*(1-.76*cloud)*clamp(.13-sun*9,0,1)*clamp(z*3,0,1)
    end
    return r*scale+red*glow+lights+56*dusk,g*scale+green*glow+.62*lights+21*dusk,bl*scale+blue*glow+lights*.21,255
end
G.sample=sample
local function byte(x) return clamp(floor(x+.5),0,255) end
local function gradient(ui,b,y,n)
    -- The latitude samples crowd towards the poles. This keeps the silhouette
    -- round even at high magnification. Leave one pixel of seam overlap.
    local h0=cos(math.pi*y/n)
    local h1=cos(math.pi*(y+1)/n)
    local r=(h0+h1)*.5
    local edge=sqrt(max(0,1-r*r))
    local nn=max(1,math.ceil(8*edge))
    for ix=0,nn-1 do
        local x=.5+edge*(ix/nn-.5)
        local band=M.new("Frame",ui,{BackgroundColor3=M.c(0xffffff),BorderSizePixel=0,
            Position=UDim2.fromScale(x,.5-.5*h0),Size=UDim2.new(edge/nn,1,.5*(h0-h1),1)})
        local colors={}
        for j=0,18 do
            local u=edge*(2*(ix+j/18)/nn-1)
            local red,g,b2=sample(b,u,r)
            colors[j+1]=ColorSequenceKeypoint.new(j/18,Color3.fromRGB(byte(red),byte(g),byte(b2)))
        end
        M.new("UIGradient",band,{Color=ColorSequence.new(colors)})
    end
end

-- A very low resolution opaque map on physical geometry stays underneath
-- the GUI at all times. It also writes depth, occluding distant stars.
local function relief(parent,b)
    local model=M.group(parent,"Superfície sólida")
    local neon=Enum.Material.Neon
    local base=M.box(model,C()*CFrame.Angles(0,math.pi*.5,0),V(.022,19.92,19.92),
        b.id=="earth" and 0x0b3259 or b.color,neon,Enum.PartType.Cylinder)
    base.Name="Núcleo opaco"
    for i=1,22 do
        local v=1-2*(i-.5)/22
        local edge=sqrt(max(0,1-(abs(v)+1/22)^2))*.998
        local nx=math.ceil(9*edge)
        for j=1,nx do
            local x=edge*(2*(j-.5)/nx-1)
            local r,g,a=sample(b,x,v)
            local col=Color3.fromRGB(byte(r*.83),byte(g*.83),byte(a*.83))
            M.box(model,C(x*10,v*10,.019),V(edge*20/nx+.004,20/22+.004,.012),col,neon)
        end
    end
    return model
end

local resolution=416
-- A discrete emission layer outside the blue limb. Adjacent cubic curves
-- share tangents, avoiding the polygon silhouette of a large neon part.
local function airglow(parent)
    local root=M.box(parent,C(),V(.04,.04,.04),0,nil,nil,1)
    root.Name="Luminescência atmosférica"
    local lines={}
    local count=12
    local t=math.pi*2/count
    local k=4/3*math.tan(t/4)
    for j=1,2 do
        for i=1,count do
            local a=(i-1)*t
            local b=i*t
            local start=M.new("Attachment",root,{Axis=V(-sin(a),cos(a),0)})
            local finish=M.new("Attachment",root,{Axis=V(-sin(b),cos(b),0)})
            local night=clamp(.48-.78*cos(a+t*.5)-.22*sin(a+t*.5),0,1)
            local color=j==1 and 0x84d9ff or 0xf6a054
            local tint=j==2 and M.c(color):Lerp(M.c(0x8bff8d),night*.77) or M.c(color)
            local band=M.new("Beam",root,{Attachment0=start,Attachment1=finish,
                FaceCamera=true,Segments=9,Color=ColorSequence.new(tint),
                LightInfluence=0,LightEmission=1,Brightness=1.1,
                Transparency=NumberSequence.new(j==1 and .57+.24*night or .9-.18*night)})
            lines[#lines+1]={band,V(cos(a),sin(a),0),V(cos(b),sin(b),0),j}
        end
    end
    local last=0
    return function(frame,r)
        root.CFrame=frame
        if abs(last-r)<.0016*r then return end
        last=r
        for _,p in ipairs(lines) do
            local q=p[1]
            local radius=r*(p[4]==1 and 1.002 or 1.016)
            q.Attachment0.Position=p[2]*radius
            q.Attachment1.Position=p[3]*radius
            q.Width0=radius*(p[4]==1 and .008 or .005)
            q.Width1=q.Width0
            q.CurveSize0=k*radius q.CurveSize1=k*radius
        end
    end
end
local function image()
    if not buffer or not Content then return nil end
    local ok,texture=pcall(function()
        return game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(resolution,resolution)})
    end)
    if ok then return texture end
    return nil
end
function G.new(parent,b)
    local solid=relief(parent,b)
    local limb=b.id=="earth" and airglow(parent)
    local panel=M.box(parent,C(),V(1,1,.04),0x01040a,nil,nil,1)
    panel.Name="Fotosfera"
    local gui=M.new("SurfaceGui",panel,{Face=Enum.NormalId.Back,LightInfluence=0,
        SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(1024,1024),
        Brightness=1.3,MaxDistance=3000,Enabled=false,AlwaysOnTop=false,Active=false})
    local n=172
    local y=0
    local texture,buf,painted
    local function paint()
        if y<n then
            local stop=min(n,y+8)
            while y<stop do
                gradient(gui,b,y,n)
                y=y+1
            end
            if y==n then gui.Enabled=true end
            return
        end
        -- Even a successful API call does not guarantee visible output.
        -- Composite only after writing all pixels. Keep native layers intact.
        if not texture then
            texture=image()
            if not texture then
                painted=true
                return
            end
            if panel.Destroying then
                panel.Destroying:Connect(function() if texture then texture:Destroy() end end)
            end
            buf=buffer.create(resolution*resolution*4)
        end
        local stop=min(n+resolution,y+8)
        while y<stop do
            local row=y-n
            local v=1-2*(row+.5)/resolution
            for j=0,resolution-1 do
                local x=2*(j+.5)/resolution-1
                if x*x+v*v<1 then
                    local r,g,a=sample(b,x,v)
                    buffer.writeu32(buf,(row*resolution+j)*4,4278190080+byte(r)+256*byte(g)+65536*byte(a))
                end
            end
            y=y+1
        end
        if y==n+resolution then
            texture:WritePixelsBuffer(Vector2.new(0,0),Vector2.new(resolution,resolution),buf)
            buf=nil
            M.new("ImageLabel",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
                ImageContent=Content.fromObject(texture),ZIndex=2})
            painted=true
        end
    end
    local lastScale,lastPose
    return function(eye,center,radius,ground)
        if not painted then
            local ok,why=pcall(paint)
            if not ok then
                if texture then
                    texture:Destroy()
                    texture=nil
                end
                buf=nil
                painted=true
                if not gui.Enabled then warn("Mapa de gradientes",why) end
            end
        end
        local delta=center-eye.Position
        local length=max(.01,delta.Magnitude)
        local slope=1/sqrt(max(.002,(length/radius)^2-1))
        -- Project the visual disk in front of the sky but behind the ship.
        -- On foot retain the real depth so mountains can obscure it.
        local depth=ground and length or min(92,625/slope)
        local scale=depth*slope/10
        if not lastScale or abs(scale-lastScale)>.005*scale then
            solid:ScaleTo(scale)
            lastScale=scale
        end
        local frame=CFrame.lookAt(eye.Position,center)
        local pose=frame*C(0,0,-depth)
        if pose~=lastPose then
            solid:PivotTo(pose)
            lastPose=pose
        end
        local front=depth-.035*scale-.09
        local d=max(.025,2*slope*(front-.02))
        panel.Size=V(d,d,.04)
        panel.CFrame=frame*C(0,0,-front)
        if limb then limb(pose,depth*slope) end
        -- Use this frame for a projected limb and the ring system as well.
        return pose,depth*slope
    end
end
return G
