-- Shared by the winners' emotes (WinnersCutscene) and the kids at the desks (RoomLife).
local Arm = {}

-- A hand put on a point, on every body (measured in Play 2026-11-20: one set of joint turns left the hand 0.5 to 0.7
-- studs off the head on some avatars; Roblox's IKControl closed that on some, stayed 0.75 off on one, and while the
-- kid was awake flipped one body's arm right over, up to 178 degrees a frame: the glitch Alan saw). So the arm is
-- bent here, after the animation has posed it and from that pose: the shoulder turns so the elbow is where a
-- two-bone arm must have it, on the side of `pole`, and the elbow turns so the hand's middle is on `target`;
-- `weight` 0 to 1 is how much of that is done. Measured in Play on four bodies: 0.00 studs off, nothing jumping.
-- `rig` gives every joint of a body and `at(part)`: where a part is by this frame's animation (its own CFrame is
-- still last frame's when this runs). Call from RunService.PreSimulation.
function Arm.rig(model)
	local joints = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Motor6D") and item.Part0 and item.Part1 then
			joints[item.Part1] = { joint = item, c0 = item.C0, c1 = item.C1, parent = item.Part0 }
		elseif item:IsA("AnimationConstraint") and item.Attachment0 and item.Attachment1 then
			joints[item.Attachment1.Parent] = { joint = item, c0 = item.Attachment0.CFrame, c1 = item.Attachment1.CFrame, parent = item.Attachment0.Parent }
		end
	end
	local function at(part)
		local j = joints[part]
		return j and at(j.parent) * j.c0 * j.joint.Transform * j.c1:Inverse() or part.CFrame
	end
	return joints, at
end
local function arc(from, to) -- the shortest turn that takes one direction to another
	local axis = from:Cross(to)
	if axis.Magnitude < 1e-6 then return CFrame.identity end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, from:Dot(to)))
end
function Arm.bendArm(joints, at, upper, lower, hand, target, pole, weight)
	local u, l = joints[upper], joints[lower]
	if not (u and l) or weight <= 0 then return end
	local turnU, turnL = u.joint.Transform, l.joint.Transform
	local shoulder = at(u.parent) * u.c0
	local bend = shoulder * turnU * u.c1:Inverse() * l.c0
	local s, elbow0, hand0 = shoulder.Position, bend.Position, at(hand).Position
	local l1, l2 = (elbow0 - s).Magnitude, (hand0 - elbow0).Magnitude
	local d = math.clamp((target - s).Magnitude, math.abs(l1 - l2) * 1.01, (l1 + l2) * 0.98)
	local along = (target - s).Unit
	local a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
	local out = pole - s
	out -= along * out:Dot(along)
	if out.Magnitude < 1e-4 then return end
	local elbow = s + along * a + out.Unit * math.sqrt(math.max(l1 * l1 - a * a, 0))
	local function some(turn) local axis, angle = turn:ToAxisAngle(); return CFrame.fromAxisAngle(axis, angle * weight) end
	local first = some(arc(elbow0 - s, elbow - s))
	local second = some(arc(s + first * (hand0 - s) - elbow, s + along * d - elbow))
	u.joint.Transform = shoulder.Rotation:Inverse() * first * (shoulder * turnU).Rotation + turnU.Position
	l.joint.Transform = (first * bend.Rotation):Inverse() * second * first * (bend * turnL).Rotation + turnL.Position
end

return Arm
