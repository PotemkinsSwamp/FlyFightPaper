local Loadouts = {}
function Loadouts.make(catalog, choice)
	local loadout = catalog:starterLoadout()
	if choice == "staple" or choice == "rubber" then loadout.weapon_mounts={choice,choice,false,false}
	elseif choice == "popper" then loadout.weapon_mounts={"popper",false,"pellet",false}
	elseif choice == "thumbtack" then loadout.weapon_mounts={"thumbtack",false,"pellet",false}
	elseif choice == "crayon" then loadout.weapon_mounts={"crayon",false,"pellet",false}
	elseif choice == "spitball" then loadout.weapon_mounts={false,false,"spitball","spitball"}
	elseif choice == "paperclip" then loadout.weapon_mounts={"paperclip",false,"pellet",false}
	elseif choice == "eraser" then loadout.weapon_mounts={"eraser",false,"pellet",false}
	elseif choice == "eraser_only" then loadout.weapon_mounts={"eraser",false,false,false}
	elseif choice == "paperclip_only" then loadout.weapon_mounts={"paperclip","paperclip",false,false}
	elseif choice == "pencil" then loadout.weapon_mounts={"pencil",false,false,false}
	-- The tutorial's fixed training plane (Alan 2026-10-18): pellets on left click, an eraser on right, a booster.
	elseif choice == "training" then loadout.weapon_mounts={"pellet","eraser",false,false};loadout.utility="boost_band"
	-- Combat School's plane until its eraser part (Alan 2026-10-19: the eraser's circle and sounds distract from aiming).
	elseif choice == "training_pellets" then loadout.weapon_mounts={"pellet","pellet",false,false};loadout.utility="boost_band"
	-- The Crash Course's plane (Alan 2026-12-24): pellets, and the gun a first match unlocks on right click.
	elseif choice == "training_crash" then loadout.weapon_mounts={"pellet","popper",false,false};loadout.utility="boost_band"
	elseif choice ~= "pellet" then return nil end
	return assert(catalog:validateLoadout(loadout,nil,50)) and loadout
end
return Loadouts
