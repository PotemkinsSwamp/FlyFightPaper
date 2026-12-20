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
    local function dot(i,d,span,color,clear,square)
        local node=far.nodes[i]
        if not node then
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
            node={a=a,b=b,image=image}
            far.nodes[i]=node
        end
        if not node.b.Enabled then node.b.Enabled=true end
        node.a.WorldPosition=d
    end
    local shown=0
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
        if pixel then
            -- The original native dust, colored haze and fine line still run.
            local color=if i%3==0 then tint(255,6,166) elseif i%3==1 then tint(0,215,255) else tint(255,197,0)
            local a=i*2.4+elapsed*4
            local radius=.4+.6*k
            dot(i,f*Vector3.new(math.cos(a)*radius,math.sin(a)*radius,0),.86-.48*k,color,.12+.85*smooth((k-.52)/.48),true)
        elseif ice then
            local d=k*reach
            local angle=d*.8-elapsed*1.85+i*math.pi
            local width=.4+.6*smooth(d/4.8)
            local warm=tint(31,227,255):Lerp(tint(255,73,206),smooth(d/8))
            local cool=tint(26,255,255):Lerp(tint(161,46,255),smooth(d/20))
            local fade=smooth((k-.55)/.45)
            local side=Vector3.new(math.cos(angle),math.sin(angle),0)*(.74*width)
            dot(i,f*side,4.15*width,if i%4==0 and d<19 then tint(231,249,255) elseif i%2==0 then warm else cool,.07+.93*fade,false)
        elseif spirit then
            local a=k*20.52-6.4*elapsed
            local side=Vector3.new(.35*math.sin(a),.19*math.cos(a*.79),0)
            local hue=if i%3==1 then tint(11,115,67) else tint(68,212,84)
            dot(i,f*side,3.05-1.1*k,hue,.06+.94*smooth((k-.39)/.61),false)
        elseif fire then
            local a=i*2.4+elapsed*.55
            local radius=.25+1.35*k
            local c=tint(223,71,14):Lerp(tint(37,25,32),smooth(k/.3))
            local shade=if i%3==0 then c:Lerp(tint(247,174,76),.16) else c
            dot(i,f*Vector3.new(math.cos(a)*radius,math.sin(a)*radius,0),3.6+4.7*k,shade,.03+.97*smooth((k-.56)/.44),false)
        else
            dot(i,f.Position,3.4+1.8*k,tint(255,167,205):Lerp(tint(255,253,247),k),.18+.82*k,false)
        end
        shown=i
    end
    for i=shown+1,far.shown or 0 do far.nodes[i].b.Enabled=false end
    far.shown=shown
    return true
end
