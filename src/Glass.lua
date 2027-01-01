-- Voronoi cells cut in the plane of the camera. The bevels follow the same
-- vertices as the solid fragments, so light breaks along the fracture lines.
local Glass={}
local v,cf=Vector3.new,CFrame.new
local function cut(poly,n,d)
    local out={}
    local a=poly[#poly]
    local ha=a:Dot(n)-d
    for _,b in ipairs(poly) do
        local hb=b:Dot(n)-d
        if (ha<=0)~=(hb<=0) then out[#out+1]=a+(b-a)*(ha/(ha-hb)) end
        if hb<=0 then out[#out+1]=b end
        a,ha=b,hb
    end
    return out
end
local function solid(class,model,size,pose,color)
    local obj=Instance.new(class)
    obj.Anchored=true
    obj.CanCollide=false
    obj.CanTouch=false
    obj.CanQuery=false
    obj.CastShadow=false
    obj.Size=size
    obj.CFrame=pose
    obj.Material=Enum.Material.Neon
    obj.Color=color
    obj.Transparency=1
    obj.Parent=model
    return obj
end
local function triangle(cell,a,b,c)
    local ab,ac,bc=b-a,c-a,c-b
    if ab.Magnitude>math.max(ac.Magnitude,bc.Magnitude) then
        a,c=c,a
    elseif ac.Magnitude>bc.Magnitude then
        a,b=b,a
    end
    ab,ac,bc=b-a,c-a,c-b
    local right=ac:Cross(ab)
    if right.Magnitude<.0001 then return end
    right=right.Unit
    local back=bc.Unit
    local up=back:Cross(right).Unit
    local height=math.abs(ab:Dot(up))
    local function wedge(side,pos,along,z)
        if height<.012 or z<.012 then return end
        local obj=solid("WedgePart",cell.model,v(.055,height,z),
            CFrame.fromMatrix(pos,side,up,along),cell.tint)
        table.insert(cell.faces,obj)
    end
    wedge(right,(a+b)/2,back,math.abs(ab:Dot(back)))
    wedge(-right,(a+c)/2,-back,math.abs(ac:Dot(back)))
end
local function build(parent,sites,i,rand)
    local center=sites[i]
    local poly={v(-143,-60,0),v(143,-60,0),v(143,60,0),v(-143,60,0)}
    for j,point in ipairs(sites) do
        if j~=i then
            local n=point-center
            poly=cut(poly,n,(center+point):Dot(n)*.5)
        end
    end
    local model=Instance.new("Model")
    model.Name="Crystal"
    model.WorldPivot=cf()
    local cell={model=model,faces={},rims={},center=center,rate=.51+rand()*.94,turn=rand()*5.6-2.8,
        delay=math.min(.24,center.Magnitude*.0027)+rand()*.08,
        tint=Color3.fromRGB(7+rand()*14,9+rand()*15,33+rand()*39)}
    for j=3,#poly do
        triangle(cell,poly[1]-center,poly[j-1]-center,poly[j]-center)
    end
    local a=poly[#poly]-center
    for _,p in ipairs(poly) do
        local b=p-center
        local delta=b-a
        if delta.Magnitude>.02 then
            local at=cf((a+b)*.5+v(0,0,.062))*CFrame.Angles(0,0,math.atan2(delta.Y,delta.X))
            local w=.078+rand()*.102
            local edge=solid("Part",model,v(delta.Magnitude,w,.05),at,Color3.fromRGB(199,230,255))
            local halo=solid("Part",model,v(delta.Magnitude,w*3.9,.05),at*cf(0,0,.016),Color3.fromRGB(120,99,255))
            table.insert(cell.rims,{edge,halo,(center+(a+b)*.5).Magnitude*.0046})
        end
        a=b
    end
    model.Parent=parent
    return cell
end
function Glass.new(parent,rand)
    local cells,sites={},{}
    local f=Instance.new("Folder")
    f.Name="Refraction"
    f.Parent=parent
    for i=1,61 do
        local a=i*2.39996+rand()*.46
        local r=4+math.pow(i/61,1.44)*88
        sites[i]=v(math.cos(a)*r*1.48,math.sin(a)*r*.68+3,0)
    end
    return function(s,cam,focal)
        -- Spread the construction across the approach to the supernova.
        if #cells<#sites then
            for i=#cells+1,math.min(#sites,#cells+2) do
                cells[i]=build(f,sites,i,rand)
            end
        end
        if s.breakage<=0 then return end
        local origin=cam*cf(0,0,-focal)
        for _,cell in ipairs(cells) do
            local m=math.clamp((s.time-16.93-cell.delay)/.88,0,1)
            local spread=m*m*cell.rate
            local pos=cell.center*(1+spread)+v(0,-spread*49,spread*40)
            local pose=origin*cf(pos)*CFrame.Angles(spread*cell.turn,spread*1.92,spread*cell.turn*.55)
            cell.model:PivotTo(pose)
            local fade=math.clamp((1-m)*2.85,0,1)
            local fill=math.clamp((s.time-16.47)*1.8,0,.96)*fade
            for _,wedge in ipairs(cell.faces) do wedge.Transparency=1-fill end
            for _,edge in ipairs(cell.rims) do
                local a=math.clamp((s.time-15.91-edge[3])*6.8,0,1)*fade
                edge[1].Transparency=1-a
                edge[2].Transparency=1-a*.18
            end
        end
    end
end
return Glass
