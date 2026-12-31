local Root=game.ReplicatedStorage.FlyFightPaper
local Catalog=require(Root.Shared.Catalog)
local Rules=require(Root.Shared.ServiceRules)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
local Spec={}
function Spec.run()
 local result,test=Suite.new()
 test("six classes: three from level 1, the rest by level 18",function()
  local open=0
  assert(#catalog:classes()==6)
  for _,class in catalog:classes() do
   if class.min_level==1 then open+=1 end
   assert(class.min_level<=18,class.id)
  end
  assert(open==3)
 end)
 test("every class plane is legal, without owning its parts",function()
  for _,class in catalog:classes() do
   local plane=catalog:classLoadout(class.id,50)
   assert(catalog:validateLoadout(plane,nil,1000000000),class.id)
   assert(catalog:deriveStats(plane),class.id)
  end
 end)
 test("each preset says how to fly it, and its agreed guns fill it",function()
  local function guns(id) local out={} for _,gun in catalog:classLoadout(id,50).weapon_mounts do table.insert(out,gun or nil) end table.sort(out) return table.concat(out,",") end
  assert(guns("striker")=="pellet,popper" and guns("scout")=="rubber,rubber,rubber" and guns("marksman")=="paperclip,paperclip,pellet")
  for _,class in catalog:classes() do assert(#class.description>60 and #class.description<=125,class.id) end
 end)
 test("no class carries an eraser or a pencil",function()
  for _,class in catalog:classes() do
   for _,weapon in catalog:classLoadout(class.id,50).weapon_mounts do assert(weapon~="eraser" and weapon~="pencil",class.id) end
  end
 end)
 test("a class stays shut below its level",function()
  assert(catalog:classLoadout("bomber",17)==nil and catalog:classLoadout("bomber",18)~=nil)
  assert(catalog:classLoadout("nope",50)==nil and catalog:classById("nope")==nil)
 end)
 test("the Crayon opened later (2026-12-30), and whoever owned it keeps it",function()
  local plane=catalog:starterLoadout();plane.body="body_heavy";plane.weapon_mounts={"crayon",false,false}
  assert(not catalog:validateLoadout(plane,{},17) and catalog:validateLoadout(plane,{crayon=true},5))
 end)
 test("a class's plane is a copy, so changing one can't change the class",function()
  local plane=catalog:classLoadout("striker",50)
  plane.weapon_mounts[1]="pencil"
  assert(catalog:classLoadout("striker",50).weapon_mounts[1]=="popper")
 end)
 test("a refold accepts only an open class's exact plane",function()
  local plane=catalog:classLoadout("carrier",50)
  assert(catalog:isClassLoadout(plane,10) and not catalog:isClassLoadout(plane,9))
  plane.weapon_mounts[3]=false
  assert(not catalog:isClassLoadout(plane,50))
 end)
 test("a plane swaps free only at its desk, before it has flown this life",function()
  assert(Rules.freeSwap("DESK",false,false,nil))
  assert(not Rules.freeSwap("DESK",true,false,nil)) -- landed without dying
  assert(not Rules.freeSwap("FLYING",true,false,nil) and not Rules.freeSwap("DESK",false,true,nil))
  assert(not Rules.freeSwap("DESK",false,false,true)) -- lessons keep their plane
 end)
 test("a pit stop to another loadout with the same parts still swaps: it is another plane, with its own skin",function()
  assert(Rules.onDesk(true,"loadout1","loadout1") and Rules.onDesk(true,nil,"loadout1"))
  assert(not Rules.onDesk(true,"loadout2","loadout1") and not Rules.onDesk(false,"loadout1","loadout1"))
 end)
 test("a saved build's parts don't pass as a class",function()
  local plane=catalog:classLoadout("striker",50)
  plane.utility=nil
  assert(not catalog:isClassLoadout(plane,50))
 end)
 return result
end
return Spec
