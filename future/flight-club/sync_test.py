"""Read-only import from the 327 runtime sources verified in FFP Test 353.

Build paths go through the isolated FlightClub assembler. All shared code
uses the same previous public base. Refuse any unreviewed overlapping hunk.
"""
from pathlib import Path
import re
import subprocess
import tempfile
from release_2520 import PIN
from mirror import clean, key
from parity import short
from sync_beta import archive

REV='46121600dc6d34f8c9d8eb40f3ec83d45847fadf'
MARKERS=re.compile(r'^<<<<<<< TRIAL\n(.*?)^\|{7} WAS\n(.*?)^=======\n(.*?)^>>>>>>> TEST(?:\n|$)',re.S|re.M)
CONFLICTS={
    'client/ChaseCamera':1,'client/EmoteShop':1,'client/FlightController':1,
    'client/FlightHUD':3,'client/FoldCam':2,'client/LevelBar':1,'client/MatchTips':1,
    'client/MenuController':1,'client/ProfileCard':1,'client/RoundEnd':1,
    'client/WinnersCutscene':2,'server/BotService':1,'server/CombatService':2,
    'server/FlightService':2,'server/ProfileRuntime':1,'server/ProfileService':1,
    'server/RoundRuntime':4,'shared/Ranks':2,
}


def one(s,old,new):
    if s.count(old)!=1: raise ValueError((old,s.count(old)))
    return s.replace(old,new)


def resolve(name,i,a,b,c):
    # a = Update 1, b = previous release, c = FFP Test.
    if name=='client/ChaseCamera':
        return a+c.split('\n',1)[1]
    if name=='client/EmoteShop':
        return a[:a.index('local function refresh()')]+c.lstrip()
    if name=='client/FlightController':
        return c.replace('script.Parent.PilotCard','script.Parent.RivalCard')
    if name=='client/FlightHUD':
        if i==0:return c.splitlines(True)[0]+a
        return c.splitlines(True)[0]+a.split('\n',1)[1]
    if name=='client/FoldCam':
        if i==0:return a
        return a.replace('if folder and mine then','if folder and mine and not require(script.Parent.DuelSight).partner() then').replace('event.killerLevel','event.killerRank')
    if name=='client/LevelBar':
        return c+'        require(script.Parent.BadgeShelf).fit(badge,place,prestige)\n'
    if name=='client/MatchTips':
        return c+a.split('\n',1)[1]
    if name=='client/MenuController':
        return a+'  duel=function()DuelMenu.open()end,\n'
    if name=='client/ProfileCard':
        return c.replace('Ranks.name(place)','require(script.Parent.BadgeShelf).fit(badge,place,prestige)')
    if name=='client/RoundEnd':
        return a.splitlines(True)[0]+c
    if name=='client/WinnersCutscene':
        return a.replace('row.displayName,row.level,row.prestige','row.displayName,row.rank,row.prestige') if i==0 else a+c
    if name=='server/BotService':
        return c+' if town.floor_studs>175 and not p.flyHigh then floor=town.floor_studs end\n'
    if name=='server/CombatService':
        if i==0:return one(c,'kind="death",','kind="death",foldEffect=effect,')
        return a.replace('elseif breakAt and','elseif breakAt and (not blimpAt or breakAt.u<=blimpAt) and')+c
    if name=='server/FlightService':
        if i==0:return c+a.split('\n',1)[1]
        return one(a,'*Frost.step','*(p.dayFactor or 1)*Frost.step')
    if name=='server/ProfileRuntime':return c+a
    if name=='server/ProfileService':
        return one(a,'unfold=true,','unfold=true,modePick=true,modePickUsed=true,')
    if name=='server/RoundRuntime':
        if i==0:return one(a,'self.flight:newRound(p);p.team=nil','self.flight:newRound(p);if not p.duel then p.team=nil end')
        if i==1:return a[:a.index(' for _,shot')]+c
        if i==2:
            return ''' if phase=="HANGAR" then
  self.day:stop()
  self.flight.finishingRound=nil
  self.flight:allHome()
  self.ballot:open()
 end
 if phase=="COUNTDOWN" then Desk.phase(self,phase) end
'''
        return c[:c.index('   self:reward(')]+a.replace('trialPlace=row.place,','trialPlace=row.place,form=form,rankChange=rankChange,rankFirst=rankFirst,')
    if name=='shared/Ranks':
        if i==0:return a[:a.index('\tif typeof')].replace('player:GetAttribute("TrialTier")\n','player:GetAttribute("TrialTier"),player:GetAttribute("Rank") or 1\n')+c
        return a.replace('level','rank').replace('Ranks.of(rank)','index(rank)')
    raise ValueError((name,i))


