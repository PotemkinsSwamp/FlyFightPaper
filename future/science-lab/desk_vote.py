"""Connect the desk intermission to the staged Update 1 scripts only."""
from pathlib import Path

HERE = Path(__file__).resolve().parent

def install(client, trial, module, add, replace):
    def cut(source, start, stop, body=''):
        a=source.text.index(start)
        b=source.text.index(stop,a)
        source.text=source.text[:a]+body+source.text[b:]

    for parent,key in [(client,'DeskBallot'),(trial,'DeskRounds')]:
        add(parent,key,(HERE/(key+'.luau')).read_text(encoding='utf8'))
    runtime=module('RoundRuntime')
    flight=module('FlightService')
    rotation=module('MapRotation')
    replace(module('Gameplay'),'["vote_seconds"] = 30','["vote_seconds"] = 20')
    replace(runtime,'local VoteRings=require(script.Parent.VoteRings)','local Desk=require(Root.Trial.DeskRounds)')
    replace(runtime,' self.rings=VoteRings.new(flight.room)','')
    replace(runtime,' self.flight:hold(false);self.rings:hide()', ' self.flight.atBell=nil;self.flight.finishingRound=nil;self.voteRoom=nil;self.flight:hold(false)')
    replace(rotation,'self.rings.ballot=self.ballot','')
    replace(rotation,'self.rings:hide()','')
    replace(runtime,'  elseif action=="devTravel"', '''  elseif action=="devBallot" and game.PlaceId==0 and Run:IsStudio() and player:GetAttribute("Dev")==true then
   if self.joined[player] and self.engine.phase=="ACTIVE" and not self.flight.tutorialRoom
     and not self.quickRoom and not self.tryVote and os.clock()>=(self.tripReadyAt or 0) then
    self.tryVote=true
    Root:SetAttribute("DevMode",nil)
    self.engine:_close(self.engine:_clock(),"ballot_preview")
   end
  elseif action=="devTravel"''')
    replace(runtime,' self.lastRound={mode=self.engine.round.mode', ''' if self.tryVote then
  self.tryVote=nil
  self.settled=true
  Desk.park(self)
  self.engine.phase="VOTE"
  self.engine.phaseEndsAt=self.engine:_clock()+Config.rounds.vote_seconds
  return
 end
 self.flight.finishingRound=true
 Desk.finish(self)
 self.lastRound={mode=self.engine.round.mode''')
    replace(runtime,'if self.engine:vote(tostring(player.UserId),mode) then','if self.joined[player] and self.engine:vote(tostring(player.UserId),mode) then')
    cut(runtime,'-- Each step of the vote lap','-- Playtime chart','''function Runtime:phaseChanged(phase)
 Desk.phase(self,phase)
end
''')
    replace(runtime,'  if self.engine.phase=="VOTE" then self:watchRings() end','')
    cut(runtime,' if self.ballot then\n  if self.engine.phase=="VOTE"', ' snapshot.endsAt=', ' if self.ballot then Desk.snapshot(self,snapshot) end\n')
    replace(runtime,'elseif action=="service" and type(value)=="string" then',
        'elseif action=="service" and self.engine.phase=="ACTIVE" and type(value)=="string" then')
    replace(runtime,'self.joined[player]=nil;player:SetAttribute("InMatch",false)\n player:SetAttribute("JoinQueued",false)',
        'self.joined[player]=nil;player:SetAttribute("InMatch",false)\n player:SetAttribute("Vote",nil)\n player:SetAttribute("JoinQueued",false)')
    replace(flight,'self.remote.OnServerEvent:Connect(function(player,action,value)',
        'self.remote.OnServerEvent:Connect(function(player,action,value)\n  if self.atBell or self.finishingRound then return end')
    replace(module('RoomCurtain'),'if s.phase=="COUNTDOWN" and s.nextRoom','if s.phase=="COUNTDOWN" and s.travel and s.nextRoom')
    # The normal winners cutscene and report card stay intact.
    ui=module('RoundEnd')
    cut(ui,'\t-- Vote card (top)','\tlocal state = { phase = nil,')
    replace(ui,'{ banner, card, vote }','{ banner, card }')
    cut(ui,'\t\telseif snap.phase == "VOTE" then','\n\tend\n\tRoot:WaitForChild("RoundView")','''\t\telse
            cover.Visible=false
        end''')
    cut(ui,'\tInput.InputBegan:Connect(function(input, processed)\n\t\tlocal index = KEYS','\nend\n\nreturn RoundEnd')
    cut(ui,'local KEYS =','local PLACES =')
    # The first-time tally explanation has its own 15s timer that can
    # otherwise outlast the report card and obscure the start of voting.
    replace(ui,'if help.showing and snap.phase ~= "RESULTS" then return end',
        'if help.showing and snap.phase ~= "RESULTS" then help.hide() return end')
    menu=module('MenuController')
    replace(menu,' Root:GetAttributeChangedSignal("CardRead"):Connect(function()\n  -- (a first visit', ''' local function waitForDesk()
  -- Keep queued first-visit offers out of the vote and out of a Ready launch.
  while player:GetAttribute("InMatch") do
   local planes=workspace:FindFirstChild("Planes")
   local p=planes and planes:FindFirstChild(tostring(player.UserId))
   if not state.overlay and not Root:GetAttribute("WinnersMoment") and not Root:GetAttribute("DeskBreak")
     and not Root:GetAttribute("RoomTrip") and not Root:GetAttribute("Cutscene")
     and not Root:GetAttribute("BellLaunch") and p and p:GetAttribute("State")=="DESK" then return end
   task.wait(.3)
  end
 end
 Root:GetAttributeChangedSignal("CardRead"):Connect(function()
  -- (a first visit''')
    replace(menu,'   local today,gift=Clock.now()//86400,state.profile and state.profile.dailyGift',
        '   waitForDesk()\n   local today,gift=Clock.now()//86400,state.profile and state.profile.dailyGift')
    menu.text=menu.text.replace('while (state.overlay or Root:GetAttribute("WinnersMoment")) and player:GetAttribute("InMatch") do task.wait(0.3) end','waitForDesk()')
    hud=module('FlightHUD')
    replace(hud,'local voteArrow, votePhase, playing = makeArrow("VoteArrow"), false, false','local votePhase, playing = false, false')
    cut(hud,'\t\t-- The vote lap: a white arrow','\t\tlocal noseRange =')
    replace(hud,'matchInfo.Enabled=shown and not countingDown','matchInfo.Enabled=shown and not countingDown and not votePhase')
    replace(hud,'desk.update(plane,inHangar)','desk.update(plane,inHangar and not Root:GetAttribute("WinnersMoment"))')
    replace(hud,'local desk = require(script.Parent.DeskHangar).new(gui.Parent, { flight = action,', '''local deskAction=require(script.Parent.DeskBallot).start(getPlane,action)
    local desk = require(script.Parent.DeskHangar).new(gui.Parent, { flight = deskAction,''')
    replace(hud,'then action("launch")','then deskAction("launch")')
    replace(hud,'then action("fresh")','then deskAction("fresh")')
    desk=module('DeskHangar')
    replace(desk,'for _, piece in statsPieces do piece.Visible = not Root:GetAttribute("VoteOpen") end',
        '''local atBell=Root:GetAttribute("DeskBreak")
        local hideNote=atBell and Root:GetAttribute("LargeBallot")
        left.Visible=not hideNote
        right.Visible=not hideNote
        notePaper.Visible=not hideNote
        note.Visible=not hideNote
        for _,piece in statsPieces do piece.Visible=true end
        for _,key in {"Repair","Fresh","Refold"} do buttons[key].Visible=not atBell end''')
    replace(desk,'local remaining = plane:GetAttribute("ProtectionRemaining") or 120','''if atBell then
            local ready=Root:GetAttribute("DeskReady")
            launch.ImageColor3=Color3.new(1,1,1)
            launch.Label.Text=if ready then "CANCEL" else "READY!"
            note.TextColor3=PaperUI.INK
            note.Text=if ready then "Launching at the bell" else Root:GetAttribute("DeskVoteNote") or "Ready to launch at the bell?"
            return
        end
        local remaining = plane:GetAttribute("ProtectionRemaining") or 120''')
