-- The tutorial's step engine (docs/plan/TUTORIAL-PLAN.md): a goal note at the top with the key to press; one focus
-- look for every step ("Grabbing attention"): the screen dims round the one button, bar or 3D target, a 3D target
-- glows with its distance, a bold guide line leads to it along a path you can fly, and a small arrow by the aim
-- circle shows which way to turn when you're flying the wrong way. A tick and a ding for each finished step, a hint
-- when stuck, and Skip (tap K: step, hold K: lesson). The steps live in TutorialLessons.luau.
-- Lessons are practice: the server makes the plane nobody's enemy and pays nothing.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Root=game.ReplicatedStorage.FlyFightPaper
local Art=require(Root.Shared.UIAssets)
local Gameplay=require(Root.Generated.Gameplay)
local PaperUI=require(script.Parent.PaperUI)
local Audio=require(script.Parent.Audio)
local Lessons=require(script.Parent.TutorialLessons)
local Touch=require(script.Parent.TouchControls)
local Options=require(script.Parent.Options)
-- The HUD rows a lesson points at, and the touch button that does that job on a phone (TouchControls).
local PHONE_NAMES={LeftStrip="Fire",RightStrip="Fire2",BoostStrip="Boost"}
local ROUND={Fire=true,Fire2=true,Boost=true,Brake=true,StickBase=true} -- round buttons get the round crayon ring, not the box
local function roundButton(names) local name=names and names[1];return Touch.active() and (ROUND[name] or ROUND[PHONE_NAMES[name]])==true end
local Course=require(Root.Shared.TrainingCourse)
local Crash=require(script.Parent.CrashCourse)
local CourseChest=require(script.Parent.CourseChest)
local Hand=require(script.Parent.Hand)
local Flying=require(script.Parent.FlightController).state
local Tutorial={active=false}
-- Arriving in the tutorial room (live): the move's teleport data says so at once, before the server knows its room
-- (Alan 2026-10-28: the menu and its song showed for 1.5 s first). MenuController keeps the menu shut meanwhile.
do
 local ok,data=pcall(function() return game:GetService("TeleportService"):GetLocalPlayerTeleportData() end)
 -- (every other move carries a note too, with {play=true} or the player's mutes in it: only this one says tutorial)
 Tutorial.arriving=ok and type(data)=="table" and data.tutorial==true
 Tutorial.arrivingLesson=Tutorial.arriving and data.lesson or nil
end
local HINT_SECONDS=10
local HOLD_SKIP_SECONDS=1.5
local STUCK_SECONDS=25 -- Build your plane has to be done (Alan 2026-12-29); this long on one step and Skip shows, so nobody is ever stuck in it
local HOOP_RADIUS=30
local HOOP_PIECES=24
local WRONG_WAY_DEGREES=75 -- the turn arrow shows when the way to go is more than this far off the plane's nose
local TURN_ARROW_REACH=170 -- how far from the middle of the screen it sits, on the side to turn to
local MIN_HOLE_PIXELS=70 -- half the dim hole's size for a far-away target
local MAX_HOLE_SHARE=.28 -- and at most this share of the screen's height for a close one
-- Lost: this long with the way more than LOST_DEGREES off the nose, or this long without getting nearer a target that stands still. Then the
-- nudge is on (FlightRules.herd) until the nose is within LOST_FOUND degrees of the way; then they fly alone until they are lost again. Not close to it: flying past is not being lost
-- (45 studs; a plane or balloon that moves 110, or the pipe would do the aiming).
local LOST_SECONDS,LOST_DEGREES,LOST_FOUND,LOST_STILL,LOST_NEAR,LOST_NEAR_MOVING=3.5,50,12,9,45,110
local CORNER_STUDS=80 -- a turn of the path this close, with the next one in sight, is behind you: the way is the next one
local MIDDLE,ROOMY=Vector3.new(0,300,0),Vector3.new(950,230,650) -- a step with nowhere to go: outside this box round the middle of the room, back in
local HERD_SAYS=3.5 -- seconds the note says so
local ROUTE_SECONDS=1 -- how often the guide line re-plans its path (often enough to follow you, not so often it jumps)
local LINE_STEP_STUDS=20 -- the line is smoothed into pieces about this long
local LINE_PIECES=48 -- at most this many pieces
local LINE_WIDTH=4.5 -- studs; bold enough to see from the chase camera (Alan)
local BARS={"HealthStrip","LiftStrip","BoostStrip"} -- (what the tag keeps off)
local LINE_HIDE_STUDS=40 -- the guide line goes away this close to the target
local DASH_SPEED=1.5 -- how fast the line's dashes crawl toward the target
local BURST_ANGLES={-150,180,150,-30,0,30} -- the "look here" marks: three each side, like the concept
local FRAME_SLICE=Rect.new(64,64,448,192) -- frame-box.png (512x256): corners stay, sides stretch
local FRAME_OUTSET=30 -- pixels a box frame sits outside its target: its crayon band (40 px art x .6 slice scale) clears the content
local TAG_SLICE=Rect.new(96,40,416,120) -- tag.png (512x160)
local PAID=require(Root.Shared.ProfileSchema).PAID_LESSONS
local LESSON_PAPER=require(Root.Generated.Economy).lesson_gift.paper -- the first time each of those is finished
local STEP_DING_DELAY=.4
local GUI_DIM,WORLD_DIM=.22,.4 -- how see-through the dim is (lighter while flying: you still need to see the room)
local YELLOW=Color3.fromRGB(255,225,70)
local SOFT_SLICE,SOFT_SEE_THROUGH=.2,.5 -- the soft frame: a third as thick as the usual one, half see-through
local CRASH_TIP_AFTER=3 -- crashes on one step before the note suggests open air
-- How long each step's note holds the world still before it moves on its own (Alan 2026-10-19: 2.5 s, a draining bar,
-- no countdown); a look step's longer note gets 5.
local READ_SECONDS,LOOK_SECONDS=2.5,5

-- keep: the plane is already where the lesson needs it (the Hangar Tour handing over to the Range), so no new one.
function Tutorial.begin(lesson,keep)
 if lesson=="crash" and Tutorial.lessons and Tutorial.lessons.quick and not Tutorial.lessons.crash then lesson="crash2" end -- (its first half was flown at the first desk: nobody flies that twice before the chest)
 if Tutorial.closeAsk then Tutorial.closeAsk() end -- a lesson starting closes the welcome question (found in Play)
 if Tutorial.active and Tutorial.close then Tutorial.close() end -- switching lessons: the old one's targets, Pal and slow motion go first
 Tutorial.lessonKey=Lessons[lesson] and lesson or "flight";Tutorial.lesson=Lessons[Tutorial.lessonKey];Tutorial.index=0;Tutorial.active=true;Tutorial.askedAt=os.clock()
 Root:SetAttribute("TutorialLesson",Tutorial.lessonKey);Root:SetAttribute("TutorialOpen",true) -- lesson first: its song is picked when TutorialOpen changes
 if not keep and not Tutorial.lesson.here then Root.RoundAction:FireServer("practice",Tutorial.lessonKey) end -- (here: BuildLesson, at your own desk)
end

