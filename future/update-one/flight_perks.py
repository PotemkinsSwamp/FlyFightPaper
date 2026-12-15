"""Small, checked adaptations of the actual Room 14 scripts in the offline export."""
def connect(module, patch, boot, root, named, source, add, here):
    for name in ('FlightEconomy','FlightProgress'):
        add(named(root,'Trial'),'ModuleScript',name,(here/(name+'.luau')).read_text(encoding='utf8'))

    def edit(label, old, new):
        patch(module(label),old,new)
    def after(label, old, code):
        edit(label,old,old+'\n'+code)
    def header(label, code):
        field=module(label)
        field.text=code+'\n'+field.text
    shared='local Trial=game.ReplicatedStorage.FlyFightPaper.Trial\nlocal Perks=require(Trial.Ladder)'
    anchor='local profiles=require(script.Parent.ProfileRuntime).new(flight.catalog)'
    patch(boot,anchor,'workspace:SetAttribute("DevAccountLevel",9)\n'+anchor)
    anchor='local rounds=require(script.Parent.RoundRuntime).new(flight,combat,bots,profiles,commerce)'
    patch(boot,anchor,anchor+'\nrequire(root.Trial.FlightProgress)(profiles,rounds)')

    # The generated test starts on its level account. Do not copy another
    # account's presets and XP over an in-progress Prestige climb.
    after('ProfileRuntime','self:devAccount(e,not (typeof(player)=="Instance" and workspace:GetAttribute("DevAccountLevel")))',
          '   require(Root.Trial.FlightEconomy).seed(profile.Data)')
    edit('ProfileRuntime','"presets","looks"}','"presets","looks","extensions","chests","earnedPaperMilli","purchasedPaperMilli","emotes","statistics","prestige"}')
    edit('ProfileRuntime','self:devAccount(e,not e.player:GetAttribute("DevAll"))',
         '''if not self:flush(e) then return end
 self:devAccount(e,not e.player:GetAttribute("DevAll"))''')
    edit('ProfileRuntime','e.player:SetAttribute("DevAll",everything)',
         '''if everything and self.mock and game.PlaceId==0 and typeof(e.player)=="Instance" then
  for _,key in {"extensions","chests","emotes","statistics"} do
   data[key]=assert(Schema.copy(data[key] or {}))
  end
  require(Root.Trial.FlightEconomy).previewAll(data)
 end
 e.player:SetAttribute("DevAll",everything)''')

    header('ProfileService',shared+'\nlocal Benefits=require(Trial.FlightEconomy)')
    edit('ProfileService','local allowed={tally=true','local allowed={trialProgress=true,tally=true')
    after('ProfileService','function Service:_effect(p,op,boostState,seed,playtimeClaim)',
          '    if self.mock and op.kind=="trialProgress" then return Benefits.apply(p,op) end')
    edit('ProfileService','Schema.mergeEconomic(p,applied.profile); result=applied.operation',
         'Schema.mergeEconomic(p,applied.profile); result=table.clone(applied.operation)')
    after('ProfileService','p.paperJarMilli=math.min(jar.cap_paper*Economy.MILLI,p.paperJarMilli+math.floor(result.paperMilli*jar.share))',
          '            Benefits.match(p,op,result)')
    after('ProfileService','if not self.catalog:get(op.catalogID) then return nil,"unknown_part" end',
          '        Benefits.markPaid(p,op.catalogID)')
    after('ProfileService','result={type="StatisticsApplied"}','        Benefits.stats(p,op)')
    # Include mission and calendar rollover credits in the same cursor, before validation.
    edit('ProfileService','local data=table.clone(s.profile.Data)','local data=assert(Schema.copy(s.profile.Data))')
    edit('ProfileService','data.version+=1\n   local valid,validation=Schema.validate(data,self.catalog)',
          'data.version+=1\n   Benefits.advance(data)\n   local valid,validation=Schema.validate(data,self.catalog)')
    edit('ProfileService','if not valid then valid,validation=Schema.validate(data,self.catalog) end',
         '''if valid then data=valid end
 Benefits.advance(data)
 valid,validation=Schema.validate(data,self.catalog)''')
    header('RoundRuntime',shared+'\nlocal Benefits=require(Trial.FlightEconomy)')
    header('TreasureMap',shared)
    edit('TreasureMap','clock(toGo)','clock(math.ceil(toGo*100/(100+Perks.totals(player:GetAttribute("Prestige") or 0).playtime)))')
    edit('RoundRuntime','local pending=(self.playtimePending[player] or 0)+dt',
         '''local speed=Perks.totals(player:GetAttribute("Prestige") or 0).playtime
 local pending=(self.playtimePending[player] or 0)+dt*(1+speed/100)''')
    after('RoundRuntime','function Runtime:reward(userId,source,input,at,accepted,beforeSend)',
          ''' if input.kind=="contribution" or input.kind=="finalBonus" then
  local pilot=Players:GetPlayerByUserId(userId)
  if pilot then input.tier=pilot:GetAttribute("Prestige") or 0 end
 end''')
    edit('RoundRuntime','kind="finalBonus",finalPaper=finalPaper,finalXP=row.finalXP',
         'kind="finalBonus",basePaper=row.finalPaper,finalPaper=finalPaper,finalXP=row.finalXP')
    after('RoundRuntime','total.xp+=event.points*Economy.xp_per_point*input.multipliers.xp',
          '''    local bp,bx=Benefits.bonus(input,input.tier or 0)
    total.paper+=bp/1000
    total.xp+=bx/1000''')
    after('RoundRuntime','missed=input.multipliers.paper==1 and finalPaper or 0}',
          '''    local bp,bx=Benefits.bonus(input,input.tier or 0)
    rewards[row.key].paper+=bp/1000
    rewards[row.key].xp+=bx/1000''')
    edit('RoundRuntime','kind="statistics",deltas={matches=', 'kind="statistics",trialPlace=row.place,deltas={matches=')

    # Apply calendar multipliers before boost conversion. Chests and time boosts stay intact.
    header('CommerceRules',shared)
    edit('CommerceRules','function Rules.dailyGiftReward(day)\n\treturn Gift.rewards[day]',
         'function Rules.dailyGiftReward(day,rank)\n\treturn Perks.calendar(Gift.rewards[day],rank)')
    edit('CommerceRules','lastDay = today }), Gift.rewards[day]','lastDay = today }), Rules.dailyGiftReward(day,prestige)')
    after('DailyGiftScreen','days[d], order[#order + 1] = entry, m',
          '''        if reward.paper then entry.paperLabel=group:FindFirstChild("Words1",true) end''')
    after('DailyGiftScreen','state = newState','''        for day,entry in days do
            if entry.paperLabel then
                entry.reward=Rules.dailyGiftReward(day,state.prestige)
                entry.paperLabel.Text=DailyGiftScreen.lines(entry.reward)[1]
            end
        end''')
    header('LooksRules',shared)
    # The local lab omits unbaked SurfaceAppearances. Reuse the same sheet
    # on the existing UV mesh when previewing or wearing a chest prize.
    edit('PlaneLooks','if not (mesh and face and part.Parent and (sheetOf(model)) == want) then return false end',
         '''if not (mesh and part.Parent and (sheetOf(model)) == want) then return false end
    local fallback=not face and (want and ("rbxassetid://"..skin.picture) or mesh.TextureID)''')
    edit('PlaneLooks','local look = face:Clone()\n\tif not want then look.Color = part.Color end\n\tlook.Parent = part',
         '''local look=face and face:Clone()
    if look then
        if not want then look.Color=part.Color end
        look.Parent=part
    else
        part.TextureID=fallback
    end''')
    edit('PlaneLooks','if spec.glow and (spec.glow.pulse','if worn.look and spec.glow and (spec.glow.pulse')
    edit('LooksRules','function LooksRules.duplicateRefund(id)','function LooksRules.duplicateRefund(id,rank)')
    edit('LooksRules','item.paper * config.duplicate_refund_percent','item.paper * Perks.totals(rank or 0).refund')
    edit('ProfileService','refund=Looks.duplicateRefund(id)','refund=Looks.duplicateRefund(id,p.prestige)')
    edit('HangarChests','Looks.duplicateRefund(item.id)','Looks.duplicateRefund(item.id,game.Players.LocalPlayer:GetAttribute("Prestige"))')

    # Keep the first free swap and the existing three paid swaps. Don't
    # change the number or cost of weekly replacements.
    missions=source(named(named(root,'Shared'),'Missions'))
    missions.text=shared+'\n'+missions.text
    for old,new in [('state.dailySwaps, #Config.swaps.daily_prices','state.dailySwaps, #Config.swaps.daily_prices+2'),
                    ('function Missions.swapPrice(state, list, index)','function Missions.swapPrice(state, list, index, rank)'),
                    ('Config.swaps.daily_prices[state.dailySwaps + 1]','Config.swaps.daily_prices[Perks.swapIndex(state.dailySwaps,rank)]'),
                    ('function Missions.swap(state, list, index, owned, seed)','function Missions.swap(state, list, index, owned, seed, rank)'),
                    ('local price, reason = Missions.swapPrice(state, list, index)','local price, reason = Missions.swapPrice(state, list, index,rank)')]:
        patch(missions,old,new)
    edit('ProfileService','Missions.swapPrice(p.missions,op.list,op.index)','Missions.swapPrice(p.missions,op.list,op.index,p.prestige)')
    edit('ProfileService','Missions.swap(p.missions,op.list,op.index,owned,seed)','Missions.swap(p.missions,op.list,op.index,owned,seed,p.prestige)')
    edit('MenuController','.swapPrice(missions,list,index)end','.swapPrice(missions,list,index,player:GetAttribute("Prestige"))end')

    # Range and fixed presets have their own counts. Only editable loadouts change.
    after('ProfileSchema','p.rangePresets[i] = { name = "Range " .. i, loadout = catalog:starterLoadout() }\n\tend',
          '    p.presets[6]={name="Loadout 6",loadout=catalog:starterLoadout()}')
    edit('ProfileSchema','#p.presets == Gameplay.menus.saved_loadouts, "five_presets_required"','#p.presets == 6, "six_presets_required"')
    after('ProfileService','elseif op.kind=="preset" then',
          '        if not Schema.integer(op.slot) or op.slot>Perks.totals(p.prestige).slots then return nil,"locked_loadout" end')
    edit('ProfileService','op.slot>Gameplay.menus.saved_loadouts then return nil,"invalid_slot" end\n\t\tp.presets',
         'op.slot>6 then return nil,"invalid_slot" end\n\t\tp.presets')
    header('HangarService',shared)
    edit('HangarService','local function slotOf(value)','local function slotOf(value,maxSlots)')
    edit('HangarService','value.slot<=PresetCount end','value.slot<=(maxSlots or PresetCount) end')
    edit('HangarService','value>PresetCount then return end','value>Perks.totals(profile.prestige).slots then return end')
    edit('HangarService','if not slotOf(value) then return end\n  local candidate=','if not slotOf(value,Perks.totals(profile.prestige).slots) then return end\n  local candidate=')
    edit('HangarService','if not slotOf(value) then return end\n  local list=','if not slotOf(value,type(value)=="table" and value.range==true and PresetCount or Perks.totals(profile.prestige).slots) then return end\n  local list=')
    header('Hangar',shared)
    after('Hangar','local shelf = BuildShelf.new(sheet, Catalog, function(i)',
          '        if not state.range and Perks.lock(i,player:GetAttribute("Prestige")) then return end')
    edit('Hangar','\tend)\n\n\t-- The Presets shelf:', '\tend, 300)\n\n\t-- The Presets shelf:')
    edit('Hangar','player:GetAttribute("MenuMessage"), atDesk(), player:GetAttribute("Level"), devMode()',
         'player:GetAttribute("MenuMessage"), atDesk(), player:GetAttribute("Level"), player:GetAttribute("Prestige") or 0, devMode()')
    header('BuildShelf',shared)
    # The five-place Range uses the same widget as the six-place flight shelf.
    after('BuildShelf','group.Text, tab.ImageColor3 = groupName, tint',
          '''        if #cubbies>0 and #cubbies~=#builds then
            frame.EndLeft:Destroy()
            frame.EndRight:Destroy()
            for i in cubbies do
                for _,part in {"Back","Plane","Front","Tape","Name","Pick"} do
                    frame[part..i]:Destroy()
                end
            end
            table.clear(cubbies)
        end''')
    edit('BuildShelf','cubby.name.Text = build.locked and',
         '''local gate=groupName=="Loadouts" and Perks.lock(i,game.Players.LocalPlayer:GetAttribute("Prestige"))
            cubby.name.Text = gate and ("Prestige "..gate) or build.locked and''')
    edit('BuildShelf','cubby.view.ImageColor3 = build.locked and','cubby.view.ImageColor3 = (gate or build.locked) and')
    header('DeskHangar',shared)
    edit('DeskHangar','photoBoard("Loadouts", 5, function(i)','photoBoard("Loadouts", 6, function(i)\n        if Perks.lock(i,Players.LocalPlayer:GetAttribute("Prestige")) then return end')
    edit('DeskHangar','HttpService:JSONEncode(presets) .. tostring(worn)','HttpService:JSONEncode(presets) .. tostring(worn)..tostring(Players.LocalPlayer:GetAttribute("Prestige"))')
    edit('DeskHangar','slot.tag.Text = build and build.name or ("Loadout " .. i)',
         '''local gate=Perks.lock(i,Players.LocalPlayer:GetAttribute("Prestige"))
            slot.view.ImageColor3=gate and Color3.fromRGB(70,70,80) or Color3.new(1,1,1)
            slot.tag.Text=gate and ("Prestige "..gate) or build and build.name or ("Loadout "..i)''')
    after('ProfileView','local state=request("read")','    assert(state and state.flight,"FlightTest profile unavailable")')
    edit('ProfileView','exit and "Sample profile" or "My profile"','"My profile"')
    edit('ProfileView','"All sample level gifts"','"Level gifts earned"')
    edit('ProfileView','"Play a sample match"','"Play a match for Paper"')
    edit('ProfileView','gains(1,prize.name,colors.green)','gains(1,prize.name.." (art later)",colors.blue)')
    edit('ProfileView','if game.Players.LocalPlayer:GetAttribute("InMatch") then',
         '''if game.Players.LocalPlayer:GetAttribute("DevAll") then
            note(pageRoot,"Switch to the level account to Prestige.",450,804,1020,100)
        elseif game.Players.LocalPlayer:GetAttribute("InMatch") then''')
    edit('ProfileView','"Reset sample",1314,853,422,91,"red",function() action("reset") end',
         '"My perks",1314,853,422,91,"blue",function() change(3,0) end')
    edit('ProfileView','"Play sample match",1314,651,422,91,"green",function() action("round") end',
         '"Test match payout",1314,651,422,91,"green",function() action("round") end')
    edit('ProfileView','strip(pageRoot,"My perks",1314,752,422,91,"yellow",function() change(3,0) end)',
         'note(pageRoot,"All levels complete!",1314,752,422,91)')
    after('ProfileView','local function change(n,detail)\n        if busy then return end\n        cancel()',
          '''        local fresh=request("read")
        if fresh and fresh.flight then
            if fresh.level~=state.level or state.prestige~=fresh.prestige then
                state=fresh
                earnedPage()
            else state=fresh end
        end''')
    after('ProfileView','local last=state\n        local ok,new=pcall(request,key,state.rev)',
          '        if key=="hold" and ok and new and new.prestige==last.prestige+1 then require(script.Parent.BadgeShelf).select(nil,nil) end')
    edit('ProfileView','if practice then\n            strip(pageRoot,"Test match payout"', 'if practice and not game.Players.LocalPlayer:GetAttribute("InMatch") and not game.Players.LocalPlayer:GetAttribute("DevAll") then\n            strip(pageRoot,"Test match payout"')
    edit('PrestigeBoard','Matches pay sample Paper and XP. Other perks are previews.','Flight perks are active. Exclusive art comes later.')
    edit('PrestigeBoard','{"Daily rerolls",tostring(e.rerolls)}','{"Daily free swaps",tostring(1+e.rerolls)}')
    edit('PrestigeBoard','{"Daily rerolls",t.rerolls}','{"Daily free swaps",1+t.rerolls}')
