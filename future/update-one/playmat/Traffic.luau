-- Source control points are the same ones used by art.cjs for the printed roads.
-- Each drive is sampled once in sheet space. Both faces use SkinMotion's UV projection.
local routes=game:GetService("HttpService"):JSONDecode([==[TRACKS_JSON]==])
local traffic={}
local function drive(side,paint,seconds,phase)
    local path=routes[side]
    local start=Vector2.new(table.unpack(path[1]))
    local samples={}
    for i=2,#path do
        local p=path[i]
        local a,b,c=Vector2.new(p[1],p[2]),Vector2.new(p[3],p[4]),Vector2.new(p[5],p[6])
        for k=0,48 do
            local t=k/48
            local u=1-t
            local point=start*u^3+a*(3*u*u*t)+b*(3*u*t*t)+c*t^3
            local distance=math.abs(point.X-365.63)
            if distance>80 and distance<193 then
                table.insert(samples,{point=point,heading=((a-start)*u^2+(b-a)*(2*t*u)+(c-b)*t^2).Unit})
            end
        end
        start=c
    end
    assert(#samples>10)
    return {layers={{kind="playmat",name=paint,path=samples,reverse=side==1,period=seconds,phase=phase}}}
end
traffic[-1]=drive(1,"Blue",5.7,.57)
traffic[1]=drive(2,"Red",6.1,.14)
local function carUV(layer,t)
    local f=(t/layer.period+layer.phase)%1
    local at=(layer.reverse and 1-f or f)*(#layer.path-1)
    local k=math.min(math.floor(at)+1,#layer.path-1)
    local one,two=layer.path[k],layer.path[k+1]
    local point=one.point:Lerp(two.point,at-k+1)
    local aim=one.heading:Lerp(two.heading,at-k+1)*(layer.reverse and -1 or 1)
    local a,b,x,c,d,y=placed((point.X/1024-ST.u0)/ST.per,(point.Y/1024-ST.v0)/ST.per,12.5,aim.X,aim.Y)
    return a,b,x,c,d,y,math.min(1,f*10,(1-f)*10),0
end
SkinMotion.playmat=traffic