function Tutorial.start(getPlane)
 local player=Players.LocalPlayer
 local gui=Instance.new("ScreenGui");gui.Name="Tutorial";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=20;gui.Parent=player.PlayerGui
 gui.ClipToDeviceSafeArea=false -- the gold frame round a button at the edge may reach past the safe area (it was cut off on an iPhone)

 -- Spotlight: the whole screen dims except a hole on the target. The dim is one frame the size of the hole with a
 -- screen-wide outline, so the hole can be round (hoops) or a rounded box (buttons). Pulse: the frame only.
 -- It has a whole-screen layer of its own, just under the notes: on a phone with a notch the notes' layer is cut to the
 -- safe area, and Roblox drew the hole far too wide there (Alan's Crash Course, 2026-12-24).
 local dimGui=Instance.new("ScreenGui");dimGui.Name="TutorialDim";dimGui.ResetOnSpawn=false;dimGui.ScreenInsets=Enum.ScreenInsets.None;dimGui.DisplayOrder=gui.DisplayOrder-1;dimGui.Parent=player.PlayerGui
 local hole=Instance.new("Frame");hole.Name="Dim";hole.BackgroundTransparency=1;hole.Visible=false;hole.Parent=dimGui
 local holeCorner=Instance.new("UICorner");holeCorner.Parent=hole
 local dimStroke=Instance.new("UIStroke");dimStroke.Color=Color3.new(0,0,0);dimStroke.Thickness=4000;dimStroke.Parent=hole
 -- Over a menu (the Hangar Tour, Alan 2026-10-21) only the spotlit button can be clicked: four see-through walls round
 -- the hole catch every other click; a look step gets one wall over everything (its Got it sits above the walls).
 -- A menu lesson covers the screen until its menu is open (Alan 2026-10-21: the Range flashed before the Hangar).
 local cover=Instance.new("Frame");cover.Name="Cover";cover.Size=UDim2.fromScale(1,1);cover.BorderSizePixel=0
 cover.BackgroundColor3=Color3.fromRGB(150,105,60);cover.ZIndex=0;cover.Visible=false;cover.Parent=gui -- PaperUI.screen's cork
 local walls={}
 for i=1,4 do
  local wall=Instance.new("TextButton");wall.Name="Block";wall.Text="";wall.BackgroundTransparency=1;wall.AutoButtonColor=false
  wall.ZIndex=0;wall.Visible=false;wall.Parent=gui;walls[i]=wall
 end
 local function block(on,low,high)
  local view=gui.AbsoluteSize
  local rects=not on and {} or low and {{0,0,view.X,low.Y},{0,high.Y,view.X,view.Y-high.Y},{0,low.Y,low.X,high.Y-low.Y},{high.X,low.Y,view.X-high.X,high.Y-low.Y}} or {{0,0,view.X,view.Y}}
  for i,wall in walls do
   local r=rects[i];wall.Visible=r~=nil
   if r then wall.Position=UDim2.fromOffset(r[1],r[2]);wall.Size=UDim2.fromOffset(math.max(0,r[3]),math.max(0,r[4])) end
  end
 end
 -- The frame (Alan's approved concept, assets/references/ui-concepts/attention-*.png): a crayon outline that
 -- stretches to any button (9-slice) or a crayon ring round a 3D target, crayon "look here" marks that pulse out
 -- round it, and for a 3D target a taped tag under it with what to do and how far.
 local Pieces=Art.tutorial
 local frame=Instance.new("ImageLabel");frame.Name="Frame";frame.BackgroundTransparency=1;frame.SliceCenter=FRAME_SLICE;frame.SliceScale=.6;frame.Visible=false;frame.Parent=gui
 local bursts={}
 for i,angle in BURST_ANGLES do
  local mark=Instance.new("ImageLabel");mark.Name="Burst";mark.Image=Pieces.burst;mark.BackgroundTransparency=1;mark.AnchorPoint=Vector2.new(.5,.5)
  mark.Size=UDim2.fromOffset(60,22);mark.Rotation=angle;mark.Visible=false;mark.Parent=gui;bursts[i]=mark
 end
 local tag=Instance.new("ImageLabel");tag.Name="Tag";tag.Image=Pieces.tag;tag.ScaleType=Enum.ScaleType.Slice;tag.SliceCenter=TAG_SLICE;tag.SliceScale=.45
 tag.BackgroundTransparency=1;tag.AnchorPoint=Vector2.new(.5,0);tag.Size=UDim2.fromOffset(300,76);tag.Visible=false;tag.Parent=gui
 local barFrame=frame:Clone();barFrame.Name="BarFrame";barFrame.Image=Pieces.frameBox;barFrame.ScaleType=Enum.ScaleType.Slice;barFrame.Parent=gui
 -- A 3D target's ring while the spotlight is on a bar (Lift bar + fan): no dim of its own, just the ring and tag.
 local targetRing=frame:Clone();targetRing.Name="TargetRing";targetRing.Image=Pieces.frameRing;targetRing.ScaleType=Enum.ScaleType.Stretch;targetRing.Parent=gui
 local tagText=PaperUI.words(tag,"Text","",0,0,300,76,36);tagText.Size=UDim2.fromScale(1,1);tagText.TextXAlignment=Enum.TextXAlignment.Center

 -- The goal note: sticky note near the top, lesson and step, the instruction, the key picture, the count.
 local note=Instance.new("ImageLabel");note.Name="Note";note.Image=Art.ingame.stickyWide;note.ScaleType=Enum.ScaleType.Fit;note.BackgroundTransparency=1
 -- The note sits just under where a match's clock would be (Alan 2026-10-19: higher, so INCOMING fits under it).
 note.AnchorPoint=Vector2.new(.5,0);note.Position=UDim2.fromScale(.5,.05);note.Size=UDim2.fromOffset(740,261);note.Rotation=-1;note.Visible=false;note.Parent=gui -- just under the top strip, out of the middle of the view
 local scale=Instance.new("UIScale");scale.Parent=note
 -- In the top middle's column (ScreenFit): under the top row (Menu button, match strip) and any news note.
 local ScreenFit=require(script.Parent.ScreenFit)
 ScreenFit.inColumn(note,3,false,true) -- on a phone: up in the top bar
 -- (Sets the note's scale too: it shrinks to fit a small phone's gap.)
 local function noteTop()
  local s=ScreenFit.scale(ScreenFit.NOTE);local x,y,fit=ScreenFit.place(note,s);scale.Scale=s*fit
  return UDim2.new(.5,x,0,y)
 end
 ScreenFit.watch(function() note.Position=noteTop() end)
 -- Everything on the note's paper at its own shape (740 x 261): the title left of the tape, the buttons above the
 -- bottom edge, clear of the peeled corner (Alan 2026-11-09: nothing hangs off its paper).
 local title=PaperUI.words(note,"Title","",30,48,270,28,24);title.TextColor3=Color3.fromRGB(150,60,40)
 local text=PaperUI.words(note,"Text","",30,76,500,90,30); -- (from under the title to the hint's line: three lines at full size)
 text.TextWrapped=true;text.TextYAlignment=Enum.TextYAlignment.Top;text.TextXAlignment=Enum.TextXAlignment.Left
 text.TextScaled=true -- a three-line step shrinks a little to fit; on a PC the box held two lines and dropped the third (seen 2026-12-19)
 local key=PaperUI.words(note,"Key","",556,86,100,44,26);key.TextXAlignment=Enum.TextXAlignment.Center;key.BackgroundTransparency=0;key.BackgroundColor3=Color3.fromRGB(250,250,245)
 Instance.new("UICorner",key).CornerRadius=UDim.new(0,8);local keyStroke=Instance.new("UIStroke");keyStroke.Thickness=3;keyStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;keyStroke.Parent=key
 local tick=PaperUI.words(note,"Tick","Done!",540,134,104,40,34);tick.TextColor3=Color3.fromRGB(40,150,60);tick.Visible=false
 local hint=PaperUI.words(note,"Hint","",30,166,600,24,22);hint.TextColor3=Color3.fromRGB(90,90,100)
 local gotIt=PaperUI.button(note,"GotIt",Art.mainmenu.strip.green or Art.mainmenu.strip.red,"Got it  [Space]",30,196,172,44,1,function() Tutorial.gotIt=true end,24)
 -- While the world is held for reading, a bar along the button drains to empty, then it lets go.
 local readBar=Instance.new("Frame");readBar.Name="ReadBar";readBar.BorderSizePixel=0;readBar.BackgroundColor3=Color3.fromRGB(35,35,35)
 readBar.BackgroundTransparency=.3;readBar.AnchorPoint=Vector2.new(0,1);readBar.Position=UDim2.new(0,8,1,-5);readBar.ZIndex=gotIt.ZIndex+2;readBar.Visible=false;readBar.Parent=gotIt
 local skip=PaperUI.button(note,"Skip",Art.mainmenu.strip.red,"Skip  [K]",300,196,172,44,-1,function() end,24) -- works like K: see skipPress
 local skipFill=Instance.new("Frame");skipFill.BackgroundColor3=Color3.new(1,1,1);skipFill.BackgroundTransparency=.5;skipFill.BorderSizePixel=0;skipFill.Size=UDim2.fromScale(0,1);skipFill.Parent=skip
 -- The note's shapes: drawn for a PC; on a phone (Alan 2026-10-28: the words were too small and the note covered the
 -- middle of the view) "wide" and short at the top or bottom, or "tall" at a side (ScreenFit.dodger moves it out of the
 -- way), bigger words both ways, no key names on the buttons; a hint takes the title's line (showHint).
 local textCap=Instance.new("UITextSizeConstraint",text);textCap.MaxTextSize=30 -- (PC: its drawn size; phones 40, in shape())
 local skipCap=Instance.new("UITextSizeConstraint",skip.Label);skipCap.MaxTextSize=30
 local notePieces={note=note,title=title,hint=hint,text=text,key=key,tick=tick,gotIt=gotIt,gotItLabel=gotIt.Label,skip=skip,skipLabel=skip.Label}
 local function at(x,y,w,h) return {Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h)} end
 local function with(t,more) for k,v in more do t[k]=v end;return t end
 local function button(x,y,w,h) return at(x+w/2,y+h/2,w,h) end -- (buttons sit by their middle)
 local SHAPES={
  -- (Buttons 96 tall: a 44-point tap at a phone's scale, ScreenCheck.)
  wide={note={Size=UDim2.fromOffset(860,200),Image=Art.ingame.stickyNote,ScaleType=Enum.ScaleType.Stretch},title=with(at(30,14,460,32),{TextSize=30}),hint=with(at(30,14,460,32),{TextSize=28}),
   text=with(at(30,48,610,144),{TextScaled=true}),key=with(at(500,8,130,38),{TextSize=26}),tick=with(at(480,150,150,44),{TextSize=36}),
   gotIt=button(660,4,180,96),gotItLabel={TextSize=30},skip=button(660,102,180,96),skipLabel={TextScaled=true}},
  tall={note={Size=UDim2.fromOffset(560,400),Image=Art.ingame.stickyNote,ScaleType=Enum.ScaleType.Stretch},title=with(at(30,20,500,34),{TextSize=30}),hint=with(at(30,20,500,34),{TextSize=28}),
   text=with(at(30,58,500,182),{TextScaled=true}),key=with(at(30,246,110,46),{TextSize=28}),tick=with(at(160,242,130,52),{TextSize=40}),
   gotIt=button(30,298,240,96),gotItLabel={TextSize=32},skip=button(290,298,240,96),skipLabel={TextScaled=true}},
 }
 -- The Crash Course's: a slim torn strip, on any screen.
 local LIVE=Vector2.new(940,156)
 local strip=Instance.new("Frame");strip.Name="Strip";strip.BackgroundTransparency=1;strip.Size=UDim2.fromOffset(LIVE.X,LIVE.Y);strip.ZIndex=0;strip.Visible=false;strip.Parent=note
 require(script.Parent.TornPaper).dress(strip,"cream",1)
 -- This screen stacks by global layers, and of two things on one layer the later one is on top: the paper lay over its own words and Skip
 -- (Alan 2026-12-24, a blank paper). So it goes on the layers under the words.
 for _,part in strip.Paper:GetChildren() do part.ZIndex=part.Name=="Shadow" and -2 or -1 end
 SHAPES.live={note={Size=UDim2.fromOffset(LIVE.X,LIVE.Y),Image="",ScaleType=Enum.ScaleType.Fit},title=with(at(38,14,460,32),{TextSize=27}),hint=with(at(38,14,460,32),{TextSize=27}),
  text=with(at(38,46,664,92),{TextScaled=true}),key=with(at(500,8,130,38),{TextSize=26}),tick=with(at(556,8,150,40),{TextSize=34}),
  gotIt=button(720,30,180,96),gotItLabel={TextSize=42},skip=button(722,30,180,96),skipLabel={TextScaled=true}}
 SHAPES.pc={}
 for name,props in SHAPES.wide do SHAPES.pc[name]={};for k in props do SHAPES.pc[name][k]=notePieces[name][k] end end
 local shapeNow="pc"
 local function shape(which)
  if which==shapeNow then return end
  shapeNow=which;for name,props in SHAPES[which] do PaperUI.set(notePieces[name],props) end
  textCap.MaxTextSize=which=="pc" and 30 or which=="live" and 42 or 40;strip.Visible=which=="live"
  text.TextYAlignment=which=="live" and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top
  skipCap.MaxTextSize=Touch.active() and 36 or 28;skip.Label.Text=Touch.active() and "Skip" or "Skip  [K]" -- (a phone's "(hold: all)" hung off the strip, 2026-12-26; holding still skips the lesson)
 end
 -- The hand (Hand) does each step first. On whatever has to be pressed, itself; with a mouse and keys, on a drawing on a slip at the
 -- left end of the Crash Course's note (under it, it lay over what is aimed at).
 local hand=Hand.new(gui,30)
 local HOW=Hand.TALL+44
 local how=Instance.new("Frame");how.Name="How";how.BackgroundTransparency=1;how.AnchorPoint=Vector2.new(1,0);how.Position=UDim2.fromOffset(14,0);how.Visible=false;how.Parent=note
 local lesson,teach=Hand.lesson(how,3);lesson.Position=UDim2.fromOffset(34,24)
 local howShown
 local function showHow(what,key)
  how.Visible=what~=nil
  if what and what~=howShown then
   how:SetAttribute("Paper",nil);how.Size=UDim2.fromOffset(Hand.WIDE[what]+68,HOW) -- (a new size: a new sheet)
   require(script.Parent.TornPaper).dress(how,"cream",2)
   for _,part in how.Paper:GetChildren() do part.ZIndex=part.Name=="Shadow" and -4 or -3 end
  end
  howShown=what or howShown;teach(what,key)
  -- (no room to the note's left, as in the Range: at its right end)
  local right=note.AbsolutePosition.X-gui.AbsolutePosition.X<how.AbsoluteSize.X
  how.AnchorPoint=Vector2.new(right and 0 or 1,0);how.Position=UDim2.new(right and 1 or 0,right and -14 or 14,0,0)
 end
 local function showHint(words) hint.Text=words;title.Visible=words=="" or not PaperUI.isPhone() end

 -- A short card in the middle: lesson finished or skipped, and how to come back (Alan: always tell them).
 -- The wide sticky note at its own shape (1024 x 361; paper 16-95% down, under the tape from 37-70% across down to 31%,
 -- the peeled corner right of 88% and below 62%). Everything sits on the paper, clear of the tape and the corner
 -- (Alan 2026-11-09). Phones: a bigger note for bigger words and taps.
 local CARD={pc={w=840,h=296,title={90,96,660,46,40},text={90,144,660,64,26},buttonY=240,buttonH=58,buttonX={285,555},one=420,size=28,x={754,58,48}},
  phone={w=1000,h=352,title={90,112,820,48,44},text={90,162,820,88,32},buttonY=292,buttonH=72,buttonX={330,670},one=500,size=36,x={900,70,64}}}
 local function cardLayout() return CARD[PaperUI.isPhone() and "phone" or "pc"] end
 local card=Instance.new("ImageLabel");card.Image=Art.ingame.stickyWide;card.ScaleType=Enum.ScaleType.Fit;card.BackgroundTransparency=1
 card.AnchorPoint=Vector2.new(.5,.5);card.Position=UDim2.fromScale(.5,.45);card.Size=UDim2.fromOffset(CARD.pc.w,CARD.pc.h);card.Visible=false;card.Parent=gui
 local cardScale=scale:Clone();cardScale.Parent=card
 ScreenFit.watch(function()cardScale.Scale=ScreenFit.scale(ScreenFit.NOTE) end)
 local t,x=CARD.pc.title,CARD.pc.text
 local cardTitle=PaperUI.loud(PaperUI.words(card,"Title","",t[1],t[2],t[3],t[4],t[5]));cardTitle.TextXAlignment=Enum.TextXAlignment.Center
 local cardText=PaperUI.words(card,"Text","You can replay any lesson: Tutorials, on the main menu.",x[1],x[2],x[3],x[4],x[5]);cardText.TextWrapped=true;cardText.TextXAlignment=Enum.TextXAlignment.Center
 cardText.TextScaled=true;local cardCap=Instance.new("UITextSizeConstraint",cardText);cardCap.MaxTextSize=x[5] -- (a long end line shrinks to fit)
 -- A strip button on the card, placed by its middle (mid) on the buttons' row, at the main menu strips' own shape.
 local function cardButton(parent,name,colour,label,mid,turn,callback)
  local l=cardLayout();local w=l.buttonH*3.9
  return PaperUI.button(parent,name,Art.mainmenu.strip[colour] or Art.mainmenu.strip.red,label,mid-w/2,l.buttonY-l.buttonH/2,w,l.buttonH,turn,callback,l.size)
 end
 -- The end card holds the plane still so the mouse can click (finish); either button lets it go first.
 local matchButton=cardButton(card,"Play","green","Go to a match",CARD.pc.buttonX[1],-1,function()
  card.Visible=false;Root.RoundAction:FireServer("lesson",{freeze=false});Root.RoundAction:FireServer("practiceDone")
 end)
 -- The lessons run in order (Flight School, Combat School, Hangar Tour): the next one is a click away.
 local nextButton=cardButton(card,"Next","green","Next lesson",CARD.pc.buttonX[2],1,function()
  card.Visible=false;Root.RoundAction:FireServer("lesson",{freeze=false});if Tutorial.nextKey then Tutorial.begin(Tutorial.nextKey) end
 end)
 -- A card with no buttons (the Hangar Tour's, in the Range) closes on a click or Space (Alan 2026-10-22), or by itself.
 local dismiss=Instance.new("TextButton");dismiss.Name="Dismiss";dismiss.Text="";dismiss.BackgroundTransparency=1;dismiss.Size=UDim2.fromScale(1,1);dismiss.ZIndex=5;dismiss.Visible=false;dismiss.Parent=card
 dismiss.Activated:Connect(function() card.Visible=false end)
 card:GetPropertyChangedSignal("Visible"):Connect(function() Root:SetAttribute("TutorialCard",card.Visible) end) -- (the Range's notes wait for it)
 -- ...and shows a green Close too (Alan 2026-10-28: "(tap to close)" in the words was easy to miss).
 local closeButton=cardButton(card,"Close","green","",CARD.pc.one,1,function() card.Visible=false end)
 Options.gotItLabel(closeButton.Label,"Close")
 -- This screen stacks by global layers, so its word and tap area go up with it (Alan's phone run 2026-10-28: on layer 1
 -- the word sat under the button, a blank paper).
 closeButton.ZIndex=6;closeButton.Label.ZIndex=6;closeButton.Hit.ZIndex=6;closeButton.Visible=false
 Input.InputBegan:Connect(function(input,processed) if not processed and card.Visible and dismiss.Visible and input.KeyCode==Options.keys.gotIt then card.Visible=false end end)

 -- A question card (Alan 2026-10-19): which lesson (the Tutorial button), or, the first time in the game, would
 -- you like the tutorial (most games ask once, can be skipped in one click, and say where to find it again).
 -- Lower than the end card: on the main menu it sat over the title (Alan 2026-11-09: nothing overlaps).
 local ask=card:Clone();ask.Name="Ask";ask.Position=UDim2.fromScale(.5,.52);ask.Parent=gui;ask.Visible=false
 for _,child in ask:GetChildren() do if child:IsA("GuiButton") then child:Destroy() end end
 -- A copy's words lose their crayon look's link to their text (it kept showing the end card's line): drawn again.
 for _,label in {ask.Title,ask.Text} do
  for _,copy in label:GetChildren() do if copy.Name:match("^Crayon") then copy:Destroy() end end
  PaperUI.crayon(label)
 end
 workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()ask.UIScale.Scale=scale.Scale end)
 -- Phones: the cards' small line was about 13 points, their buttons 30 tall (Alan 2026-10-28: make mobile good): a
 -- bigger card with bigger words and taps (ScreenCheck asks 44).
 local function cardPlace(button,mid)
  local l=cardLayout();local w=l.buttonH*3.9
  PaperUI.set(button,{Position=UDim2.fromOffset(mid,l.buttonY),Size=UDim2.fromOffset(w,l.buttonH)});button.Label.TextSize=l.size
 end
 PaperUI.onPhone(function(phone)
  local l=CARD[phone and "phone" or "pc"]
  for _,piece in {card,ask} do
   piece.Size=UDim2.fromOffset(l.w,l.h)
   piece.Title.Position,piece.Title.Size,piece.Title.TextSize=UDim2.fromOffset(l.title[1],l.title[2]),UDim2.fromOffset(l.title[3],l.title[4]),l.title[5]
   piece.Text.Position,piece.Text.Size,piece.Text.TextSize=UDim2.fromOffset(l.text[1],l.text[2]),UDim2.fromOffset(l.text[3],l.text[4]),l.text[5]
  end
  cardPlace(matchButton,l.buttonX[1]);cardPlace(nextButton,l.buttonX[2]);cardPlace(closeButton,l.one)
 end)
 local choices={}
 local function choose(title,words,options)
  ask.Title.Text,ask.Text.Text=title,words
  for _,button in choices do button:Destroy() end;table.clear(choices)
  local l=cardLayout()
  for i,option in options do
   table.insert(choices,cardButton(ask,"Choice"..i,option[3] or "green",option[1],#options==1 and l.one or l.buttonX[i],i==1 and -1 or 1,function() ask.Visible=false;option[2]() end))
  end
  -- The X: a little square of red torn paper in the note's top right corner, on the paper.
  local close=PaperUI.button(ask,"Close",Art.mainmenu.boxRed,"X",l.x[1],l.x[2],l.x[3],l.x[3],2,function() ask.Visible=false end,math.floor(l.x[3]*0.6))
  table.insert(choices,close)
  ask.Visible=true
 end
 Tutorial.closeAsk=function() ask.Visible=false end
 -- The Training board (the Tutorial button; Alan 2026-10-19, concept assets/references/ui-concepts/training-board-c.png):
 -- its own cork board floating over the game, the title on a taped sheet, each card a pinned sheet of coloured paper
 -- (name, line and doodle drawn on it) with a live Play strip under them (Replay, and a tick, once a lesson is finished:
 -- the tick is saved on the account). The Range is a card too but not a lesson (no tick). From a match, Play first
 -- says you'll leave it (the lesson runs on another server).
 local BoardArt=Art.trainingboard
 Tutorial.lessons={}
 -- A lesson beside a running match (OwnLesson: the Crash Course in its small map): on this screen the room is a lesson's until it ends.
 do
  local mine=false
  local function own()
   if player:GetAttribute("OwnLesson")~=nil then
    mine=true
    if not Root:GetAttribute("TutorialRoom") then Root:SetAttribute("TutorialRoom",true) end
   elseif mine then mine=false;Root:SetAttribute("TutorialRoom",Root:GetAttribute("DevTutorialRoom")==true or Root:GetAttribute("RoomClass")=="tutorial") end -- (what the room is now: somebody else's lesson may have ended meanwhile)
  end
  player:GetAttributeChangedSignal("OwnLesson"):Connect(own);Root:GetAttributeChangedSignal("TutorialRoom"):Connect(own);own()
 end
 Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile) if type(profile)=="table" and type(profile.lessons)=="table" then Tutorial.lessons=profile.lessons end end)
 -- Sheet positions measured from the concept (1920x1080 sheet).
 local CARDS={{key="flight",art="paperFlight",x=106,turn=-1},{key="combat",art="paperCombat",x=548,turn=1},
  {key="hangar",art="paperHangar",x=980,turn=-1.5},{key="range",art="paperRange",x=1414,turn=1.5}}
 local boardCover,boardSheet=PaperUI.screen(player.PlayerGui,"TrainingBoard",BoardArt.bg,.85)
 boardCover.BackgroundTransparency,boardCover.BackgroundColor3=.45,Color3.fromRGB(20,14,8) -- the game dims behind the board
 boardCover.Active=true -- (a tap on the board stops here: on a lesson's picture it pressed the main menu under it, 2026-12-20)
 boardCover.Parent.DisplayOrder=15 -- above the menus, under the lesson's own cards (Leave this match?)
 local pieces={PaperUI.image(boardSheet,"Title",BoardArt.title,365,80,1170,290,0)}
 local boardBefore=nil
 table.insert(pieces,PaperUI.button(boardSheet,"Back",BoardArt.stripRed,"Back",1555,135,270,170,0,function() boardCover.Visible=false end,72))
 local cards={}
 local function go(key)
  boardCover.Visible=false
  local before=boardBefore
  local function start() if before then before() end;Tutorial.begin(key) end
  if player:GetAttribute("InMatch") and not Root:GetAttribute("TutorialRoom") then
   choose("Leave this match?",key=="crash" and "The Crash Course takes about 2 minutes. Then you're back in this room." or "This runs in your own private room, so you'll leave this match. Your progress is saved.",
    {{"Go",start},{"Stay",function() end,"red"}})
  else start() end
 end
 for _,card in CARDS do
  local paper=PaperUI.image(boardSheet,"Card_"..card.key,BoardArt[card.art],card.x,378,420,600,card.turn);table.insert(pieces,paper)
  local tickMark=PaperUI.image(paper,"Tick",BoardArt.tick,297,332,110,100,-4);tickMark.Visible=false
  local whole=Instance.new("TextButton");whole.Name="Whole";whole.Text="";whole.BackgroundTransparency=1;whole.Size=UDim2.fromScale(1,1);whole.ZIndex=0;whole.Parent=paper -- the whole card starts its lesson, not only its Play
  whole.Activated:Connect(function() go(card.key) end)
  cards[card.key]={tick=tickMark,button=PaperUI.button(paper,"Play",BoardArt.stripGreen,"Play",38,443,355,115,0,function() go(card.key) end,80)}
  if PAID[card.key] then -- what finishing it pays, until it has
   local gift=Instance.new("Frame");gift.Name="Gift";gift.BackgroundTransparency=1;gift.Position,gift.Size,gift.Rotation=UDim2.fromOffset(60,372),UDim2.fromOffset(300,72),-2;gift.Parent=paper
   require(script.Parent.TornPaper).dress(gift,"tagGold",0)
   local words=PaperUI.loud(PaperUI.words(gift,"Words","+"..PaperUI.commas(LESSON_PAPER).." Paper",18,6,264,60,54));words.TextXAlignment=Enum.TextXAlignment.Center;words.ZIndex=3
   cards[card.key].line=gift
  end
 end
 -- The Crash Course (Alan 2026-12-24): its own paper in the board's free corner, the Sticker chest on it until it is won.
 do
  local paper=Instance.new("Frame");paper.Name="Card_crash";paper.BackgroundTransparency=1;paper.Position,paper.Size=UDim2.fromOffset(80,74),UDim2.fromOffset(290,284);paper.Rotation=-1.5;paper.Parent=boardSheet;table.insert(pieces,paper)
  require(script.Parent.TornPaper).dress(paper,"cream",0)
  local name=PaperUI.loud(PaperUI.words(paper,"Name","Crash Course",18,22,254,52,46));name.TextXAlignment=Enum.TextXAlignment.Center
  local chest=require(script.Parent.ChestArtwork).picture(PaperUI.image(paper,"Chest","",34,78,112,112),require(Root.Shared.LooksRules).chest(require(Root.Generated.Economy).crash_course.chest))
  local line=PaperUI.words(paper,"Line","Win\nthis!",160,84,110,100,44);line.TextWrapped=true
  local tickMark=PaperUI.image(paper,"Tick",BoardArt.tick,160,92,96,88,-4);tickMark.Visible=false
  local whole=Instance.new("TextButton");whole.Name="Whole";whole.Text="";whole.BackgroundTransparency=1;whole.Size=UDim2.fromScale(1,1);whole.ZIndex=0;whole.Parent=paper
  whole.Activated:Connect(function() go("crash") end)
  cards.crash={tick=tickMark,line=line,chest=chest,button=PaperUI.button(paper,"Play",BoardArt.stripGreen,"Play",30,198,230,68,0,function() go("crash") end,48)}
 end
 PaperUI.popIn(boardCover,pieces)
 function Tutorial.putAway() boardCover.Visible,ask.Visible=false,false end -- (the match ended under the board: MenuController)
 function Tutorial.choose(before)
  ask.Visible=false;boardBefore=before
  for key,card in cards do local done=Lessons[key]~=nil and Tutorial.lessons[key]==true;card.tick.Visible=done;card.button.Label.Text=done and "Replay" or "Play";if card.line then card.line.Visible=not done end end
  boardCover.Visible=true
  Audio.opened("board")
 end

 -- Slow motion (the Aiming lesson, Alan 2026-10-19): the server slows the plane and targets; this screen shows it.
 -- Colours soften and cool, the music slows, a whoosh, and a crayon tag says so. Off again with a quick whoosh.
 local slowLook=Instance.new("ColorCorrectionEffect");slowLook.Name="TutorialSlowMo";slowLook.Enabled=false;slowLook.Parent=game:GetService("Lighting")
 local slowTag=Instance.new("ImageLabel");slowTag.Name="SlowTag";slowTag.Image=Art.tutorial.tag;slowTag.ScaleType=Enum.ScaleType.Slice;slowTag.SliceCenter=TAG_SLICE;slowTag.SliceScale=.45
 slowTag.BackgroundTransparency=1;slowTag.AnchorPoint=Vector2.new(1,0);slowTag.Position=UDim2.new(1,-30,0,110);slowTag.Size=UDim2.fromOffset(220,52);slowTag.Rotation=3;slowTag.Visible=false;slowTag.Parent=gui
 -- Small, and on a phone tucked under Health and Lift (Alan 2026-10-28: it was big and in the way).
 -- The words keep their phone size (150 x 36) and the paper is a little bigger round them (Alan 2026-10-28: the words
 -- spilled past it; "like it's written on the piece of paper").
 PaperUI.phone(slowTag,{AnchorPoint=Vector2.new(0,0),Position=UDim2.fromOffset(8,150),Size=UDim2.fromOffset(200,60),Rotation=-2})
 local slowWords=PaperUI.words(slowTag,"Text","SLOW MOTION",0,0,220,52,26);slowWords.Size=UDim2.fromScale(1,1);slowWords.TextScaled=true;slowWords.TextXAlignment=Enum.TextXAlignment.Center
 slowWords.AnchorPoint,slowWords.Position=Vector2.new(.5,.5),UDim2.fromScale(.5,.5)
 PaperUI.phone(slowWords,{Size=UDim2.fromOffset(150,36)})
 local slowOn=false
 local function setSlow(on)
  if on==slowOn then return end
  slowOn=on;Audio.play(on and "slowDown" or "speedUp");Audio.slowMusic(on)
  slowLook.Enabled=true;slowTag.Visible=on
  game:GetService("TweenService"):Create(slowLook,TweenInfo.new(.6),{Saturation=on and -.45 or 0,Contrast=on and .08 or 0,TintColor=on and Color3.fromRGB(215,230,255) or Color3.new(1,1,1)}):Play()
 end
 -- The Aiming lesson's first target: a glowing star in clear air.
 local star=Instance.new("Part");star.Name="TutorialStar";star.Shape=Enum.PartType.Ball;star.Size=Vector3.one*12;star.Material=Enum.Material.Neon;star.Color=YELLOW
 star.Anchored,star.CanCollide,star.CanQuery,star.CanTouch,star.CastShadow=true,false,false,false,false

 -- The target glows through walls.
 local glowOutline=Instance.new("Highlight");glowOutline.Name="TutorialGlow";glowOutline.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
 glowOutline.OutlineColor=YELLOW;glowOutline.FillColor=YELLOW;glowOutline.FillTransparency=.75;glowOutline.Enabled=false;glowOutline.Parent=player.PlayerGui
 -- Flying the wrong way: a paper arrow by the aim circle points the way to turn (back if it's behind you).
 -- See-through and smaller than the line, which does the main pointing (Alan).
 local turnArrow=Instance.new("ImageLabel");turnArrow.Name="TurnArrow";turnArrow.Image=Pieces.arrow;turnArrow.BackgroundTransparency=1;turnArrow.ScaleType=Enum.ScaleType.Fit
 turnArrow.AnchorPoint=Vector2.new(.5,.5);turnArrow.Size=UDim2.fromOffset(130,82);turnArrow.Visible=false;turnArrow.Parent=gui
 -- The guide line: crayon dashes that crawl toward the target along a path you can really fly (the bots' air
 -- routes round the buildings when the straight way is blocked), so following it gets you there.
 local Routes=require(Root.Shared.AirRoutes)
 local Maps=require(Root.Shared.SmallMaps)
 local routes,routesOf=nil,nil
 local function airRoutes()
  local town=Crash.town();if player:GetAttribute("OwnLesson") and not town then return nil end -- (on its way)
  local room=town or workspace:FindFirstChild("Arena")
  if routesOf~=room then routes,routesOf=nil,room end
  if not routes and town then
   local cast=RaycastParams.new();cast.FilterType=Enum.RaycastFilterType.Include;cast.FilterDescendantsInstances=require(Root.Shared.Rooms).solid();cast.RespectCanCollide=true
   local points,course={},Maps[town:GetAttribute("Map")].course
   for _,list in {course.away,course.over,{course.start}} do for _,at in list do table.insert(points,town:GetAttribute("Turn")*Vector3.new(table.unpack(at))) end end
   routes=Routes.new({room=workspace.SmallTowns,cast=cast,boundsSize=town:GetAttribute("Room"),points=points})
  elseif not routes and room then
   local cast=RaycastParams.new();cast.FilterType=Enum.RaycastFilterType.Include;cast.FilterDescendantsInstances=require(Root.Shared.Rooms).solid();cast.RespectCanCollide=true
   local world=Gameplay.world
   routes=Routes.new({room=room,cast=cast,boundsSize=Vector3.new(world.width_studs,world.height_studs,world.depth_studs)})
  end
  return routes
 end
 local lineStart=Instance.new("Attachment");lineStart.Name="TutorialLine"
 local dots,lines={},{}
 local function lineTo(i)
  if not lines[i] then
   local dot=Instance.new("Attachment");dot.Parent=workspace.Terrain;dots[i]=dot
   local line=Instance.new("Beam");line.Name="TutorialGuide";line.Attachment0=i==1 and lineStart or dots[i-1];line.Attachment1=dot
   line.FaceCamera=true;line.Width0,line.Width1=LINE_WIDTH,LINE_WIDTH;line.Texture=Pieces.dash;line.TextureMode=Enum.TextureMode.Wrap;line.TextureLength=16
   line.TextureSpeed=DASH_SPEED;line.LightEmission=1;line.LightInfluence=0;line.Enabled=false;line.Parent=workspace.Terrain;lines[i]=line
  end
  return lines[i],dots[i]
 end
 local route,routeAt,routeFor={},0,nil

 -- Hoops: the Training Room's fixed course (TrainingCourse.luau, clear air checked by hand in Studio). All
 -- hoops show at once so the next one is already in view; the one to fly through now is bright, the rest pale.
 -- The last hoop sends you north with the west fan 90 degrees to your left and 450 studs of clear air ahead, so
 -- there's time to read the Lift note and turn (Alan: the old course aimed straight into the fan).
 local COURSE=Course.POINTS
 local hoops,lastLocal={},nil
 local function paint(model,now)
  for _,piece in model:GetChildren() do piece.Transparency=now and 0 or .55 end
 end
 local function clearHoop()
  local done=table.remove(hoops,1);if done then done.model:Destroy() end;lastLocal=nil
  if hoops[1] then paint(hoops[1].model,true) end
 end
 local function clearCourse() for _,h in hoops do h.model:Destroy() end;table.clear(hoops);lastLocal=nil end
 local function placeCourse(from)
  for i=from,#COURSE do
   local at=COURSE[i];local ahead=COURSE[i+1] or at+(at-COURSE[i-1])
   local spot=CFrame.lookAt(at,ahead)
   local model=Instance.new("Model");model.Name="TutorialHoop"
   -- 24 pieces laid end to end round the circle (each a little longer than its share, so there are no gaps).
   for k=1,HOOP_PIECES do
    local a=k/HOOP_PIECES*math.pi*2
    local piece=Instance.new("Part");piece.Anchored,piece.CanCollide,piece.CanQuery,piece.CanTouch=true,false,false,false
    piece.Size=Vector3.new(2*math.pi*HOOP_RADIUS/HOOP_PIECES*1.08,3.5,3);piece.Material=Enum.Material.SmoothPlastic;piece.Color=k%2==0 and Color3.fromRGB(235,60,50) or Color3.fromRGB(250,248,240) -- red and white paper, like the concept
    piece.CFrame=spot*CFrame.Angles(0,0,a)*CFrame.new(0,HOOP_RADIUS,0);piece.Parent=model
   end
   paint(model,i==from);model.Parent=workspace
   table.insert(hoops,{cframe=spot,model=model})
  end
 end

 -- Spotlight on GUI pieces found by name anywhere on screen; pulse = a HUD bar's own frame, no dim.
 local spotNames,pulseName=nil,nil
 -- A lesson that teaches a menu (lesson.screen: the Hangar Tour's HangarScreen) shows over it while it's open, and
 -- finds its buttons only on it, only if really on screen (the Hangar keeps its other page hidden, not removed).
 -- (Not while the pause menu sits on top of it: Esc over the Hangar keeps the Hangar showing underneath.)
 -- A step can be about another one (step.screen: the Crash Course's Settings).
 local function menuLayer()
  local step=Tutorial.lesson and Tutorial.lesson.steps[Tutorial.index]
  local screen=step and step.screen or Tutorial.lesson and Tutorial.lesson.screen
  local layer=screen and player.PlayerGui:FindFirstChild(screen)
  local cover=layer and layer:FindFirstChild("Cover")
  local pause=player.PlayerGui:FindFirstChild("PauseScreen")
  return cover and cover.Visible and not (pause and pause.Cover.Visible) and layer or nil
 end
 local function showing(item) -- the item's ScreenGui, if it's a piece really on screen
  if item:IsA("GuiObject") and item.Visible and item.AbsoluteSize.X>0 and not (item.Parent:IsA("GuiObject") and not item.Parent.Visible) then
   -- (the HUD's bars come twice, a PC's and a touch screen's: only the one showing counts)
   local layer=item:FindFirstAncestorWhichIsA("ScreenGui");if layer and layer.Enabled and layer~=gui then return layer end
  end
 end
 local found={} -- name -> the piece last found (walking all of PlayerGui every frame is slow)
 local function findGui(name)
  name=Touch.active() and PHONE_NAMES[name] or name -- a phone has round buttons where a PC has HUD rows
  local layer=menuLayer()
  if layer then
   local item=layer:FindFirstChild(name,true)
   local up=item
   while up and up:IsA("GuiObject") do if not up.Visible then return end;up=up.Parent end
   if item and item:IsA("GuiObject") and item.AbsoluteSize.X>0 then return item,layer end
   return
  end
  local last=found[name]
  local shownOn=last and last:IsDescendantOf(player.PlayerGui) and showing(last)
  if shownOn then return last,shownOn end
  for _,item in player.PlayerGui:GetDescendants() do
   local on=item.Name==name and showing(item)
   if on then found[name]=item;return item,on end
  end
 end
 local function box(names)
  local low,high
  for _,name in names do
   local item=findGui(name)
   if item then
    -- Absolute positions are screen-wide; this layer's own offsets start at its corner (under the top bar or not).
    -- Paper buttons have see-through margins above and below the art: frame the paper, not the whole box. Their
    -- ends reach the sides, so only a sliver comes off there (Alan: the desk card's strips were cut off).
    local trim=item:IsA("ImageButton") and item.AbsoluteSize*Vector2.new(.02,.1) or Vector2.zero
    local a=item.AbsolutePosition-gui.AbsolutePosition+trim;local b=a+item.AbsoluteSize-trim*2
    low=low and Vector2.new(math.min(low.X,a.X),math.min(low.Y,a.Y)) or a
    high=high and Vector2.new(math.max(high.X,b.X),math.max(high.Y,b.Y)) or b
   end
  end
  return low,high
 end
 -- When a step is done the spotlight fades out at once (Alan: it lingered after LAUNCH was clicked).
 -- `dim` is how dark the rest of the screen gets (nil = no dim, just the frame); `round` makes the hole a circle;
 -- `words` puts the tag under it.
 local spotAlpha,last=0,nil
 local function placeTag(center,high,words,transparency)
  local clock=os.clock()
  local small=PaperUI.isPhone() and .7 or 1
  tagText.Text=words;tag.Size=UDim2.fromOffset(math.max(210,#words*17+70)*small,76*small);tagText.TextSize=36*small;tag.Visible=true
  -- Under the thing, or over it, or beside it: the first place on the screen that is clear of the note and of the three bars
  -- (2026-12-30: it lay on the Lift bar the lesson was about, and on the note's words). Nowhere clear: no tag.
  local view,size=gui.AbsoluteSize,tag.AbsoluteSize
  local side=math.min(size.X/2+8,view.X/2);local half=high-center
  local barLow,barHigh=box(BARS);local noteLow=note.AbsolutePosition-gui.AbsolutePosition
  local function hits(at,low2,high2) return at.X-size.X/2<high2.X and at.X+size.X/2>low2.X and at.Y<high2.Y and at.Y+size.Y>low2.Y end
  local place
  for _,at in {Vector2.new(center.X,high.Y+10),Vector2.new(center.X,center.Y-half.Y-10-size.Y),Vector2.new(high.X+10+size.X/2,center.Y-size.Y/2),Vector2.new(center.X-half.X-10-size.X/2,center.Y-size.Y/2)} do
   at=Vector2.new(math.clamp(at.X,side,view.X-side),at.Y)
   if at.Y>6 and at.Y+size.Y<view.Y-6 and not (note.Visible and hits(at,noteLow,noteLow+note.AbsoluteSize)) and not (barLow and hits(at,barLow,barHigh)) then place=at;break end
  end
  if not place then tag.Visible=false;return end
  tag.Position=UDim2.fromOffset(place.X,place.Y+math.sin(clock*3)*4);tag.Rotation=-2+math.sin(clock*1.7)*1.5
  tag.ImageTransparency=transparency;tagText.TextTransparency=transparency
 end
 -- `soft`: a HUD piece you must still see through (the crosshair, Alan 2026-10-19: the bold frame hid it): a thin,
 -- see-through frame close round it, no dim and no marks.
 local function drawSpot(low,high,dim,round,words,dt,soft)
  if low then spotAlpha,last=1,{low,high,dim,round,words,soft}
  elseif spotAlpha>0 then spotAlpha=math.max(0,spotAlpha-dt/.25);if spotAlpha>0 then low,high,dim,round,words,soft=table.unpack(last) end end
  local fade=function(t) return 1-(1-t)*spotAlpha end
  frame.Visible=low~=nil;hole.Visible=dim~=nil and low~=nil;tag.Visible=low~=nil and words~=nil
  for _,mark in bursts do mark.Visible=low~=nil and not soft end
  if not low then return end
  -- Alive, to catch the eye: the frame breathes and wobbles, the marks pulse outward, the dim deepens and lifts.
  local clock=os.clock();local beat=(math.sin(clock*5)+1)/2
  -- A box frame stays fully outside what it frames even at its smallest (Alan: it covered the bar's words).
  local grow=soft and 10+beat*3 or (round and 6 or FRAME_OUTSET)+beat*8
  frame.SliceScale=soft and SOFT_SLICE or .6
  low-=Vector2.new(grow,grow);high+=Vector2.new(grow,grow)
  local center,half=(low+high)/2,(high-low)/2
  holeCorner.CornerRadius=round and UDim.new(.5,0) or UDim.new(0,14)
  frame.Image=round and Pieces.frameRing or Pieces.frameBox;frame.ScaleType=round and Enum.ScaleType.Stretch or Enum.ScaleType.Slice
  frame.Position=UDim2.fromOffset(low.X,low.Y);frame.Size=UDim2.fromOffset(high.X-low.X,high.Y-low.Y)
  frame.Rotation=round and math.sin(clock*2.3)*1.5 or 0;frame.ImageTransparency=fade(soft and SOFT_SEE_THROUGH or 0)
  local shift=gui.AbsolutePosition-dimGui.AbsolutePosition;hole.Position=UDim2.fromOffset(low.X+shift.X,low.Y+shift.Y);hole.Size=frame.Size
  for i,mark in bursts do
   local angle=math.rad(BURST_ANGLES[i]);local out=24+beat*16
   local at=center+Vector2.new(math.cos(angle)*(half.X+out),math.sin(angle)*(half.Y+out))
   mark.Position=UDim2.fromOffset(at.X,at.Y);mark.ImageTransparency=fade(beat*.3)
  end
  if words then placeTag(center,high,words,fade(0)) end
  if dim then dimStroke.Transparency=fade(dim+beat*.18) end
 end

 -- A 3D target: its glow, the guide line along a flyable path, the dim hole and tag round it when it's on screen,
 -- and the big arrow when it isn't. Returns the hole's box (in this layer's pixels) and the tag's words, or nil.
 local marked=nil
 local lost={} -- away (seconds the wrong way), at (the target), best and since (nearest so far, when), piped (nudged since when), said (when the note said so)
 local function herd(body,way,distance,dt)
  local now=os.clock()
  local moved=lost.at and (marked.position-lost.at).Magnitude or math.huge
  if moved>60 then lost={away=0,best=distance,since=now} elseif moved>.05 or distance<lost.best-15 then lost.best,lost.since,lost.moving=distance,now,moved>.05 end
  lost.at=marked.position
  if distance<(lost.moving and LOST_NEAR_MOVING or LOST_NEAR) then lost.piped,lost.away,lost.since=nil,0,now;return nil end
  local off=math.deg(math.acos(math.clamp(way:Dot(body.CFrame.LookVector),-1,1)))
  lost.away=off>LOST_DEGREES and lost.away+dt or math.max(0,lost.away-dt*2)
  if lost.piped then
   if off<LOST_FOUND then lost.piped,lost.away,lost.best,lost.since=nil,0,distance,now end
  elseif off>LOST_FOUND and (lost.away>LOST_SECONDS or now-lost.since>LOST_STILL) then lost.piped,lost.said=now,now end
  return lost.piped and way or nil
 end
 local function drawMarker(body,dt)
  glowOutline.Adornee=marked and marked.instance;glowOutline.Enabled=marked~=nil and marked.instance~=nil
  turnArrow.Visible=false
  local shown=0
  if marked and body then
   -- Re-plan the path a few times a second (and at once for a new target).
   if routeFor~=marked.position or os.clock()-routeAt>ROUTE_SECONDS then
    routeFor,routeAt=marked.position,os.clock()
    local paths=airRoutes()
    route=(not paths or paths:clear(body.Position,marked.position,12)) and {marked.position} or paths:path(body.Position,marked.position,body.CFrame.LookVector)
    if route[#route]~=marked.position then table.insert(route,marked.position) end
   end
   -- (A turn already flown stayed the way to go until the next plan, so the line and the nudge pulled back to it.)
   if #route>1 and (route[1]-body.Position).Magnitude<CORNER_STUDS then
    local paths=airRoutes();if not paths or paths:clear(body.Position,route[2],12) then table.remove(route,1) end
   end
   if (marked.position-body.Position).Magnitude>LINE_HIDE_STUDS then
    -- A smooth curve (Catmull-Rom) through the plane and the path's turns, starting straight at the first turn.
    local points={body.Position};for _,point in route do table.insert(points,point) end
    lineStart.Parent=body
    for i=1,#points-1 do
     local p1,p2=points[i],points[i+1]
     local p0=points[i-1] or p1-(p2-p1)
     local p3=points[i+2] or p2+(p2-p1)
     for k=1,math.max(1,math.ceil((p2-p1).Magnitude/LINE_STEP_STUDS)) do
      if shown>=LINE_PIECES then break end
      local t=k/math.max(1,math.ceil((p2-p1).Magnitude/LINE_STEP_STUDS))
      local point=.5*((2*p1)+(p2-p0)*t+(2*p0-5*p1+4*p2-p3)*t*t+(3*p1-p0-3*p2+p3)*t*t*t)
      shown+=1;local line,dot=lineTo(shown);dot.WorldPosition=point;line.Enabled=true
     end
    end
   end
  end
  for i=shown+1,#lines do lines[i].Enabled=false end
  if not marked and body and dt then
   local town=Crash.town()
   local out=body.Position-(town and town:GetAttribute("Middle") or MIDDLE)
   local roomy=town and town:GetAttribute("Room")/2-Vector3.new(170,60,170) or ROOMY
   if math.abs(out.X)>roomy.X or math.abs(out.Y)>roomy.Y or math.abs(out.Z)>roomy.Z then Flying.herd=-out.Unit end
  end
  if not marked then return end
  local camera=workspace.CurrentCamera
  local distance=body and math.floor((marked.position-body.Position).Magnitude) or 0
  local point,onScreen=camera:WorldToViewportPoint(marked.position)
  local view=camera.ViewportSize
  local nextPoint=route[1] or marked.position
  if body and dt and not marked.free then local way=(nextPoint-body.Position).Unit;Flying.herd=marked.steer and way or herd(body,way,distance,dt) end
  if body and (nextPoint-body.Position).Unit:Dot(body.CFrame.LookVector)<math.cos(math.rad(WRONG_WAY_DEGREES)) then
   -- The way to go, seen from the camera, flattened onto the screen; straight behind = turn right.
   local way=camera.CFrame:VectorToObjectSpace((nextPoint-body.Position).Unit)
   local flat=Vector2.new(way.X,-way.Y);if flat.Magnitude<.15 then flat=Vector2.new(1,0) end
   flat=flat.Unit
   local at=view/2+flat*(TURN_ARROW_REACH+math.sin(os.clock()*5)*10)
   -- Under the lesson's note, never on its words (a phone's screen is short: smaller there too, 2026-12-24).
   local small=math.clamp(view.Y/700,.6,1);turnArrow.Size=UDim2.fromOffset(130*small,82*small)
   local top=note.AbsolutePosition-gui.AbsolutePosition;local foot=top.Y+note.AbsoluteSize.Y
   if note.Visible and foot<view.Y/2 and at.X>top.X-65*small and at.X<top.X+note.AbsoluteSize.X+65*small then at=Vector2.new(at.X,math.max(at.Y,foot+62*small)) end
   turnArrow.Position=UDim2.fromOffset(at.X,at.Y);turnArrow.Rotation=math.deg(math.atan2(flat.Y,flat.X));turnArrow.ImageTransparency=.3;turnArrow.Visible=true
  end
  if not onScreen then return end
  -- Hole size: the target's radius seen from here, never smaller than a thumb nor bigger than a big part of the screen.
  local across=marked.radius*view.Y/(2*point.Z*math.tan(math.rad(camera.FieldOfView)/2))
  local half=math.clamp(across,MIN_HOLE_PIXELS,view.Y*MAX_HOLE_SHARE)
  local center=Vector2.new(point.X,point.Y) -- viewport pixels = this layer's pixels (it ignores the top bar)
  return center-Vector2.new(half,half),center+Vector2.new(half,half),string.format("%s %d",marked.text,distance)
 end

 local bolts=workspace:FindFirstChild("SpeedPickups")
 local ctx={data={},dt=0}
 -- marker(where, words, how big round it is, the thing to make glow, steer: help them there the whole way, not only when lost)
 ctx.marker=function(position,words,radius,instance,steer) marked={position=position,text=words,radius=radius or 20,instance=instance,steer=steer} end
 local clicked,hooked={},{}
 ctx.spotlight=function(...)
  spotNames={...}
  for _,name in spotNames do
   local item=findGui(name)
   if item and item:IsA("GuiButton") and not hooked[item] then hooked[item]=true;item.Activated:Connect(function() clicked[name]=true end);item:GetAttributeChangedSignal("Pressed"):Connect(function() clicked[name]=true end) end -- (Pressed: PaperUI.onPress)
  end
 end
 ctx.clicked=function(name) return clicked[name]==true end
 local softSpot,softTag=false,nil
 ctx.softSpot=function(...) ctx.spotlight(...);softSpot=true end
 ctx.softTag=function(words) softTag=words end -- a tag under the soft frame ("AIM HERE")
 ctx.pulse=function(name) pulseName=name end
 -- For the Crash Course: the fans, and the hangar's own buttons.
 ctx.fan,ctx.inFan=Lessons.nearestFan,Lessons.inFan
 ctx.menuOpen=function() return menuLayer()~=nil end
 local dingAt=0
 ctx.ding=function() dingAt=os.clock();Audio.play(Tutorial.lesson and Tutorial.lesson.ding or "ding") end
 -- The hoop to fly through now (the course is laid out the first time): its CFrame and its model.
 ctx.hoop=function() if not hoops[1] then placeCourse(1) end;return hoops[1].cframe,hoops[1].model end
 ctx.clearHoop=clearHoop
 ctx.passedHoop=function()
  if not hoops[1] or not ctx.body then return false end
  local now=hoops[1].cframe:PointToObjectSpace(ctx.body.Position);local before=lastLocal;lastLocal=now
  if not before or (before.Z<0)==(now.Z<0) then return false end
  local t=before.Z/(before.Z-now.Z);local cross=before:Lerp(now,t)
  return Vector2.new(cross.X,cross.Y).Magnitude<=HOOP_RADIUS
 end
 -- The lesson's server side (RoundRuntime:lesson): targets, the Pal, slow motion, a repair.
 ctx.player=player
 ctx.lesson=function(cmd) if cmd.slow~=nil then setSlow(cmd.slow==true) end;Root.RoundAction:FireServer("lesson",cmd) end
 -- Practice target planes still in the air, nearest first.
 ctx.targets=function()
  local list={}
  for _,model in workspace.Planes:GetChildren() do
   local root=model:FindFirstChild("Root")
   if root and model:GetAttribute("DrillOf")==player.UserId and model:GetAttribute("State")=="FLYING" then table.insert(list,model) end
  end
  if ctx.body then table.sort(list,function(a,b) return (a.Root.Position-ctx.body.Position).Magnitude<(b.Root.Position-ctx.body.Position).Magnitude end) end
  return list
 end
 -- Counts the server keeps on the player (DrillDown, PalFolds, PalEraserMisses, EraserHits...).
 ctx.count=function(name) return player:GetAttribute(name) or 0 end
 ctx.pal=function()
  local model=workspace.Planes:FindFirstChild(player:GetAttribute("TutorialFoe") or "")
  return model and model:GetAttribute("State")=="FLYING" and model or nil
 end
 ctx.star=function(position) star.Position=position;star.Parent=workspace;return star end
 -- The nearest one when first asked, and that same one until it is taken: the nearest changed as the plane turned, and the way with it (Alan 2026-12-24).
 local boltNow=nil
 ctx.nearestBolt=function(position)
  bolts=bolts or workspace:FindFirstChild("SpeedPickups");if not bolts then return nil end
  local best,distance=nil,math.huge;local now=workspace:GetServerTimeNow()
  if boltNow and boltNow.Parent==bolts and (boltNow:GetAttribute("ReadyAt") or 0)<=now then return boltNow end
  for _,bolt in bolts:GetChildren() do
   if bolt:IsA("BasePart") and (bolt:GetAttribute("ReadyAt") or 0)<=now then local d=(bolt.Position-position).Magnitude;if d<distance then best,distance=bolt,d end end
  end
  boltNow=best
  return best
 end

 local stepStarted,doneAt,holdK,relaunchAsked=0,nil,nil,0
 local crashedAt,crashes=nil,0
 -- Read, then act (Alan 2026-10-19: "it gives the player time to read and then act"): every step that starts in the
 -- air first holds the world still (RoundRuntime:lesson freeze) with its note up, until Go (Space). A "look" step
 -- (gotIt) is all reading: its Got it lets the world go and finishes it. `reading`: nil, "waiting" (not flying yet), true.
 -- It lets go by itself after READ_SECONDS with a countdown on the button (Alan: don't make them press anything);
 -- Space still goes early.
 local reading,readingAt=nil,0
 local function leaveStep() local step=Tutorial.lesson and Tutorial.lesson.steps[Tutorial.index];if step and step.leave and ctx.data then step.leave(ctx) end end
 local function startStep(index)
  leaveStep()
  Tutorial.index=index;require(script.Parent.Report).lesson(Tutorial.lesson.reportAs or Tutorial.lessonKey,index+(Tutorial.lesson.before or 0));ctx.data={};table.clear(clicked);stepStarted=os.clock();doneAt=nil;tick.Visible=false;Tutorial.gotIt=false;Tutorial.skipStep=false
  clearCourse();star.Parent=nil;crashes=0;reading="waiting";Root:SetAttribute("LessonMechanic",nil)
  if Tutorial.lesson.screen or Tutorial.lesson.live then reading=nil end -- (live: the Crash Course never holds the world still) -- a menu lesson has nothing in the air to hold still
  if index==1 and not Tutorial.lesson.here then airRoutes() end -- plan the room's air routes once, while the plane still sits on the desk
  local step=Tutorial.lesson.steps[index]
  lost={};boltNow=nil
  if step and step.enter then step.enter(ctx) end
 end
 local function close()
  leaveStep();Tutorial.active=false;Root:SetAttribute("TutorialOpen",false);clearCourse();note.Visible=false;star.Parent=nil;reading=nil;Root:SetAttribute("LessonMechanic",nil)
  if not Tutorial.lesson.here then ctx.lesson({freeze=false,slow=false,drill=false,pal=false}) end
 end
 Tutorial.close=close
 -- Menu > Leave during a lesson: end it with no end card and back to the menu. (Only withdrawing the plane used to
 -- leave the lesson running, and it kept asking for a new plane: Alan 2026-10-19, "it keeps pulling me back".)
 function Tutorial.quit()
  if not Tutorial.active then return false end
  require(script.Parent.Report).lessonQuit("menu")
  close()
  if Tutorial.lesson.here then return false end -- (it runs in a match: leaving that is the menu's own)
  Root.RoundAction:FireServer("practiceDone","menu");return true
 end
 local function finish(skipped)
  local lesson=Tutorial.lesson
  if not skipped and lesson.thenKey then leaveStep();Tutorial.index=0;Tutorial.begin(lesson.thenKey);return end -- (its second half)
  -- The Crash Course's end: no card, straight to a match, and its chest at the desk there (Alan 2026-12-29).
  if not skipped and lesson.prize and not Tutorial.lessons.crash and Tutorial.onPrize then
   leaveStep();note.Visible=false;Tutorial.active=false;drawMarker();drawSpot(nil,nil,nil,false,nil,1);barFrame.Visible=false;targetRing.Visible=false
   Audio.play("finish");require(script.Parent.Report).lesson(nil);Root.RoundAction:FireServer("lessonDone","crash")
   Tutorial.lessons.crash=true
   task.spawn(function()
    if not Root:GetAttribute("DevTutorialRoom") then Tutorial.wonPrize(10) end -- (a practice room of its own: saved before the move)
    Root:SetAttribute("TutorialOpen",false);Root.RoundAction:FireServer("practiceDone")
    Tutorial.onPrize()
   end)
   return
  end
  close()
  Audio.play("finish")
  if lesson.here then -- (no card: back at the desk)
   if skipped then require(script.Parent.Report).lessonQuit("skipped") else require(script.Parent.Report).lesson(nil) end
   if Tutorial.onBuilt then Tutorial.onBuilt(skipped) end
   return
  end
  if skipped then require(script.Parent.Report).lessonQuit("skipped") else require(script.Parent.Report).lesson(nil) end -- (telemetry: where lessons are given up)
  if lesson.back and not skipped then Tutorial.lessons[Tutorial.lessonKey]=true;Root.RoundAction:FireServer("lessonDone",Tutorial.lessonKey) end -- (the first desk's quick lesson: straight to the match, the rest is offered after it)
  if lesson.thenKey or lesson.prize or lesson.back then Root.RoundAction:FireServer("practiceDone");return end -- (the Crash Course skipped, or flown again: no card either)
  local paid=not skipped and PAID[Tutorial.lessonKey] and not Tutorial.lessons[Tutorial.lessonKey]
  if not skipped then Tutorial.lessons[Tutorial.lessonKey]=true;Root.RoundAction:FireServer("lessonDone",Tutorial.lessonKey) end -- its tick on the Training board
  cardTitle.Text=skipped and "Lesson skipped" or Tutorial.lesson.doneTitle or (Tutorial.lesson.name.." done!")
  cardText.Text=(paid and "+"..PaperUI.commas(LESSON_PAPER).." Paper is yours! " or "")..(Tutorial.lesson.doneText or "You can replay any lesson: Tutorials, on the main menu.")
  Tutorial.nextKey=Tutorial.lesson.next
  nextButton.Visible=Tutorial.nextKey~=nil;nextButton.Label.Text=Tutorial.nextKey and "Next: "..Lessons[Tutorial.nextKey].name or ""
  local l=cardLayout()
  cardPlace(matchButton,Tutorial.nextKey and l.buttonX[1] or l.one)
  card.Visible=true
  -- The Hangar Tour ends in the Range, which carries on as the Range (lesson.stay). The mouse aims there, so the card
  -- has no buttons and goes by itself.
  local stay=Tutorial.lesson.stay
  matchButton.Visible,dismiss.Visible,closeButton.Visible=stay==nil,stay~=nil,stay~=nil
  -- The words end above the buttons' row; the Hangar Tour's long end line shrinks to fit (its Close button sat on the
  -- third line: seen 2026-12-19).
  cardText.Size=UDim2.fromOffset(l.text[3],l.text[4]);cardCap.MaxTextSize=l.text[5]
  if stay then nextButton.Visible=false;Tutorial.begin(stay,true);task.delay(7,function() card.Visible=false end);return end
  -- Finished or skipped in the air: everything holds still and the mouse is free to pick a button (Alan 2026-10-22).
  -- (A skip used to go straight on to a match, so "Next: Hangar Tour" opened a match: Alan's phone run 2026-10-28.)
  if ctx.state=="FLYING" then ctx.lesson({freeze=true}) end
 end
 Input.InputBegan:Connect(function(input,processed)
  if processed or not Tutorial.active then return end
  if input.KeyCode==Options.keys.gotIt then Tutorial.gotIt=true
  elseif input.KeyCode==Enum.KeyCode.Return then clicked.Launch=true
  elseif input.KeyCode==Enum.KeyCode.K then holdK=os.clock() end
 end)
 -- The Skip button works like K (phones have no K): a tap skips the step, held for HOLD_SKIP_SECONDS the whole lesson.
 local skipPress
 for _,target in {skip,skip.Hit} do -- (Hit: its phone tap area, PaperUI.button)
  target.InputBegan:Connect(function(input)
   if Tutorial.active and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then skipPress=input;holdK=os.clock() end
  end)
 end
 Input.InputEnded:Connect(function(input)
  if (input.KeyCode==Enum.KeyCode.K or input==skipPress) and holdK then
   if os.clock()-holdK<HOLD_SKIP_SECONDS and Tutorial.active then Tutorial.skipStep=true end
   holdK,skipPress=nil,nil
  end
 end)

 -- The tutorial's own room (a new player's first join, or a replay) starts Flight School by itself, once.
 local function autoStart()
  if (Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("DevTutorialRoom") and not player:GetAttribute("OwnLesson") or Tutorial.arriving) and not Tutorial.autoStarted and not Tutorial.active then
   Tutorial.autoStarted=true;task.delay(Tutorial.arriving and 0 or 1,function() Tutorial.begin(Tutorial.arrivingLesson or player:GetAttribute("StartLesson")) end)
  end
 end
 Root:GetAttributeChangedSignal("TutorialRoom"):Connect(autoStart);autoStart()
 -- Studio test hook: set DevLesson (flight, aim, combat) on ReplicatedStorage.FlyFightPaper to open that lesson.
 if RunService:IsStudio() then Root:GetAttributeChangedSignal("DevLesson"):Connect(function() Tutorial.begin(Root:GetAttribute("DevLesson")) end) end

 -- Over a menu the note sits bottom right (the Hangar's Save corner: clear of the cards, the plane and the bars, Alan
 -- 2026-10-21: it hid the gear cards' names), and moves out of the spotlight's way: top middle, bottom middle, corners.
 local NOTE_SPOTS={{1,1},{.5,0},{.5,1},{1,0},{0,0},{0,1}}
 -- In the air the note keeps out of the way of what the step is about (ScreenFit.dodger, Alan 2026-10-28).
 local dodge=ScreenFit.dodger(note)
 local function placeNote(menu,low,high,boxes,dt)
  note.AnchorPoint=Vector2.new(.5,0)
  local live=Tutorial.lesson.live;local phone=PaperUI.isPhone() and not live;local home=live and "live" or phone and "wide" or "pc"
  if not menu then
   local s=ScreenFit.scale(ScreenFit.NOTE);local x,y,fit=ScreenFit.place(note,s,SHAPES[home].note.Size.X.Offset)
   local function size(spot)
    local v=SHAPES[phone and (spot=="left" or spot=="right") and "tall" or home].note.Size
    return Vector2.new(v.X.Offset,v.Y.Offset)*s*(spot=="home" and fit or 1)
   end
   local px,py,turn,spot,f=dodge(Vector2.new(gui.AbsoluteSize.X/2+x,y),size,Tutorial.lessonKey..Tutorial.index,boxes,-1,dt)
   shape(phone and (spot=="left" or spot=="right") and "tall" or home)
   scale.Scale=s*(spot=="home" and fit or f);note.Position=UDim2.fromOffset(px,py);note.Rotation=turn
   return
  end
  shape(home);note.Rotation=-1
  scale.Scale=ScreenFit.scale(ScreenFit.NOTE)
  low,high=low or Vector2.new(-1e4,-1e4),high or Vector2.new(-1e4,-1e4)
  -- Corners hug the screen's sides; the note may cover the frame's outer edge, never the hole.
  local view=gui.AbsoluteSize;local w,h=note.Size.X.Offset*scale.Scale,note.Size.Y.Offset*scale.Scale;local m=view.Y*.05;local side=20;local pad=FRAME_OUTSET/2
  -- The Crash Course's, in the Hangar: under the plane, over the two buttons not pressed there; it covered the cards' words (2026-12-30).
  if Tutorial.lesson.live then
   local x,y=PaperUI.isPhone() and w/2+view.X*.015 or view.X/2-230*view.Y/1080,view.Y*.975-h
   if x-w/2>0 and (x+w/2<low.X-pad or x-w/2>high.X+pad or y+h<low.Y-pad or y>high.Y+pad) then note.Position=UDim2.fromOffset(x,y);return end
  end
  for _,spot in NOTE_SPOTS do
   local x=spot[1]==.5 and view.X/2 or spot[1]==1 and view.X-side-w/2 or side+w/2
   local y=spot[2]==0 and m or view.Y-m-h
   if Tutorial.lesson.here and spot[1]==.5 and spot[2]==0 and not PaperUI.isPhone() then x,y=view.X*.345,view.Y*.15 end -- (under the Paper count, which goes down: BuildLesson)
   if x+w/2<low.X-pad or x-w/2>high.X+pad or y+h<low.Y-pad or y>high.Y+pad then note.Position=UDim2.fromOffset(x,y);return end
  end
  note.Position=noteTop()
 end
 RunService.RenderStepped:Connect(function(dt)
  marked,spotNames,pulseName,softSpot,softTag=nil,nil,nil,false,nil
  Flying.herd=nil
  block(false);cover.Visible=false
  local menu=Tutorial.active and menuLayer()~=nil
  -- A menu open over the lesson (Esc) is what the player is looking at: no dim, spotlight or note on top of it (Alan 2026-10-19),
  -- unless it's the menu the lesson teaches.
  local overlay=Root:GetAttribute("OverlayOpen") and not menu
  -- Moving to the tutorial room (live): the lesson waits for the new room (Alan 2026-10-28: "Tap LAUNCH" showed on
  -- the menu for the 3 s the save took).
  if not Tutorial.active or overlay or player:GetAttribute("Routing") then hand.hide();Touch.shown.lesson=nil;note.Visible=false;barFrame.Visible=false;targetRing.Visible=false;drawMarker();drawSpot(nil,nil,nil,false,nil,dt);CourseChest.step(nil);return end
  local here=Tutorial.lesson.here
  if here and (Root:GetAttribute("WinnersMoment") or not player:GetAttribute("InMatch")) then require(script.Parent.Report).lessonQuit("menu");close();return end
  if Tutorial.index==0 then startStep(1) end
  local plane=getPlane()
  if not plane or not plane.Parent or not plane:GetAttribute("Practice") then plane=nil end
  ctx.plane=plane;ctx.body=plane and plane:FindFirstChild("Root");ctx.state=plane and plane:GetAttribute("State");ctx.dt=dt
  -- The server refuses practice until the classroom and the save have loaded: keep asking.
  if not plane and not here and os.clock()-Tutorial.askedAt>(Tutorial.arriving and 1 or 4) then Tutorial.askedAt=os.clock();Root.RoundAction:FireServer("practice",Tutorial.lessonKey) end
  local step=Tutorial.lesson.steps[Tutorial.index]
  if not step then finish(false);return end
  CourseChest.step(Tutorial.lesson.chest and not menu and ctx.state=="FLYING" and (Tutorial.lesson.before+Tutorial.index-(doneAt and 0 or 1)) or nil,dt)
  -- The Range is a room, not a lesson (Alan 2026-10-19): no note, no read pause, no skipping (K sent you to a match);
  -- its one step only gets the plane onto the stage. Menu > Leave ends it.
  if Tutorial.lesson.room then
   note.Visible=false;holdK=nil;Tutorial.skipStep=false;barFrame.Visible=false;targetRing.Visible=false;drawMarker();drawSpot(nil,nil,nil,false,nil,dt)
   if plane then step.update(ctx) end
   return
  end
  if ctx.state=="FLYING" then ctx.data.flew=true end
  -- Back at the desk after a crash: fly again by yourself (only the launch and landing steps wait for you).
  if ctx.state=="DESK" and Tutorial.index>1 and not step.land and not step.gotIt and os.clock()-relaunchAsked>2 then relaunchAsked=os.clock();Root.FlightAction:FireServer("launch") end
  note.Visible=not overlay
  title.Text=Tutorial.lesson.chest and "" or string.format("%s  -  step %d of %d",Tutorial.lesson.name,Tutorial.index+(Tutorial.lesson.before or 0),Tutorial.lesson.total or #Tutorial.lesson.steps)
  -- Folded mid-lesson (Combat Training keeps crashes): a kind word and a countdown, then the plane takes off by
  -- itself and the step carries on where it was (the server keeps the targets and holds the Pal's fire).
  if ctx.state=="DESTROYED" and not crashedAt then crashedAt=os.clock();crashes+=1 end
  if crashedAt and ctx.state=="FLYING" then crashedAt=nil end
  if crashedAt and not step.land then
   local left=math.ceil(Gameplay.combat.respawn_seconds-(os.clock()-crashedAt))
   text.Text=left>0 and string.format("Folded! Walls fold paper planes. Back in the air in %d...",left) or "Taking off again..."
   key.Visible,gotIt.Visible,tick.Visible=false,false,false
   showHint(crashes>=CRASH_TIP_AFTER and "Tip: fly higher, away from the buildings." or "")
   drawMarker();drawSpot(nil,nil,nil,false,nil,dt);barFrame.Visible=false;targetRing.Visible=false
   if ctx.state=="DESK" and os.clock()-relaunchAsked>1 then relaunchAsked=os.clock();Root.FlightAction:FireServer("launch") end
   return
  end
  -- The read pause starts the first moment this step is in the air; Go lets the world move again.
  if reading=="waiting" and ctx.state=="FLYING" then reading=true;readingAt=os.clock();Tutorial.gotIt=false;ctx.lesson({freeze=true}) end
  local readFor=step.gotIt and LOOK_SECONDS or READ_SECONDS
  if reading==true and os.clock()-readingAt>=readFor then Tutorial.gotIt=true end
  if reading=="waiting" and ctx.state~="FLYING" and ctx.state~="TAKEOFF" then reading=nil end -- starts at a desk: nothing to freeze
  if reading==true and Tutorial.gotIt then
   reading=nil;ctx.lesson({freeze=false});stepStarted=os.clock()
   if not step.gotIt then Tutorial.gotIt=false end
  end
  ctx.reading=reading==true
  local result=(plane or here) and step.update(ctx) or false
  if reading then result=step.count and 0 or false end -- nothing counts while frozen
  local count=step.count
  -- A lesson can need things set up first (the Hangar Tour: the plane on the Range stage, the Hangar open): until
  -- lesson.ready says so the note waits and nothing counts. Asked after update, so the click that closes the Hangar
  -- on its last step counts before the Hangar would be opened again.
  local waiting=Tutorial.lesson.ready~=nil and not doneAt and result~=true and not Tutorial.lesson.ready(ctx,step)
  if waiting then Tutorial.gotIt,result,spotNames,marked=false,false,nil,nil end
  cover.Visible=waiting and (Tutorial.lesson.screen~=nil or Tutorial.lesson.covers==true)
  -- A look step can have pages (step.pages: a number, or worked out from ctx): Got it turns to the next one, the last
  -- one finishes the step. The step reads ctx.data.page (1 first) to pick its words and spotlight.
  local pages=type(step.pages)=="function" and step.pages(ctx) or step.pages
  if step.gotIt and Tutorial.gotIt and pages and (ctx.data.page or 1)<pages then
   ctx.data.page=(ctx.data.page or 1)+1;Tutorial.gotIt=false;stepStarted=os.clock();ctx.ding()
  end
  local finished=count and type(result)=="number" and result>=count or result==true or (step.gotIt and Tutorial.gotIt)
  -- A step's words can change with what's happening (a function of ctx), e.g. the eraser warnings.
  local words=type(step.text)=="function" and step.text(ctx) or step.text
  if lost.said and os.clock()-lost.said<HERD_SAYS and not doneAt and not reading then words="This way! We'll help you steer." end
  if not Touch.active() then words=words:gsub("Hold Shift","Hold "..Options.keyName("boost")) end -- (your key; a phone swaps its words from this text)
  text.Text=words..(count and (not step.counts or step.counts(ctx)) and type(result)=="number" and string.format("  %d/%d",math.min(result,count),count) or "")
  if waiting then text.Text=Tutorial.lesson.waitText or "One moment..." end
  key.Text=step.key=="Shift" and not Touch.active() and Options.keyName("boost") or step.key or "";key.Visible=step.key~=nil and not (step.pcKey and Touch.active()) -- pcKey: a key a phone has no button for
  gotIt.Visible=step.gotIt==true and not waiting or reading==true
  if here and os.clock()-stepStarted<STUCK_SECONDS then holdK,Tutorial.skipStep=nil,false end
  skip.Visible=not (gotIt.Visible and Tutorial.lesson.live) and not (here and os.clock()-stepStarted<STUCK_SECONDS) -- (the Crash Course's small note has room for one button; its Skip lay over Got it)
  gotIt.Label.Text=(reading==true and not step.gotIt and "Go" or step.button or "Got it")..((PaperUI.isPhone() or step.button) and "" or "  ["..Options.keyName("gotIt").."]") -- (phones have no keys)
  local left=reading==true and math.clamp(1-(os.clock()-readingAt)/readFor,0,1) or 0
  readBar.Visible=left>0;readBar.Size=UDim2.new(left,-16*left,0,6)
  local stuck=os.clock()-stepStarted>HINT_SECONDS and not doneAt and not reading
  showHint(stuck and step.hint and ("Tip: "..step.hint) or crashes>=CRASH_TIP_AFTER and "Tip: fly higher, away from the buildings." or "")
  skipFill.Size=UDim2.fromScale(holdK and math.min(1,(os.clock()-holdK)/HOLD_SKIP_SECONDS) or 0,1)
  if holdK and os.clock()-holdK>=HOLD_SKIP_SECONDS then holdK=nil;finish(true);return end
  if finished and not doneAt then
   -- The step's ding comes a beat after (on LAUNCH it clashed with take-off), and only once if a hoop just dinged.
   doneAt=os.clock();tick.Visible=true
   -- Over a menu the ding comes with the click (Alan 2026-10-21: late, it didn't sound like his doing).
   if os.clock()-dingAt>.5 then if Tutorial.lesson.screen then ctx.ding() else task.delay(STEP_DING_DELAY,ctx.ding) end end
  end
  if step.free and marked then marked.free=true end -- (a step about waiting or dodging: nobody steers you)
  if doneAt then spotNames,pulseName,marked=nil,nil,nil end
  -- One focus look for everything: a button (spotlight, dims the rest) or the 3D target. A HUD bar the step
  -- talks about (pulse) gets its own breathing frame the whole step, so it shows next to a 3D target (Lift + fan).
  local low,high,words=drawMarker(ctx.body,ctx.state=="FLYING" and not reading and dt or nil)
  local matters=ScreenFit.matters(plane);table.insert(matters,{low,high}) -- what the note must keep off (placeNote)
  for _,label in {tag,slowTag} do if label.Visible then local a=label.AbsolutePosition-gui.AbsolutePosition;table.insert(matters,{a,a+label.AbsoluteSize}) end end
  targetRing.Visible=spotNames~=nil and low~=nil
  local spotLow,spotHigh=nil,nil
  if spotNames then
   local targetLow,targetHigh=low,high
   low,high=box(spotNames);spotLow,spotHigh=low,high
   drawSpot(low,high,not softSpot and not Tutorial.lesson.live and (ctx.state=="FLYING" and not menu and WORLD_DIM or GUI_DIM) or nil,roundButton(spotNames),softSpot and softTag or nil,dt,softSpot)
   if targetLow then
    local grow=6+(math.sin(os.clock()*5)+1)*4
    targetRing.Position=UDim2.fromOffset(targetLow.X-grow,targetLow.Y-grow);targetRing.Size=UDim2.fromOffset(targetHigh.X-targetLow.X+grow*2,targetHigh.Y-targetLow.Y+grow*2)
    targetRing.Rotation=math.sin(os.clock()*2.3)*1.5;targetRing.ImageTransparency=0
    placeTag((targetLow+targetHigh)/2,targetHigh+Vector2.new(grow,grow),words,0)
   end
  else drawSpot(low,high,low and not Tutorial.lesson.live and WORLD_DIM or nil,true,words,dt) end -- (live: flown at full speed, so the room stays lit)
  local barLow,barHigh=nil,nil;if pulseName then barLow,barHigh=box({pulseName}) end
  barFrame.Visible=barLow~=nil
  if barLow then
   local grow=FRAME_OUTSET+(math.sin(os.clock()*6)+1)*5
   barFrame.Position=UDim2.fromOffset(barLow.X-grow,barLow.Y-grow);barFrame.Size=UDim2.fromOffset(barHigh.X-barLow.X+grow*2,barHigh.Y-barLow.Y+grow*2)
   local round=roundButton({pulseName})
   barFrame.Image=round and Pieces.frameRing or Pieces.frameBox;barFrame.ScaleType=round and Enum.ScaleType.Stretch or Enum.ScaleType.Slice
   barFrame.Rotation=0;barFrame.ImageTransparency=0
  end
  -- What to press: a lit button is tapped (not one that is only looked at: its step waits for Got it), a flying control held, the stick moved.
  do
   local wanted=not doneAt and not waiting and not reading and pulseName
   local kind,a,b=nil,nil,nil
   if spotLow and not softSpot and not doneAt and not waiting and not step.gotIt then kind,a,b="tap",spotLow,spotHigh
   elseif wanted and barLow then
    local self=Touch.active() and Root:GetAttribute("AutoFire")~=false
    kind=if pulseName=="Repair" then "tap" elseif pulseName=="StickBase" then (if Touch.steering then nil else "drag") -- (their own thumb is there)
     elseif Touch.active() and pulseName~="LiftStrip" and not (self and pulseName=="Fire") then "hold" else nil
    a,b=barLow,barHigh
   end
   if kind then
    local s=ScreenFit.scale(ScreenFit.NOTE);local reach=(b.X-a.X)*.3
    local _,way=hand.show(kind,kind=="tap" and a+(b-a)*Vector2.new(.7,.35) or (a+b)/2,math.max(170*s,80),reach);Touch.shown.lesson=kind=="drag" and way*reach or nil
   else hand.hide();Touch.shown.lesson=nil end
   local what=wanted and Tutorial.lesson.live and not Touch.active() and ({StickBase="steer",Fire="shoot",LeftStrip="shoot",RightStrip="second",Brake="brake",BoostStrip="bolt"})[pulseName] or nil
   showHow(what,what=="brake" and Options.keyName("brake") or what=="bolt" and Options.keyName("boost") or nil)
  end
  if menu and here and doneAt then block(true) end -- (between two steps too: only the lit thing works)
  if menu and not doneAt and not waiting then
   if step.gotIt and not (step.reach and spotLow) then block(true) elseif spotLow then block(true,spotLow,spotHigh) end -- a lost button: nothing blocked, never stuck
  end
  table.insert(matters,{spotLow,spotHigh});table.insert(matters,{barLow,barHigh})
  placeNote(menu,spotLow,spotHigh,ctx.state=="FLYING" and matters or {},dt) -- at the desk it stays home (its buttons)
  if Tutorial.skipStep and not doneAt then doneAt=os.clock()-1 end
  -- step.linger: a done step stays a while, spotlight off, so its result can be seen (a new wing on the plane).
  if doneAt and os.clock()-doneAt>(step.linger or .8) then startStep(Tutorial.index+1) end
 end)
end
return Tutorial
