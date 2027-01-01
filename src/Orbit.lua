-- VNTZ / ECLIPSE
-- Pure animation model. Coordinates are in hundredths of the visible height.
-- Cubic Hermite arcs use endpoint derivatives, including the lens displacement.
local Dust=require(script.Parent:WaitForChild("Stardust"))
local Orbit = {duration = 19.15}
local pi, sin, cos, sqrt, exp = math.pi, math.sin, math.cos, math.sqrt, math.exp
local abs, min, max = math.abs, math.min, math.max
local function smooth(a,b,t)
    local x = max(0,min(1,(t-a)/(b-a)))
    return x*x*(3-2*x)
end
Orbit.ease = smooth
local function pulse(c,w,t)
    return exp(-((t-c)/w)^2)
end
local ringScale={1.017,1.045,1.098,1.16,1.31,1.39,1.57}
local ringWidth={.32,.61,1.6,1.4,1.92,.37,.26}
local ringColors={"white","pearl","plasma","plasma","azure","pink","indigo"}
local function states(t)
    local birth = smooth(1.45,2.7,t)
    local fold = smooth(5.41,7.94,t)
    local collapse = smooth(13.17,14.09,t)
    local hole = smooth(7.13,11.98,t)^0.69 * (1-collapse)
    local blast = smooth(14.86,15.48,t)*(1-smooth(15.58,16.48,t))
    local lift = smooth(9.55,13,t)
    local angle = -0.218*fold + 0.024*sin(t*1.2)*fold + collapse*0.25
    local shake = .052*pulse(7.8,.4,t)+.085*hole+.21*pulse(13.68,.38,t)+.27*blast
    return {
        time=t, night=smooth(.52,1.63,t)*(1-smooth(16.99,17.65,t)),
        birth=birth, fold=fold, collapse=collapse, blast=blast, lift=lift,
        radius=hole*20.4, theta=angle, shake=shake,
        grow=smooth(2.12,5.98,t), disk=smooth(6.45,8.35,t)*(1-smooth(13.48,14.03,t)),
        tunnel=smooth(13.23,14.21,t)*(1-smooth(14.94,15.55,t)),
        breakage=smooth(15.91,16.49,t), fall=smooth(16.95,17.96,t),
        pull=smooth(6.19,11.95,t)*(1-smooth(13.52,14.05,t)),
        glow=1.15*pulse(2.22,.29,t)+.64*pulse(7.49,.27,t)+.87*pulse(9.68,.32,t)+1.55*pulse(13.86,.15,t)+1.1*pulse(15.36,.17,t),
        cx=sin(.99*t)*.63, cy=6.8-5.9*smooth(5,11.8,t)+1.9*collapse,
    }
end
Orbit.at = states
-- Reproducible stream for star streaks, shell eccentricities and ejecta.
function Orbit.stream(seed)
    return function()
        seed = seed*16807 % 2147483647
        return seed/2147483647
    end
end
function Orbit.seed()
    local random = Orbit.stream(110723)
    local bank = {}
    for i=1,640 do
        bank[i]={random(),random(),random(),random(),random(),random(),random(),random()}
    end
    return bank
end

