"""Bind the pass only to the combined Studio export. Read the same 100 worksheet cells."""
import json
import re

def reward(text):
    if text=="Reserved":
        return dict(kind="reserved",name="Reserved",label="To be decided")
    if match:=re.fullmatch(r'(\d+) Paper',text):
        return dict(kind="paper",amount=int(match[1]),name=text,label="Wallet")
    if match:=re.fullmatch(r'(\d+) min of 2x (pilot XP|Paper)',text):
        return dict(kind="boost",id="xp" if match[2]=="pilot XP" else "paper",
                    amount=int(match[1]),name="2x "+match[2],label=match[1]+" minutes")
    if text=="20 min of both boosts":
        return dict(kind="both",amount=20,name="Both boosts",label="20 minutes each")
    if text.endswith(" chest"):
        tier=text[:-6]
        key=tier.lower().replace(" ","_")
        assert key in ("golden_star","blue_ribbon","paper","sticker")
        return dict(kind="chest",id=key,name=tier,label="Treasure chest")
    if text=="Fold effect / Mint Condition + 500 Paper":
        return dict(kind="look",id="toybox_mint_condition",name="Mint Condition",label="Fold + 500 Paper",extraPaper=500)
    label,name=text.split(" / ")
    def key(value):
        return "toybox_"+re.sub("[^a-z0-9]+","_",value.lower())
    album={"Block Town":"card_blocks","Building Brick":"stamp_brick","Teddy Bear":"stamp_bear",
           "Dino Dash":"card_dino","All Aboard":"card_train","Golden Claw":"stamp_claw","Cursed Plush":"card_plush"}
    ident="album_"+album[name] if label in ("Pilot card","Stamp") else key(name)
    item=dict(kind="look",id=ident,name=name,label=label)
    if label=="Emote":
        code,role={
            "Bear Hug":("BearHug","runner_up"),"Yo-Yo Pro":("YoYoPro","runner_up"),
            "Robot Mode":("RobotMode","leader"),"Wind Me Up":("WindMeUp","leader"),
            "Jack Attack":("JackAttack","leader")
        }[name]
        item.update(emote=code,role=role)
    if label=="Card + stamp":
        assert name=="Dino Dash + Tiny Rex"
        item.update(id="album_card_dino",bundle="album_stamp_dino")
    if label in ("Legendary set","Secret set"):
        skin,trail=name.split(" + ")
        item.update(id=key(skin),bundle=key(trail),name=skin,label=label.split()[0]+" + trail")
    return item

def catalogue(here):
    text=(here/'FlightPass.html').read_text(encoding='utf8')
    rows=json.loads(text.split("const rows=",1)[1].split("const cases=",1)[0])
    titles=json.loads(text.split("const milestones=",1)[1].split("const rows=",1)[0])
    assert [t["stage"] for t in titles]==[10,20,30,40,50] and len({t["id"] for t in titles})==5
    costs=json.loads(re.search(r'climb:(\[[0-9,]+\])',text)[1])
    assert len(rows)==50 and all(len(pair)==2 for pair in rows)
    assert rows[47]==["Blue Ribbon chest","Golden Star chest"] and sum(costs)*10==80000
    table=[[reward(t) for t in pair] for pair in rows]
    awards=[cell[k] for pair in table for cell in pair if cell["kind"]=="look"
            for k in ("id","bundle") if k in cell]
    assert len(awards)==len(set(awards))==22
    assert [(n,i,r["emote"]) for n,row in enumerate(table,1) for i,r in enumerate(row,1)
            if "emote" in r]==[(5,2,"BearHug"),(10,1,"YoYoPro"),(20,1,"RobotMode"),
                               (30,2,"WindMeUp"),(40,2,"JackAttack")]
    assert table[48][0]["id"]=="toybox_mint_condition" and table[48][0]["extraPaper"]==500
    assert table[44][1]["id"]=="toybox_jack_in_the_box"
    assert len([k for k in awards if k.startswith('album_')])==8
    assert table[44][0].get("bundle")=="album_stamp_dino"
    assert table[49][1]["id"]=="toybox_cursed_plush" and table[49][1]["bundle"]=="toybox_loose_threads"
    for i in (0,1):
        track=[pair[i] for pair in table]
        assert sorted(r['id'] for r in track if r['kind']=='chest')==sorted(
            ['paper','sticker','sticker','blue_ribbon']+['golden_star']*i)
        assert sum(r['amount'] if r['kind']=='paper' else r.get('extraPaper',0) for r in track)==(4150,7200)[i]
        for key,minutes in [('paper',(100,210)),('xp',(100,225))]:
            assert sum(r['amount'] for r in track if r['kind']=='both' or
                       r['kind']=='boost' and r['id']==key)==minutes[i]
    return dict(costs=costs,rows=table,titles=titles)

