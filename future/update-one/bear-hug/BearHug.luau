-- Bear Hug. All pose offsets are in the teddy's own frame. The podium copy
-- owns the toy. The original seated player never gets new parts or joints.
local Hug={}
local run=game:GetService("RunService")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local curve=HUG_CURVE
local function squeeze(t)
    local f=math.clamp(t*30+1,1,#curve)
    local k=math.min(#curve-1,math.floor(f))
    return curve[k]+(curve[k+1]-curve[k])*(f-k)
end
local function rigToy(who)
    local model=script.Teddy:Clone()
    local groups={}
    for _,g in model:GetChildren() do
        local parts={}
        for _,p in g:GetChildren() do
            table.insert(parts,{part=p,offset=p.CFrame,size=p.Size})
        end
        groups[g.Name]=parts
    end
    model.Parent=who.cast
    return groups
end

-- Move each piece with its parent. Scale centers as well as sizes so the
-- nose, bow, eyes and soles stay stuck to the stuffing at peak pressure.
local function set(parts,frame,size,hidden)
    for _,piece in parts do
        local p=piece.part
        local cf=piece.offset
        local dim=piece.size*size
        if (p.Size-dim).Magnitude>.0005 then p.Size=dim end
        p.CFrame=frame*C(cf.Position*size)*cf.Rotation
        if hidden~=nil then p.Transparency=if hidden then 1 else 0 end
    end
end

local function hold(st,chest,t)
    local h=squeeze(t)
    local s=st.unit
    local face=st.direction
    local turn=chest.LookVector*V(1,0,1)
    local flat=CFrame.lookAt(chest.Position,chest.Position+turn.Unit)
    local depth=st.chest.Size.Z*.45+s*(.59-.17*h)
    local y=st.lift+s*(.08*h+.03*math.sin(t*3.6))
    local cf=flat*C(face*(.06+.19*h)*s,y,-depth)*R(-.07+.13*h,0,-face*.045*h)
    return cf,h
end

local function fitHands(st)
    local t=st.track.TimePosition
    local chest=st.at(st.chest)
    local cf,h=hold(st,chest,t)
    local s=st.unit
    for _,arm in st.arms do
        local sign=arm.sign
        -- Hands start on the sides. During the squeeze they come round
        -- the front, press the belly inward and meet under the bow.
        local across=(.73-.53*h)*s+arm.hand.Size.X*(.14+.12*h)
        local front=(.26+.15*h)*s+.15*arm.hand.Size.Z
        local target=cf:PointToWorldSpace(V(sign*across,(-.028-.06*h)*s-.07*arm.hand.Size.Y,-front))
        local pole=chest:PointToWorldSpace(V(sign*2.1,-1.55,-.58)*s)
        st.kit.bendArm(st.joints,st.at,arm.upper,arm.lower,arm.hand,target,pole,1)
    end
end

local function dress(st,t)
    local cf,h=hold(st,st.chest.CFrame,t)
    local s=st.unit
    local d=st.direction
    local q=squeeze(t-.065)
    local give=q-h
    local all=Vector3.one*s
    local g=st.groups
    set(g.Body,cf,V(1+.14*h,1-.10*h,1-.30*h)*s)
    local bow=cf*C(0,(.39-.045*h)*s,-(.52-.13*h)*s)
    set(g.Bow,bow*R(.10,0,-d*(.04+.17*give)),V(1+.1*h,1-.11*h,1)*s)
    local head=cf*C(V(d*(.12+.36*q),.872-.147*q,-.094-.045*q)*s)
        *R(.05-.05*q,-d*.14,d*(.08+.24*q+.075*give))
    local skull=V(1+.088*q,1-.166*q,1-.04*q)*s
    set(g.Face,head,skull)
    set(g.Open,head,skull,q>.59)
    set(g.Closed,head,skull,q<=.59)
    -- A small pair of hearts floats up only on the long comforting hug.
    for n,key in {"Heart","SmallHeart"} do
        local a=math.clamp((t-3.39-(n-1)*.21)/.98,0,1)
        local pop=math.min(1,a*5,(1-a)*4)
        local offset=V(d*(.57+.27*n+.22*a),.41+1.03*a,-.1)
        local at=head*C(offset*s)*R(0,0,d*(.35*n-.48*a))
        set(g[key],at,all*math.max(.03,(1.75-.34*n)*pop),pop==0)
    end
    local lag=squeeze(t-.105)
    for side,sign in {Left=-1,Right=1} do
        local ear=head*C(V(sign*.61,.335,.035)*skull)
        set(g[side.."Ear"],ear*R(.08+give*.7,sign*.15,0),V(1,1-.13*lag,1)*s)
        local arm=cf*C(V(sign*(.58+.045*h),.048+.065*h,-.053-.04*h)*s)
        set(g[side.."Arm"],arm*R(.2*h,0,-sign*h*.2),V(1,.99-.10*h,1-.2*h)*s)
        local foot=cf*C(V(sign*(.468+.11*lag),-.613+.083*lag,-.392+.04*lag)*s)
        set(g[side.."Foot"],foot*R(.02+.26*lag+.41*give,-sign*.095,sign*(.12+.18*lag)),all)
    end
end

function Hug.start(kit,who)
    local clip=Instance.new("Animation")
    clip.AnimationId=kit.ourClip(if who.place==2 then "BearHug" else "BearHugRight")
    local track=who.animator:LoadAnimation(clip)
    clip:Destroy()
    track.Priority=Enum.AnimationPriority.Action
    track.Looped=false
    track:Play(0,1,0)
    local model=who.model
    local joints,at=kit.rig(model)
    local unit=kit.Avatars.standing_height_studs/(5*who.scale)
    local arms={}
    for side,sign in {Left=-1,Right=1} do
        local u,l,p=model[side.."UpperArm"],model[side.."LowerArm"],model[side.."Hand"]
        local a,b,c=joints[u],joints[l],joints[p]
        if a and b and c then
            local reach=(a.c1.Position-b.c0.Position).Magnitude+(b.c1.Position-c.c0.Position).Magnitude+c.c1.Position.Magnitude
            unit=math.min(unit,reach*.58)
            table.insert(arms,{upper=u,lower=l,hand=p,sign=sign})
        end
    end
    local lift=math.clamp((model.UpperTorso.Size.Y-1.50*unit)*.46,-.25*unit,.48*unit)-.255*unit
    local st={kit=kit,lift=lift,track=track,held=true,seat=kit.seatOn(who.cast,who.top),model=model,
        chest=model.UpperTorso,unit=unit,direction=if who.place==2 then 1 else -1,
        groups=rigToy(who),arms=arms,at=at,joints=joints}
    st.bend=run.PreSimulation:Connect(function()
        if st.model.Parent then fitHands(st) end
    end)
    dress(st,0)
    return st
end

function Hug.step(st,since,shot,steady,winners)
    st.kit.sit(st.model,st.seat)
    dress(st,st.track.TimePosition)
end
function Hug.stop(st)
    st.bend:Disconnect()
end
return Hug
