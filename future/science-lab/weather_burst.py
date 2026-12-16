"""Connect weather shattering only in the isolated ThreeMaps composition."""
from pathlib import Path

HERE=Path(__file__).resolve().parent

def install(trial, module, client, add, replace):
    add(trial,'HazardBurst',(HERE/'HazardBurst.luau').read_text('utf8'))
    combat=module('CombatService')
    replace(combat,'local Pond=require(Root.Trial.GiantSwat)',
            'local Pond=require(Root.Trial.GiantSwat)\nlocal Burst=require(Root.Trial.HazardBurst)')
    replace(combat,' self.trackClock=0\n self.input',' self.weather=Burst.new(self)\n self.trackClock=0\n self.input')
    # The existing plane and wall tests run first. Only scenery signs closer than
    # the candidate may consume this shot, and the nearest collision wins.
    react='''   Pond.react(self.flight,shot.position,delta,shot.radius,now,result,target and t or nil)
   LabPet.react(shot.position,delta,shot.radius,now,result,target and t or nil)'''
    replace(combat,react,'''   local limit=math.min(target and t or math.huge,result and result.Distance/delta.Magnitude or math.huge)
   local breakAt=Burst.find(self,shot,delta,now,limit)
   shot.travelAt=now
   if not breakAt then
'''+react+'''
   end''')
    replace(combat,'if t3 and (not result or t3*delta.Magnitude<=result.Distance)',
            'if t3 and (not breakAt or t3<=breakAt.u) and (not result or t3*delta.Magnitude<=result.Distance)')
    replace(combat,'if taken then -- a paper sign took the shot','''if taken then -- a paper sign took the shot
   elseif breakAt and Burst.split(self,shot,breakAt) then
    self:finish(shot,shot.position+delta*breakAt.u)''')
    replace(combat,' if self.clock>=.1 then self.clock%=.1 end',' Burst.step(self,now)\n if self.clock>=.1 then self.clock%=.1 end')
    replace(combat,'position,weaponId,far,soak)','position,weaponId,far,soak,fragment)')
    replace(combat,'self.flight:damage(target,actual,"weapon",nil,{kind="weapon",weapon=weaponId})',
            '''self.flight:damage(target,actual,"weapon",nil,{kind=fragment or "weapon",weapon=weaponId,
    shatterOwner=fragment and attacker.id})''')
    # For a lethal fragment only, the pilot who broke the hazard gets the fold.
    # Keep the normal assist threshold and all original damage history.
    mark=' if cause=="vacancy" or cause=="round_end" then killer=nil;assists={} end'
    replace(combat,mark,''' local owner=p.how and p.how.shatterOwner
 if owner and cause=="weapon" and owner~=p.id and killer~=owner then
  killer,finisher,assists=owner,nil,{}
  for id,n in damage do
   if id~=owner and n>=p.stats.health*Config.assist_min_fraction_original_health then table.insert(assists,id) end
  end
  table.sort(assists)
 end
'''+mark)
    lines=module('Lines')
    replace(lines,'function Lines.plan(how, killer)','''Lines.ways.snowPiece={"{v} caught a snowball fragment"}
Lines.ways.rockPiece={"{v} flew into a meteor fragment"}
function Lines.plan(how, killer)''')
    hook='require(Root.Shared.LabFog).watch(function() return plane end)'
    replace(client,hook,hook+'\nrequire(Root.Trial.HazardBurst).watch()')

    gate='  elseif action=="devTravel"'
    replace(module('RoundRuntime'),gate,'''  elseif action=="devEruption" and game.PlaceId==0 and Run:IsStudio() and player:GetAttribute("Dev")==true then
   local arena=workspace.Arena
   if self.joined[player] and self.engine.phase=="ACTIVE" and not self.flight.tutorialRoom
     and workspace:GetAttribute("ActiveRoom")=="Lab" and arena:GetAttribute("LabStart")
     and not arena:GetAttribute("EruptionAt") and not Root:GetAttribute("RoomTrip") then
    arena:SetAttribute("TestEruptionAt",workspace:GetServerTimeNow())
   end
'''+gate)