def connect_pass(here,module,patch,add,folder,client,boot):
    data=json.dumps(catalogue(here),separators=(',',':'))
    assert ']==]' not in data
    add(folder,'ModuleScript','PassCatalogue','return game:GetService("HttpService"):JSONDecode([==['+data+']==])')
    for name in ('FlightPass','PassTitles','PassEndpoint','PassBoard','PassTrack','PassPreview','RewardScene','ToyboxScene'):
        add(client if name in ('PassBoard','PassTrack','PassPreview','RewardScene','ToyboxScene') else folder,'ModuleScript',name,(here/(name+'.luau')).read_text(encoding='utf8'))
    anchor='require(root.Trial.FlightProgress)(profiles,rounds)'
    patch(boot,anchor,anchor+'\nrequire(root.Trial.PassEndpoint)(profiles,rounds)')
    def edit(name,old,new):
        patch(module(name),old,new)

    service=module('ProfileService')
    service.text='local FlightPass=require(game.ReplicatedStorage.FlyFightPaper.Trial.FlightPass)\n'+service.text
    edit('ProfileService','local allowed={trialFlight=true','local allowed={trialPass=true,trialFlight=true')
    anchor='if data.starterPack.offeredAt==0 then'
    edit('ProfileService',anchor,'if self.mock then FlightPass.migrateBank(data) end\n '+anchor)
    # A bank withdrawal follows the same verified clock path as a gift.
    edit('ProfileService','local timedReward,playtimeClaim\n if intent and intent.kind=="dailyGift" then',
         '''local timedReward,playtimeClaim
 if self.mock and op.kind=="trialPass" then
  timedReward=FlightPass.boost(s.profile.Data,op)
 elseif intent and intent.kind=="dailyGift" then''')
    anchor='if boostState then p.boosts=assert(Schema.copy(boostState)) end'
    edit('ProfileService',anchor,anchor+'''
 if self.mock and op.kind=="trialPass" then
  if op.user then
   local pilot=game.Players:GetPlayerByUserId(op.user)
   if not pilot or pilot:GetAttribute("InMatch") or (pilot:GetAttribute("DevAll") and op.mode~="wear" and op.mode~="remove" and op.mode~="fold" and op.mode~="burst" and op.mode~="jack" and op.mode~="mint" and op.mode~="emote" and op.mode~="classic") then return nil,"trial_unavailable" end
  end
  return FlightPass.apply(p,op,os.time())
 end''')
    anchor='Awards.credit(data,op,result)'
    edit('ProfileService',anchor,anchor+'''
 if self.mock and op.kind=="statistics" and op.passTime and op.deltas.matches==1 then
  FlightPass.match(data,op.passTime,op.devMission and {} or result.finishedMissions)
 end''')
    # Only count time flying. Merge adjacent samples and clip at settlement
    # because a delayed event can move the match cutoff earlier.
    edit('MatchService','interval(p.eligibleIntervals, self.now, finish)',
         '''interval(p.eligibleIntervals, self.now, finish)
            if p.sample.state=="FLYING" and dt>0 then
                p.flightSpans=p.flightSpans or {}
                local last=p.flightSpans[#p.flightSpans]
                if last and last[2]==self.now then last[2]=finish
                else table.insert(p.flightSpans,{self.now,finish}) end
            end''')
    edit('MatchService','local row = MathUtil.copy(p)',
         '''local row = MathUtil.copy(p)
        row.flightSeconds=0
        for _,span in row.flightSpans or {} do
            row.flightSeconds+=math.max(0,math.min(at,span[2])-span[1])
        end
        row.flightSpans=nil''')
    edit('RoundRuntime','kind="statistics",trialPlace=row.place,',
         '''kind="statistics",trialPlace=row.place,
    flightMillis=math.round((row.flightSeconds or 0)*1000),statTime=r.completedAtUnix,
    logDamage=math.floor(row.damage or 0),logPodium=row.completion and not r.result.draw and row.place and row.place<=3 or false,
    passTime=row.completion and not row.devFull and r.completedAtUnix or nil,''')
    edit('MenuController','local board=Board.new(gui.Parent,{',
         '''local board=Board.new(gui.Parent,{
  pass=function()Menu.openFlightPass()end,''')
    edit('MenuController','local pauseScreen=PauseScreen.new(gui.Parent,{',
         '''local pauseScreen=PauseScreen.new(gui.Parent,{
  pass=function()Menu.openFlightPass()end,''')
    edit('MenuController',' function Menu.updateOne(tab)',
         ''' function Menu.openFlightPass()
  if not paper.pass then
   paper.pass=require(script.Parent.PassBoard)(gui.Parent,home,function(id)
    chestsScreen.pickPassChest(id)
    Menu.show("chests")
   end)
  end
  paper.pass.open()
  Menu.show("pass")
 end
 function Menu.updateOne(tab)''')
    edit('MenuBoard','image(sheet, "Drawing1", Art.drawing1, 105, 180, 390, 400, -4)',
         'image(sheet, "Drawing1", Art.drawing1, 127, 122, 353, 315, -4)')
    edit('MenuBoard','buttons.Parent = sheet','''buttons.Parent = sheet
    table.insert(pieces,button(buttons,"FlightPass",Art.strip.yellow,"Flight Pass",129,458,424,110,-2,actions.pass,58))''')
    edit('PauseScreen','local pieces = { board, title, note,','''local pieces = { board, title, note,
        button(sheet,"FlightPass",strip.yellow,"Flight Pass",155,545,410,108,-1,api.pass,56),''')
    edit('ChestsScreen','local self = { frame = cover }','''local self = { frame = cover }
    local preferred
    function self.pickPassChest(id) preferred=id end''')
    edit('ChestsScreen','if state.chestPanel then ctx.render() else Chests.show(ctx, nil, "skin") end',
         '''if preferred then
            local id=preferred
            preferred=nil
            Chests.show(ctx,nil,"skin",id)
        elseif state.chestPanel then ctx.render() else Chests.show(ctx, nil, "skin") end''')
    # The standalone room drops unbaked surfaces. Keep the real shaped prize
    # and its layers when the original diffuse map is present.
    shapes,=[c for c in client.findall('Item') if c.findtext('Properties/string[@name="Name"]')=='SkinShapes']
    code=shapes.find('Properties/ProtectedString[@name="Source"]')
    patch(code,'if shape.layers and not (look and layers) then return false end',
          'if shape.layers and not (layers and (look or shape.pictures and shape.pictures.color)) then return false end')
    patch(code,'if surface then surface:Clone().Parent = part end',
          '''if surface then surface:Clone().Parent = part
        elseif shape.pictures and shape.pictures.color then part.TextureID="rbxassetid://"..shape.pictures.color end''')
    anchor='e.player:SetAttribute("FlightTitle",Awards.worn(e.snapshot))'
    edit('ProfileRuntime',anchor,anchor+'''
 local pass=e.snapshot.extensions and e.snapshot.extensions.flightPass
 e.player:SetAttribute("PassRevision",pass and pass.rev or 0)''')

