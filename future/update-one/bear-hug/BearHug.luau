-- Bear Hug. All pose offsets are in the teddy's own frame. The podium copy
-- owns the toy. The original seated player never gets new parts or joints.
local Hug={}
local run=game:GetService("RunService")
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local drawCurve=DRAW_CURVE
local pressureCurve=HUG_CURVE
local function sample(curve,t)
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
    local draw=sample(drawCurve,t)
    local h=sample(pressureCurve,t)
    local s=st.unit
    local d=st.direction
    -- Keep the bear on the outside while the shoulders turn inward.
    -- A torso-relative offset would swing it across the winner's sightline.
    local root=st.model.HumanoidRootPart.CFrame
    local flat=root.Rotation+V(root.Position.X,chest.Position.Y,root.Position.Z)
    local reach=st.reachFit*(1-draw)
    local depth=st.chest.Size.Z*(.31+.12*draw)+s*(.83-.27*draw-.15*h-.08*reach)
    local y=st.lift+s*(.025+.035*draw+.025*h-.09*reach)
    local side=d*(1.02-.77*draw-.158*reach)*s
    local cf=flat*C(side,y,-depth)*R(-.045,d*.13,-d*(.29-.04*draw))
    return cf,h,draw
end

local function fitHands(st)
    local t=st.track.TimePosition
    local chest=st.at(st.chest)
    local cf,h,draw=hold(st,chest,t)
    local s=st.unit
    for _,arm in st.arms do
        local sign=arm.sign
        -- Hands start on the sides. During the squeeze they come round
        -- the front, press the belly inward and meet under the bow.
        local inside=if sign~=st.direction then 1-draw else 0
        local across=(.73-.53*h+.06*inside)*s+arm.hand.Size.X*(.14+.12*h)
        local front=(.26+.15*h-.26*inside)*s+.15*arm.hand.Size.Z
        local target=cf:PointToWorldSpace(V(sign*across,(-.028-.06*h+.11*inside)*s-.07*arm.hand.Size.Y,-front))
        local pole=chest:PointToWorldSpace(V(sign*2.1,-1.55,-.58)*s)
        st.kit.bendArm(st.joints,st.at,arm.upper,arm.lower,arm.hand,target,pole,1)
    end
end

local function dress(st,t)
    local cf,h=hold(st,st.chest.CFrame,t)
    local s=st.unit
    local d=st.direction
    local all=Vector3.one*s
    local g=st.groups
    set(g.Body,cf,V(1+.14*h,1-.10*h,1-.30*h)*s)
    local bow=cf*C(0,(.39-.045*h)*s,-(.52-.13*h)*s)
    set(g.Bow,bow*R(.10,0,0),V(1+.1*h,1-.11*h,1)*s)
    -- Fixed stitching. No head translation, blinking or ear animation.
    local head=cf*C(0,.835*s,-.08*s)
    set(g.Face,head,all)
    -- Hearts belong to the pilot on the second squeeze.
    for n,key in {"Heart","SmallHeart"} do
        local a=math.clamp((t-4.34-(n-1)*.21)/.98,0,1)
        local pop=math.min(1,a*5,(1-a)*4)
        local pilot=st.model.Head
        local offset=V(-d*(pilot.Size.X*.52+s*(.17*n+.14*a)),pilot.Size.Y*.32+s*.87*a,-.2*s)
        local at=(st.model.HumanoidRootPart.CFrame.Rotation+pilot.Position)*C(offset)*R(0,0,-d*(.35*n-.48*a))
        set(g[key],at,all*math.max(.03,(1.75-.34*n)*pop),pop==0)
    end
    for side,sign in {Left=-1,Right=1} do
        local ear=head*C(V(sign*.61,.335,.035)*s)
        set(g[side.."Ear"],ear*R(.08,sign*.15,0),all)
        local arm=cf*C(V(sign*(.58+.045*h),.048+.065*h,-.053-.04*h)*s)
        set(g[side.."Arm"],arm*R(.2*h,0,-sign*h*.2),V(1,.99-.10*h,1-.2*h)*s)
        local foot=cf*C(V(sign*(.468+.065*h),-.613+.04*h,-.392+.04*h)*s)
        set(g[side.."Foot"],foot*R(.02,-sign*.095,sign*.12),all)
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
    -- Deep chests and wide shoulders limit how far the inside hand reaches.
    local size=model.UpperTorso.Size/unit
    local fit=math.clamp(math.max(size.Z-1.35,1.18*(size.X-1.35)),0,2)
    local st={kit=kit,lift=lift,track=track,reachFit=fit,held=true,seat=kit.seatOn(who.cast,who.top),model=model,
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
