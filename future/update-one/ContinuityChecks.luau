-- Server-side, isolated ThreeMaps only. No live profile or DataStore writes.
-- Pass a copied record to a new service so in-memory replay caches cannot help.
return function()
    assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local schema=require(root.Shared.ProfileSchema)
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local service=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local pass=require(root.Trial.FlightPass)
    local album=require(root.Trial.PilotCollection)
    local economy=require(root.Trial.FlightEconomy)
    local ballot=require(root.Trial.RoomBallot)
    local now=os.time()
    local id="50404"
    local store,record
    local function attach(data)
        record={Data=assert(schema.copy(data)),IsActive=function()return true end}
        store=service.new({mock=true,catalog=catalog,unix=function()return now end})
        local result=store:attach(id,record,{connected=true,mapLoaded=true})
        assert(result.status=="ok",tostring(result.code))
    end
    local function reconnect()
        store:detach(id)
        attach(record.Data)
    end
    local function view()
        return pass.view(record.Data,now)
    end
    local function apply(op)
        local result=store:apply(id,op)
        assert(result.status=="ok" and not result.replayed,tostring(result.code))
        assert(store:apply(id,op).replayed,"Lost retry protection")
    end
    local function send(mode,act)
        local op=store:prepare(id,{kind="trialPass",mode=mode,rev=view().rev,emoteID=act})
        apply(op)
        return op
    end
    local function settlement(number,stamp)
        local op={id="rewardContinuity:"..number,rewardSource="flighttest:"..number,kind="statistics",
            statTime=stamp,passTime=stamp,flightMillis=125000,missions=false,
            albumRound=true,careerMatch=true,careerStreak=2,
            deltas={matches=1,eliminations=3,deaths=1,wins=0}}
        apply(op)
        return op
    end
    attach(schema.defaults(catalog))
    local base=view()
    local first=settlement(1,now)
    assert(view().xp==600 and view().stage==0)
    reconnect()
    assert(store:apply(id,first).replayed and view().xp==600)
    local second=settlement(2,now)
    assert(view().xp==800 and view().stage==1 and view().items.album_card_blocks)
    assert(view().stock.paper==base.stock.paper)
    local purchase=send("premium")
    local credited=view().stock.paper
    assert(credited==base.stock.paper+1)
    reconnect()
    assert(store:apply(id,second).replayed)
    assert(store:apply(id,purchase).code=="old_session_operation")
    assert(view().stock.paper==credited and view().xp==800)
    local retry=store:prepare(id,{kind="trialPass",mode="premium",rev=view().rev})
    assert(store:apply(id,retry).code=="already_premium" and view().stock.paper==credited)
    send("gold")
    assert(view().free==48 and view().paid==48 and view().stock.golden_star==base.stock.golden_star+1)
    send("emote","JackAttack")
    send("emote","BearHug")
    send("jack")
    local title=pass.titles[4].id
    apply(store:prepare(id,{kind="trialPass",mode="wear",title=title,rev=view().rev}))
    assert(album.apply(record.Data,"dino:dino"))
    local at48=view()
    reconnect()
    local function worn()
        local s=view()
        assert(s.leader=="JackAttack" and s.runner_up=="BearHug" and s.foldEffect=="toybox_jack_in_the_box")
        assert(s.worn==title and album.current(record.Data)=="dino:dino")
        assert(s.stock.golden_star==base.stock.golden_star+1)
    end
    worn()
    assert(view().bank.xp==at48.bank.xp and view().bank.paper==at48.bank.paper)
    send("next")
    assert(not view().secretOwned and view().items.album_card_plush and view().items.toybox_mint_condition)
    reconnect()
    assert(not view().secretOwned)
    send("finish")
    local at50=view()
    assert(at50.secretOwned and at50.items.toybox_loose_threads and at50.items.toybox_snap_attack)
    assert(at50.paper==base.paper+11350 and at50.bank.paper==310 and at50.bank.xp==325)
    send("usePaper")
    send("end")
    send("useXP")
    local gap=settlement(3,now)
    local stats=economy.describe(record.Data)
    assert(stats.statistics.matches==3 and stats.season.matches==2)
    assert(stats.awards.counts.albumMatches==3 and stats.albumOwned.album_card_plane,"Missing three-match card")
    assert(stats.awards.counts.careerMatches==3 and stats.awards.counts.doubles==3 and stats.albumOwned.album_stamp_lava)
    assert(stats.statistics.flightMillis==375000 and stats.season.flightMillis==250000)
    local gapBalance=view().bank
    assert(gapBalance.paper==295 and gapBalance.xp==310)
    -- Simulate the same pass replacement as PassChecks. This tests retention,
    -- not a production calendar or the next season's catalogue.
    record.Data.extensions.flightPass=nil
    reconnect()
    worn()
    assert(store:apply(id,gap).replayed)
    local after=view()
    assert(after.stage==0 and not after.premium and after.xp==0 and after.secretOwned)
    assert(after.paper==at50.paper and record.Data.looks.owned.toybox_loose_threads)
    assert(after.bank.paper==gapBalance.paper and after.bank.xp==gapBalance.xp,"Unspent minutes were lost")
    -- Spend from the previous pass before earning any XP on the new one.
    local xpSeconds=record.Data.boosts.xpSeconds
    local spend=send("useXP")
    assert(record.Data.boosts.xpSeconds>xpSeconds+890 and view().bank.xp==295)
    local stale=store:prepare(id,{kind="trialPass",mode="useXP",rev=spend.rev})
    assert(store:apply(id,stale).code=="stale_pass" and view().bank.xp==295)
    assert(record.Data.boosts.xpSeconds<=xpSeconds+900,"Stale claim started another boost")
    settlement(4,now)
    stats=economy.describe(record.Data)
    assert(stats.statistics.matches==4 and stats.season.matches==1 and view().xp==600)
    assert(stats.awards.counts.albumMatches==4 and stats.albumOwned.album_card_plane)
    assert(stats.awards.counts.careerMatches==4 and stats.awards.counts.doubles==4)
    assert(stats.statistics.flightMillis==500000 and stats.season.flightMillis==125000)
    assert(schema.validate(record.Data,catalog))
    -- Old trial saves stored minutes inside the season. Reconnecting twice
    -- must move, not duplicate, those minutes. Test a final partial claim.
    store:detach(id)
    local legacy=schema.defaults(catalog)
    pass.logForMatch(legacy,now)
    legacy.extensions.passBoosts=nil
    legacy.extensions.flightPass.bank={paper=7,xp=23}
    attach(legacy)
    assert(not record.Data.extensions.flightPass.bank)
    assert(record.Data.extensions.passBoosts.paper==7)
    reconnect()
    local visible=view()
    visible.bank.paper=900
    assert(view().bank.paper==7 and view().bank.xp==23)
    send("usePaper")
    assert(view().bank.paper==0 and record.Data.boosts.paperSeconds>410)
    local empty=store:prepare(id,{kind="trialPass",mode="usePaper",rev=view().rev})
    assert(store:apply(id,empty).code=="empty_bank")
    record.Data.extensions.flightPass=nil
    reconnect()
    assert(view().bank.paper==0 and view().bank.xp==23)
    send("skip")
    local added=0
    for i=1,10 do
        local prize=pass.rows[i][1]
        if prize.kind=="boost" and prize.id=="xp" then added+=prize.amount end
    end
    assert(view().bank.xp==23+added and added>0)
    for _,three in {false,true} do
        local rng=Random.new(50404)
        local last
        for i=1,600 do
            local rooms,mask=ballot.deal(rng,last,three)
            assert(mask~=last and rooms.FFA and rooms.TDM and rooms.CONTROL)
            local seen={}
            for _,mode in ballot.modes do seen[ballot.resolve(rooms,mode)]=true end
            assert(seen.Lab and seen.Town and (seen.Snow==true)==three)
            last=mask
        end
    end
    return {reconnects=7,ballots=1200,careerMatches=stats.awards.counts.careerMatches,
        seasonMatches=stats.season.matches,breakMinutes=gapBalance,replacementMinutes=after.bank}
end