FLIGHT_BACKDROP="""function PaperUI.flightBackdrop(parent,name,x,y,w,h,mystery,image)
    local view=(image or PaperUI.image)(parent,name,"rbxassetid://132119699807840",x,y,w,h)
    view.ScaleType=Enum.ScaleType.Crop
    view.BackgroundTransparency=0
    view.BackgroundColor3=Color3.fromRGB(166,198,219)
    view.ImageTransparency=mystery and 0 or .25
    view.ImageColor3=if mystery then Color3.fromRGB(152,112,183) else Color3.fromRGB(198,212,229)
    return view
end"""

PREVIEW_LIGHT="""function TV.previewLight(set,h)
    -- The cone sits behind the pilot, like the live winner lights.
    -- Compensate for lens distance while keeping the pool on the books' mark.
    local width=CONE_WIDE*h
    local lamp=makeSpotlight(Vector3.new(0,-.34,-.91)*h,set,width*1.32,CONE_TALL*h*1.32,width*.90)
    lamp.pool.CFrame=CFrame.new(Vector3.yAxis*.0015*width)*lamp.pool.CFrame.Rotation
    for _,cone in lamp.cones do cone.Transparency=CONE_CLEAR end
    lamp.pool.Transparency=POOL_CLEAR
end"""

def install_podium_rewards(module,patch):
    """Extend only the FlightTest modules. Keep the priced catalogue and bot pools intact."""
    def edit(name,old,new):
        patch(module(name),old,new)
    edit('PaperUI','\nreturn PaperUI','\n'+FLIGHT_BACKDROP+'\n\nreturn PaperUI')
    edit('WinnersCutscene','TV.albumBooks=stackBooks','TV.albumBooks=stackBooks\n'+PREVIEW_LIGHT)
    # Reward IDs remain stable across seasons. The ordinary shop's free/paid
    # catalogue has a separate invariant: a price is required for Robux grants.
    anchor='table.freeze(Config.emotes)'
    edit('EmoteRules',anchor,'''local season={}
for stage,pair in ipairs(require(script.Parent.Parent.Trial.PassCatalogue).rows) do
    for track,item in ipairs(pair) do
        if item.emote then
            assert(byKind[item.role] and not byID[item.emote])
            local entry=table.freeze({id=item.emote,kind=item.role,name=item.name,tier="season",
                reward=item.id,stage=stage,premium=track==2})
            byID[item.emote]=entry
            table.insert(season,entry)
        end
    end
end
Rules.season=table.freeze(season)
'''+anchor)
    edit('ProfileSchema','assert(Emotes.price(id) and owned==true, "invalid_emote_ownership")',
         '''assert(owned==true and (Emotes.price(id) or (Emotes.get(id) and Emotes.get(id).reward)), "invalid_emote_ownership")''')
    edit('HangarService','elseif not Emotes.price(value) or Emotes.owns(profile.emotes,value) then',
         '''elseif Emotes.get(value).reward and not Emotes.owns(profile.emotes,value) then self:message(player,"Earn it in the Flight Pass.")
   elseif not Emotes.price(value) or Emotes.owns(profile.emotes,value) then''')
    # Bots keep drawing from the original pool. Human picks have already
    # passed server ownership checks, and must also match the podium slot.
    edit('WinnersCutscene','Cutscene.chosen[place] = pick and table.find(place == 1 and firsts or ups, pick) and pick or Cutscene.FREE[place]',
         '''local item=require(Root.Shared.EmoteRules).get(pick)
            local valid=item and item.kind==(place==1 and "leader" or "runner_up")
            Cutscene.chosen[place] = valid and pick or Cutscene.FREE[place]''')
    edit('WinnersCutscene','local place = table.find(Cutscene.FIRSTS, name) and 1 or 2',
         '''local choice=require(Root.Shared.EmoteRules).get(name)
    local place = choice and choice.kind=="leader" and 1 or 2''')
    edit('WinnersCutscene','TV.POSE = { ToyPilot =', '''TV.POSE = {
    BearHug={"BearHug",.29}, YoYoPro={"YoYoPro",.36}, RobotMode={"RobotMode",.46},
    WindMeUp={"WindMeUp",.71}, JackAttack={"JackAttack",.32},
    ToyPilot =''')
    edit('EmoteShop','local select\n','local select, showPage\n    local captions={}\n')
    edit('EmoteShop','for i, emote in list do -- three across; the ninth spot on each board is a painted doodle', '''local regular=#list
        for _,entry in Emotes.season do
            if entry.kind==column.kind then table.insert(list,entry) end
        end
        local offset=column.x+2*(CARD_W+GAP)
        local flip=PaperUI.button(sheet,"Page"..column.kind,Assets.hangar.cardSquare,"",offset,236+2*PITCH,CARD_W,CARD_H,0,function()
            showPage(not state.toybox,column.kind)
        end,10)
        PaperUI.image(flip,"Star",Assets.results.goldStar,56,13,54,54)
        local caption=centred(PaperUI.words(flip,"PageName","Toybox >",8,65,CARD_W-16,45,29))
        PaperUI.loud(caption)
        PaperUI.fitWords(caption,CARD_W-25)
        PaperUI.image(flip,"Pin",Assets.hud[column.pin],CARD_W/2-8,-9,16,16)
        captions[column.kind]=caption
        for index, emote in list do
            local i=if emote.reward then index-regular else index''')
    edit('EmoteShop','cards[emote.id] = { button = button,', '''button.Visible=not emote.reward
            cards[emote.id] = { button = button,''')
    edit('EmoteShop','state.owned[id] or Emotes.price(id) == nil','state.owned[id] or emote.tier=="free"')
    edit('EmoteShop','if Prices.selling then -- Studio practice buys, or the live shop (RobuxPrices)', '''if emote.reward then
                lineWords.Text="Flight Pass  /  "..(emote.premium and "Premium" or "Free").." Stage "..emote.stage
            elseif Prices.selling then -- Studio practice buys, or the live shop (RobuxPrices)''')
    anchor='local function refresh()'
    edit('EmoteShop',anchor,'''showPage=function(toybox,kind)
        state.toybox=toybox
        for _,caption in captions do caption.Text=toybox and "< Back" or "Toybox >" end
        for _,card in cards do card.button.Visible=(card.emote.reward~=nil)==toybox end
        local pick=Emotes.free(kind)
        if toybox then
            for _,entry in Emotes.season do
                if entry.kind==kind then pick=entry.id break end
            end
        end
        if state.worn[kind] and cards[state.worn[kind]] and cards[state.worn[kind]].button.Visible then
            pick=state.worn[kind]
        end
        state.tapped=-math.huge
        select(pick,true)
    end
    '''+anchor)
    edit('EmoteShop','or not price and "Free" or state.owned[id] and "Owned" or PaperUI.commas',
         '''or card.emote.tier=="free" and "Free" or state.owned[id] and "Owned"
                or card.emote.reward and ((card.emote.premium and "Premium " or "Free ")..card.emote.stage)
                or PaperUI.commas''')
    edit('EmoteShop','then select(first, false); play(first) end','then local initial=state.toybox and state.pick or first; select(initial,false); play(initial) end')
