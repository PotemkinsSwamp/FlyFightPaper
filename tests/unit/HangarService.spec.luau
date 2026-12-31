local Root=game.ReplicatedStorage.FlyFightPaper
local Hangar=require(game.ServerScriptService.FlyFightPaper.HangarService)
local Flight=require(game.ServerScriptService.FlyFightPaper.FlightService) -- its real wear (skin and trail onto the plane)
local Catalog=require(Root.Shared.Catalog)
local Schema=require(Root.Shared.ProfileSchema)
local Looks=require(Root.Shared.LooksRules)
local Emotes=require(Root.Shared.EmoteRules)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
	local result,test=Suite.new()
	local function fixture()
		local catalog=Catalog.new(require(Root.Generated.Catalog))
		local profile=Schema.defaults(catalog);profile.xpMilli=60000000;profile.ownership.staple=true;profile.ownership.rubber=true
		local profiles={calls={}}
		function profiles:view() return profile end
		function profiles:enqueue(_,input,_,callback)
			if self.busy then return false end
			table.insert(self.calls,input)
			if self.defer then self.pending=callback else callback(self.ok~=false) end
			return true
		end
		local player={attributes={}}
		function player:SetAttribute(key,value) self.attributes[key]=value end
		return Hangar.new({catalog=catalog,pilots={},wear=Flight.wear},profiles),player,profiles,catalog,profile
	end
	test("retired look purchase buttons explain how to obtain an item and never charge",function()
		for _,case in {{"hazard_stripes",false,"Find that look in treasure chests."},{"water_spray",false,"Find that look in treasure chests."},
			{"confetti",true,"You already own it."},{"dragon_embers",false,"That trail comes with its skin."},{"missing",false,"That can't be bought."}} do
			local service,player,profiles,_,profile=fixture()
			if case[2] then profile.looks.owned[case[1]]=true end
			local before=Schema.canonical(profile)
			service:handle(player,"buyLook",case[1])
			assert(#profiles.calls==0 and player.attributes.MenuMessage==case[3])
			assert(Schema.canonical(profile)==before)
		end
	end)
	test("an upgrade is sent only for a real choice; a bought token goes on the choice it was bought for",function()
		local service,player,profiles,_,profile=fixture();profile.xpMilli=0;profile.tokensBought=1
		for _,bad in {{part="nose_1"},{part="nose_1",way=3},{part="nose_0",way=2},{part="pellet",way=1},{way=1},"nose_1"} do service:handle(player,"upgradePart",bad);service:handle(player,"buyUpgrade",bad) end
		assert(#profiles.calls==0)
		profiles.defer=true;service:handle(player,"upgradePart",{part="nose_1",way=2,how="paper"})
		local op=profiles.calls[1];assert(op.kind=="upgradePart" and op.part=="nose_1" and op.way==2 and op.how=="paper")
		local reply=profiles.pending;reply(true,{count=2});assert(player.attributes.MenuMessage=="Needle Nose: 2 of 3 to Creased.",player.attributes.MenuMessage)
		reply(true,{count=3});assert(player.attributes.MenuMessage=="Needle Nose is Creased now.",player.attributes.MenuMessage)
		profile.upgrades={nose_1={0,3,0,1}} -- (the one token is used)
		local asked={};service.commerce={prompt=function(_,_,key)table.insert(asked,key);return true end}
		service:handle(player,"buyUpgrade",{part="nose_1",way=1});assert(asked[1]=="upgrade_token" and #profiles.calls==1)
		profile.tokensBought=2;service:useWanted(player)
		assert(#profiles.calls==2 and profiles.calls[2].part=="nose_1" and profiles.calls[2].way==1 and profiles.calls[2].how=="token")
		service:useWanted(player);assert(#profiles.calls==2 and player.attributes.MenuMessage=="Your upgrade token is here.")
		profile.tokensBought=5;service:handle(player,"buyUpgrade",{part="nose_1",way=1});assert(#asked==1 and #profiles.calls==3,"nobody pays while a token waits")
	end)
	test("Unfold: Paper or Robux in the Hangar, refused while your plane is in a match",function()
		local service,player,profiles=fixture()
		service.flight.pilots[player]={model={}}
		service:handle(player,"unfold");assert(#profiles.calls==0 and player.attributes.MenuMessage=="Unfold in the Hangar, between matches.")
		service.flight.pilots[player]=nil
		service:handle(player,"unfold");assert(profiles.calls[1].kind=="unfold" and profiles.calls[1].paid==nil)
		local asked;service.commerce={prompt=function(_,_,key)asked=key;return true end}
		service:handle(player,"unfold","robux");assert(asked=="unfold" and #profiles.calls==1)
	end)
	test("chest buttons send only the chosen chest and source with the displayed opening number",function()
		local service,player,profiles=fixture()
		for _,source in {"earned","paper","paidStock"} do
			service:handle(player,"openChest",{chest="trail_sticker",source=source,opened=4})
			local op=profiles.calls[#profiles.calls]
			assert(op.source==source and op.opened==4 and op.chest=="trail_sticker" and op.kind=="openChest")
		end
		for _,bad in {{chest="trail_sticker",opened=4},{chest="trail_sticker",opened=4,source="free"},
			{chest="trail_sticker",opened=4,source="earned",lookID="water_spray"}} do
			service:handle(player,"openChest",bad)
		end
		assert(#profiles.calls==3)
	end)
	test("emote buy and wear buttons never queue a purchase and refuse invalid picks",function()
		local service,player,profiles,_,profile=fixture()
		local before=Schema.canonical(profile)
		for _,case in {
			{"buyEmote","CameraFlick","Emotes are bought with Robux."},{"buyEmote","ToyPilot","You already own it."},
			{"buyEmote","missing","That can't be bought."},{"wearEmote","Nap","You don't own that yet."},
			{"wearEmote","missing","You don't own that yet."},
		} do
			service:handle(player,case[1],case[2])
			assert(#profiles.calls==0 and player.attributes.MenuMessage==case[3])
		end
		assert(Schema.canonical(profile)==before)
	end)
	test("emote buttons queue only the emote id and reply after the save",function()
		local service,player,profiles,_,profile=fixture()
		local emote=Emotes.get("CameraFlick")
		profiles.defer=true
		local answers=0
		service.onAnswer=function() answers+=1 end
		service:handle(player,"buyEmote",emote.id)
		assert(#profiles.calls==0 and answers==1 and player.attributes.MenuMessage=="Emotes are bought with Robux." and not profile.emotes.owned[emote.id])
		profile.emotes.owned[emote.id]=true
		service:handle(player,"wearEmote",emote.id)
		assert(#profiles.calls==1 and Schema.canonical(profiles.calls[1])==Schema.canonical({kind="emoteWear",emoteID=emote.id}))
		assert(answers==1 and profile.emotes.leader=="ToyPilot")
		profiles.pending(true)
		assert(answers==2)
	end)
	test("wearing owned looks waits for the save before changing the current pilot and model",function()
		local service,player,profiles,_,profile=fixture();profile.looks.owned={shark_jet=true,water_spray=true}
		local model=Instance.new("Folder");model:SetAttribute("Skin","hazard_stripes");model:SetAttribute("Trail","confetti")
		local p={model=model,skin="hazard_stripes",trail="confetti"};service.flight.pilots[player]=p
		profiles.defer=true;player.attributes.MenuMessage="Keep this message.";player.attributes.DevSkin="dragon"
		local before=Schema.canonical(profile);local value={skin="shark_jet",trail="water_spray",planes={"loadout1"}}
		service:handle(player,"wearLook",value)
		assert(#profiles.calls==1 and Schema.canonical(profiles.calls[1])==Schema.canonical({kind="lookWear",skinID="shark_jet",trailID="water_spray",planes={"loadout1"}}))
		assert(p.skin=="hazard_stripes" and p.trail=="confetti" and model:GetAttribute("Skin")=="hazard_stripes" and model:GetAttribute("Trail")=="confetti")
		assert(player.attributes.DevSkin=="dragon")
		value.skin="dragon";value.trail="dragon_embers";profiles.pending(true)
		if game:GetService("RunService"):IsStudio() then assert(player.attributes.DevSkin==nil) end
		local ok=p.skin=="shark_jet" and p.trail=="water_spray" and model:GetAttribute("Skin")==p.skin and model:GetAttribute("Trail")==p.trail
		model:Destroy()
		assert(ok and player.attributes.MenuMessage=="Keep this message.")
		assert(Schema.canonical(profile)==before,"wear preview changed saved progress")
	end)
	test("taking looks off clears the current model attributes and pilot choices without a success message",function()
		local service,player,profiles,_,profile=fixture();profile.looks={owned={shark_jet=true,water_spray=true},worn={loadout1={skin="shark_jet",trail="water_spray"}}}
		local model=Instance.new("Folder");model:SetAttribute("Skin","shark_jet");model:SetAttribute("Trail","water_spray")
		local p={model=model,skin="shark_jet",trail="water_spray"};service.flight.pilots[player]=p
		service:handle(player,"wearLook",{skin="",trail="",planes={"loadout1"}})
		local ok=#profiles.calls==1 and p.skin==nil and p.trail==nil and model:GetAttribute("Skin")==nil and model:GetAttribute("Trail")==nil
		model:Destroy();assert(ok and player.attributes.MenuMessage==nil)
	end)
	test("wearing a single trail keeps the plane's own skin",function()
		local service,player,profiles,_,profile=fixture()
		profile.looks.owned={shark_jet=true,water_spray=true}
		profiles.defer=true
		local p={skin="shark_jet"};service.flight.pilots[player]=p
		service:handle(player,"wearLook",{kind="trail",id="water_spray",planes={"loadout1"}})
		assert(Schema.canonical(profiles.calls[1])==Schema.canonical({kind="lookWear",slot="trail",lookID="water_spray",planes={"loadout1"}}))
		profiles.pending(true,{type="LooksWorn",skinID="shark_jet",trailID="water_spray"})
		assert(p.skin=="shark_jet" and p.trail=="water_spray")
	end)
	test("an unowned skin or trail refuses the entire wear request",function()
		for _,value in ipairs({{skin="dragon",trail="water_spray",planes={"loadout1"}},{skin="shark_jet",trail="confetti",planes={"loadout1"}},{skin="water_spray",trail="",planes={"loadout1"}}}) do
			local service,player,profiles,_,profile=fixture();profile.looks.owned={shark_jet=true,water_spray=true}
			local before=Schema.canonical(profile)
			service:handle(player,"wearLook",value)
			assert(#profiles.calls==0 and player.attributes.MenuMessage=="You don't own that yet.")
			assert(Schema.canonical(profile)==before)
		end
	end)
	test("failed wear saves keep the old pilot and model looks",function()
		local service,player,profiles,_,profile=fixture();profile.looks.owned={shark_jet=true,water_spray=true}
		local model=Instance.new("Folder");model:SetAttribute("Skin","hazard_stripes");model:SetAttribute("Trail","confetti")
		local p={model=model,skin="hazard_stripes",trail="confetti"};service.flight.pilots[player]=p;profiles.ok=false
		service:handle(player,"wearLook",{skin="shark_jet",trail="water_spray",planes={"loadout1"}})
		local ok=#profiles.calls==1 and p.skin=="hazard_stripes" and p.trail=="confetti" and model:GetAttribute("Skin")==p.skin and model:GetAttribute("Trail")==p.trail
		model:Destroy();assert(ok)
	end)
	test("look wear saves work from the menus and keep choices on a pilot awaiting its next model",function()
		local service,player,profiles,_,profile=fixture();profile.looks.owned={shark_jet=true,water_spray=true}
		service:handle(player,"wearLook",{skin="shark_jet",trail="water_spray",planes={"loadout1"}})
		assert(#profiles.calls==1 and player.attributes.MenuMessage==nil)
		local p={};service.flight.pilots[player]=p
		service:handle(player,"wearLook",{skin="shark_jet",trail="water_spray",planes={"loadout1"}})
		assert(#profiles.calls==2 and p.skin=="shark_jet" and p.trail=="water_spray")
	end)
	test("wearLook needs planes, and the flown plane changes only when it is one of them",function()
		local service,player,profiles,_,profile=fixture();profile.looks.owned={shark_jet=true,water_spray=true}
		service:handle(player,"wearLook",{skin="shark_jet",trail="water_spray"})
		assert(#profiles.calls==0)
		local p={lookKey="loadout1"};service.flight.pilots[player]=p
		service:handle(player,"wearLook",{skin="shark_jet",trail="water_spray",planes={"loadout2"}})
		assert(#profiles.calls==1 and p.skin==nil and p.trail==nil)
		service:handle(player,"wearLook",{skin="shark_jet",trail="water_spray",planes={"loadout2","loadout1"}})
		assert(#profiles.calls==2 and p.skin=="shark_jet" and p.trail=="water_spray")
	end)
	test("look actions reject malformed request values and any extra wear fields",function()
		local service,player,profiles=fixture()
		for _,value in ipairs({false,1,{},string.rep("x",161)}) do service:handle(player,"buyLook",value) end
		for _,value in ipairs({false,"skin",{},{skin=""},{trail=""},{skin=1,trail=""},{skin="",trail=false},
			{skin=string.rep("x",161),trail=""},{skin="",trail=string.rep("x",161)},
			{skin="",trail="",extra=true},{skin="",trail="",[1]="extra"}}) do service:handle(player,"wearLook",value) end
		assert(#profiles.calls==0 and player.attributes.MenuMessage==nil)
	end)
	test("saving a third type returns the hangar's button rule and never queues a save",function()
		local service,player,profiles,catalog=fixture();local loadout=catalog:starterLoadout()
		loadout.weapon_mounts={"pellet","staple","rubber",false}
		service:handle(player,"savePreset",{slot=1,name="Too many types",loadout=loadout})
		assert(player.attributes.MenuMessage=="Two weapon types per plane: one for left click, one for right click." and #profiles.calls==0)
	end)
	test("a gun bolted on at the workbench is saved and put on the plane at the desk at once; not at the desk it is an ordinary save",function()
		local service,player,profiles,catalog=fixture();local loadout=catalog:starterLoadout()
		local state,fitted="DESK",0
		local pilot={model={GetAttribute=function() return state end}}
		service.flight.pilots[player]=pilot
		function service.flight:refold(p,build,pit) assert(p==pilot and pit==true and Schema.canonical(build)==Schema.canonical(loadout));fitted+=1 end
		function service.flight:swapAtDesk() return false end
		player.attributes.SelectedClass="fighter"
		service:handle(player,"savePreset",{slot=1,loadout=loadout,bolt=true})
		assert(#profiles.calls==1 and fitted==1 and player.attributes.SelectedPreset==1 and player.attributes.SelectedClass==nil and player.attributes.MenuMessage==nil)
		pilot.serviceBusy=true
		service:handle(player,"savePreset",{slot=1,loadout=loadout,bolt=true})
		pilot.serviceBusy=nil;state="FLYING"
		service:handle(player,"savePreset",{slot=1,loadout=loadout,bolt=true})
		assert(fitted==1 and player.attributes.MenuMessage=="Saved. Land at your desk to fly it.")
	end)
	test("saving repeated mounts of two types still queues the normal preset operation",function()
		local service,player,profiles,catalog=fixture();local loadout=catalog:starterLoadout()
		loadout.weapon_mounts={"staple","pellet","staple",false}
		service:handle(player,"savePreset",{slot=1,name="Two types",loadout=loadout})
		assert(#profiles.calls==1 and profiles.calls[1].kind=="preset")
		assert(Schema.canonical(profiles.calls[1].loadout)==Schema.canonical(loadout))
	end)
	test("a Range build may use parts you don't own and queues the Range's own save",function()
		local service,player,profiles,catalog=fixture();local loadout=catalog:starterLoadout()
		loadout.nose="nose_5";loadout.utility="boost_twin"
		service:handle(player,"saveRangePreset",{slot=2,loadout=loadout})
		assert(#profiles.calls==1 and profiles.calls[1].kind=="rangePreset" and profiles.calls[1].slot==2 and profiles.calls[1].name=="Range 2")
		service:handle(player,"savePreset",{slot=2,loadout=loadout})
		assert(#profiles.calls==1,"match builds still need owned parts")
	end)
	test("a name over 20 letters is refused without a save",function()
		local service,player,profiles=fixture()
		service:handle(player,"renamePreset",{range=true,slot=1,name=string.rep("a",21)})
		assert(#profiles.calls==0 and player.attributes.MenuMessage=="Names are 1 to 20 letters.")
	end)
	test("creator codes: right and wrong ones, three weeks from the first real use, tries, one per player",function()
		local Codes=require(game.ServerScriptService.FlyFightPaper.Codes)
		local saved,store=Codes.store,{data={},UpdateAsync=nil}
		function store:GetAsync(key) if self.down then error("down") end;return self.data[key] end
		function store:UpdateAsync(key,change) if self.down then error("down") end;self.data[key]=change(self.data[key]);return self.data[key] end
		assert(select(2,Codes.check({},"planeone",nil,true,1))=="Codes are busy. Try again soon.","no list yet is not a wrong code")
		Codes.store=store;Codes.take({["Plane-One"]=true,OLD=false,[3]=true,ODD="yes"})
		local day=86400
		assert(Codes.check({}," plane one ",nil,false,1000)=="PLANEONE" and store.data.PLANEONE==nil,"a tester's try starts nothing")
		assert(Codes.check({},"PLANEONE",nil,true,5000)=="PLANEONE" and store.data.PLANEONE==5000)
		assert(Codes.check({},"planeone",nil,true,5000+21*day-1)=="PLANEONE" and store.data.PLANEONE==5000)
		local function refused(text,now,used) local code,why=Codes.check({},text,used,true,now);assert(code==nil);return why end
		assert(refused("planeone",5000+21*day)=="This code has ended." and refused("old",1)=="This code isn't on right now.")
		for _,bad in {"nope","","odd",string.rep("a",61),false} do assert(refused(bad,1)=="No such code. Check the spelling.") end
		assert(refused("planeone",6000,"OTHER")=="You've already gotten your creator code gift.")
		store.down=true;assert(refused("planeone",6000)=="Codes are busy. Try again soon.");store.down=nil
		local eager={}
		for i=1,5 do Codes.check(eager,"nope",nil,true,100+i) end
		assert(select(2,Codes.check(eager,"planeone",nil,true,110))=="Too many tries. Wait a minute." and Codes.check(eager,"planeone",nil,true,161)=="PLANEONE")
		-- Through the shop's button: the right code asks the save for the gift, a second one never does.
		local service,player,profiles,_,profile=fixture();service.unix=function() return 6000 end
		function player:GetAttribute(key) return self.attributes[key] end
		player.UserId=1
		service:handle(player,"useCode",{});service:handle(player,"useCode","nope")
		assert(#profiles.calls==0 and player.attributes.CodeReply:find("No such code",1,true))
		profiles.defer=true;service:handle(player,"useCode","plane one")
		assert(#profiles.calls==1 and profiles.calls[1].kind=="codeGift" and profiles.calls[1].code=="PLANEONE")
		service.onAnswer=function() player.fresh=true end;profiles.pending(true,{given=true});assert(player.fresh and player.attributes.CodeReply:find("Code used!",1,true))
		profile.extensions={code="PLANEONE"};service:handle(player,"useCode","planeone")
		assert(#profiles.calls==1 and player.attributes.CodeReply:find("already gotten",1,true))
		Codes.store=saved;Codes.take(nil)
	end)
	return result
end
return Spec
