-- Run via Studio on disposable server accounts. Never packaged in the game.
return function()
    assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local Pass=require(root.Trial.FlightPass)
    local service=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local schema=require(root.Shared.ProfileSchema)
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local now=os.time()
    -- A short isolated round with a late cutoff, a service stop and a practice sample.
    local Match=require(game.ServerScriptService.FlyFightPaper.MatchService)
    local participant={key="test",wantedPaper=0,present=true,connected=true,qualified=true,kills=0,devFull=true,
        eligibleIntervals={},activityIntervals={}}
    local round={id="log",mode="FFA",participants={test=participant},fullSeconds=60*require(root.Generated.Economy).completion_min_active_share,endsAt=60}
    local engine=setmetatable({now=0,serial=1,seed=1,round=round,context={
        clock={now=function()return 40 end},config={rounds={results_seconds=5}},
        economy=require(root.Generated.Economy)}},Match)
    local function sample(state,t,practice)
        participant.sample={state=state,eligible=true,practice=practice}
        engine:_activeInterval(t)
    end
    sample("DESK",2)
    sample("TAKEOFF",3)
    sample("FLYING",4)
    sample("FLYING",6.5)
    sample("LANDING",8)
    sample("SERVICING",11)
    sample("FLYING",17,true)
    sample("FLYING",22)
    engine:_end(21,"timer")
    local row=round.result.participants[1]
    assert(row.flightSeconds==7.5 and not row.flightSpans,"airborne clock")
    assert(Pass.threshold[1]==800 and Pass.threshold[48]==75200 and Pass.threshold[50]==80000)
    assert(Pass.rows[48][1].id=="blue_ribbon" and Pass.rows[48][2].id=="golden_star")
    assert(Pass.premiumPrice==499)
    -- The reward key, the inventory slot and the podium animation use
    -- independent identifiers. Exercise the chain with an ordinary profile.
    do
        local E=require(root.Shared.EmoteRules)
        local grants={{5,2,"BearHug","runner_up"},{10,1,"YoYoPro","runner_up"},
            {20,1,"RobotMode","leader"},{30,2,"WindMeUp","leader"},{40,2,"JackAttack","leader"}}
        assert(#E.season==#grants)
        assert(Pass.rows[1][2].kind=="chest" and Pass.rows[1][2].id=="paper")
        assert(Pass.rows[10][2].kind=="both" and Pass.rows[10][2].amount==20)
        for _,entry in grants do
            local stage,track,id,role=table.unpack(entry)
            local item=Pass.rows[stage][track]
            assert(item.emote==id and item.role==role and not E.price(id))
            local pilot=schema.defaults(catalog)
            local function send(mode,value)
                return Pass.apply(pilot,{mode=mode,emoteID=value,rev=Pass.view(pilot,now).rev},now)
            end
            if track==2 then assert(send("premium")) end
            Pass.logForMatch(pilot,now)
            local s=pilot.extensions.flightPass
            s.xp=Pass.threshold[stage]-200
            s.seenDays[tostring(Pass.view(pilot,now).day)]=true
            assert(not E.wear(pilot.emotes,id) and not send("emote",id))
            Pass.match(pilot,now,{})
            assert(s.stage==stage and s.items[item.id] and E.owns(pilot.emotes,id))
            assert(E.worn(pilot.emotes,role)==E.free(role))
            local other=role=="runner_up" and "leader" or "runner_up"
            assert(send("emote",id) and E.worn(pilot.emotes,role)==id)
            assert(E.worn(pilot.emotes,other)==E.free(other))
            assert(not send("emote","ToyPilot") and not send("emote","unknown"))
            assert(schema.validate(pilot,catalog))
            pilot.extensions.flightPass=nil
            Pass.logForMatch(pilot,now)
            assert(E.worn(pilot.emotes,role)==id and E.owns(pilot.emotes,id))
        end
        local pilot=schema.defaults(catalog)
        local function give(mode,id)
            return Pass.apply(pilot,{mode=mode,rev=Pass.view(pilot,now).rev,emoteID=id},now)
        end
        assert(give("gold"))
        assert(not give("mint") and not give("emote","BearHug"))
        local wallet=pilot.paperMilli
        assert(give("next") and pilot.paperMilli==wallet+500000)
        assert(give("mint") and Pass.foldEffect(pilot)=="toybox_mint_condition")
        assert(give("emote","RobotMode") and give("emote","YoYoPro"))
        assert(give("premium"))
        for _,entry in grants do assert(E.owns(pilot.emotes,entry[3])) end
        assert(give("emote","BearHug") and give("emote","JackAttack"))
        assert(pilot.emotes.leader=="JackAttack" and pilot.emotes.runnerUp=="BearHug")
        local before=pilot.paperMilli
        assert(not give("premium") and pilot.paperMilli==before)
        assert(Pass.foldEffect(pilot)=="toybox_mint_condition" and schema.validate(pilot,catalog))
        assert(give("classic") and Pass.foldEffect(pilot)=="classic")
    end
    local album=require(root.Trial.PilotCollection)
    local names={"Toybox Rookie","Action Figure","Limited Edition","Master Collector","Toybox King"}
    local awards=require(root.Trial.Achievements)
    local function chestTotals(now,paid)
        assert(now.paper==(paid and 2 or 1) and now.sticker==(paid and 4 or 2))
        assert(now.blue_ribbon==(paid and 2 or 1) and now.golden_star==(paid and 1 or 0))
    end
    do
        local pilot=schema.defaults(catalog)
        local id="toybox_stuffing_burst"
        assert(Pass.rows[35][1].id==id and Pass.foldEffect(pilot)=="classic")
        assert(not Pass.apply(pilot,{mode="burst",rev=Pass.view(pilot,now).rev},now))
        local ledger=pilot.extensions.flightPass
        ledger.xp=Pass.threshold[35]-200
        ledger.seenDays[tostring(Pass.view(pilot,now).day)]=true
        Pass.match(pilot,now,{})
        assert(Pass.foldEffect(pilot)==id and not ledger.items.album_stamp_bear)
        assert(Pass.apply(pilot,{mode="classic",rev=ledger.rev},now) and Pass.foldEffect(pilot)=="classic")
        assert(Pass.apply(pilot,{mode="burst",rev=ledger.rev},now))
        local jack="toybox_jack_in_the_box"
        assert(Pass.rows[45][2].id==jack)
        local all=schema.defaults(catalog)
        Pass.previewAll(all)
        assert(Pass.view(all,now).foldEffect==jack and Pass.foldEffect(all,true)==jack)
        assert(Pass.apply(all,{mode="classic",rev=Pass.view(all,now).rev},now))
        assert(Pass.view(all,now).foldEffect=="classic" and Pass.foldEffect(all,true)=="classic")
        ledger.xp=Pass.threshold[45]-200
        Pass.match(pilot,now,{})
        assert(ledger.stage==45 and not Pass.apply(pilot,{mode="jack",rev=ledger.rev},now))
        assert(Pass.apply(pilot,{mode="premium",rev=ledger.rev},now))
        assert(ledger.items[jack] and Pass.foldEffect(pilot)==id)
        assert(Pass.apply(pilot,{mode="jack",rev=ledger.rev},now) and Pass.foldEffect(pilot)==jack)
        pilot.extensions.flightPass=nil
        assert(Pass.foldEffect(pilot)==jack)
        assert(Pass.apply(pilot,{mode="burst",rev=Pass.view(pilot,now).rev},now))
        assert(Pass.foldEffect(pilot)==id)
    end
    local rows={{1,1,"card_blocks"},{5,1,"stamp_brick"},{35,2,"stamp_bear"},{45,1,"card_dino"},
        {15,2,"card_train"},{20,2,"stamp_claw"},{49,2,"card_plush"}}
    for _,r in rows do
        local n,side,key=r[1],r[2],"album_"..r[3]
        assert(Pass.rows[n][side].id==key)
        local pilot=schema.defaults(catalog)
        local before=Pass.view(pilot,now)
        assert(Pass.apply(pilot,{mode="premium",rev=before.rev},now))
        local pass=pilot.extensions.flightPass
        pass.xp=Pass.threshold[n]-200
        pass.seenDays[tostring(Pass.view(pilot,now).day)]=true
        assert(not pass.items[key])
        Pass.match(pilot,now,{})
        assert(pass.stage==n and pass.items[key] and album.owned(pilot)[key],key)
        for _,t in Pass.titles do assert((pass.items[t.id]==true)==(n>=t.stage)) end
    end
    -- A free seasonal skin has no premium, store, chest, trail or bot dependency.
    local Looks=require(root.Shared.LooksRules)
    local key="toybox_playmat"
    local rex="toybox_wind_up_rex"
    local snap="toybox_snap_attack"
    local clockwork=assert(Looks.item(snap))
    local dinosaur=assert(Looks.item(rex))
    assert(dinosaur.trail==snap and dinosaur.matchingTrail==snap)
    assert(clockwork.kind=="trail" and not clockwork.sold and clockwork.passStage==50)
    assert(Pass.rows[50][1].bundle==snap)
    assert(dinosaur.passStage==50 and dinosaur.tier=="legendary" and not dinosaur.sold)
    local plush="toybox_cursed_plush"
    local yarn="toybox_loose_threads"
    do
        local deals=require(root.Shared.DealRules)
        for _,id in {key,rex,snap,plush,yarn,"toybox_rush_hour"} do
            assert(Looks.item(id) and not deals.slot(id),"pass reward in deal pool: "..id)
        end
        local picks=deals.pick(deals.week(now),{},{},{})
        assert(#picks==8,"weekly deal count")
        local seen={}
        for i,id in picks do
            assert(not seen[id] and deals.slot(id)==deals.SLOTS[i] and not id:match("^toybox_"),id)
            seen[id]=true
        end
    end
    -- Access is the durable skin grant. The Stage 49 collectible has
    -- separate artwork and must never grant a preview of the final plane.
    do
        local p=schema.defaults(catalog)
        local function masked()
            local s=Pass.view(p,now)
            local reward=Pass.display(s,50,2)
            assert(Pass.previewable(reward))
            for n,pair in Pass.rows do
                for track,prize in pair do
                    assert(Pass.previewable(Pass.display(s,n,track))==(prize.kind=="look"))
                end
            end
            assert(reward.mystery and not reward.id and not reward.bundle and reward.name=="???")
            assert(Pass.display(s,50,1).id==rex)
            assert(Pass.display(s,49,2).id=="album_card_plush" and Pass.display(s,49,2).name=="Patchwork")
        end
        local function award(mode)
            assert(Pass.apply(p,{mode=mode,rev=Pass.view(p,now).rev},now))
        end
        masked()
        award("premium")
        award("gold")
        award("next")
        assert(p.extensions.collectibles.album_card_plush)
        masked()
        award("finish")
        local skin=Pass.display(Pass.view(p,now),50,2)
        assert(skin.id==plush and skin.bundle==yarn)
        p.extensions.flightPass=nil
        assert(Pass.display(Pass.view(p,now),50,2).id==plush)
        p=schema.defaults(catalog)
        award("finish")
        masked()
        award("premium")
        assert(Pass.display(Pass.view(p,now),50,2).id==plush)
    end
    local doll=assert(Looks.item(plush))
    local threads=assert(Looks.item(yarn))
    assert(doll.trail==yarn and doll.matchingTrail==yarn and Pass.rows[50][2].bundle==yarn)
    assert(threads.passStage==50 and threads.premium and not threads.sold and threads.tier=="secret")
    assert(Pass.rows[45][2].id~=yarn and Pass.rows[49][2].id=="album_card_plush")
    assert(Pass.rows[50][2].id==plush and doll.tier=="secret" and doll.premium and not doll.sold)
    assert(clockwork.tier=="legendary" and Pass.rows[50][1].id==rex)
    do
        -- The original trial stored a placeholder at 45. It never granted a wearable trail.
        local legacy=schema.defaults(catalog)
        Pass.logForMatch(legacy,now)
        local s=legacy.extensions.flightPass
        s.premium,s.stage,s.free,s.paid,s.xp=true,45,45,45,Pass.threshold[45]
        s.items[yarn]=true
        legacy.extensions.collectibles[yarn]=true
        Pass.logForMatch(legacy,now)
        assert(not s.items[yarn] and not Looks.owns(legacy,yarn) and not Looks.wear(legacy,{"loadout1"},"",yarn,"early45"))
        s.stage,s.free,s.paid,s.xp=49,49,49,Pass.threshold[49]
        s.items.album_card_plush=true
        Pass.logForMatch(legacy,now)
        assert(not Looks.owns(legacy,plush) and not Looks.owns(legacy,yarn))
        s.stage,s.free,s.paid,s.xp=50,50,50,Pass.threshold[50]
        s.items[plush]=true
        local before=legacy.paperMilli
        Pass.logForMatch(legacy,now)
        assert(s.items[yarn] and Looks.owns(legacy,yarn) and Looks.owns(legacy,plush))
        legacy.extensions.flightPass=nil
        Pass.logForMatch(legacy,now)
        assert(legacy.paperMilli==before and Looks.owns(legacy,yarn) and Looks.owns(legacy,plush))
    end
    local collector=schema.defaults(catalog)
    Pass.match(collector,now,{})
    local finish=collector.extensions.flightPass
    finish.xp=Pass.threshold[50]-400
    Pass.match(collector,now,{})
    assert(finish.stage==49 and not Looks.owns(collector,rex) and not Looks.owns(collector,snap))
    Pass.match(collector,now,{})
    assert(finish.stage==50 and not finish.premium and Looks.owns(collector,rex))
    assert(Looks.owns(collector,snap))
    collector.extensions.flightPass=nil
    local worn=assert(Looks.wear(collector,{"loadout1"},rex,snap,"rex50")).profile
    assert(worn.looks.worn.loadout1.trail==snap and Looks.wear(collector,{"loadout1"},"",snap,"snap50"))
    assert(not worn.looks.worn.loadout2 and worn.looks.worn.loadout1.skin==rex and schema.validate(worn,catalog))
    do
        local rules=require(root.Shared.ServiceRules)
        assert(rules.onDesk(true,"loadout1","loadout1"))
        assert(not rules.onDesk(true,"loadout2","loadout1"),"same parts do not mean same outfit")
        local copy=assert(Looks.wear(worn,{"loadout2","loadout6"},rex,"","multi")).profile
        assert(copy.looks.worn.loadout1.trail==snap and copy.looks.worn.loadout2.trail=="")
        assert(copy.looks.worn.loadout6.skin==rex and schema.validate(copy,catalog))
        assert(not copy.looks.worn.loadout3 and not worn.looks.worn.loadout6)
    end
    local rush="toybox_rush_hour"
    local road=assert(Looks.item(rush))
    assert(Pass.rows[25][2].id==rush and road.premium and road.passStage==25 and not road.sold)
    local skin=assert(Looks.item(key))
    assert(skin.passStage==25 and skin.tier=="rare" and not skin.robux and not skin.trail)
    assert(Pass.rows[25][1].id==key)
    for _,chest in Looks.config().chests do
        for _,item in Looks.chestItems(chest.id) do assert(item.id~=key and item.id~=rush and item.id~=rex and item.id~=snap and item.id~=plush and item.id~=yarn) end
    end
    local test=schema.defaults(catalog)
    Pass.match(test,now,{})
    local season25=test.extensions.flightPass
    season25.xp=Pass.threshold[25]-400
    Pass.match(test,now,{})
    assert(season25.stage==24 and not Looks.owns(test,key) and not Looks.wear(test,{"loadout1"},key,"","early"))
    Pass.match(test,now,{})
    assert(season25.stage==25 and not season25.premium and Looks.owns(test,key))
    assert(not Looks.owns(test,rush) and not Looks.wear(test,{"loadout1"},key,rush,"free"))
    for _,early in {true,false} do
        local driver=schema.defaults(catalog)
        Pass.match(driver,now,{})
        local run=driver.extensions.flightPass
        local function premium()
            assert(Pass.apply(driver,{rev=Pass.view(driver,now).rev,mode="premium"},now))
        end
        if early then premium() end
        run.xp=Pass.threshold[25]-400
        Pass.match(driver,now,{})
        assert(run.stage==24 and not Looks.owns(driver,rush))
        Pass.match(driver,now,{})
        if not early then premium() end
        assert(run.stage==25 and Looks.owns(driver,rush))
        driver.extensions.flightPass=nil
        local paired=assert(Looks.wear(driver,{"loadout1"},key,rush,"both")).profile
        assert(paired.looks.worn.loadout1.skin==key and paired.looks.worn.loadout1.trail==rush and schema.validate(paired,catalog))
    end
    assert(Looks.wear(test,{"loadout1"},key,"","stage25").profile.looks.worn.loadout1.skin==key)
    test.extensions.flightPass=nil
    assert(Looks.owns(test,key) and schema.validate(test,catalog))
    local free=schema.defaults(catalog)
    Pass.match(free,now,{})
    local season=free.extensions.flightPass
    season.xp=Pass.threshold[45]-400
    Pass.match(free,now,{})
    assert(season.stage==44 and not season.items.album_stamp_dino and not season.items.album_card_dino)
    Pass.match(free,now,{})
    assert(season.stage==45 and not season.premium and season.items.album_stamp_dino and season.items.album_card_dino)
    assert(album.apply(free,"dino:dino"))
    free.extensions.flightPass=nil
    assert(album.current(free)=="dino:dino")
    for _,early in {true,false} do
        local pilot=schema.defaults(catalog)
        local function advance(mode)
            local s=Pass.view(pilot,now)
            return assert(Pass.apply(pilot,{rev=s.rev,mode=mode},now))
        end
        if early then advance("premium") end
        for k,price in {400,550,700,850,1000} do
            local before=Pass.view(pilot,now)
            local earned=advance("skip")
            local after=Pass.view(pilot,now)
            assert(earned.price==price and after.stage==k*10 and after.premium==early)
            assert(not Pass.apply(pilot,{mode="skip",rev=before.rev},now))
        end
        local final=Pass.view(pilot,now)
        assert(Looks.owns(pilot,plush)==early and Looks.owns(pilot,yarn)==early)
        chestTotals(final.stock,early)
        if not early then assert(final.paper==4150 and final.bank.xp==100 and final.bank.paper==100) end
        assert((final.items.album_card_plush==true)==early and final.items.album_card_dino)
        assert(not Pass.skip(final) and final.stock.golden_star==(early and 1 or 0))
        assert(not Pass.apply(pilot,{mode="skip",rev=final.rev},now))
        if not early then advance("premium") end
        local paid=Pass.view(pilot,now)
        assert(album.apply(pilot,"plush:claw") and album.current(pilot)=="plush:claw")
        assert(Looks.owns(pilot,plush) and Looks.wear(pilot,{"loadout1"},plush,"","plush50"))
        assert(paid.items[yarn] and Looks.owns(pilot,yarn))
        local dressed=assert(Looks.wear(pilot,{"loadout1"},plush,yarn,"secret50")).profile
        assert(dressed.looks.worn.loadout1.trail==yarn and schema.validate(dressed,catalog))
        chestTotals(paid.stock,true)
        assert(paid.premium and paid.stock.golden_star==1 and paid.paper==11350)
    end
    for i=0,49 do
        local partial=Pass.threshold[i]+100
        local skip=Pass.skip({stage=i,xp=partial})
        assert(skip.amount==math.min(10,50-i) and skip.price>0)
        assert(skip.xp==Pass.threshold[skip.to]+(i<40 and 100 or 0))
    end
    assert(Pass.skip({stage=48,xp=75200}).price==200)
    assert(Pass.skip({stage=49,xp=79999}).price==1)
    for _,when in {"before","after","end"} do
        local store=service.new({mock=true,catalog=catalog,unix=function()return now end,random=function()return 1 end})
        local rec={Data=schema.defaults(catalog),IsActive=function()return true end}
        assert(store:attach("1001",rec,{connected=true,mapLoaded=true}).status=="ok")
        require(root.Trial.FlightEconomy).seed(rec.Data)
        local function state() return Pass.view(rec.Data,now) end
        local function send(op,reason)
            if type(op)=="string" then op={kind="trialPass",mode=op,rev=state().rev} end
            local prepared=assert(store:prepare("1001",op))
            local r=store:apply("1001",prepared)
            if reason then assert(r.status=="error" and r.code==reason,tostring(r.code)) return end
            assert(r.status=="ok",op.kind.." "..tostring(r.code))
            local old=rec.Data
            assert(store:apply("1001",prepared).replayed and old==rec.Data,"operation replay")
            return r.value
        end
        local base=state()
        send("useXP","empty_bank")
        send("wear","title_locked")
        if when=="before" then send("premium") end
        for n=1,47 do
            send("next")
            local v=state()
            assert(v.stage==n and not v.items[plush] and not v.items[yarn])
            for i,t in Pass.titles do
                assert(t.stage==i*10 and t.name==names[i] and v.unlocked[t.id]==(n>=t.stage))
                if n==t.stage-1 then
                    send({kind="trialPass",mode="wear",title=t.id,rev=v.rev},"title_locked")
                end
            end
        end
        assert(state().stock.golden_star==0)
        send("gold")
        assert(state().stock.blue_ribbon==(when=="before" and 2 or 1) and state().stock.golden_star==(when=="before" and 1 or 0))
        if when=="after" then
            assert(state().paper==base.paper+3650)
            send("premium")
            assert(state().paper==base.paper+10850 and state().stock.golden_star==1)
        end
        send("finish")
        if when=="end" then send("premium") end
        local v=state()
        assert(v.xp==80000 and v.free==50 and v.paid==50)
        assert(v.paper==base.paper+11350 and v.bank.paper==310 and v.bank.xp==325)
        assert(v.stock.golden_star==1 and v.stock.sticker==4 and v.stock.paper==base.stock.paper+2)
        local count=0
        for _ in v.items do count+=1 end
        assert(count==27 and v.items.toybox_mint_condition and v.items.toybox_jack_in_the_box and v.items[yarn] and not v.items.pass_ace and v.items.toybox_cursed_plush and v.items.toybox_wind_up_rex and v.items.toybox_snap_attack)
        send("premium","already_premium")
        send({kind="trialPass",mode="next",rev=v.rev-1},"stale_pass")
        send({kind="trialPass",mode="wear",title="wings",rev=state().rev},"title_locked")
        for _,i in {5,4,3,2,1,5} do
            local t=Pass.titles[i]
            send({kind="trialPass",mode="wear",title=t.id,rev=state().rev})
            assert(awards.worn(rec.Data)==t.id and awards.title(t.id)==names[i] and state().last==names[i].." equipped")
        end
        send("remove")
        assert(awards.worn(rec.Data)=="")
        -- An ordinary boost waiting in the inventory is independent of banked pass minutes.
        rec.Data.keptBoosts.xp_900=1
        send("usePaper")
        send("useXP")
        assert(rec.Data.keptBoosts.xp_900==1,"pass use consumed a saved boost")
        assert(state().bank.paper==295 and state().bank.xp==310)
        assert(rec.Data.boosts.paperSeconds>890 and rec.Data.boosts.xpSeconds>890)
        send({kind="useBoost",boost="xp_900"})
        assert(not rec.Data.keptBoosts.xp_900 and rec.Data.boosts.xpSeconds>1790)
        send({kind="useBoost",boost="xp_900"},"no_boost")
        assert(state().bank.paper==295 and state().bank.xp==310,"inventory use spent pass minutes")
        send({kind="openChest",source="earned",chest="golden_star",opened=0})
        assert(state().stock.golden_star==0)
        send("end")
        assert(state().day==43 and state().stock.golden_star==0)
        send("match","season_closed")
        send({kind="trialPass",mode="wear",title=Pass.titles[1].id,rev=state().rev})
        assert(awards.worn(rec.Data)==Pass.titles[1].id)
        assert(state().xp==80000 and state().paper==v.paper)
    end
    local store=service.new({mock=true,catalog=catalog,unix=function()return now end})
    local rec={Data=schema.defaults(catalog),IsActive=function()return true end}
    assert(store:attach("1010",rec,{connected=true,mapLoaded=true}).status=="ok")
    local function report(eligible)
        local summary={eligible=eligible,completedAt=now,mode="FFA",folds=30,assists=10,damage=5000,paper=1000,
            seconds=480,wins=1,top3=1,targets=9,boosts=20,zone_points=500,zone_folds=5,deaths=0,best_life=20,byGear={}}
        local op=store:prepare("1010",{kind="statistics",passTime=eligible and now or nil,
            statTime=now,flightMillis=92345,trialPlace=2,
            deltas={matches=1,eliminations=30,deaths=0,wins=1},missions=summary})
        local r=store:apply("1010",op)
        assert(r.status=="ok",tostring(r.code))
        assert(store:apply("1010",op).replayed)
        return r.value.finishedMissions
    end
    report(false)
    assert(Pass.view(rec.Data,now).xp==0)
    local xp,missions=0,0
    for i=1,4 do
        local list=report(true)
        xp+=i==1 and 600 or 200
        for _,m in list do
            missions+=1
            xp+=if m.tier=="easy" or m.tier=="medium" or m.tier=="hard" then 250 else 1000
        end
        assert(Pass.view(rec.Data,now).xp==xp,"settled XP")
    end
    assert(missions>0,"mission fixture")
    -- Each result above was applied twice. The second delivery is a replay.
    local economy=require(root.Trial.FlightEconomy)
    local data=rec.Data
    local view=economy.describe(data)
    for _,s in {view.statistics,view.season} do
        assert(s.matches==5 and s.wins==5 and s.eliminations==150 and s.deaths==0)
        assert(s.flightMillis==461725 and s.bestStreak==20 and s.mostFolds==30)
        assert(s.assists==50 and s.damage==25000 and s.best==2 and s.podiums==5)
        assert(s.zonePoints==2500 and s.targets==45)
    end
    view.season.matches=100
    assert(Pass.log(data).matches==5,"view changed server stats")
    local player=game.Players:GetPlayers()[1]
    assert(economy.apply(data,{mode="hold",user=player.UserId,rank=data.prestige,rev=view.rev,early=true}))
    assert(economy.describe(data).season.matches==5 and economy.describe(data).statistics.matches==5)
    local function finish(day)
        local op=store:prepare("1010",{kind="statistics",statTime=now+(day-1)*86400,
            flightMillis=7500,trialPlace=1,careerStreak=2,careerAssists=1,missions=false,
            deltas={matches=1,eliminations=2,deaths=1,wins=0}})
        assert(store:apply("1010",op).status=="ok")
    end
    finish(42)
    finish(43)
    view=economy.describe(rec.Data)
    assert(view.season.matches==6 and view.statistics.matches==7)
    assert(view.season.flightMillis==469225 and view.statistics.flightMillis==476725)
    assert(view.season.best==1 and view.season.bestStreak==20 and view.season.deaths==1)
    rec.Data.extensions.flightPass=nil
    assert(next(economy.describe(rec.Data).season)==nil)
    finish(1)
    view=economy.describe(rec.Data)
    assert(view.season.matches==1 and view.season.bestStreak==2 and view.season.flightMillis==7500)
    assert(view.statistics.matches==8 and view.statistics.bestStreak==20 and view.statistics.flightMillis==484225)
    local pilot=schema.defaults(catalog)
    Pass.match(pilot,now,{{tier="easy"},{tier="two_day"},{tier="fixed"}})
    assert(Pass.view(pilot,now).xp==1850)
    Pass.match(pilot,now+86400,{})
    assert(Pass.view(pilot,now).xp==2450)
    Pass.match(pilot,now+42*86400,{})
    assert(Pass.view(pilot,now).xp==2450)
    return "Season and lifetime records, airborne time, 50 stages, five wearable emotes and Mint Condition, both upgrade orders, five titles, 4+5 chests, boost clock and "..missions.." mission events"
end
