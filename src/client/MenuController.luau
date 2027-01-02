local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Root=game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Hangar=require(script.Parent.Hangar)
local Report=require(script.Parent.Report)
local Overlay=require(script.Parent.Overlay)
local Options=require(script.Parent.Options)
local Tutorial=require(script.Parent.Tutorial)
local Loading=require(script.Parent.Loading)
local Board=require(script.Parent.MenuBoard)
local MenuDesk=require(script.Parent.MenuDesk)
local SettingsScreen=require(script.Parent.SettingsScreen)
local PauseScreen=require(script.Parent.PauseScreen)
local ShopScreen=require(script.Parent.ShopScreen)
local EmoteShop=require(script.Parent.EmoteShop)
local Prices=require(game.ReplicatedStorage.FlyFightPaper.Shared.RobuxPrices) -- the shop switch
local MissionsScreen=require(script.Parent.MissionsScreen)
local TreasureMap=require(script.Parent.TreasureMap)
local Boosts=require(script.Parent.BoostsScreen)
local CodeGift=require(script.Parent.CodeGift)
local FeedbackScreen=require(script.Parent.FeedbackScreen)
local DailyGiftScreen=require(script.Parent.DailyGiftScreen)
local Clock=require(Root.Shared.DevClock)
local WaitScreen=require(script.Parent.WaitScreen)
local PaperUI=require(script.Parent.PaperUI)
local Unlock=require(script.Parent.UnlockMoment)
local GiftMoment=require(script.Parent.GiftMoment)
local InviteWelcome=require(script.Parent.InviteWelcome)
local ChestOpening=require(script.Parent.ChestOpening)
local Looks=require(Root.Shared.LooksRules)
local WearPicker=require(script.Parent.WearPicker)
local PlaneLooks=require(script.Parent.PlaneLooks)
local FirstVisit=require(script.Parent.FirstVisit)
local UnlockCard=require(script.Parent.UnlockCard)
local RewardNotice=require(script.Parent.RewardNotice)
local ChestsScreen=require(script.Parent.ChestsScreen)
local HangarChests=require(script.Parent.HangarChests)
local WelcomeChest=require(script.Parent.WelcomeChest)
local BetaWelcome=require(script.Parent.BetaWelcome)
local BeginnerMatch=require(script.Parent.BeginnerMatch)
local DuelMenu=require(script.Parent.DuelMenu)
local ClassBoard,WhatsNew=require(script.Parent.ClassBoard),require(script.Parent.WhatsNew)
local function paged() return DuelMenu.showing() or ClassBoard.showing() or WhatsNew.showing() end -- (a page over the main menu)
local Menu={}
function Menu.start()
 local player=Players.LocalPlayer
 FirstVisit.start(player:WaitForChild("PlayerGui"))
 -- Moved here by Play (another room for your level, or your friend's): Play goes on by itself, so you land at your desk,
 -- not the menu (first visit piece 2's back-up, Alan 2026-12-02).
 local ok,arrival=pcall(function() return game:GetService("TeleportService"):GetLocalPlayerTeleportData() end)
 local autoPlay=ok and type(arrival)=="table" and arrival.play==true
 local prizeWaits=ok and type(arrival)=="table" and arrival.prize==true -- (the Crash Course was finished in a practice room: its chest)
 local action=Root:WaitForChild("RoundAction")
 local gui=Instance.new("ScreenGui");gui.Name="GameMenu";gui.DisplayOrder=6;gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
 local openButton=PaperUI.button(gui,"OpenMenu",require(Root.Shared.UIAssets).mainmenu.strip.yellow,"Menu",16,64,180,46,-2,function()Menu.pause()end,28) -- 46 tall: a thumb-sized tap (44+); 180 wide: the strip's own shape
 openButton.Label.TextColor3=PaperUI.INK
 -- Up in Roblox's top bar, just right of Roblox's own buttons (Alan 2026-10-20: lower down it covered the Range Menu).
 local function dock()
  local bar=GuiService.TopbarInset
  if bar.Height>0 then openButton.Position=UDim2.fromOffset(bar.Min.X+10+openButton.Size.X.Offset/2,bar.Min.Y+bar.Height/2) end
 end
 -- A phone (Alan 2026-12-04): as tall as before but much narrower, about two of Roblox's buttons wide, so it is a torn
 -- yellow scrap (the friends tag's paper, which reads the same at any width) rather than the long strip squashed.
 local UIAssets=require(Root.Shared.UIAssets)
 PaperUI.phone(openButton,{Size=UDim2.fromOffset(92,40),Image=UIAssets.settings.tag,ImageColor3=Color3.fromRGB(255,214,70),ScaleType=Enum.ScaleType.Stretch})
 PaperUI.onPhone(function() task.defer(dock) end)
 dock();GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(dock)
 require(script.Parent.ScreenFit).inRow(openButton) -- the top row: notes stack under it
 -- A red count on Menu (Alan 2026-12-17, the pit stop desk): Treasure Map prizes and missions waiting to be claimed, now
 -- that their strips have left the desk. A number in a red circle, not colour alone.
 local menuCount=PaperUI.bang(openButton,30,24)
 menuCount.Position=UDim2.new(1,-6,0,16) -- (all of it on the screen: the button is up at the top edge)
 local missionsWaiting=0
 local function showCount()
  local n=(player:GetAttribute("PlaytimeReady") or 0)+missionsWaiting
  menuCount.Visible=n>0;menuCount.Bang.Text=n>9 and "9+" or tostring(n)
 end
 player:GetAttributeChangedSignal("PlaytimeReady"):Connect(showCount)
 local state={screen="home",snapshot=nil,profile=nil,overlay=false,lastPhase=nil}
 local fresh={} -- boosts that came in since the last "Use now or Keep": name -> how many (newBoosts)
 local Audio=require(script.Parent.Audio)
 local OPENS={missions="paper",gift="paper",boosts="paper",feedback="paper",playtime="paper",shop="board",chests="board",emotes="cart"} -- (Menu.show)
 require(script.Parent.FriendsTag).start(player.PlayerGui,function()return state.tagWhere end) -- (where: set by render)
 local render
 -- Back goes back to where you were, everywhere (Alan 2026-12-20: "not back to somewhere else"). trail: the pages under the
 -- one that shows, oldest first, each as it was left; with none left, the place the first was opened from: the main menu,
 -- the Menu's clipboard, or the game itself (state.fromDesk), and there state.again opens what it was pressed on.
 local trail={}
 local function overlay(open)
  state.overlay=open
  if not open then state.under,state.again=nil,nil;table.clear(trail) end -- (Roblox's own menu also opens on Esc: that mustn't drop the Hangar underneath)
  Overlay.set("menu",open)
  if render then render() end
 end
 local function home()
  -- A reply to the screen being left (a chest's "Racing Stripe is yours!") is not news for the board: it stayed above
  -- Play until the next reply (Alan 2026-11-28). The board's own replies (Play's room messages) arrive while it shows.
  if state.screen~="home" then player:SetAttribute("MenuMessage",nil) end
  state.screen,state.under="home",nil;state.fromDesk=false;table.clear(trail);render()
 end
 local function goBack()
  local last,again=table.remove(trail),state.again
  if last then
   player:SetAttribute("MenuMessage",nil)
   state.screen,state.fromDesk,state.giftFrom=last.screen,last.fromDesk,last.giftFrom
   render()
   if last.again then last.again() end
  elseif state.fromDesk then
   home();overlay(false)
   if again then again() end
  else home() end
 end
 MenuDesk.start()
 local board=Board.new(gui.Parent,{
  play=function()Loading.town(function()state.launching=true;action:FireServer("join")end)end,
  duel=function()DuelMenu.open()end,
  hangar=function()Menu.show("hangar")end,
  settings=function()Audio.opened("paper");state.screen="settings";render()end,
  tutorial=function()Loading.town(function()Tutorial.choose(function()overlay(false)end)end)end, -- the Training board
  crash=function()Loading.town(function()overlay(false);Tutorial.begin("crash")end)end, -- the Crash Course's tag
  shop=function()Menu.show("shop")end,
  missions=function()Menu.show("missions")end,
  emotes=function()Menu.show("emotes")end, -- the Emotes page (docs/plan/EMOTE-SHOP-PLAN.md)
  rewards=function()Menu.show("playtime")end, -- the Treasure Map
  boosts=function()Menu.show("boosts")end,
  codes=Prices.selling and function()Menu.show("shop",false,"Codes")end or nil,
  feedback=function()Menu.show("feedback")end,
  chests=function()Menu.show("chests")end, -- the board's chest: the chest shelf over the menu
 })
 local function saveSettings(settings)
  -- The newest settings are saved only when they aren't the usual, so a server of the version before can still read the save.
  local kept=table.clone(settings)
  if kept.stayUpright then kept.stayUpright=nil end
  if kept.vibration then kept.vibration=nil end
  if kept.autoShoot~=false then kept.autoShoot=nil end
  if not kept.legacyCamera then kept.legacyCamera=nil end
  if kept.graphics=="Auto" then kept.graphics=nil end
  kept.calmCamera=nil -- (everybody's now)
  action:FireServer("settings",kept);Options.apply(settings)
 end
 -- Settings is an overlay (Alan 2026-12-14): X goes back to the screen it was opened over (the main menu, the pause
 -- clipboard, or the pause clipboard over the Hangar).
 local settingsScreen=SettingsScreen.new(gui.Parent,{
  save=function(settings) saveSettings(settings) end,
  back=function()state.screen="home";render()end,
  feedback=function()Menu.show("feedback")end, -- (off the main menu since 2027-01-02)
  news=function()state.screen="home";render();WhatsNew.open()end,
  -- The touch buttons are being dragged: no menu shows (render), and what was up comes back after, the one behind too.
  moving=function(on)
   local was=state.moving
   state.moving=on and {} or nil
   if not on and was then for screen in was do screen.frame.Visible=true end end
   render()
  end,
 })
 local hangarScreen
 hangarScreen=Hangar.new(gui.Parent,{
  action=action,
  shop=Prices.selling and function()Menu.show("shop",false,"Paper")end or nil, -- "Get Paper" (Studio, or once the shop is live: RobuxPrices)
  back=goBack,
  flown=function()home();overlay(false)end,
  -- The Customize board's Fly away from a desk: back to the match you are in, else Play, as the main menu's button.
  play=function()
   if player:GetAttribute("InMatch") then home();overlay(false);return end
   Loading.town(function()
    state.launching=true;action:FireServer("join")
    task.delay(3,function() if not player:GetAttribute("InMatch") and state.screen=="hangar" then state.screen="home";render() end end)
   end)
  end,
  fly=function()Loading.town(function()
   local draft=hangarScreen.draft()
   -- From the main menu, join first; the build is fitted once our plane is waiting at a desk. The Hangar stays up until then
   -- (the InMatch signal below); a join that is refused goes back to the menu, which says why.
   if player:GetAttribute("InMatch") then home();overlay(false)
   else
    action:FireServer("join")
    task.delay(3,function() if not player:GetAttribute("InMatch") and state.screen=="hangar" then state.screen="home";render() end end)
   end
   task.spawn(function()
    for _=1,40 do
     local plane=workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
     if plane and plane:GetAttribute("State")=="DESK" then Root.FlightAction:FireServer("loadout",draft);return end
     task.wait(.25)
    end
   end)
  end)end,
 })
 -- Paper screens drawn full-screen; anything not listed still uses the dark panel.
 -- Esc over the Hangar (Alan 2026-10-22): the pause menu opens on top of it (state.under), and Resume or Esc again
 -- goes back to the Hangar instead of the room.
 local function back() state.screen,state.under=state.under,nil;render() end
 local pauseScreen=PauseScreen.new(gui.Parent,{
  resume=function()if state.under then back() else overlay(false) end end,
  hangar=function()Menu.show("hangar")end,
  boosts=function()Menu.show("boosts")end,
  shop=function()Report.offer("escape shop","tapped");Menu.show("shop")end,
  settings=function()Audio.opened("paper");state.screen="settings";render()end,
  feedback=function()Menu.show("feedback")end, -- (in Training's old place, Alan 2026-12-19: Training is on the main menu)
  leave=function()if not Tutorial.quit() then action:FireServer("withdraw",true) end;overlay(false);home()end,
 })
 local shopScreen=ShopScreen.new(gui.Parent,{hangar=function()Menu.show("hangar",false,"customize","skin")end,action=action,buy=function(key)action:FireServer(Prices.buyAction,key)end,
  back=goBack})
 -- Buying and putting on the winners' emotes (opened from the main menu, under Missions).
 local emoteScreen=EmoteShop.new(gui.Parent,{action=action,buy=function(key)action:FireServer(Prices.buyAction,key)end,back=goBack})
 local waitScreen=WaitScreen.new(gui.Parent,{cancel=function()action:FireServer("withdraw",true)end})
 local missionsScreen=MissionsScreen.new(gui.Parent,{
  claim=function(list,index)action:FireServer("missionClaim",{list=list,index=index})end,
  claimAll=function()action:FireServer("missionClaimAll")end,
  swap=function(list,index)action:FireServer("missionSwap",{list=list,index=index})end,
  swapPrice=function(missions,list,index)return require(Root.Shared.Missions).swapPrice(missions,list,index)end,
  openChest=function(id) -- a claimed mission chest, opened over the planner (the earned chest, as the binder opens it)
   local wallet=state.profile and state.profile.chests
   if wallet then action:FireServer("openChest",{chest=id,opened=wallet.opened,source="earned"}) end
  end,
  back=goBack})
 -- The Treasure Map (playtime) and, over it, its chest's choice (PickOne): take a stop's number, or the chest's
 -- "paper", "boosts" or "spin". A chest won on the wheel can be opened at once (the earned chest, as the binder opens it).
 -- Opened from a Rewards strip (the main menu's or the desk's): its X goes back to where it was opened.
 local mapScreen=TreasureMap.new(gui.Parent,{
  take=function(box)action:FireServer("takePlaytime",box)end,takeAll=function()action:FireServer("takePlaytimeAll")end,
  openChest=function(id)
   local wallet=state.profile and state.profile.chests
   if wallet then action:FireServer("openChest",{chest=id,opened=wallet.opened,source="earned"}) end
  end,
  gift=function()state.giftFrom="playtime";Menu.show("gift",state.fromDesk)end, -- the map's "Daily gift" button
  back=goBack})
 -- The daily gift's week (docs/plan/DAILY-GIFT-PLAN.md): from the map's button its X goes back to the map; opened on
 -- join for missed days, back to the main menu. Save and No thanks are the server's answer about the missed days.
 local giftScreen=DailyGiftScreen.new(gui.Parent,{
  back=goBack,
  claim=function()action:FireServer("claimDailyGift","claim")end,
  save=function()action:FireServer("claimDailyGift","save")end,
  drop=function()action:FireServer("claimDailyGift","drop")end})
 local chestsScreen=ChestsScreen.new(gui.Parent,{action=action,back=goBack})
 -- The boosts you have (Alan 2026-12-19): over the main menu, or over the Menu's clipboard in a match; X goes back to it.
 local function useBoost(key)action:FireServer("useBoost",key)end
 local boostsScreen=Boosts.new(gui.Parent,{use=useBoost,back=goBack,
  shop=Prices.selling and function()player:SetAttribute("MenuMessage",nil);Menu.show("shop",false,"Boosts")end or nil}) -- (its answer to Use is not the shop's news)
 local feedbackScreen=FeedbackScreen.new(gui.Parent,{back=goBack}) -- over the main menu or the Menu's clipboard, as Boosts
 local paper={home=board,settings=settingsScreen,hangar=hangarScreen,pause=pauseScreen,shop=shopScreen,emotes=emoteScreen,queued=waitScreen,missions=missionsScreen,playtime=mapScreen,gift=giftScreen,chests=chestsScreen,boosts=boostsScreen,feedback=feedbackScreen}
 Unlock.start({
  seen=function(level)action:FireServer("unlocksSeen",level)end,
  seenLevel=function()return state.profile and state.profile.unlocksSeen or 0 end,
  open=function(slot)Menu.show("hangar",false,slot and "customize",slot)end, -- Put it on / See it: that part's tab
 })
 InviteWelcome.start(board)
 GiftMoment.start({seen=function(n)action:FireServer("giftSeen",n)end,board=board,
  openChest=function(id)local wallet=state.profile and state.profile.chests;if id and wallet then action:FireServer("openChest",{chest=id,opened=wallet.opened,source="earned"}) end end})
 -- Open a menu screen directly (the desk's Customize button, the menu buttons, Studio photo mode).
 -- page: which Hangar page to open on ("customize" = the binder).
 -- slot: a Customize tab to open on (the unlock card's Put it on / See it).
 -- part: a part to open trying on, with its Buy (the fold cam's Buy).
 -- again: opens the thing it was pressed on, when Back ends up in the game again (the desk's Pit stop sheet).
 function Menu.show(screen,fromDesk,page,slot,part,again)
  local fromGame=player:GetAttribute("InMatch")==true and not state.overlay
  if fromGame or state.screen=="home" then table.clear(trail);state.again=again
  elseif state.screen~=screen then
   table.insert(trail,{screen=state.screen,fromDesk=state.fromDesk,again=state.screen=="shop" and shopScreen.here() or nil})
  end
  if fromGame then overlay(true) end
  state.under=nil
  if screen=="hangar" then hangarScreen.open(page,slot,part) end
  if (screen=="missions" or screen=="gift" or screen=="hangar" or screen=="boosts") and state.screen~=screen then player:SetAttribute("MenuMessage",nil) end
  -- Its opening sound, by what the page is made of (Audio.opened); not on the way back from the Gift Calendar to the map.
  local sound=screen=="hangar" and (page=="customize" and "paper" or "board") or OPENS[screen]
  if sound and state.screen~=screen and state.screen~="gift" then Audio.opened(sound) end
  if screen~="gift" then state.giftFrom=nil end
  state.screen=screen;state.fromDesk=fromDesk==true or fromGame;action:FireServer("profile");render()
  if screen=="shop" and page then shopScreen.jump(page) end -- page: a shop section ("Paper") or card ("PaperJar")
 end
 -- The match is over (RoundEnd): whatever menu is open is put away, so the winners' scene and the vote are seen and can
 -- be used (Alan 2026-12-19, live: the Hangar stayed, the vote cards lay over it and a click on one hit the plane
 -- behind). A build left unsaved is kept: the Hangar opens on it next time.
 function Menu.away()
  if state.overlay then Tutorial.putAway();home();overlay(false) end
 end
-- Rounds never stop (Alan 2026-10-17): the round end plays out in the room (RoundEnd), so no menu opens by itself.
-- The beta's welcome is still to come at this main menu (once, after a first match; shown when the next profile arrives).
local function welcomeDue(profile)
 return (not profile.mock or player:GetAttribute("TestAccount")) and profile.lessons and not profile.lessons.betaWelcome and not state.betaWelcomed and not paged()
  and not player:GetAttribute("NewPilot") and profile.statistics and profile.statistics.matches>0
  and not player:GetAttribute("InMatch") and not Tutorial.arriving and not autoPlay
end
render=function()
  if state.boarding then return end -- (Play was pressed: this stays as it is until the plane is here)
  if state.moving then
   for _,screen in pairs(paper) do if screen.frame.Visible then state.moving[screen]=true;screen.frame.Visible=false end end
   openButton.Visible,FirstVisit.atMenu=false,false
   return
  end
  local inMatch=player:GetAttribute("InMatch")==true
  local snap=state.snapshot
  local queued=player:GetAttribute("JoinQueued")==true
  local open=(not inMatch and not Tutorial.arriving and not state.straight) or state.overlay or queued -- (arriving: the lesson opens instead; straight: a first visit's desk)
  openButton.Visible=inMatch and not open and not Root:GetAttribute("FirstDesk") and not Root:GetAttribute("LensCovered") -- (LensCovered: Book Kicker's book is on the lens, WinnersCutscene)
  -- Which paper screen shows: waiting for a desk, round results, the in-match clipboard, or the chosen screen.
  local key=queued and "queued" or state.screen=="home" and (inMatch and "pause") or state.screen
  local current=open and paper[key]
  -- The floating friends tag shows in a match with no menu open (the desk, flying); the board has its own.
  state.tagWhere=inMatch and not open and not player:GetAttribute("NewPilot") and "match" or nil -- (not in a first match)
  local under=key=="pause" and state.under and paper[state.under] -- stays as it was, under the pause menu
   -- The Gift Calendar pops up over the menu or map it came from (Alan 2026-12-02); after a first match, over the game.
   or key=="gift" and (state.giftFrom and paper[state.giftFrom] or not state.fromDesk and paper.home)
   -- Missions and the Treasure Map are overlays too (Alan 2026-12-04): the main menu stays behind them, dimmed.
   or (key=="missions" or key=="playtime" or key=="chests") and not state.fromDesk and paper.home
   or (key=="boosts" or key=="feedback") and (inMatch and pauseScreen or paper.home)
   -- Settings shows over what it was opened from (Alan 2026-12-14): the Hangar under the pause menu, the main menu, or
   -- in a match the live game (the pause clipboard steps aside).
   or key=="settings" and (state.under and paper[state.under] or not inMatch and paper.home)
  -- The main menu stays behind an overlay's own overlay too: the Gift Calendar opened from the Treasure Map hid it, so
  -- the street showed behind both, and the board popped in afresh on the way out (Alan 2026-12-12).
  local base=under and under~=paper.home and not state.fromDesk and not inMatch and paper.home or nil
  for _,screen in pairs(paper) do if screen~=current and screen~=under and screen~=base then screen.frame.Visible=false end end
  -- (Back to an overlay from a whole page, Boosts from the shop: the menu it lay over had been put away.)
  for _,screen in {base or false,under or false} do
   if screen and current and not screen.frame.Visible then screen.update(player,state.profile,snap);screen.frame.Visible=true end
  end
  if current==mapScreen then mapScreen.float(state.fromDesk==true) end -- from the desk: just the map, over the live game
  if current==missionsScreen then missionsScreen.float(state.fromDesk==true) end -- the same for Missions (Alan 2026-12-04)
  -- While a chest opens, the page behind it stays as it was: its new numbers gave the prize away (Alan 2026-12-15: back
  -- to the page you were on); it catches up when the prize is put away.
  if current then
   if current~=state.drawn or not ChestOpening.busy() then state.drawn=current;current.update(player,state.profile,snap) end
   current.frame.Visible=true
  end
  state.shows=current and key or nil -- (which screen is up: offerBoosts)
  Report.screen(not current and "game" or key=="hangar" and hangarScreen.screen() or key) -- telemetry: seconds on each screen, shop visits
  FirstVisit.atMenu=current==board and not BetaWelcome.showing() and not BeginnerMatch.showing() and not paged() -- the arrow at Play shows only with nothing over the main menu
  if player:GetAttribute("NewPilot") then return end -- (a first visit is on its way to the desk: nothing pops up over it)
  -- One pop-up at a time: the beta's welcome lay over the backpack at every new player's first main menu, and drags on it reached
  -- the zip behind (2026-12-25). Both papers draw this again when they close.
  if BetaWelcome.showing() or BeginnerMatch.showing() or paged() or state.profile and welcomeDue(state.profile) then return end
  -- Things unlocked and not yet opened: the backpack when the main menu shows (Alan 2026-11-11: not the in-match menu).
  if current and key=="home" and #Unlock.waiting(state.profile)>0 and not Tutorial.arriving then Unlock.offer(state.profile) end
  -- A friend's gift: the plane brings it when the main menu shows (after the backpack).
  if current and key=="home" and not Tutorial.arriving and not Unlock.playing() and not InviteWelcome.showing() then GiftMoment.offer() end
  -- Rewards kept for the player (missions nobody claimed), then chests still waiting in the Hangar (Alan 2026-12-04).
  if current and key=="home" and not Tutorial.arriving and not Unlock.playing() and not InviteWelcome.showing() and not GiftMoment.playing() and not ChestOpening.busy() and not Boosts.asking() and not CodeGift.busy() and not next(fresh) then RewardNotice.offer(state.profile) end -- (one pop-up at a time: a note waits for the chest prize to be put away)
  if current and key=="home" then WhatsNew.offer(state.profile) end -- (0.5: once, to who played before; it looks itself whether anything else is up)
 end
 -- A boost that just came in (a gift, a prize, a buy) asks "Use now" or "Keep" (Alan 2026-12-19), over the menu it came in
 -- at, once the prize's own show is over. Not over the Menu's clipboard in a match: it waits for the next menu.
 local function offerBoosts()
  local key=state.shows
  if not key or key=="pause" or key=="queued" or Tutorial.arriving or CodeGift.busy() or Boosts.asking() or Unlock.playing() or InviteWelcome.showing() or GiftMoment.playing()
   or ChestOpening.busy() or BetaWelcome.showing() or BeginnerMatch.showing() or paged() or mapScreen.busy() or giftScreen.busy() or RewardNotice.showing() then return end
  local new,kept={},state.profile and state.profile.keptBoosts or {}
  for boost,n in fresh do new[boost]=math.min(n,kept[boost] or 0);if new[boost]==0 then new[boost]=nil end end -- (used meanwhile)
  table.clear(fresh)
  if key~="boosts" then Boosts.ask(gui.Parent,Boosts.list(new,state.profile and state.profile.boosts),{use=useBoost,kept=state.codeBoost and function() CodeGift.tellBoost(gui.Parent) end or nil});state.codeBoost=nil end -- (the Boosts page shows them itself)
 end
 -- A creator's code worked (HangarService useCode): its chest right away, then its boost.
 player:GetAttributeChangedSignal("CodeReply"):Connect(function()
  if not (player:GetAttribute("CodeReply") or ""):find("Code used!",1,true) then return end
  state.codeBoost=not (state.profile and state.profile.boosts and state.profile.boosts.permanentXP)
  CodeGift.play(gui.Parent,{profile=function() return state.profile end,
   open=function(id) action:FireServer("openChest",{chest=id,opened=state.profile.chests.opened,source="earned"}) end})
 end)
 local function newBoosts(profile,before)
  local total=0
  for boost,n in profile.keptBoosts or {} do
   total+=n
   if before and n>(before[boost] or 0) then fresh[boost]=(fresh[boost] or 0)+n-(before[boost] or 0);state.freshAt=os.clock() end
  end
  player:SetAttribute("KeptBoosts",total)
  if next(fresh) and not state.offering then
   state.offering=true
   task.spawn(function() -- (half a second with nothing more: several prizes taken at once make one note)
    while next(fresh) do task.wait(.3);if os.clock()-state.freshAt>.5 then offerBoosts() end end
    state.offering=false
   end)
  end
 end
 -- Menu.pause: the Menu button's job, also for the Range's crosshair-as-cursor (RangeBoard).
 -- The pause clipboard's opening sound: only when it really opens (in a match, with no menu up).
 local function clipboard() if player:GetAttribute("InMatch") and not state.overlay then Audio.opened("board") end end
 function Menu.pause() clipboard();state.screen="home";overlay(true) end
 local function escape()
  if state.under and state.screen=="home" then back()
  elseif state.overlay and state.screen=="hangar" then state.under,state.screen="hangar","home";render()
  else clipboard();state.screen="home";overlay(true) end
 end
 -- (the Menu strip's own tap calls Menu.pause: on a phone its bigger Hit area takes the tap, and only the strip's
 -- callback hears that, Alan 2026-12-04: "it just gives feedback")
 Input.InputBegan:Connect(function(input,processed)
  -- Tab opens the scoreboard over the game (Scoreboard); the Menu button and Esc open the menu (Alan 2026-11-06).
  if input.KeyCode==Enum.KeyCode.Tab and not Input:GetFocusedTextBox() and player:GetAttribute("InMatch") then
   if not state.overlay then Root:SetAttribute("StandingsOpen",not Root:GetAttribute("StandingsOpen") or nil) end
  elseif input.KeyCode==Enum.KeyCode.Escape then if player:GetAttribute("InMatch") then escape() else board.fold() end end
 end)
 GuiService.MenuOpened:Connect(function()if player:GetAttribute("InMatch") then overlay(true) end end)
 Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
  state.snapshot=snap
 end)
 ChestOpening.closed=function() task.defer(render) end -- (the page behind catches up, and the notes held back are offered)
 local function account() return tostring(player:GetAttribute("DevAll"))..tostring(player:GetAttribute("TestAccount")) end
 local devAll=account()
 local function giftDay()
  local gift=state.profile and state.profile.dailyGift
  return gift and require(Root.Shared.CommerceRules).giftToday(gift,Clock.now(),player:GetAttribute("DayOffset")) or Clock.now()//86400
 end
 Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
  local oldLooks,oldBoosts=state.profile and state.profile.looks,state.profile and state.profile.keptBoosts
  local previous=state.profile and state.profile.chests
  state.profile=profile;require(script.Parent.PlaneLooks).upgrades=profile.upgrades;Options.apply(profile.settings)
  missionsWaiting=MissionsScreen.waiting(profile.missions);showCount()
  -- Today's gift not opened yet (Alan 2026-12-02: it pops up on joining, as in other games): the gift page opens once a
  -- day at the main menu, with its "save your streak?" note when missed days wait.
  -- Their own calendar's day (CommerceRules.giftToday). The server keeps the clock it is told once a visit, and answers
  -- with a fresh profile; until then no day is counted.
  local offset=player:GetAttribute("DayOffset")
  if not offset then action:FireServer("dayOffset",Clock.ahead()) end
  local today=giftDay()
  -- Not on the day of a first match (its chest is that day's gift: Menu.welcome), nor before the beta's welcome has been
  -- read. A move from Play doesn't ask again either.
  -- Showing up counts the day (Alan 2026-12-18): the server is told once the day's first profile is in, and the gift
  -- then waits until claimed (the page, or Rewards > Treasure Map > Daily gift). While the "save your streak?" question
  -- is open it is told once a day; otherwise again after 30 s if the day still isn't counted (a busy save).
  local gift=profile.dailyGift
  local giftsWaiting=gift and #(gift.waiting or {}) or 0
  if offset and gift and gift.lastDay<today then
   local open=require(Root.Shared.CommerceRules).giftMissedOnVisit(gift,today)>0
   if state.arriveDay~=today or not open and os.clock()-(state.arriveAt or -1e9)>30 then
    state.arriveDay,state.arriveAt=today,os.clock()
    action:FireServer("claimDailyGift","arrive")
   end
   giftsWaiting+=1 -- (today's, about to be counted, or the question about missed days)
  end
  player:SetAttribute("GiftWaiting",giftsWaiting) -- the red "!" on Rewards and on the map's Daily gift button (TreasureMap)
  if player:GetAttribute("NewPilot") then state.giftAsked=today end
  if state.giftAsked~=today and state.screen=="home" and not state.overlay and not paged() and not player:GetAttribute("InMatch") and not Tutorial.arriving
   and offset and giftsWaiting>0 and not autoPlay and (profile.mock or profile.lessons and profile.lessons.betaWelcome) then
   state.giftAsked=today;Menu.show("gift")
  end
  -- The beta's welcome (BetaWelcome): once, at the first main menu after a first match (Alan 2026-12-23: nothing to read
  -- before flying). A Studio save keeps nothing, so there it shows from the dev menu (workspace DevBetaWelcome) or on the
  -- Dev menu's brand-new account, not on every Play.
  -- Only at the main menu: a player sent straight into a match or a lesson (from a server still on the old version,
  -- say) gets it at their next menu, not over the flight.
  if welcomeDue(profile) then
   state.betaWelcomed=true;BetaWelcome.show(gui.Parent,profile,render)
  end
  if profile.kept then RewardNotice.keep(profile.kept) end -- missions paid without a Claim!: told at the main menu
  local function wearPrize(prize)
   if PlaneLooks.devSkin ~= nil then PlaneLooks.setDevSkin(nil) end
   if player:GetAttribute("DevTrail") ~= nil then player:SetAttribute("DevTrail", nil) end
   -- A skin and trail belong to the plane (Alan 2026-12-19): which loadouts it goes on is asked first.
   WearPicker.show(prize,state.profile,function(planes) action:FireServer("wearLook",{kind=prize.kind,id=prize.id,planes=planes}) end)
  end
  local wallet=profile.chests
  local chestPrize
  if previous and wallet and wallet.opened>previous.opened then
   local item,chest=Looks.item(wallet.lastSkin),Looks.chest(wallet.lastChest)
   if item and chest then
    chestPrize=item.id
    ChestOpening.show(wallet.opened,chest,item,wallet.lastRefund,previous.misses,wallet.misses,wearPrize,HangarChests.another(chest,function() return state.profile end))
   end
  end
  -- A new look (bought, or given) shows its unlock paper, skins as trails (Alan 2026-12-13: "they're both shown the
  -- same way"); a trail that came with a new skin shows only the skin's. Ignore the initial inventory, the prize
  -- already being shown, and the Dev menu's account buttons, which owns every look at once (Alan 2026-12-09: it walked
  -- him through every trail's unlock screen).
  local switched=account()~=devAll;devAll=account()
  newBoosts(profile,not switched and oldBoosts or nil)
  if oldLooks and profile.looks and not switched then
   local fresh,withSkin={},{}
   for id,owned in profile.looks.owned do
    local item=owned and not oldLooks.owned[id] and id~=chestPrize and Looks.item(id)
    if item then table.insert(fresh,item);if item.trail then withSkin[item.trail]=true end end
   end
   -- (a whole collection at once is a creator's gift, ProfileService creatorGift: shown nowhere, not as 75 unlock papers)
   if #fresh<20 then for _,item in fresh do if not withSkin[item.id] then ChestOpening.unlock(item,wearPrize) end end end
  end
  render() -- screens skip the redraw themselves when nothing they show changed
 end)
 -- The first match's report card has been read (RoundEnd sets CardRead): the welcome chest, then the weapon the match unlocked
 -- (UnlockCard), whose one button, "Equip it", brings the desk with it on the workbench (FirstVisit.bench; Alan 2026-12-24).
 -- `item`: the dev menu's button. Yields until the card is gone.
 function Menu.unlocked(item)
  local prize=Unlock.prize()
  if not (item or prize) then return end
  Report.offer("unlock card","seen")
  local going=false
  UnlockCard.show(item or prize.item,function(on) Overlay.set("unlock",on) end,function() going=true;Report.offer("unlock card","tapped") end)
  if not going then return end
  FirstVisit.after=nil
  task.spawn(function() -- (a plane just taking off or landing: asked again until it is there)
   for _=1,12 do
    local plane=workspace.Planes:FindFirstChild(tostring(player.UserId))
    if not player:GetAttribute("InMatch") or plane and plane:GetAttribute("State")=="DESK" then return end
    Root.FlightAction:FireServer("hangar")
    task.wait(0.4)
   end
  end)
 end
 local Quick=require(script.Parent.QuickLaunch)
 -- At their desk in the break with nothing open and no Launch pressed: something may come up now.
 local function resting() return Root:GetAttribute("HangarBreak") and not state.overlay and not Quick.keen end
 -- The welcome chest (WelcomeChest; PROGRESS-EVERY-DAY-PLAN item 1): at the end of a new player's first match, after the podium and
 -- the report card (from 2026-12-23 to 24 it came at the first takedown; Alan 2026-12-24: nothing pops up in the first match). The
 -- server gives it (ProfileService welcomeChest); the calendar then counts day 1 from the next visit. Yields until it's over; false
 -- if no chest came. Also the dev menu's button (always: the moment even without a chest).
 local function ready() local p=state.profile;return p and p.lessons and p.lessons.welcomeChest and p.chests and p.chests.stock.paper>=1 end
 local flying,flown=false,false -- the moment is up; it has been, this visit
 function Menu.welcome(always)
  if (flying or flown) and not always then return false end
  local deadline=os.clock()+(always and 3.5 or 8) -- (the profile comes every 3 s)
  while not ready() and os.clock()<deadline do task.wait(0.5) end
  if not always and (not ready() or not resting()) then return false end
  state.giftAsked,flying,flown=giftDay(),true,true
  Report.offer("first gift","seen")
  WelcomeChest.play({hold=function(on) Overlay.set("chest",on) end,
   open=function() Report.offer("first gift","tapped");local wallet=state.profile and state.profile.chests;if wallet then action:FireServer("openChest",{chest="paper",opened=wallet.opened,source="earned"}) end end})
  flying=false
  return true
 end
 -- The Crash Course's offer (CrashOffer): once, answered yes or no (tipCrash); a no leaves the small tag on Training. False if there is
 -- nothing to offer. `always`: the dev menu's button. Yields until it is gone.
 function Menu.crash(always)
  local lessons=state.profile and state.profile.lessons
  if not always and (type(lessons)~="table" or lessons.crash or lessons.tipCrash or state.crashAsked) then return false end
  Report.offer("crash course","seen")
  local answer=require(script.Parent.CrashOffer).show(function(on) Overlay.set("crash",on) end,type(lessons)=="table" and lessons.quick==true)
  if answer==nil then return true end -- (the next round put it away: offered again after the next match)
  state.crashAsked=true
  Report.offer("crash course",answer and "tapped" or "no")
  action:FireServer("lessonDone","tipCrash")
  if answer then Tutorial.begin("crash") end
  return true
 end
 -- Build your plane (BuildLesson; Alan 2026-12-29: "They force you to upgrade something"): once, in one of a new player's first breaks, for
 -- whoever didn't take the Crash Course (it ends in the same lessons). It counts as had once its Paper is given.
 local function toBuild()
  local p=state.profile;local lessons=p and p.lessons
  return type(lessons)=="table" and not lessons.build and not lessons.crash and not state.built and p.statistics~=nil and p.statistics.matches>=1 and p.statistics.matches<=3
 end
 local function build() state.built=true;Tutorial.begin("build") end
 function Tutorial.onBuilt(skipped)
  if not skipped then Report.offer("build plane","done") end
  if player:GetAttribute("SelectedClass") then action:FireServer("selectPreset",player:GetAttribute("SelectedPreset") or 1) end -- (the plane they built is the one they fly)
  Hangar.tour.close()
  FirstVisit.built()
 end
 workspace:GetAttributeChangedSignal("DevBuildPlane"):Connect(build)
 -- The same offer as a button beside Launch, after going down twice (QuickLaunch; Alan 2026-12-26). Leaving it alone is no answer:
 -- they are still asked after the match.
 Quick.course=function()
  local p=state.profile
  local lessons=p and p.lessons
  return type(lessons)=="table" and not lessons.crash and not lessons.tipCrash and not state.crashAsked and p.statistics~=nil and p.statistics.matches<=3
 end
 Quick.startCourse=function()
  state.crashAsked=true
  Report.offer("crash course down","tapped")
  action:FireServer("lessonDone","tipCrash")
  Tutorial.begin("crash")
 end
 -- Its chest, carried in like the welcome chest: at the desk of the match you came back to (Alan 2026-12-29), whichever room that is.
 function Tutorial.wonPrize(seconds)
  local kind=require(Root.Generated.Economy).crash_course.chest
  local deadline=os.clock()+seconds
  repeat
   local p=state.profile
   if p and p.lessons and p.lessons.crash and p.chests and (p.chests.stock[kind] or 0)>=1 then return kind end
   task.wait(0.1)
  until os.clock()>deadline
 end
 function Tutorial.onPrize()
  local function there()
   local plane=workspace.Planes:FindFirstChild(tostring(player.UserId))
   return plane and plane:GetAttribute("State")=="DESK" and not plane:GetAttribute("Practice") and player:GetAttribute("InMatch") and not state.overlay and not Tutorial.active and not Loading.holding
  end
  local kind=Tutorial.wonPrize(30)
  local deadline=os.clock()+600 -- (flown off before it came: the next time at the desk)
  while kind and not there() and os.clock()<deadline do task.wait(0.1) end
  if not kind or not there() then return false end
  WelcomeChest.play({chest=kind,title="Crash Course done!",hold=function(on) Overlay.set("chest",on) end,
   open=function() local wallet=state.profile and state.profile.chests;if wallet then action:FireServer("openChest",{chest=kind,opened=wallet.opened,source="earned"}) end end})
  return true
 end
 if prizeWaits then task.spawn(Tutorial.onPrize) end
 -- Whoever left before their first match ended (most new players: 80%) is offered it at the desk on the next visit, before flying; and
 -- a second or third match's card offers it to whoever hasn't answered yet.
 task.spawn(function()
  while not state.profile do task.wait(0.5) end
  local lessons=state.profile.lessons
  if type(lessons)~="table" or not lessons.tipFirstVisit or not player:GetAttribute("NewPilot") then return end
  for _=1,120 do
   local plane=workspace.Planes:FindFirstChild(tostring(player.UserId))
   if plane and plane:GetAttribute("State")=="DESK" and player:GetAttribute("InMatch") and not state.overlay and not Root:GetAttribute("TutorialOpen") then
    task.wait(1.5);Menu.crash();return
   end
   task.wait(0.5)
  end
 end)
 -- (the others' next match may have begun under a card: whoever is still at the desk goes on with theirs)
 local function sat()
  local plane=workspace.Planes:FindFirstChild(tostring(player.UserId))
  return plane~=nil and plane:GetAttribute("State")=="DESK" and player:GetAttribute("InMatch") and not state.overlay and not Quick.keen and not Tutorial.active
 end
 -- In the Hangar after a match (Alan 2026-12-29: as a button beside Launch 1 in 10 found the first gift): the first chest is carried in and
 -- opens by itself, then whoever hasn't answered is asked about the course (after the second and third match too), then whoever
 -- didn't take it builds their plane (BuildLesson). The new gun stands on the workbench from the second break on (FirstVisit.bench). Launch
 -- pressed first: all of it waits for the next break.
 Root:GetAttributeChangedSignal("HangarBreak"):Connect(function()
  if not Root:GetAttribute("HangarBreak") then return end
  task.wait(state.gift and 0.1 or 1.2)
  while Root:GetAttribute("HangarBreak") and state.overlay do task.wait(0.3) end
  if state.gift and resting() and Menu.welcome() then
   state.gift=nil
   task.wait(0.6)
   if sat() and Quick.course() then Menu.crash() end
  elseif resting() and not FirstVisit.firstMatch and Quick.course() then Menu.crash() end
  if toBuild() and not FirstVisit.firstMatch and not Quick.course() then
   task.wait(0.4)
   if sat() then build() elseif Quick.keen then Report.offer("build plane","launched") end
  end
  FirstVisit.after=nil
 end)
 workspace:GetAttributeChangedSignal("DevCrashOffer"):Connect(function() task.spawn(Menu.crash,true) end)
 workspace:GetAttributeChangedSignal("DevBetaWelcome"):Connect(function() if workspace:GetAttribute("DevBetaWelcome") then BetaWelcome.show(gui.Parent,state.profile,render) end end)
 DuelMenu.start(render)
 -- A duel's round comes to you: whatever page was open goes (a duel begins while you read, or its clock ran out in the Hangar).
 Root:GetAttributeChangedSignal("Duel"):Connect(function()
  local now=Root:GetAttribute("Duel")
  if now=="REST" or now=="FIGHT" then Menu.away() end
 end)
 BeginnerMatch.start(gui.Parent,render) -- (a beginner with a friend here: the server's question, BeginnerOffer)
 -- (Studio: workspace DevWelcomeChest, set by the dev menu's Welcome chest, plays it now)
 if game:GetService("RunService"):IsStudio() then
  workspace:GetAttributeChangedSignal("DevWelcomeChest"):Connect(function() if workspace:GetAttribute("DevWelcomeChest") then task.spawn(Menu.welcome,true) end end)
 end
 -- The first match's report card is up: its chest comes in the Hangar behind it (above).
 Root:GetAttributeChangedSignal("CardRead"):Connect(function()
  if not FirstVisit.firstMatch or not Root:GetAttribute("CardRead") then return end
  FirstVisit.firstMatch,FirstVisit.after=nil,true
  state.giftAsked,state.gift=giftDay(),true -- (the calendar waits for the next visit)
 end)
 -- Roblox's notification box (Alan 2026-12-07, docs/decisions/2026-12-07-reminders-box-timing-and-free-chest.md): when
 -- the player is enjoying the game: after a match's report card, 3+ finished matches and this one in the top 3 (the
 -- server's GoodMatch), or the 5th anyway; no reward (Roblox never says yes or no). Once a visit; Roblox itself shows it
 -- at most once in 30 days and never to under-13s. ponytail: top 3 only; a level-up or an unlock could count too.
 Root:GetAttributeChangedSignal("CardRead"):Connect(function()
  local p=state.profile
  local played=p and p.statistics and p.statistics.matches or 0
  if state.notifyAsked or not Root:GetAttribute("CardRead") or not (played>=5 or played>=3 and player:GetAttribute("GoodMatch")) then return end
  state.notifyAsked=true
  task.delay(4,function()
   while (state.overlay or Root:GetAttribute("WinnersMoment")) and player:GetAttribute("InMatch") do task.wait(0.3) end
   local notify=game:GetService("ExperienceNotificationService")
   local ok,can=pcall(notify.CanPromptOptInAsync,notify)
   if not (ok and can) then return end
   local closed;closed=notify.OptInPromptClosed:Connect(function()
    closed:Disconnect()
    local checked,again=pcall(notify.CanPromptOptInAsync,notify)
    if checked then Report.notify(again and "can ask again" or "cannot ask again") end
   end)
   Report.notify("shown")
   pcall(notify.PromptOptIn,notify)
  end)
 end)
 if autoPlay and not player:GetAttribute("NewPilot") then task.defer(function() Loading.town(function()state.launching=true;action:FireServer("join")end) end) end
 -- After Play the menu stays up until your plane is really here: InMatch comes up to a few seconds before it, and in between
 -- the screen showed wherever the camera had been left, the Hangar's room most of all (Alan 2026-12-22).
 local function here()
  local plane=workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
  return plane and plane:FindFirstChild("Root") or player:GetAttribute("JoinQueued") or Root:GetAttribute("WinnersMoment") or not player:GetAttribute("InMatch")
 end
 -- One press of Play flies (Alan 2027-01-02, docs/decisions/2027-01-02-launch-desk.md): the plane is on its desk, so the kid throws it, or in
 -- the break it says "ready". Waits a moment for the kid, never for long: without them the plane just goes.
 local function atDesk()
  local plane=workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
  return plane and plane:GetAttribute("State")=="DESK" and not plane:GetAttribute("Practice") and player:GetAttribute("InMatch")
   and not Root:GetAttribute("Duel") and not Root:GetAttribute("WinnersMoment") and not Root:GetAttribute("TutorialOpen") and not player:GetAttribute("NewPilot")
 end
 player:GetAttributeChangedSignal("InMatch"):Connect(function()
  local launching=state.launching and player:GetAttribute("InMatch")
  state.launching=nil
  local fromBoard=launching and board.frame.Visible and state.screen=="home"
  if player:GetAttribute("InMatch") and (launching or not here()) then
   local since=os.clock();state.boarding=since
   while not here() and os.clock()-since<6 do task.wait() end
   if state.boarding~=since then return end
   if fromBoard then MenuDesk.stay();board.clear() end
   local Throw=require(script.Parent.LaunchThrow)
   local waited=os.clock()
   while launching and atDesk() and (os.clock()-waited<0.22 or os.clock()-waited<1.5 and Root:GetAttribute("LaunchThrow")~=false and not Root:GetAttribute("HangarBreak") and not Throw.ready()) do task.wait() end
   if state.boarding~=since then MenuDesk.handOver(0.3);return end
  end
  state.boarding,state.straight=nil,nil
  if player:GetAttribute("InMatch") then Tutorial.arriving=false;Boosts.dismiss();CodeGift.dismiss() end
  state.screen="home";state.fromDesk,state.under=false,nil;table.clear(trail);state.overlay=false;Overlay.clear();render()
  if launching and atDesk() then Quick.launch() end
  MenuDesk.handOver(0.45)
 end)
 -- A first visit (Alan 2026-12-23, docs/decisions/2026-12-23-the-first-sixty-seconds.md): no menu, no pages, straight to
 -- the desk in a running match behind the one loading screen. Only a beginner with a friend here is asked something first
 -- (BeginnerMatch); its answer leads on here. Never stuck: 20 s without a desk and the menu shows after all.
 function Menu.straight()
  if not player:GetAttribute("NewPilot") or player:GetAttribute("InMatch") or player:GetAttribute("Routing") or player:GetAttribute("BeginnerOffer")
   or BeginnerMatch.showing() or paged() or Tutorial.arriving or Root:GetAttribute("TutorialRoom") or state.straight then return end
  local try={};state.straight=try;render()
  Loading.straight(function()action:FireServer("join")end,function()return player:GetAttribute("InMatch") and here()end)
  task.delay(20,function()
   while Loading.holding and state.straight==try do task.wait(.5) end -- (a slow phone's town is still arriving)
   if state.straight==try then state.straight=nil;render() end
  end)
 end
 player:GetAttributeChangedSignal("NewPilot"):Connect(function()
  if player:GetAttribute("NewPilot") and not player:GetAttribute("InMatch") then state.screen="home" end -- (the Dev menu's brand-new player, whatever page is open)
  render();Menu.straight()
 end)
 player:GetAttributeChangedSignal("BeginnerOffer"):Connect(function() Menu.straight() end) -- (answered)
 Root:GetAttributeChangedSignal("FirstDesk"):Connect(render)
 Menu.straight()
 -- (never stuck without a menu: if the lesson hasn't started in 20 s, the menu shows after all)
 if Tutorial.arriving then task.delay(20,function() if Tutorial.arriving then Tutorial.arriving=false;render() end end) end
 player:GetAttributeChangedSignal("ProfileStatus"):Connect(render)
 player:GetAttributeChangedSignal("JoinQueued"):Connect(render)
 player:GetAttributeChangedSignal("MenuMessage"):Connect(render)
 player:GetAttributeChangedSignal("Routing"):Connect(render)
 player:GetAttributeChangedSignal("GiftInbox"):Connect(render)
 Root:GetAttributeChangedSignal("LensCovered"):Connect(render)
 render();action:FireServer("profile")
 task.spawn(function()while gui.Parent do task.wait(3);action:FireServer("profile","tick") end end)
 Hangar.warmSkins(function()return state.profile end)
end
return Menu