def merge(tmp,name,trial,base,latest):
    if trial in (base,latest):return latest
    if latest==base:return trial
    paths=[tmp/f for f in ('trial','base','latest')]
    for path,text in zip(paths,(trial,base,latest)):
        path.write_bytes((text+'\n').encode())
    p=subprocess.run(['git','merge-file','-p','--diff3','-L','TRIAL','-L','WAS','-L','TEST',*paths],capture_output=True)
    if p.returncode!=CONFLICTS.get(name,0):raise ValueError((name,p.returncode,p.stderr))
    parsed=p.stdout.decode().replace('\r','')
    chunks=iter(range(p.returncode))
    merged=MARKERS.sub(lambda m:resolve(name,next(chunks),*m.groups()),parsed)
    assert '<<<<<<<' not in merged and '>>>>>>>' not in merged,name
    return clean(merged)


def sources(original):
    base={short(key(p)):text for p,text in archive(PIN).items()}
    current=archive(REV)
    assert len(current)==434
    names={short(key(p)):key(p) for p in current}
    result={short(p):obj.text for p,obj in original.items()}
    with tempfile.TemporaryDirectory() as tmp:
        for file,text in current.items():
            name=short(key(file))
            if name not in result:
                assert not file.endswith(('.client.luau','.server.luau')),file
                result[name]=text
            else:
                result[name]=merge(Path(tmp),name,result[name],base[name],text)
            if name.startswith('tests/'):assert result[name]==text
    integrate(result)
    assert '["mode"] = "mock"' in result['generated/Commerce']
    assert '["live_sales_authorized"] = false' in result['generated/Commerce']
    return result,names


