-- Shared silhouette for the museum shot, the flyable vehicle and the landed cabin.
-- One ship unit = 4 studs on the deck. +Z is the cargo door, -Z the windscreen.
local M=require(script.Parent:WaitForChild("Art"))
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi,cos,sin=math.pi,math.cos,math.sin
local metal,light,glass=Enum.Material.Metal,Enum.Material.Neon,Enum.Material.SmoothPlastic
local chalk,carbon,gun,orange,cyan,window=0xdadbd3,0x0f1823,0x495967,0xe05b29,0x76efff,0x0e2e40
local I={scale=4,height=60.8}
function I.new(parent,cf,mode)
    local deck=mode=="deck"
    local g=M.group(parent,"ÍBIS  /  02")
    local function make(q,x,y,z,col,mat,wedge,solid,alpha)
        local h=M.box(g,q,V(x,y,z),col,mat or metal,wedge and "w" or nil,alpha)
        if solid and deck then h.CanQuery=true h.CanCollide=true end
        return h
    end
    local function plate(x,y,z,w,h,d,col,solid)
        return make(C(x,y,z),w,h,d,col,metal,nil,solid)
    end
    -- Recessed central bay and a faceted forward windshield.
    plate(0,-1.27,-.14,3.12,.22,6.92,carbon,true)
    plate(0,1.13,-.05,3.1,.23,6.7,chalk,true)
    plate(0,1.29,.34,1.18,.12,5.41,gun)
    plate(0,1.37,.21,.26,.046,5.1,orange)
    plate(0,-.81,-4.16,2.92,.71,1.72,gun,true)
    make(C(0,-.59,-5.47)*R(.08,0,0),2.74,1.05,2.4,chalk,nil,true)
    make(C(0,.36,-3.97)*R(-.56,0,0),2.86,.15,2.35,window,glass,nil,true,deck and .65 or .04)
    for _,x in ipairs({-1.37,0,1.37}) do
        make(C(x,.38,-3.97)*R(-.56,0,0),.073,.21,2.37,carbon)
    end
    for i=1,6 do
        plate(0,1.43,.43+i*.34,1,.05,.15,carbon)
    end
    local doors={}
    for _,s in ipairs({-1,1}) do
        plate(s*1.47,-.05,-.17,.22,2.22,6.85,gun,true)
        plate(s*1.5,-.44,-3.84,.24,1.33,1.29,chalk,true)
        make(C(s*1.5,.51,-3.7)*R(.28,0,0),.23,.61,1.5,carbon,nil,true,true)
        make(C(1.44*s,0,-4.06),.09,1.91,1.58,window,glass,nil,true,.32)
        plate(1.5*s,.98,.12,.4,.46,6.68,chalk)
        plate(1.53*s,1.23,.56,.21,.05,5.79,orange)
        -- Swept booms with canted control surfaces, recessed thrusters and tip strobes.
        local wing=C(s*3.81,-.18,.68)*R(0,-s*.54,s*.13)
        make(wing,4.02,.34,3.93,chalk,nil,true)
        make(wing*C(0,-.18,.12),4.06,.09,3.84,gun)
        make(wing*C(0,-.081,-1.79),4.05,.14,.28,carbon)
        make(wing*C(s*1.48,.044,.24)*R(-.084,0,0),.28,.112,3.5,orange)
        make(wing*C(0,-.05,2.04),3.78,.25,.33,carbon)
        make(wing*C(s*2,.16,1.09)*R(.09,0,-s*.44),.18,1.22,1.86,gun,nil,true)
        make(wing*C(s*2,.49,1.68),.23,.15,.21,s==1 and 0x64ffbe or 0xff3825,light)
        local q=C(s*2.16,.27,0)
        make(q*C(0,0,.81),1.48,1.59,6.56,carbon)
        make(q*C(0,.78,.25),1.53,.46,5.59,chalk)
        make(q*C(0,.48,-2.65)*R(.1,0,0),1.46,1.1,1.63,chalk,nil,true)
        make(q*C(0,-.18,-2.58),1.27,.62,.18,gun)
        for i=0,3 do
            make(q*C(.787*s,.28,-1.22+i*.48)*R(-.25,0,0),.09,.73,.19,gun)
            make(q*C(0,1.028,-1.13+i*.48),1.14,.064,.17,carbon)
        end
        local fin=q*C(s*.36,1.66,2.57)*R(-.04,0,-s*.39)
        make(fin,.2,2.45,2.73,chalk,nil,true)
        make(fin*C(0,.13,1.32),.23,2.39,.18,orange)
        local engine=q*C(0,0,3.98)*R(pi*.5,0,0)
        M.disc(g,engine,.862,1.13,gun,metal)
        M.disc(g,engine*C(0,.62,0),.731,.19,carbon,metal)
        for k=0,9 do
            local p=engine*R(0,k*pi/5,0)*C(0,.55,.8)*R(-.18,0,0)
            make(p,.42,.68,.092,k%2==0 and gun or 0x909fa6)
        end
        local core=M.disc(g,engine*C(0,.73,0),.49,.08,deck and gun or cyan,deck and metal or light)
        M.disc(g,engine*C(0,.81,0),.32,.09,deck and carbon or 0xf2ffff,deck and metal or light)
        if mode=="menu" then M.flare(core,2.9,cyan,.32) end
        if mode~="flight" and mode~="menu" then
            for _,z in ipairs({-2,2}) do
                make(C(s*2.04,-.87,z)*R(0,0,.22*s),.25,1.02,.34,gun)
                plate(s*2.17,-1.33,z,.73,.14,1.07,carbon)
            end
        end
        if deck then
            -- The door is a real collision surface and opens before a walking avatar arrives.
            local leaf=make(C(s*.69,-.06,3.18),1.38,2.17,.12,gun,nil,nil,true)
            local edge=make(C(s*.055,-.06,3.18),.056,1.86,.17,cyan,light)
            doors[#doors+1]={leaf,edge,s}
            for k=-3,3 do
                local z=k*.85
                make(C(s*1.3,0,z),.13,2.22,.099,carbon)
                make(C(s*1.16,.9,z)*R(0,0,-s*.71),.09,.54,.111,gun)
                make(C(s*1.25,.31,z),.055,.75,.055,cyan,light)
                make(C(s*.91,-1.148,z),.043,.012,.72,k==3 and orange or chalk)
                if k%2==0 then
                    make(C(s*1.21,-.66,z),.27,.82,.61,carbon)
                    make(C(s*1.06,-.56,z),.044,.084,.39,orange,light)
                end
            end
            make(C(s*.94,.96,0),.14,.05,5.92,0xeafbff,light)
            make(C(s*.87,-.43,-2.81)*R(-.32,.32*s,0),.69,.46,.12,carbon)
            make(C(s*.87,-.41,-2.73)*R(-.32,.32*s,0),.54,.29,.032,cyan,light)
        end
    end
    if deck then
        local lid=plate(0,1,0,.41,.08,1.06,gun)
        M.new("PointLight",lid,{Color=M.c(0xade4ff),Range=3.8,Brightness=1.22,Shadows=false})
        -- Front bulkhead below the bridge window. Non-slip lip toward the pad.
        plate(0,-.54,-3.36,2.73,1.19,.26,carbon,true)
        make(C(0,0,-3.36),2.72,2.17,.05,window,glass,nil,true,1)
        make(C(0,-1.3,3.94)*R(.107,0,0),2.64,.14,1.74,gun,nil,nil,true)
        for j=-3,3 do make(C(0,-1.23-j*.022,3.96+j*.201),2.35,.019,.043,orange) end
        g:ScaleTo(I.scale)
    else
        plate(0,-.03,3.22,2.9,2.15,.23,gun)
        for i=1,5 do plate(0,.81-i*.31,3.36,2.52,.12,.08,carbon) end
        make(C(0,.9,3.37),1.2,.06,.09,cyan,light)
    end
    g:PivotTo(cf)
    if not deck then return g end
    local open=0
    local function animate(pos,dt)
        local inside=math.abs(pos.X)<5.43 and pos.Z>=-13.55 and pos.Z<13.7 and pos.Y<65.1
        local target=(inside or (math.abs(pos.X)<9.5 and pos.Z>=10 and pos.Z<25)) and 1 or 0
        if open~=target then
            open=math.clamp(open+math.min(dt,.12)*(target==1 and 2.55 or -1.7),0,1)
            local shift=1.39*open^2*(3-2*open)
            for _,set in ipairs(doors) do
                local s=set[3]
                set[1].CFrame=cf*C(s*(.69+shift)*4,-.24,12.72)
                set[1].CanCollide=open<.76
                set[2].CFrame=cf*C(s*(.055+shift)*4,-.24,12.72)
            end
        end
        return inside,open
    end
    return g,animate
end
return I
