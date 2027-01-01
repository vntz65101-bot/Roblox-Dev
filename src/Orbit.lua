-- VNTZ / ECLIPSE
-- Pure animation model. Coordinates are in hundredths of the visible height.
-- Cubic Hermite arcs use endpoint derivatives, including the lens displacement.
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
local ringWidth={.3,.68,1.55,1.1,2.95,.24,.39}
local ringColors={"white","pearl","plasma","azure","ultra","pink","indigo"}
local function states(t)
    local birth = smooth(1.45,2.7,t)
    local fold = smooth(5.28,8.32,t)
    local collapse = smooth(12.83,14.07,t)
    local hole = smooth(7.05,11.95,t)^0.69 * (1-collapse)
    local blast = smooth(14.86,15.48,t)*(1-smooth(15.58,16.48,t))
    local lift = smooth(9.55,13,t)
    local angle = -0.267*fold + 0.047*sin(t*1.2)*fold + collapse*0.25
    local shake = .052*pulse(7.8,.4,t)+.085*hole+.21*pulse(13.68,.38,t)+.27*blast
    return {
        time=t, night=smooth(.52,1.63,t)*(1-smooth(16.99,17.65,t)),
        birth=birth, fold=fold, collapse=collapse, blast=blast, lift=lift,
        radius=hole*20.4, theta=angle, shake=shake,
        grow=smooth(2.15,6.18,t), disk=smooth(6.45,8.35,t)*(1-smooth(13.48,14.03,t)),
        tunnel=smooth(13.23,14.21,t)*(1-smooth(14.94,15.55,t)),
        breakage=smooth(15.91,16.49,t), fall=smooth(16.95,17.96,t),
        pull=smooth(6.19,11.95,t)*(1-smooth(13.52,14.05,t)),
        glow=1.15*pulse(2.22,.29,t)+.64*pulse(7.49,.27,t)+.87*pulse(9.68,.32,t)+1.55*pulse(13.86,.15,t)+1.9*blast,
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
            line(i%5==0 and "ice" or "dust",intensity,.05+p[7]*.135,-4,
                x,y,x+h*(sin(angle)+amount*cos(angle)),y+h*.72*(-cos(angle)+amount*sin(angle)))
        end
    end
    -- The projected galaxy is made of two logarithmic arms and their satellites.
    local galaxy = s.birth*(1-smooth(6.72,8.44,t))
    if galaxy>.004 then
        local aspect = .91-.755*fold
        local rad = (8+s.grow*47+fold*31)*(.63+.37*s.birth)
        local spin = .72*t+s.grow*1.28+fold*1.85
        local function armPoint(a,span,len,k)
            local x,y = len*cos(a),len*sin(a)
            return x,aspect*y,span*(x*k-y),aspect*span*(y*k+x)
        end
        for i=1,math.floor(405*detail*galaxy) do
            local p = bank[i]
            local haze = i<=96
            local f = .04+.96*p[1]^1.28
            local len = rad*f
            local scatter = (p[3]+p[4]+p[5]-1.5)*(haze and .64 or 1.03)
            local a = spin+(i%2)*pi-3.02*math.log(f)+scatter+sin(i+t*.85)*.055
            local extent = (haze and .37+.85*p[2] or .019+.27*p[2]^2)
            local k = haze and -.30 or -.21*p[4]
            local alpha = galaxy*(.39+.61*p[7])*min(1,(1.12-f)*3.4)
            local w = (haze and .85+5.6*p[6] or .063+.28*p[6]^2)*(1-fold*.48)
            local style
            if haze then
                style = (i%3==0 and "mistBlue" or (i%2==0 and "mistViolet" or "cluster"))
            else
                style = i%11==0 and "pink" or (i%3==0 and "ice" or "pearl")
            end
            local x,y,dx,dy = armPoint(a,extent,len,k)
            local X,Y,DX,DY = armPoint(a+extent,extent,len*exp(k*extent),k)
            curve(style,alpha,w,w*.39,-2,x,y,dx,dy,X,Y,DX,DY,haze and 14 or 5)
        end
        for j=1,7 do
            local q=(1+j*.66)*(1+.26*sin(t*4))
            ring(j<4 and "white" or "indigo",galaxy*(1-j*.088),q*.72,-1,q,q*aspect,spin)
        end
        star(0,0,9+sin(t*5)*2.2,galaxy,-.7)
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
        for i=1,84+math.floor((315*detail-84)*power*power) do
            local p,base = bank[i],i<=84
            local far = base and (i%2==0) or (not base and p[1]<.56)
            local south = far and i%7==0
            local f = base and ((i-1)%28 - (i-1)%2)/26 or p[2]^1.36
            local half = (far and 0 or pi)
            local start,span
            if base then
                span=pi/3
                start=half+math.floor((i-1)/28)*span
            else
                local a = (p[3]+t*(.128+p[4]*.17)/(f+.56))%1
                span=.05+p[5]^2*.82
                start=half+a*(pi-span)
            end
            local A = rr*.89+size*(9+f*64)
            local H = A*(.123+.021*p[6])*(south and -1 or 1)
            local B = rr*(1.09+.59*f)+5*size
            local offset = size*((p[7]-.5)*2.27+.52*sin(t*2+i)) - (far and 0 or .028*rr)
            local bend=far and ((south and -.99 or 1.14)*rr*(1+f*.21)-H*.67) or 0
            local x,y,dx,dy=diskPoint(start,span,A,H,B,bend,offset)
            local X,Y,DX,DY=diskPoint(start+span,span,A,H,B,bend,offset)
            local alpha = power*(.46+p[8]*.54)*(1-.43*f)
            local style,w
            if base then
                style=(f<.31 and "plasma" or (f<.71 and "azure" or "ultra"))
                w=far and 4.65 or 2.45
                alpha=alpha*.78
            else
                style=(f<.22 and "pearl" or (f<.56 and "ice" or (i%2==0 and "pink" or "indigo")))
                if i%5==0 then style="cluster" end
                w=(i%5==0) and 1.38+p[6]*1.9 or .075+p[6]^3*.52
                alpha=alpha*min(1,abs(sin((start-half+span*.5)*pi/(pi-span)))*3+.2)
            end
            curve(style,alpha,w*size,(base and w or w*.42)*size,far and -1.6 or 1.45,
                x,y,dx,dy,X,Y,DX,DY,base and 18 or 9)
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
                local bright=.17+.83*max(0,sin(a+b*.5)+.26)
                local haze=i%4==0
                arc(haze and "mistViolet" or (p[1]<.5 and "pearl" or (i%3==0 and "pink" or "ice")),
                    power*bright*(.31+.69*p[6]),haze and 3.3 or .082+.22*p[5],-.52,R,R*.975,a,b,0,.035)
            end
            -- Bright ribbon almost tangent to the lower lip.
            for i=1,9 do
                local y=.21*r+(i-5)*.23
                local A=rr*(1.27+.087*i)
                curve(i==5 and "white" or (i%2==0 and "ice" or "azure"),
                    power*(1-abs(i-5)*.13),i==5 and .63 or .24,.17,1.9,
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
            curve(i%7==0 and "indigo" or "mistBlue",s.tunnel*(.22+.46*p[4]),
                i%7==0 and .18 or 5.6,.45,-2,x,y,h*(-.61*x-y),h*(-.61*y+x),
                X,Y,h*(-.61*X-Y),h*(-.61*Y+X),15)
        end
        star(0,0,4,s.tunnel,0)
    end
    if s.blast>.001 then
        local f=smooth(14.88,16.36,t)
        for i=1,math.floor(195*detail) do
            local p=bank[i+12]
            local a=p[2]*pi*2
            local v=f*(30+130*p[4])
            local tail=v*(.1+.67*p[5])
            line(i%2==1 and "ice" or "pearl",s.blast,.08+p[6]*.32,3,
                v*cos(a),v*sin(a),tail*cos(a),tail*sin(a))
        end
        for i=1,6 do
            local A=1+(f^.65)*(48+16*i)
            ring(i%2==1 and "pearl" or "ultra",s.blast*(1-.07*i),
                i%2==1 and .44 or 3.4,2,A,A*(.72+.046*i),t)
        end
        star(0,0,34,s.blast,2.8)
    end
    if s.glow>.003 then
        star(0,0,3+s.glow*11,s.glow*(1-s.disk),.5)
    end
end
return Orbit
