-- Bring friends (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md): Roblox's own invite window and group
-- join window, behind our buttons. The rewards are the server's (RoundRuntime, ProfileService).
local SocialService = game:GetService("SocialService")
local GroupService = game:GetService("GroupService")
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Economy = require(Root.Generated.Economy)
local InviteFriends = {}

-- Whether Roblox lets this player send invites (some phones and accounts can't): hide the button when not.
function InviteFriends.canInvite()
	local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, Players.LocalPlayer)
	return ok and can == true
end

function InviteFriends.invite()
	local options = Instance.new("ExperienceInviteOptions")
	options.PromptMessage = "Invite friends to fly with you!"
	options.LaunchData = tostring(Players.LocalPlayer.UserId) -- (RoundRuntime:firstJoin reads it if Roblox's referral id is missing)
	pcall(SocialService.PromptGameInvite, SocialService, Players.LocalPlayer, options)
	require(script.Parent.Report).invited()
end

-- The group button shows only once there is a group (config economy friends.group_id) and its chest isn't taken.
function InviteFriends.hasGroup(profile)
	return Economy.friends.group_id ~= 0 and not (profile and profile.friends and profile.friends.group)
end

-- True when the player is in the group now (just joined, or already was: the server checks and pays either way).
function InviteFriends.joinGroup()
	local ok, status = pcall(GroupService.PromptJoinAsync, GroupService, Economy.friends.group_id)
	local member = ok and (status == Enum.GroupMembershipStatus.Joined or status == Enum.GroupMembershipStatus.AlreadyMember)
	if member then Root.RoundAction:FireServer("groupJoined") end
	return member
end

return InviteFriends