def integrate(s):
    # Room deals and the mode vote must not store different objects in rounds.ballot.
    for name in ('trial/MapRotation','trial/DeskRounds'):
        s[name]=s[name].replace('self.ballot','self.roomChoices').replace('rounds.ballot','rounds.roomChoices')
    k='trial/MapRotation'
    s[k]=s[k].replace('if not choices and not root:GetAttribute("DevMode") then','if not mode and not choices and not root:GetAttribute("DevMode") then')
    s[k]=one(s[k],'elseif choices then ballot.resolve(choices,mode)','elseif not table.find(ballot.modes,mode) then "Town" elseif choices then ballot.resolve(choices,mode)')
    k='trial/DeskRounds'
    s[k]=s[k].replace('rounds.voteRoom=rounds.roomChoices[mode]','rounds.voteRoom=rounds.roomChoices[mode] or "Town"')
    k='server/RoundRuntime'
    # The test constructor reads hangar.commerce. The reference only creates
    # that service a few lines later, before connecting the player actions.
    create=' self.ballot=require(script.Parent.Ballot).new(self,self.hangar)'
    s[k]=one(s[k],create+'\n','')
    s[k]=one(s[k],' self.hangar.onAnswer=',create+'\n self.hangar.onAnswer=')
    # Keep the FFP Test mode vote, timed picks and duel routing. Preserve the
    # map transition and ready countdown before the chosen match actually starts.
    s[k]=one(s[k],'elseif action=="vote" or action=="pickMode" then self.ballot:act','elseif (action=="vote" or action=="pickMode") and self.engine.phase~="VOTE" then self.ballot:act')
    s[k]=one(s[k],'if self.ballot then\n  if snapshot.phase==','if self.roomChoices then\n  if snapshot.phase==')
    s[k]=s[k].replace('local voted=self.ballot:take();self:begin','local voted=self.pendingClubMode or self.ballot:take();self.pendingClubMode=nil;self:begin')
    s[k]=one(s[k],'function Runtime:phaseChanged(phase)\n','''function Runtime:phaseChanged(phase)
 if phase=="READY" and self.settled and self.ballot and self.ballot.vote and next(self.joined) then
  local chosen=Root:GetAttribute("DevMode") or self.ballot:take()
  self.ballot:clear()
  self.pendingClubMode=chosen
  self.engine.nextMode=chosen
  self.engine.phase="COUNTDOWN"
  self.engine.phaseEndsAt=self.engine.now+3
  self.lastPhase="COUNTDOWN"
  phase="COUNTDOWN"
 elseif phase=="COUNTDOWN" and not self.pendingClubMode then
  self.pendingClubMode=self.engine.nextMode
 end
''')
    k='server/Ballot'
    s[k]=one(s[k],'self.vote.endsAt = math.huge', '''local options=self.rounds.roomChoices
    if options then
        if #self.vote.cards>=3 and self.vote.cards[3]~="CHOOSE" then
            local special=false
            for i=1,3 do
                local m=self.vote.cards[i]
                if m~="FFA" and m~="TDM" and m~="CONTROL" then special=true end
            end
            if special then
                local nextRoom=1
                local choices=if self.random:NextInteger(1,2)==1 then {"Lab","Snow"} else {"Snow","Lab"}
                for i=1,3 do
                    local m=self.vote.cards[i]
                    if m=="FFA" or m=="TDM" or m=="CONTROL" then
                        options[m]=choices[nextRoom]
                        nextRoom+=1
                    end
                end
            end
        end
    end
    self.vote.endsAt = math.huge''')
    s[k]=one(s[k],'card.votes = {}','''card.votes = {}
        if self.rounds.roomChoices and card.mode~="CHOOSE" then
            local room=self.rounds.roomChoices[card.mode] or "Town"
            card.room=require(Root.Trial.RoomBallot).names[room]
        end''')
    k='client/VoteLine'
    s[k]=one(s[k],'card.votes.Text = #voters','card.votes.TextScaled=true; card.votes.Text = (data.room and data.room.."  /  " or "") .. #voters')
    # Earned ranks use points, even on Update 1's custom prestige plates.
    k='client/PrestigeFrame'
    s[k]=s[k].replace('Ranks.of(level)','math.clamp(level or 1,1,10)')
    k='client/BadgeShelf'
    s[k]=s[k].replace('math.max(1,(i-1)*5)','i').replace('math.max(1,(preview.index-1)*5)','preview.index')
    k='client/PilotCard'
    s[k]=s[k].replace('level=level or (player and player:GetAttribute("Level")) or 1,','level=(player and player:GetAttribute("Rank")) or level or 1,')
    k='client/ProfileView'
    s[k]=s[k].replace('local rank,delta=Ranks.next(state.level)','''local currentRank=game.Players.LocalPlayer:GetAttribute("Rank") or 1
        local nextRank=math.min(currentRank+1,10)
        local rank=Ranks.name(nextRank)
        local threshold=(nextRank-1)*require(root.Generated.Gameplay).ranks.per_rank
        local goal=if currentRank==10 then "Top rank" else tostring(threshold).." Rank Points"''')
    s[k]=s[k].replace('delta and state.level+delta or state.level','nextRank').replace('rank and (rank.." at level "..(state.level+delta)) or Ranks.name(state.level)','rank.." / "..goal').replace('rank or Ranks.name(state.level)','rank').replace('"Level "..(state.level+(delta or 0))','goal')
    s[k]=s[k].replace('true),state.level,state.prestige)','true),game.Players.LocalPlayer:GetAttribute("Rank") or 1,state.prestige)')
    # PilotCard is the album renderer. RivalCard contains FFP Test's challenge card.
    for k in ('client/FlightController','client/Scoreboard','client/FoldCam','client/RoundEnd'):
        assert 'require(script.Parent.RivalCard)' in s[k],k
