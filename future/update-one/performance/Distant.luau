-- At classroom distances a pixel grain, ember, gem or wisp is smaller
-- than one display pixel. Sample the same flight history in world space.
-- Local pilots, previews, VR and the UFO's abducted cow stay full size.
local function useDistant(s)
    return s.pixelsPerStud<(if s.farActive then 2.45 else 2.1)
end
local function distantTrail(s,now,frame)
    local kind=s.kind
    local pixel=kind=="pixel_burst"
    local ice=kind=="shard_dust"
    local spirit=kind=="spirit_wake"
    local fire=kind=="dragon_embers"
    local petals=kind=="blossom"
    if not (pixel or ice or spirit or fire or petals) or not s.otherPilot then return false end
    local enabled=useDistant(s)
    local far=s.farView
    if not enabled then
        if s.farActive then
            far.host.Parent=far.park
            s.anchor.Parent=far.parent
            if pixel and s.emitter then s.emitter.Parent=s.anchor end
            s.farActive=nil
            s.nextBend=nil
        end
        return false
    end
    if not far then
        local host=Instance.new("Part")
        host.Name="Distant-"..kind
        host.Anchored,host.CanCollide,host.CanQuery,host.CanTouch,host.CastShadow=true,false,false,false,false
        host.Transparency,host.Size=1,Vector3.one*.05
        host.CFrame=frame
        far={host=host,parent=s.anchor.Parent,park=Instance.new("Folder"),nodes={}}
        s.farView=far
    end
    if not s.farActive then
        s.farActive=true
        s.anchor.Parent=far.park
        far.host.Parent=far.parent
    end
    if pixel and s.emitter then s.emitter.Parent=far.host end
    if s.poseSkipped then return true end
    local elapsed=now-s.start
    local steps=if pixel then 52 elseif spirit then 38 elseif ice then 64 else 36
    local period=if spirit or ice or pixel then 1 else DURATION
    local reach=if spirit then 38 elseif ice then 105 else math.huge
    local tint=Color3.fromRGB
    -- Each sample has a fixed color, width and fade for its entire
    -- lifetime. Compute those once, then only update its world position.
    local function create(i,k)
        local span,color,clear,radius
        local square=pixel
        if pixel then
            color=if i%3==0 then tint(255,6,166) elseif i%3==1 then tint(0,215,255) else tint(255,197,0)
            span,clear,radius=.86-.48*k,.12+.85*smooth((k-.52)/.48),.4+.6*k
        elseif ice then
            local d=k*reach
            local width=.4+.6*smooth(d/4.8)
            local warm=tint(31,227,255):Lerp(tint(255,73,206),smooth(d/8))
            local cool=tint(26,255,255):Lerp(tint(161,46,255),smooth(d/20))
            color=if i%4==0 and d<19 then tint(231,249,255) elseif i%2==0 then warm else cool
            span,clear,radius=4.15*width,.07+.93*smooth((k-.55)/.45),.74*width
        elseif spirit then
            color=if i%3==1 then tint(11,115,67) else tint(68,212,84)
            span,clear=3.05-1.1*k,.06+.94*smooth((k-.39)/.61)
        elseif fire then
            local c=tint(223,71,14):Lerp(tint(37,25,32),smooth(k/.3))
            color=if i%3==0 then c:Lerp(tint(247,174,76),.16) else c
            span,clear,radius=3.6+4.7*k,.03+.97*smooth((k-.56)/.44),.25+1.35*k
        else
            color=tint(255,167,205):Lerp(tint(255,253,247),k)
            span,clear=3.4+1.8*k,.18+.82*k
        end
        local a=Instance.new("Attachment")
        a.Parent=far.host
        local b=Instance.new("BillboardGui")
        b.LightInfluence=0
        b.AlwaysOnTop=false
        local image=Instance.new("ImageLabel")
        image.BackgroundTransparency=1
        image.Size=UDim2.fromScale(1,1)
        image.Image="rbxasset://textures/particles/"..(if square then "SquareParticle.png" else "smoke_main.dds")
        image.ImageColor3=color
        image.ImageTransparency=clear
        image.Parent=b
        -- Match the optical density of the overlapping clouds. The
        -- copies share a single world anchor and never move separately.
        if square then
            image.BorderSizePixel=0
            image.BackgroundColor3=color
            image.BackgroundTransparency=math.min(1,clear+.3)
        else
            for j=2,if fire then 5 elseif spirit then 4 elseif ice then 2 else 3 do
                image:Clone().Parent=b
            end
        end
        b.Size=UDim2.fromScale(span,span)
        b.Parent=a
        local node={a=a,b=b,radius=radius}
        far.nodes[i]=node
        return node
    end
    local shown=0
    local previous=far.shown or 0
    for i=1,steps do
        local k=(i-.5)/steps
        local f
        if spirit or ice then
            f=s.sample(k*reach)
            if not f then break end
        else
            if k*period>elapsed then break end
            f=past(s,now-k*period)
        end
        local node=far.nodes[i] or create(i,k)
        if i>previous then node.b.Enabled=true end
        local d
        if spirit then
            local a=k*20.52-6.4*elapsed
            d=f*Vector3.new(.35*math.sin(a),.19*math.cos(a*.79),0)
        elseif petals then
            d=f.Position
        else
            local angle=if ice then k*reach*.8-elapsed*1.85+i*math.pi
                elseif fire then i*2.4+elapsed*.55 else i*2.4+elapsed*4
            d=f*Vector3.new(math.cos(angle)*node.radius,math.sin(angle)*node.radius,0)
        end
        node.a.WorldPosition=d
        shown=i
    end
    for i=shown+1,far.shown or 0 do far.nodes[i].b.Enabled=false end
    far.shown=shown
    return true
end
