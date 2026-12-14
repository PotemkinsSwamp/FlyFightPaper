-- Run via Studio on disposable server accounts. Never packaged in the game.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local Pass=require(root.Trial.FlightPass)
    local service=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local schema=require(root.Shared.ProfileSchema)
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local now=os.time()
    assert(Pass.threshold[1]==800 and Pass.threshold[48]==75200 and Pass.threshold[50]==80000)
    assert(Pass.rows[48][1].id=="blue_ribbon" and Pass.rows[48][2].id=="golden_star")
    assert(Pass.premiumPrice==499)
    local album=require(root.Trial.PilotCollection)
    local names={"Toybox Rookie","Action Figure","Limited Edition","Master Collector","Toybox King"}
    local awards=require(root.Trial.Achievements)
    local function chestTotals(now,paid)
        assert(now.paper==(paid and 2 or 1) and now.sticker==(paid and 4 or 2))
        assert(now.blue_ribbon==(paid and 2 or 1) and now.golden_star==(paid and 1 or 0))
    end
    local rows={{1,1,"card_blocks"},{5,1,"stamp_brick"},{35,1,"stamp_bear"},{45,1,"card_dino"},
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
        chestTotals(final.stock,early)
        if not early then assert(final.paper==4150 and final.bank.xp==100 and final.bank.paper==100) end
        assert((final.items.album_card_plush==true)==early and final.items.album_card_dino)
        assert(not Pass.skip(final) and final.stock.golden_star==(early and 1 or 0))
        assert(not Pass.apply(pilot,{mode="skip",rev=final.rev},now))
        if not early then advance("premium") end
        local paid=Pass.view(pilot,now)
        assert(album.apply(pilot,"plush:claw") and album.current(pilot)=="plush:claw")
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
            assert(v.stage==n)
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
        assert(count==25 and not v.items.pass_ace and v.items.toybox_cursed_plush and v.items.toybox_wind_up_rex and v.items.toybox_snap_attack)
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
        send("usePaper")
        send("useXP")
        assert(state().bank.paper==295 and state().bank.xp==310)
        assert(rec.Data.boosts.paperSeconds>890 and rec.Data.boosts.xpSeconds>890)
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
    local pilot=schema.defaults(catalog)
    Pass.match(pilot,now,{{tier="easy"},{tier="two_day"},{tier="fixed"}})
    assert(Pass.view(pilot,now).xp==1850)
    Pass.match(pilot,now+86400,{})
    assert(Pass.view(pilot,now).xp==2450)
    Pass.match(pilot,now+42*86400,{})
    assert(Pass.view(pilot,now).xp==2450)
    return "50 stages, both upgrade orders, five titles, 4+5 chests, boost clock and "..missions.." mission events"
end
