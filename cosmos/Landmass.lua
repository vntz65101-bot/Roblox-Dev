-- Server-owned terrain. Occupied landing sites are shared. Release the least
-- recently used one when a new expedition needs its physical slot.
local A=require(game:GetService("ReplicatedStorage"):WaitForChild("Atlas"))
local terrain=workspace.Terrain
local V=Vector3.new
local T={zones={},slots={}}
local function chunk(zone,cx,cz)
    local b=zone.b
    local minH,maxH=500,0
    local H={}
    local wet=A.wet(b)
    local mat=Enum.Material[A.biomes[b.kind][4]]
    local x0,z0=cx*160,cz*160
    for i=1,40 do
        local col={}
        for j=1,40 do
            local h=A.zoneHeight(b,zone.points,x0+4*i-2,z0+4*j-2)
            col[j]=h
            minH=math.min(minH,h)
            maxH=math.max(maxH,h)
        end
        H[i]=col
    end
    local bottom=math.max(0,math.floor(minH/4)-4)*4
    local top=math.ceil(math.max(maxH,wet and A.sea or 0)/4)*4+4
    local mats,occ={},{}
    for i=1,40 do
        mats[i]={}
        occ[i]={}
        for y=1,(top-bottom)/4 do
            local floor=bottom+4*(y-1)
            local m,o={},{}
            for j=1,40 do
                local h=H[i][j]
                if wet and floor<A.sea and h<=floor+1.9 then
                    m[j]=Enum.Material.Water o[j]=1
                elseif h<=floor then
                    m[j]=Enum.Material.Air o[j]=0
                else
                    local rock=h>108 or (i>1 and math.abs(h-H[i-1][j])>3.7)
                    m[j]=wet and h<44 and Enum.Material.Sand or
                        (rock and b.kind~="frost" and Enum.Material.Rock or mat)
                    o[j]=math.min(1,(h-floor)/4)
                end
            end
            mats[i][y]=m occ[i][y]=o
        end
    end
    terrain:WriteVoxels(Region3.new(zone.o+V(x0,bottom,z0),zone.o+V(x0+160,top,z0+160)),4,mats,occ)
end
local order={}
for i=-6,5 do for j=-6,5 do table.insert(order,{i,j,d=(i+.5)^2+(j+.5)^2}) end end
table.sort(order,function(a,b) return a.d<b.d end)
function T.get(b,lab)
    local key=lab and ("lab_"..b.id) or b.id
    if T.zones[key] and not T.zones[key].failed then return T.zones[key] end
    local slot=#T.slots+1
    if slot>4 then
        local oldest
        for k,z in ipairs(T.slots) do
            if z.users==0 and z.done and (not oldest or z.used<oldest) then oldest=z.used slot=k end
        end
    end
    local old=T.slots[slot]
    local a=slot-1
    local o=V(((a+4)%9-4)*2560,0,math.floor((a+4)/9)*2560)
    if old and T.zones[old.key]==old then T.zones[old.key]=nil end
    local zone={key=key,b=b,o=o,points=A.sites(b),enemies={},users=0,used=os.clock(),slot=slot}
    T.zones[key]=zone
    T.slots[slot]=zone
    task.spawn(function()
        local ok,err=pcall(function()
            if old then
                for i=-3,2 do
                    terrain:FillBlock(CFrame.new(o+V(i*320+160,144,0)),V(320,320,1920),Enum.Material.Air)
                    task.wait()
                end
            end
            for n,c in ipairs(order) do
                chunk(zone,c[1],c[2])
                if n==12 then zone.ready=true end
                if n%3==0 then task.wait() end
            end
        end)
        if not ok then warn("Terreno",err) zone.failed=true end
        zone.done=true
    end)
    return zone
end
return T
