-- Run from the repository root with Lua 5.3+ or texlua.
-- Checks the same coordinates used by the client, without loading a 3D engine.
local dust=dofile("src/Stardust.lua")
local env=setmetatable({
    script={Parent={WaitForChild=function(_,key) return key end}},
    require=function(name) assert(name=="Stardust") return dust end
},{__index=_G})
local orbit=assert(loadfile("src/Orbit.lua","t",env))()
local rng=orbit.stream(98981)
local diffuse=0
for i=1,dust.count do
    local x,y,w,l,angle,id,power,ghost=dust.sample(i,rng)
    assert(x*x+y*y<=1.00001 and w>0 and l>=w and angle==angle)
    assert(id>=1 and id<=4 and power>=0 and power<=1)
    if ghost then diffuse=diffuse+1 end
end
assert(diffuse>0 and diffuse<dust.count)
local data=orbit.seed()
for tick=0,math.ceil(orbit.duration*60) do
    local t=tick/60
    local s=orbit.at(t)
    local spin,radius,aspect,light=dust.layout(s)
    assert(spin==spin and radius>0 and aspect>0 and light>=0 and light<=1)
    local n,near,far=0,0,0
    local function draw(kind,alpha,w,h,z,x,y,u,v,X,Y,U,V,segments)
        for _,num in ipairs({alpha,w,h,z,x,y,u,v,X,Y,U,V}) do
            assert(math.abs(num)<2000)
        end
        n=n+1
        assert(kind~="cluster" and segments>=3 and segments<=100 and w>=0 and h>=0)
        if z>0 then near=near+1 else far=far+1 end
    end
    orbit.draw(s,data,draw,1)
    if t==12 then assert(s.radius>20 and s.radius<21 and near>0 and far>0) end
    if t==5 then assert(aspect>.75 and light>.9) end
    if t==15.5 then assert(s.blast>.98 and s.radius==0) end
    if t<.42 or t>18.5 then assert(n==0 and light==0) end
end
print("Stellar distribution, projection and effect transitions OK")
