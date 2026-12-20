-- Studio Edit only. Run once before Play and again immediately after Stop.
-- Never save the temporary roster. Every life still uses normal loadout,
-- collision fitting and weapons. No inventory data is changed.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
assert(not game:GetService("RunService"):IsRunning())
local prior=_G.mythicalCheck
if prior then
    assert(prior[1].Source:gsub("\r","")==prior[3]:gsub("\r",""),"FlightService changed during test")
    prior[1].Source=prior[2]
    _G.mythicalCheck=nil
    return "restored"
end
local scriptObj=game.ServerScriptService.FlyFightPaper.FlightService
local original=scriptObj.Source
local s,n=original:gsub("function Service:build%(p%)",function()
    return [=[function Service:build(p)
 if Run:IsStudio() and game.PlaceId==0 and not p.practice then
  local set={"dragon","origami_crane","pixel_invader","ufo","crystal_jet","phantom"}
  local item=Looks.item(set[1+(p.seat-1)%6])
  p.skin,p.trail=item.id,item.trail
 end]=]
end)
assert(n==1)
s,n=s:gsub("function Service:looksFor%(p%)","function Service:looksFor(p)\n if Run:IsStudio() and game.PlaceId==0 then return false end")
assert(n==1)
_G.mythicalCheck={scriptObj,original,s}
scriptObj.Source=s
return "ready"
