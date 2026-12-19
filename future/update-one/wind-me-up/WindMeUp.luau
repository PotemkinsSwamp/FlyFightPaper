-- Wind Me Up. The spotlight releases the held clip on the real winner's avatar.
-- The brass key uses the existing Wind-Up Rex mesh and its original surface.
local Wind = {firstSound=.50}
local V, at, rot = Vector3.new, CFrame.new, CFrame.Angles
local clicks={.50,1.16,1.66,2.06,2.39,2.66,2.88}
local cues={}
for i,t in clicks do table.insert(cues,{t,"tvOff",1.12+.08*i}) end
table.insert(cues,{3.13,"old_crayon",1.2})
for i,t in {3.95,4.61,5.25,5.87,6.44,7.04} do
    table.insert(cues,{t,"kickLand",if i==6 then .85 else 1.15+i%2*.14})
end
table.insert(cues,{7.60,"purchase",1.12})
table.insert(cues,{8.96,"tvOff",1.35})
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end

local function spindle(parent,name,radius,length,color)
    local p=Instance.new("Part")
    p.Name=name
    p.Shape=Enum.PartType.Cylinder
    p.Size=V(length,2*radius,2*radius)
    p.Color=color
    p.Material=Enum.Material.Metal
    p.Anchored=true
    p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=false,false,false,false
    p.Parent=parent
    return p
end

function Wind.start(kit,who)
    local animation=Instance.new("Animation")
    animation.AnimationId=kit.ourClip("WindMeUp")
    local track=who.animator:LoadAnimation(animation)
    animation:Destroy()
    track.Priority=Enum.AnimationPriority.Action
    track.Looped=false
    track:Play(0,1,0)
    local body=who.model.UpperTorso
    local size=math.clamp((body.Size.Y+body.Size.X)*.3,.74,1.30)
    -- Compact avatars are enlarged further to stand equally tall on the podium.
    -- Cap the whole mechanism together so its spindle stays seated in the handle.
    size=math.min(.81*size,29/who.scale)
    local key=script.BrassKey:Clone()
    key.Size=V(2.22,1.24,.50)*size
    key.Color=Color3.new(1,1,1)
    key.Reflectance=.095
    script.Parent.Parent.SkinShapes.RexMaterial:Clone().Parent=key
    key.Parent=who.cast
    local neck=spindle(who.cast,"Winder",size*.134,size*1.98,Color3.fromRGB(248,164,37))
    local mount=spindle(who.cast,"Key socket",size*.36,size*.45,Color3.fromRGB(146,74,18))
    local ring=spindle(who.cast,"Brass rim",size*.30,size*.18,Color3.fromRGB(255,200,74))
    return {track=track,held=true,body=body,key=key,mount=mount,ring=ring,neck=neck,
        audio=kit.Audio,nextCue=1,size=size}
end

-- The crank stores two turns, then releases them through the six marching beats.
local function angle(t)
    local turns=0
    for _,c in clicks do
        turns+=ease((t-c+.13)/.15)*1.05-ease((t-c-.02)/.09)*.05
    end
    local release=ease((t-3.14)/3.94)
    local bounce=ease((t-7.01)/.10)-ease((t-7.11)/.16)
    local twitch=ease((t-8.87)/.085)-ease((t-8.96)/.18)
    return math.pi*4*(turns/7-release)-.32*bounce+.25*twitch
end

local sideways=rot(0,math.pi*.5,0)
local upright=CFrame.fromMatrix(Vector3.zero,Vector3.yAxis,Vector3.zAxis,Vector3.xAxis)
function Wind.step(st,since)
    local t=st.track.TimePosition
    local size=st.size
    local back=st.body.CFrame*at(0,.05*size,st.body.Size.Z*.43)*rot(0,math.rad(29),0)
    st.mount.CFrame=back*at(0,0,.135*size)*sideways
    st.ring.CFrame=back*at(0,0,.39*size)*sideways
    st.neck.CFrame=back*at(0,0,1.11*size)*sideways
    st.key.CFrame=back*at(0,0,2.44*size)*rot(0,0,angle(t))*upright
    while cues[st.nextCue] and cues[st.nextCue][1]<=t do
        local cue=cues[st.nextCue]
        st.nextCue+=1
        if t-cue[1]<.19 then st.audio.play(cue[2],nil,nil,nil,cue[3]) end
    end
end

return Wind
