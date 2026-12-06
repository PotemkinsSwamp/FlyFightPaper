local Root=game.ReplicatedStorage.FlyFightPaper
local Rules=require(Root.Shared.CommerceRules)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
 local result,test=Suite.new()
 test("screens show Roblox's price for this player, the approved one until then or while off sale",function()
  local clone=Root.Shared.RobuxPrices:Clone();clone.Parent=Root.Shared -- a fresh copy: nothing loaded yet
  local Prices=require(clone);clone:Destroy()
  local catalog=assert(Rules.catalog(require(Root.Generated.Commerce)))
  local pack,pass,eraser=catalog.byKey.paper_pack_1500,catalog.byKey.permanent_2x_xp,catalog.byKey.part_eraser
  local part={id="eraser",paper_price=11500,min_level=22}
  assert(Prices.robux("paper_pack_1500",99)==99 and Prices.robux("no_such_key",7)==7)
  local total,base,skip=Prices.part(part,15);assert(total==Rules.partRobux(11500,22,15) and base+skip==total)
  -- Roblox's two pages (a Plus player's prices), one off-sale product with no price, and the pass.
  local pageList={{{ProductId=pack.productID,PriceInRobux=89},{ProductId=eraser.productID,PriceInRobux=539}},
   {{ProductId=eraser.skipIDs[7],PriceInRobux=899},{ProductId=eraser.skipIDs[10],PriceInRobux=nil}}}
  local pages={index=1,IsFinished=false}
  function pages:GetCurrentPage()return pageList[self.index]end
  function pages:AdvanceToNextPageAsync()self.index+=1;self.IsFinished=self.index==#pageList end
  local marketplace={}
  function marketplace:GetDeveloperProductsAsync()return pages end
  function marketplace:GetProductInfoAsync(id,kind)
   assert(kind==Enum.InfoType.GamePass)
   return id==pass.productID and {PriceInRobux=1349} or {}
  end
  Prices.load(marketplace)
  assert(Prices.robux("paper_pack_1500",99)==89 and Prices.robux("permanent_2x_xp",1499)==1349)
  total,base,skip=Prices.part(part,15) -- 7 levels early: the "+ skip 7 levels" product
  assert(total==899 and base==539 and skip==360)
  total=Prices.part(part,22);assert(total==539)
  total=Prices.part(part,1);assert(total==Rules.partRobux(11500,22,1)) -- off sale: Roblox gave no price
 end)
 return result
end
return Spec
