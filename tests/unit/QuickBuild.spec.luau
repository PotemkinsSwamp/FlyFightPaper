-- Quick build (shared/QuickBuild): each button gives the plane it names, legal, guns kept, and never one that folds at once.
local Root=game.ReplicatedStorage.FlyFightPaper
local Builder=require(Root.Shared.BuilderModel)
local Catalog=require(Root.Shared.Catalog)
local QuickBuild=require(Root.Shared.QuickBuild)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local catalog=Catalog.new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
local STAT={Speed=function(s) return s.speed end,Health=function(s) return s.health end,Handling=function(s) return s.pitch+s.yaw end}
local function owned()
 local all={}
 for _,parts in catalog.structuresBySlot do for _,part in parts do all[part.id]=true end end
 for _,gun in catalog.weapons do all[gun.id]=true end
 return all
end
function Spec.run()
 local result,test=Suite.new()
 local starter=catalog:starterLoadout()
 test("each button's plane is legal, keeps the starter's guns, leads the others in its own number and stands a few hits",function()
  local builder=Builder.new(catalog,starter,owned(),1)
  local got={}
  for _,kind in QuickBuild.KINDS do
   local plane=QuickBuild.best(builder,kind)
   assert(builder:validate(plane),kind.." is not legal")
   got[kind]=catalog:deriveStats(plane)
   assert(got[kind].health>=85 and got[kind].speed>=80,kind..": "..got[kind].health.." health, "..got[kind].speed.." speed")
   local before,after=0,0
   for _,gun in starter.weapon_mounts do if gun then before+=1 end end
   for _,gun in plane.weapon_mounts do if gun then after+=1 end end
   assert(after==before,kind.." lost a gun")
  end
  for kind,stat in STAT do
   for other,stats in got do assert(stat(got[kind])>=stat(stats),other.." beats "..kind.." in "..kind) end
  end
  assert(Builder.equal(builder.candidate,starter),"the plane on the table was changed")
 end)
 test("it counts the condition your parts are in",function()
  local builder=Builder.new(catalog,starter,owned(),1)
  local plain=QuickBuild.best(builder,"Health")
  builder.upgrades={body_standard={3,0},nose_0={3,0},wings_0={3,0},tail_0={3,0}}
  local best=QuickBuild.best(builder,"All-round")
  assert(best.body~=nil and catalog:deriveStats(best,builder.upgrades).health>=catalog:deriveStats(starter).health,"worse than the starter")
  assert(plain.body~="body_standard")
 end)
 return result
end
return Spec