-- A stroke carries 2 endpoints + derivatives, not a chain of straight parts.
-- Layers behind the event horizon have negative depth.
function Orbit.draw(s,bank,emit,detail)
    local t,fold,r,death = s.time,s.fold,s.radius,s.collapse
    local C,S = cos(s.theta),sin(s.theta)
    local cx,cy = s.cx,s.cy
    local function line(style,alpha,w,z,x,y,X,Y,w2)
        local a,b = X-x,Y-y
        emit(style,alpha,w,w2 or w*.12,z,x+cx,y+cy,a,b,X+cx,Y+cy,a,b,3)
    end
    local function curve(style,alpha,w,w2,z,x,y,dx,dy,X,Y,DX,DY,segments)
        emit(style,alpha,w,w2,z,cx+x*C-y*S,cy+x*S+y*C,dx*C-dy*S,dx*S+dy*C,
            cx+X*C-Y*S,cy+X*S+Y*C,DX*C-DY*S,DX*S+DY*C,segments)
    end
    local function arc(style,alpha,w,z,R,H,a,span,y,edge)
        local b,k = a+span,4*math.tan(span*.25)
        curve(style,alpha,w,edge or w,z,R*cos(a),H*sin(a)+y,-R*sin(a)*k,H*cos(a)*k,
            R*cos(b),H*sin(b)+y,-R*sin(b)*k,H*cos(b)*k,math.max(5,math.ceil(abs(span)*16)))
    end
    local function ring(style,alpha,w,z,R,H,phase)
        for j=0,3 do arc(style,alpha,w,z,R,H,phase+j*pi*.5,pi*.5,0) end
    end
    local function star(x,y,len,power,layer)
        line("flare",power,len*.068,layer,x-len,y,x+len,y,len*.068)
        line("flare",power*.74,len*.038,layer,x,y-len*.59,x,y+len*.59,len*.038)
        line("star",power*.7,len*.57,layer,x-len*.6,y,x+len*.6,y,len*.57)
    end
    -- Parallax: points turn into long streaks as gravity increases.
    local speed = .25+s.pull*.8+s.grow*.4+death*1.3
    if s.night>.01 and t<17.58 then
        for i=1,math.floor(152*detail) do
            local p = bank[i+400]
            local angle = p[1]*2*pi+(1+p[2])*(t*.06+s.grow*.46+death*1.5)
            local f = (p[3]-.028*t*(1+p[4])-.17*s.pull-.27*death+.5*s.blast)%1
            local a = 10+112*f
            local x,y = a*cos(angle),a*sin(angle)*.72
            local h = (.8+p[5]*3.4)*speed
            local amount = .17+.78*s.blast
            local intensity = s.night*(.3+.66*p[6])*min(1,7*f,7*(1-f))*(1-.86*s.tunnel)
            line(i%5==0 and "ice" or "dust",intensity,.083+p[7]*.18,-4,
                x,y,x+h*(sin(angle)+amount*cos(angle)),y+h*.72*(-cos(angle)+amount*sin(angle)))
        end
    end
    -- The light filaments share the same coordinates as the two star groups.
    local spin,rad,aspect=Dust.layout(s)
    local galaxy = s.birth*(1-smooth(6.74,8.57,t))
    if galaxy>.002 then
        local function point(a,h,len,k)
            local x,y=len*cos(a),len*sin(a)
            return x,aspect*y,h*(x*k-y),aspect*h*(y*k+x)
        end
        for i=1,math.floor(315*detail*galaxy) do
            local p=bank[i]
            local f=.055+.91*p[1]^.96
            local len=rad*f
            local haze=i<=79
            local offset=(p[3]+p[4]+p[5]-1.5)*(.23+.37*f)
            local a=spin+(i%2)*pi+Dust.arm(f)+offset+.14*sin(t*(1+p[5])+i)
            local extent=haze and .19+.64*p[2] or .016+.16*p[2]^2
            local k=haze and -.29 or -.15
            local alpha=galaxy*(haze and .58 or 1)*(.51+.49*p[7])*min(1,(1.05-f)*4)
            local w=(haze and 1.9+6.1*p[6] or .092+.33*p[6]^1.8)*(1-fold*.32)
            local style
            if haze then
                style=i%3==0 and "mistBlue" or (i%2==0 and "mistViolet" or "cloudIce")
            else
                style=i%13==0 and "pink" or (i%3==0 and "ice" or "pearl")
            end
            local x,y,dx,dy=point(a,extent,len,k)
            local X,Y,DX,DY=point(a+extent,extent,len*exp(k*extent),k)
            curve(style,alpha,w,w*(haze and .65 or .24),-2,x,y,dx,dy,X,Y,DX,DY,haze and 16 or 6)
        end
        -- Soft nucleus and a few short diffraction spikes.
        local cap=galaxy*(1-.78*fold)
        local q=(.68+.32*s.grow)*(1-.34*fold)
        for j=1,7 do
            local h=(1.1+j*1.96)*q
            local tilt=1.47*j+t*.22
            local x,y=h*cos(tilt),h*sin(tilt)*aspect
            curve(j<4 and "pearlFog" or "mistViolet",cap*.93,h*1.75,h*1.75,-1,
                -x,-y,2*x,2*y,x,y,2*x,2*y,10)
        end
        star(0,0,4.2+sin(t*3)*.67,cap,-.7)
    end
    -- The far half of the flow is bent into a pair of images. Its near half
    -- crosses in front of an actual opaque horizon, on a separate depth plane.
    if s.disk>.001 then
        local power=s.disk
        local rr=max(.22,r)
        local size=(1-death*.92)
        local function diskPoint(a,span,A,H,B,band,offset)
            local x,y=A*cos(a),H*sin(a)+offset
            local dx,dy=-A*sin(a)*span,H*cos(a)*span
            local u=x/B
            local deflection=band*exp(-u*u)
            return x,y+deflection,dx,dy-2*deflection*u*dx/B
        end
        -- Keep the same radius, thickness, and lens across each pair of
        -- adjacent arc endpoints. Only broken streamers have a random offset.
        local baseCount=4*2*11
        for i=1,baseCount+math.floor(242*detail*power*power) do
            local fixed=i<=baseCount
            local channel=fixed and (i-1)%22+1 or i
            local p=bank[channel]
            local far=fixed and i%2==0 or not fixed and p[1]<.62
            local south=far and channel%8==0
            local f=fixed and math.floor((channel-1)/2)/10 or p[2]^1.28
            local half=far and 0 or pi
            local start,span,life
            if fixed then
                span=pi/4
                start=half+math.floor((i-1)/22)*span
                life=1
            else
                local u=(p[3]+t*(.098+p[4]*.133)/(f+.59))%1
                span=.028+p[5]^2*.61
                start=half+u*(pi-span)
                life=min(1,9*u,9*(1-u))
            end
            local A=rr*.89+size*(9+f*81)
            local H=A*(.128+.018*p[6])*(south and -1 or 1)
            local B=rr*(1.17+.52*f)+5*size
            local offset=size*((p[7]-.5)*(fixed and .43 or 3.58)
                +.54*sin(t*1.52+channel))-(far and 0 or .026*rr)
            local bend=far and ((south and -.96 or 1.16)*rr*(1+f*.24)-H*.66) or 0
            local x,y,dx,dy=diskPoint(start,span,A,H,B,bend,offset)
            local X,Y,DX,DY=diskPoint(start+span,span,A,H,B,bend,offset)
            local alpha=power*(.58+p[8]*.42)*(1-.18*f)*life
            local style,w
            if fixed then
                style=f<.3 and "plasma" or (f<.61 and "azure" or "ultra")
                w=far and 2.6 or 1.74
                alpha=alpha*.59
            elseif i%4==0 then
                style=f<.29 and "pearlFog" or (i%8==0 and "cloudIce" or "mistViolet")
                w=1.25+p[6]*4.1
            else
                style=f<.23 and "pearl" or (i%7==0 and "pink" or (i%3==0 and "pearl" or "ice"))
                w=.13+p[6]^2*.61
                if far and not south then w=w*1.26 end
            end
            curve(style,alpha,w*size,(fixed and w or w*.4)*size,far and -1.6 or 1.45,
                x,y,dx,dy,X,Y,DX,DY,fixed and 17 or 8)
        end
        -- Irregular blue and magenta tongues just outside the photon ring.
        local surge=smooth(10.43,13.71,t)*(1-smooth(13.74,14.02,t))
        for i=1,math.floor(42*detail*surge) do
            local p=bank[i+370]
            local a=p[1]*2*pi+t*.34
            local len=rr*(1.34+.75*p[2])*(1+.38*surge)
            local x,y=cos(a),sin(a)
            line(i%2==0 and "mistViolet" or "mistBlue",power*surge*.58,
                2+p[3]*4,-2,x*rr,y*rr,len*x,len*y,.18)
        end
        if r>.22 then
            -- Photon orbit, lensing corona and a specular knot on the approaching side.
            for i=1,7 do
                local R=r*ringScale[i]
                ring(ringColors[i],power*(1-i*.078),ringWidth[i],-.36,R,R,t*.23)
            end
            for i=1,math.floor(94*detail*power) do
                local p=bank[430+i]
                local R=r*(1.04+.67*p[1]^1.77)
                local a=p[2]*2*pi+t*(.17+.63*p[4])
                local b=.1+p[3]*1.12
                local bright=.48+.53*max(0,sin(a+b*.5)+.17)
                local haze=i%4==0
                arc(haze and "mistViolet" or (p[1]<.5 and "pearl" or (i%3==0 and "pink" or "ice")),
                    power*bright*(.31+.69*p[6]),haze and 5.4 or .14+.41*p[5],-.52,R,R*.975,a,b,0,.035)
            end
            -- Bright ribbon almost tangent to the lower lip.
            for i=1,9 do
                local y=.21*r+(i-5)*.23
                local A=rr*(1.27+.087*i)
                curve(i==5 and "white" or (i%2==0 and "ice" or "azure"),
                    power*(1-abs(i-5)*.165),i==5 and .49 or .23,.17,1.9,
                    -A,0,A*.9,-y*3.2,A,0,A*.94,y*2.65,22)
            end
            local xx,yy=-r*.97,-.166*r
            star(xx*C-yy*S,xx*S+yy*C,7.1+s.glow*6,power,2.1)
        end
    end
    if s.tunnel>.001 then
        for i=1,math.floor(164*detail) do
            local p=bank[i]
            local f=.012+p[1]^2
            local a=2.9*t+(i%2)*pi-1.62*math.log(f)+p[3]*.61
            local h=.9+p[2]*.56
            local A=f*104
            local B=A*exp(-.61*h)
            local x,y=A*cos(a),A*sin(a)
            local X,Y=B*cos(a+h),B*sin(a+h)
            curve(i%5==0 and "indigo" or "mistBlue",s.tunnel*(.24+.54*p[4]),
                i%5==0 and .24 or 6.6,.45,-2,x,y,h*(-.61*x-y),h*(-.61*y+x),
                X,Y,h*(-.61*X-Y),h*(-.61*Y+X),15)
        end
        star(0,0,4,s.tunnel,0)
    end
    if s.blast>.001 then
        local f=smooth(14.88,16.36,t)^.63
        for i=1,math.floor(195*detail) do
            local p=bank[i+12]
            local a=p[2]*pi*2
            local v=f*(55+121*p[4])
            local tail=v*(.28+.6*p[5])
            line(i%2==1 and "ice" or "pearl",s.blast,.079+p[6]*.176,3,
                v*cos(a),v*sin(a),tail*cos(a),tail*sin(a))
        end
        local function shock(A,H,tilt,w)
            local c,d=C,S
            C,S=cos(tilt),sin(tilt)
            ring("pearl",s.blast*.84,w,2,A,H,t)
            ring("indigo",s.blast*.39,w*3.5,1.8,A,H,t)
            C,S=c,d
        end
        local size=1+148*f
        shock(size,size,.04,.31)
        shock(size*1.22,size*.32,-.27+t*.004,.52)
        shock(size*.38,size*.98,-.52,.28)
        local core=pulse(15.34,.21,t)
        star(0,0,7+8*core,core*.85,2.8)
        for j=1,32 do
            local p=bank[j+145]
            local a=p[1]*pi*2
            local dist=(4+34*f)*p[2]^.55
            local x,y=dist*cos(a),dist*sin(a)
            local h=3.1+p[3]*8.4
            line(j%3==0 and "mistViolet" or "pearlFog",s.blast*(.35+.32*core),
                h*1.5,1,x-h,y,x+h,y,h*1.5)
        end
    end
    if s.glow>.003 and t<15 then
        star(0,0,3+s.glow*11,s.glow*(1-s.disk),.5)
    end
end
return Orbit
