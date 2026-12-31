-- Execute in the combined Studio server against new, independent memory records.
return function()
    assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local modules=game.ServerScriptService.FlyFightPaper
    local profiles=require(modules.ProfileService)
    local schema=require(root.Shared.ProfileSchema)
    local commerce=require(root.Shared.CommerceRules)
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local ladder=require(root.Trial.Ladder)
    local progress=require(root.Trial.Progress)
    local flight=require(root.Trial.FlightEconomy)
    local awards=require(root.Trial.Achievements)
    local missions=require(root.Shared.Missions)
    local now=1728000000
    -- Private copy. The player supplies only the live Studio guard for E.apply.
    -- No action is sent to the player's profile or the live profile service.
    local user=game.Players:GetPlayers()[1]
    if user and not user:GetAttribute("InMatch") and not user:GetAttribute("DevAll") then
        local account="582924"
        local holder={Data=schema.defaults(catalog),IsActive=function() return true end}
        local data=holder.Data
        data.xpMilli=progress.threshold(50)
        local up=require(root.Shared.PartUpgrades)
        data.ownership.rubber=true
        data.ownership.boost_band=true
        data.ownership.crayon=true
        data.paperMilli=30000000
        data.presets[5].name="Glider"
        data.presets[5].loadout.wings="wings_1"
        data.presets[5].loadout.weapon_mounts[1]="rubber"
        data.presets[3].loadout.utility="boost_band"
        local service
        local function attach()
            service=profiles.new({mock=true,catalog=catalog,unix=function() return now end,random=function() return 1 end})
            assert(service:attach(account,holder,{connected=true,mapLoaded=true}).status=="ok")
            flight.seed(holder.Data)
        end
        attach()
        flight.markPaid(holder.Data,"rubber")
        local function verifyBalances()
            local available=flight.tokenBalance(holder.Data)
            local wallet=flight.describe(holder.Data).tokens
            assert(available.part==wallet.part and available.gear==wallet.gear)
            assert(available.items==nil and available.kept==nil)
        end
        verifyBalances()
        local function apply(kind,item,refusal,rev)
            local p=holder.Data
            local t=p.extensions.flightTest
            local op={kind="trialProgress",mode=kind,user=user.UserId,rev=rev or t.revision,
                rank=p.prestige,early=progress.level(p)<50,item=item}
            local request=assert(service:prepare(account,op))
            local reply=service:apply(account,request)
            if refusal then
                assert(reply.status=="error" and reply.code==refusal,tostring(reply.code))
                assert(holder.Data==p)
            else
                assert(reply.status=="ok",tostring(reply.code))
                local cost=if kind=="respec" then 10000000 elseif kind=="cap" then -1730000 else 0
                assert(holder.Data.paperMilli==p.paperMilli-cost and holder.Data.extensions.flightTest.revision==t.revision+1,kind.." "..p.paperMilli.." -> "..holder.Data.paperMilli.." rev "..t.revision.." -> "..holder.Data.extensions.flightTest.revision)
                assert(service:apply(account,request).replayed)
                assert(holder.Data.paperMilli==p.paperMilli-cost)
            end
            verifyBalances()
        end
        local function real(input,code)
            local op=assert(service:prepare(account,input))
            local result=service:apply(account,op)
            if code then
                assert(result.status=="error" and result.code==code,tostring(result.code))
            else
                assert(result.status=="ok",tostring(result.code))
                assert(service:apply(account,op).replayed)
            end
            return result.value
        end
        -- Two simulated receipts, one spent and one still in inventory.
        for i=1,2 do real({kind="receipt",receiptId="wallet"..i,grant={kind="upgradeToken"}}) end
        assert(up.tokens(holder.Data,50)==7)
        apply("hold")
        assert(up.tokens(holder.Data,1)==2 and holder.Data.tokensBought==2)
        assert(flight.describe(holder.Data).tokens.saved==2)
        apply("part","rubber","invalid_token")
        apply("part","boost_band","invalid_token")
        apply("part","wings_1","invalid_token")
        local save=service:prepare(account,{kind="preset",slot=3,name="My change",loadout=catalog:starterLoadout()})
        assert(service:apply(account,save).status=="ok")
        local function raise(id,way,how)
            real({kind="upgradePart",part=id,way=way,how=how})
        end
        for i=1,3 do raise("wings_1",1,"paper") end
        raise("wings_1",2,"token")
        apply("part","wings_1","invalid_token")
        raise("wings_1",1,"token")
        apply("part","wings_1")
        local amount=holder.Data.paperMilli
        assert(up.tokens(holder.Data,1)==0)
        real({kind="unfold"},"nothing_used")
        raise("tail_1",1,"paper")
        local undo=real({kind="unfold"})
        assert(undo.refund==200 and undo.back==0 and holder.Data.paperMilli==amount)
        assert(not holder.Data.upgrades.tail_1 and up.tokens(holder.Data,1)==0)
        apply("part","wings_1","invalid_token")
        apply("part","tail_1","trial_unavailable",1)
        for n=2,7 do
            apply("hold")
            local row=holder.Data.upgrades.wings_1
            assert(row[1]==6 and row[2]==3 and row[3]==0 and row[4]==0)
            assert(up.tokens(holder.Data,1)==2 and holder.Data.unfolds==0)
            if n<5 then apply("gear","crayon","invalid_token") end
            if n==5 then
                local wallet=flight.describe(holder.Data).tokens
                assert(wallet.gear==1 and wallet.part==1)
                apply("gear","rubber")
                apply("gear","crayon","invalid_token")
                assert(holder.Data.presets[5].loadout.wings=="wings_1")
            end
        end
        assert(holder.Data.presets[3].name=="My change")
        apply("cap")
        for _,id in {"tail_1","body_standard","nose_1"} do
            for i=1,9 do raise(id,1,"paper") end
            if id=="nose_1" then apply("part",id,"invalid_token") else apply("part",id) end
        end
        apply("gear","boost_band","invalid_token")
        holder.Data.extensions.flightPass=nil
        require(root.Trial.FlightPass).logForMatch(holder.Data,os.time())
        local http=game:GetService("HttpService")
        local encoded=http:JSONEncode(holder.Data.extensions.flightTest.tokens)
        holder.Data=assert(schema.copy(holder.Data))
        holder.Data.extensions.flightTest.tokens=http:JSONDecode(encoded)
        attach()
        local counts={}
        for _,item in flight.describe(holder.Data).tokens.items do
            if item.kept then
                local key=item.kind..item.order
                assert(not counts[key])
                counts[key]=item.id
            end
            assert((item.class~=nil)==(item.kind=="gear"))
        end
        assert(counts.part1=="wings_1" and counts.gear1=="rubber" and counts.part2=="tail_1" and counts.part3=="body_standard")
        for n=8,10 do apply("hold") end
        local final=flight.describe(holder.Data)
        assert(final.tokens.gear==0 and final.tokens.part==0 and final.tokens.used==4)
        assert(holder.Data.ownership.rubber and not holder.Data.upgrades.nose_1)
        assert(holder.Data.presets[5].loadout.wings=="wings_1" and #holder.Data.presets==5)
        assert(up.count(holder.Data.upgrades,"body_standard")==9 and up.tokens(holder.Data,1)==2)
        assert(schema.validate(holder.Data,catalog))
        local before=holder.Data
        before.paperMilli=9999999
        apply("respec",nil,"insufficient_paper")
        assert(before.paperMilli==9999999 and before.upgrades.wings_1)
        before.paperMilli=10000000
        assert(final.tokens.parked[1]==5)
        apply("respec")
        assert(holder.Data.paperMilli==0 and holder.Data.prestige==10 and progress.level(holder.Data)==1)
        local reset=flight.describe(holder.Data)
        assert(reset.tokens.used==0 and reset.tokens.part==3 and reset.tokens.gear==1)
        assert(not holder.Data.ownership.rubber and not next(holder.Data.upgrades))
        assert(up.tokens(holder.Data,1)==2 and holder.Data.presets[5].loadout.wings=="wings_0")
        apply("respec",nil,"no_tokens_spent")
        apply("gear","rubber")
        apply("gear","crayon","invalid_token")
        assert(holder.Data.presets[5].loadout.wings=="wings_1" and holder.Data.ownership.rubber)
        assert(holder.Data.paperMilli==0 and schema.validate(holder.Data,catalog))
    end
    for n=0,10 do
        local service=profiles.new({mock=true,catalog=catalog,unix=function() return now end,random=function() return 1 end})
        local holder={Data=schema.defaults(catalog),IsActive=function()return true end}
        holder.Data.prestige=n
        holder.Data.chests.stock.sticker=2
        local account="1001"
        local ready=service:attach(account,holder,{connected=true,mapLoaded=true})
        assert(ready.status=="ok",ready.code)
        -- Simulate the first join of a pre-beta pilot and a subsequent visit.
        local prior=assert(schema.copy(holder.Data))
        assert(#prior.presets==5 and #prior.rangePresets==5)
        local function sameBuilds()
            for i=1,5 do
                assert(schema.canonical(prior.presets[i])==schema.canonical(holder.Data.presets[i]))
            end
            assert(schema.canonical(prior.rangePresets)==schema.canonical(holder.Data.rangePresets))
        end
        flight.seed(holder.Data)
        sameBuilds()
        assert(#holder.Data.presets==5 and schema.validate(holder.Data,catalog))
        flight.seed(holder.Data)
        sameBuilds()
        assert(#holder.Data.presets==5 and schema.validate(holder.Data,catalog))
        local function apply(op,refused)
            local prepared=assert(service:prepare(account,op))
            local result=service:apply(account,prepared)
            if refused then assert(result.status=="error" and result.code==refused,tostring(result.code)) return end
            assert(result.status=="ok",op.kind.." "..tostring(result.code))
            local balance=holder.Data.paperMilli
            local xp=holder.Data.xpMilli
            local again=service:apply(account,prepared)
            assert(again.replayed and balance==holder.Data.paperMilli and xp==holder.Data.xpMilli,"replay")
            return result.value
        end
        local perks=ladder.totals(n)
        local pilot={GetAttribute=function(_,key) return ({PlaytimeSeconds=0,Prestige=n})[key] end,
            SetAttribute=function() end}
        local clock={playtimeTouch={[pilot]=os.clock()},playtimePending={}}
        require(modules.RoundRuntime).countPlaytime(clock,pilot,10)
        assert(math.abs(clock.playtimePending[pilot]-10*(1+perks.playtime/100))<1e-5)
        clock.playtimeTouch[pilot]=nil
        local counted=clock.playtimePending[pilot]
        require(modules.RoundRuntime).countPlaytime(clock,pilot,10)
        assert(counted==clock.playtimePending[pilot],"idle playtime")
        -- One thousand points, with double boosts, cross several levels.
        local r=apply({kind="contribution",points=1000,multipliers={paper=2,xp=2}})
        assert(r.xpMilli==1360000+13600*n and r.paperMilli==364000+2730*n,"boosted bonus")
        local f=apply({kind="finalBonus",basePaper=100,finalPaper=150,finalXP=200,multipliers={paper=1,xp=1}})
        assert(f.paperMilli==150000+1500*n and f.xpMilli==200000+4000*n,"final bonus")
        local s=flight.describe(holder.Data)
        assert(s.awards.total==0,"XP is not an achievement")
        assert(s.slots==s.level-1 and s.levelPaper==s.slots*10)
        local price=holder.Data.paperMilli
        local arrived=apply({kind="dailyGift",day=now//86400,played=true})
        assert(arrived.type=="DailyGiftArrived" and holder.Data.paperMilli==price,"arrival queues the gift")
        local gift=apply({kind="dailyGift",day=now//86400,claim=true})
        local daily=n>=9 and 110 or 100
        assert(gift.paper==daily and holder.Data.paperMilli-price==daily*1000,"daily gift")
        assert(commerce.dailyGiftReward(2,n).paper==(n>=9 and 138 or 125))
        assert(commerce.dailyGiftReward(3,n).xp_seconds==900 and commerce.dailyGiftReward(7,n).chest=="paper")
        local gap={next=28,lastDay=19998,playedDay=19998,freeSaveDay=0}
        assert(not commerce.giftDropped(gap,20000,n),"one free grace day")
        assert(commerce.giftDropped(gap,20001,n).next==math.max(1,28-perks.back))
        assert(commerce.giftSaved(gap,20001,n).freeSaveDay==20001+perks.free)
        local chest=apply({kind="openChest",opened=0,chest="sticker",source="earned"})
        local before=holder.Data.paperMilli
        local duplicate=apply({kind="openChest",opened=1,chest="sticker",source="earned"})
        local item=require(root.Shared.LooksRules).item(chest.skin)
        assert(duplicate.skin==chest.skin and duplicate.refund==math.floor(item.paper*perks.refund/100))
        assert(holder.Data.paperMilli==before+duplicate.refund*1000 and holder.Data.chests.stock.sticker==0)
        local earned=awards.view(holder.Data)
        assert(earned.earned.gift and earned.earned.box and earned.counts.chests==2 and earned.total==2)
        apply({kind="trialTitle",title="landing"},"title_locked")
        apply({kind="trialFlight",event="wins"},"invalid_flight")
        for _=1,5 do apply({kind="trialFlight",event="launches"}) end
        apply({kind="trialFlight",event="landings"})
        apply({kind="statistics",deltas={wins=1,matches=1,eliminations=5}})
        apply({kind="trialTitle",title="wings"})
        assert(awards.worn(holder.Data)=="wings")
        earned=awards.view(holder.Data)
        assert(earned.counts.launches==5 and earned.counts.landings==1 and earned.total==8)
        earned.earned.wings=nil
        assert(awards.worn(holder.Data)=="wings","view mutated ownership")
        apply({kind="trialTitle",title=""})
        assert(awards.worn(holder.Data)=="")
        if n==0 then
            -- Use separate Studio records. No shortcut is exposed to pilots.
            local record=holder.Data.extensions.awards
            record.counts.careerFolds=4985
            record.counts.fifteenFolds=73
            record.counts.careerMatches=999
            record.counts.streakEight=149
            local finish={kind="statistics",deltas={wins=1,matches=1,eliminations=15},
                careerMatch=false,careerStreak=9,careerAssists=2,careerFFA=true}
            apply(finish)
            assert(awards.view(holder.Data).counts.careerFolds==4985,"solo or practice progress")
            finish.careerMatch=true
            apply(finish)
            local first=awards.view(holder.Data)
            assert(first.earned.nova_legend and not first.reserved.skin_nova and holder.Data.looks.owned.skin_nova)
            assert(first.earned.nova_rush and not first.reserved.trail_nova and holder.Data.looks.owned.trail_nova)
            assert(require(root.Trial.FlightPass).ownsFold(holder.Data,"singularity"))
            assert(first.counts.ffaWins==1 and first.counts.careerAssists==2 and first.counts.careerMatches==1000)
            assert(first.counts.careerFolds==5000 and not first.earned.ink_legend)
            apply({kind="trialTitle",title="ink_legend"},"title_locked")
            apply(finish)
            local second=awards.view(holder.Data)
            assert(second.earned.ink_legend and not second.reserved.skin_ink and holder.Data.looks.owned.skin_ink and holder.Data.looks.owned.trail_ink)
            assert(require(root.Trial.FlightPass).ownsFold(holder.Data,"cut_to_pieces"))
            assert(second.counts.fifteenFolds==75 and second.counts.tenFolds==2)
            apply({kind="trialTitle",title="ink_legend"})
            assert(awards.worn(holder.Data)=="ink_legend" and holder.Data.looks.owned.skin_ink)
            apply({kind="lookWear",slot="skin",lookID="skin_ink",planes={"loadout1"}})
            apply({kind="lookWear",slot="trail",lookID="trail_ink",planes={"loadout1"}})
            local skin,trail=require(root.Shared.LooksRules).worn(holder.Data.looks,"loadout1")
            assert(skin=="skin_ink" and trail=="trail_ink")
        end
        for i=1,6 do
            local want=5
            apply({kind="preset",slot=i,name="Test "..i,loadout=catalog:starterLoadout()},i>want and "locked_loadout" or nil)
            assert((holder.Data.presets[i]~=nil and holder.Data.presets[i].name=="Test "..i)==(i<=want))
        end
        assert(service:view(account,true).status=="ok")
        local free=1+(n>=7 and 2 or n>=3 and 1 or 0)
        for k=1,free+1 do
            local old=holder.Data.missions.daily[1].action
            local expected=k<=free and 0 or 150
            local balance=holder.Data.paperMilli
            assert(missions.swapPrice(holder.Data.missions,"daily",1,n)==expected)
            local result=apply({kind="missionSwap",list="daily",index=1})
            assert(result.price==expected and holder.Data.paperMilli==balance-expected*1000 and holder.Data.missions.daily[1].action~=old)
        end
    end
    local pilot={}
    for _,row in awards.rows do assert(awards.title(row.id)==row.title) end
    for _,kind in {"MissionClaimed","MissionClaimed","MissionClaimed","PlaytimeBoxTaken"} do
        awards.credit(pilot,{}, {type=kind})
    end
    awards.credit(pilot,{mode="cap"},{type="TrialProgress"})
    assert(awards.view(pilot).total==2)
    awards.credit(pilot,{mode="hold"},{type="TrialProgress"})
    for _=1,5 do awards.credit(pilot,{}, {type="ChestOpened"}) end
    assert(awards.view(pilot).earned.graduate and awards.view(pilot).total==5)
    assert(#awards.rows==36 and not awards.rows[24].hint and awards.rows[25].hint)
    for _,row in awards.rows do
        if not row.prize then continue end
        local marks={[row.key]=row.goal-1}
        if row.stat then marks[row.stat]=row.times end
        assert(not awards.complete(row,marks),row.id)
        marks[row.key]=row.goal
        if row.stat then
            marks[row.stat]-=1
            assert(not awards.complete(row,marks),row.id)
            marks[row.stat]+=1
        end
        local full={looks={owned={}},extensions={awards={counts=marks,earned={},wear=""}}}
        awards.credit(full,{mode="hold"},{type="TrialProgress"})
        if row.look then
            assert(full.looks.owned[row.prize] and not awards.view(full).reserved[row.prize],row.id)
        else
            assert(awards.view(full).reserved[row.prize]==row.id,row.id)
        end
        assert(awards.equip(full,row.id))
        awards.credit(full,{mode="hold"},{type="TrialProgress"})
        local after=awards.view(full)
        assert(after.wear==row.id and after.counts[row.key]==row.goal and after.earned[row.id])
        if not row.look then
            assert(awards.equip(full,""))
            assert(awards.view(full).reserved[row.prize]==row.id and not full.looks.owned[row.prize],row.id)
        end
    end
    -- Run each pair with either leg missing, both met, then an extra event.
    local payouts=0
    for _,row in awards.rows do
        if not row.bonus or not row.stat then continue end
        payouts+=1
        for _,key in {row.key,row.stat} do
            local data=schema.defaults(catalog)
            local marks={[row.key]=row.goal,[row.stat]=row.times}
            -- The individual survival payouts have their own threshold tests.
            local prior=if row.linked then {survivor=true,frostfire=true} else {}
            marks[key]-=1
            data.extensions=data.extensions or {}
            data.extensions.awards={counts=marks,earned=prior,wear=""}
            local stock=data.chests.stock
            local balance,earned,paid=data.paperMilli,data.earnedPaperMilli,data.purchasedPaperMilli
            local sticker,ribbon=stock.sticker,stock.blue_ribbon
            awards.credit(data,{event="speedTest"},{type="FlightRecorded"})
            assert(not awards.flightEvent("speedTest"))
            awards.credit(data,{},{type="ChestOpened"})
            assert(not awards.equip(data,row.id) and data.paperMilli==balance and stock.sticker==sticker and stock.blue_ribbon==ribbon)
            marks[key]+=1
            awards.credit(data,{},{type="ChestOpened"})
            assert(awards.equip(data,row.id))
            awards.credit(data,{mode="hold"},{type="TrialProgress"})
            assert(data.paperMilli==balance+(row.bonus.paper or 0)*1000)
            assert(data.earnedPaperMilli==earned+(row.bonus.paper or 0)*1000 and data.purchasedPaperMilli==paid)
            assert(stock.sticker==sticker+(row.bonus.chest=="sticker" and 1 or 0))
            assert(stock.blue_ribbon==ribbon+(row.bonus.chest=="blue_ribbon" and 1 or 0))
            assert(schema.validate(data,catalog))
        end
    end
    assert(payouts==6)
    do
        local looks=require(root.Shared.LooksRules)
        local rules=require(root.Shared.DealRules)
        local id="trail_ink"
        local item=assert(looks.item(id))
        assert(item.kind=="trail" and not item.robux and not item.sold and not rules.slot(id))
        local rec={Data=schema.defaults(catalog),IsActive=function()return true end}
        rec.Data.extensions={awards={counts={careerFolds=2489,tenFolds=24},earned={},wear=""}}
        local function join()
            local s=profiles.new({mock=true,catalog=catalog,unix=function()return now end})
            local r=s:attach("819",rec,{connected=true,mapLoaded=true})
            assert(r.status=="ok",r.code)
            return s
        end
        local s=join()
        local function play(input)
            local op=assert(s:prepare("819",input))
            local r=s:apply("819",op)
            assert(r.status=="ok",r.code)
            assert(s:apply("819",op).replayed)
        end
        local function match(n,credit)
            play({kind="statistics",deltas={matches=1,eliminations=n},careerMatch=credit})
        end
        assert(not looks.wear(rec.Data,{"loadout1"},nil,id,"tooEarly"))
        assert(not looks.grant(rec.Data,id,"notForSale"))
        match(30,false)
        match(10,true)
        assert(not looks.owns(rec.Data,id) and awards.view(rec.Data).counts.careerFolds==2499)
        match(1,true)
        assert(looks.owns(rec.Data,id) and awards.view(rec.Data).earned.ink_rush)
        assert(not awards.view(rec.Data).earned.ink_legend and not rec.Data.looks.owned.skin_ink)
        play({kind="lookWear",slot="trail",lookID=id,planes={"loadout1"}})
        assert(select(2,looks.worn(rec.Data.looks,"loadout1"))==id)
        assert(select(2,looks.worn(rec.Data.looks,"loadout2"))=="")
        s=join()
        assert(select(2,looks.worn(rec.Data.looks,"loadout1"))==id)
        play({kind="lookWear",slot="trail",lookID="",planes={"loadout1"}})
        rec.Data.looks.owned[id]=nil -- prior title-only record
        s=join()
        assert(looks.owns(rec.Data,id) and select(2,looks.worn(rec.Data.looks,"loadout1"))=="")
        local all=schema.defaults(catalog)
        flight.previewAll(all)
        assert(looks.owns(all,id) and schema.validate(all,catalog))
    end
    local recordOwner={Data=schema.defaults(catalog),IsActive=function()return true end}
    local store=profiles.new({mock=true,catalog=catalog,unix=function()return now end,random=function()return 1 end})
    assert(store:attach("810",recordOwner,{connected=true,mapLoaded=true}).status=="ok")
    flight.seed(recordOwner.Data)
    local start=recordOwner.Data.paperMilli
    local initial=recordOwner.Data.chests.stock.sticker
    local function event(key)
        local op=assert(store:prepare("810",{kind="trialFlight",event=key}))
        assert(store:apply("810",op).status=="ok")
        assert(store:apply("810",op).replayed)
    end
    for _=1,25 do event("launches") end
    for _=1,9 do event("landings") end
    assert(recordOwner.Data.paperMilli==start)
    event("landings")
    event("launches")
    assert(recordOwner.Data.paperMilli==start+100000 and awards.view(recordOwner.Data).earned.air_mail)
    for i=1,5 do event("vent"..i) end
    for _=1,3 do event("pond") end
    event("vent1")
    assert(recordOwner.Data.chests.stock.sticker==initial+1 and awards.view(recordOwner.Data).earned.field_trip)
    local album=require(root.Trial.PilotCollection)
    local titles=album.titles(album.ownedTitles(recordOwner.Data))
    for _,item in titles do
        if item.id=="snack" then assert(item.name=="Gerbil Snack" and item.source=="Mind the little paws") end
    end
    assert(awards.equip(recordOwner.Data,"field_trip"))
    assert(awards.equip(recordOwner.Data,"air_mail"))
    assert(recordOwner.Data.paperMilli==start+100000 and recordOwner.Data.chests.stock.sticker==initial+1)
    assert(schema.validate(recordOwner.Data,catalog))
    return true
end
