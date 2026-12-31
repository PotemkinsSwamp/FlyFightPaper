-- Run on local Play server only. This file does not ship in the place.
return function()
    assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local book=require(root.Trial.PilotCollection)
    local profiles=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local schema=require(root.Shared.ProfileSchema)
    local flight=require(root.Trial.FlightEconomy)
    local catalogue=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    assert(#book.cards>=17 and #book.stamps>=15)
    local unlocked=schema.defaults(catalogue)
    flight.previewAll(unlocked)
    local everything=flight.describe(unlocked)
    local progress=require(root.Trial.Progress)
    assert(everything.level==progress.cap and everything.prestige==progress.max)
    for _,list in {book.cards,book.stamps} do
        for _,item in list do assert(everything.albumOwned[item.id],item.id) end
    end
    for _,entry in book.titles(everything.titleOwned) do assert(everything.titleOwned[entry.id],entry.name) end
    assert(schema.validate(unlocked,catalogue))
    local all=schema.defaults(catalogue)
    local t=require(root.Trial.PassTitles)
    local title=t.at(40).id
    local earned={}
    local collectibles={[title]=true}
    for _,list in {book.cards,book.stamps} do
        for _,item in list do
            if item.goal or item.discovery then earned[item.discovery or item.id]=true else collectibles[item.id]=true end
        end
    end
    all.extensions={collectibles=collectibles,awards={counts={},earned=earned,wear=""}}
    local titles=require(root.Trial.Achievements)
    assert(titles.equip(all,title))
    assert(not titles.equip(all,t.at(50).id))
    assert(not titles.equip(all,"album_card_train"))
    assert(#book.titles(book.ownedTitles(all))==#titles.rows+#t.list)
    local combinations=0
    for i,c in book.cards do
        for j=0,#book.stamps do
            local k=c.key..":"..(j>0 and book.stamps[j].key or "none")
            local a,b=book.indices(k)
            assert(a==i and b==j)
            assert(book.apply(all,k) and book.current(all)==k)
            assert(titles.worn(all)==title)
            assert(titles.equip(all,"") and book.current(all)==k)
            assert(titles.equip(all,title) and book.current(all)==k)
            combinations+=1
        end
    end
    for _,total in {1,3,4,5,6,8,9,15,30,101} do
        for _,per in {5,6,8,9} do
            local seen=0
            for start=1,total,per do
                local now,pages,first,last=book.page(total,per,start)
                assert(now<=pages and first==seen+1 and last-first<per)
                seen=last
            end
            assert(seen==total)
        end
    end
    local service=profiles.new({mock=true,catalog=catalogue,unix=os.time,random=function() return 1 end})
    local holder={Data=schema.defaults(catalogue),IsActive=function()return true end}
    assert(service:attach("101",holder,{connected=true,mapLoaded=true}).status=="ok")
    flight.seed(holder.Data)
    local balance=holder.Data.paperMilli
    local function try(choice,ok,reason)
        local op=assert(service:prepare("101",{kind="trialAlbum",choice=choice}))
        local result=service:apply("101",op)
        if ok then
            assert(result.status=="ok" and flight.describe(holder.Data).album==choice)
            assert(service:apply("101",op).replayed)
        else
            assert(result.status=="error" and result.code==(reason or "invalid_album"))
        end
    end
    assert(book.current(holder.Data)=="graph:plane")
    local function owned(list)
        local n=0
        for _,v in list do if book.owns(holder.Data,v) then n+=1 end end
        return n
    end
    assert(owned(book.cards)==2 and owned(book.stamps)==5)
    assert(not next(flight.describe(holder.Data).titleOwned))
    try("graph:claw",false,"locked_album")
    try("train:plane",false,"locked_album")
    try("ruled:duck",true)
    try("graph:none",true)
    try("rocket:rocket",false,"locked_album")
    local awards=require(root.Trial.Achievements)
    local function record(event)
        local op=assert(service:prepare("101",{kind="trialFlight",event=event}))
        assert(service:apply("101",op).status=="ok")
        assert(service:apply("101",op).replayed)
    end
    for _=1,5 do record("launches") end
    assert(not book.owned(holder.Data).album_stamp_dino)
    for _=1,14 do record("speed") end
    assert(not book.owned(holder.Data).album_stamp_rocket)
    record("speed")
    assert(book.owned(holder.Data).album_stamp_rocket and not book.owned(holder.Data).album_card_rocket)
    for _=16,49 do record("speed") end
    assert(not book.owned(holder.Data).album_card_rocket)
    record("speed")
    try("rocket:rocket",true)
    assert(owned(book.cards)==3 and owned(book.stamps)==6)
    for _,bad in {"","train:bear:claw","none:claw","train:nothing","train:blocks","bogus:bee",string.rep("x",128)} do
        try(bad,false)
        assert(book.current(holder.Data)=="rocket:rocket")
    end
    try("rocket:none",true)
    try("plane:plane",false,"locked_album")
    assert(holder.Data.paperMilli==balance)
    local routes=require(game.ServerScriptService.FlyFightPaper.AlbumRoutes)
    local map=routes.new(workspace.Arena)
    local function trace(a,b,expected)
        local hits={}
        routes.trace(map,{},a,b,function(id)hits[id]=true end)
        if expected then assert(hits[expected],expected) else assert(not next(hits)) end
    end
    assert(#map.planets==(map.town and 3 or 5))
    for i,part in map.planets do
        local point=part.Position-Vector3.yAxis*(part.Size.X/2+22)
        trace(point-Vector3.zAxis*38,point+Vector3.zAxis*38,(map.town and "town" or "lab")..i)
    end
    if map.town then
        assert(#map.spots==5)
        for i,pos in map.spots do
            trace(pos-Vector3.xAxis*60,pos+Vector3.xAxis*24,"vent"..i)
            trace(pos-Vector3.yAxis*112,pos-Vector3.yAxis*120)
        end
        trace(Vector3.new(-470,40,-510),Vector3.new(-422,40,-510),"pond")
        trace(Vector3.new(-470,140,-510),Vector3.new(-422,140,-510))
        trace(Vector3.new(-492,30,-449),Vector3.new(-493,30,-449))
        trace(Vector3.new(-620,40,-510),Vector3.new(-400,40,-510))
    end
    record("vent2") record("vent2") record("lab1") record("lab1")
    record("pond")
    local data=holder.Data
    local now=os.time()
    local pass=require(root.Trial.FlightPass)
    pass.match(data,now,{})
    for _=1,5 do assert(pass.apply(data,{mode="skip",rev=data.extensions.flightPass.rev},now)) end
    assert(pass.apply(data,{mode="wear",title=pass.titles[5].id,rev=data.extensions.flightPass.rev},now))
    assert(book.apply(data,"dino:dino"))
    local player=game.Players:GetPlayers()[1]
    assert(flight.apply(data,{mode="hold",user=player.UserId,rank=data.prestige,rev=flight.describe(data).rev,early=true}))
    assert(data.prestige==1)
    data.extensions.flightPass=nil
    pass.match(data,now,{})
    assert(book.current(data)=="dino:dino" and awards.worn(data)==pass.titles[5].id)
    assert(flight.describe(data).titleOwned[title])
    assert(flight.describe(data).wornTitle==t.at(50).id)
    assert(awards.equip(data,"wings") and book.current(data)=="dino:dino")
    assert(awards.equip(data,title) and book.current(data)=="dino:dino")
    for _,t in pass.titles do assert(pass.view(data,now).unlocked[t.id]) end
    assert(awards.view(data).counts.secrets==1 and awards.view(data).counts.planets==1 and awards.view(data).counts.pond==1)
    assert(book.owned(data).album_card_rocket and not book.owned(data).album_stamp_ufo)
    for i=1,5 do record("vent"..i) record("lab"..i) end
    record("pond") record("pond")
    data=holder.Data
    local function stats(i)
        awards.credit(data,{albumRound=true,careerMatch=true,deltas={matches=1,eliminations=2},careerStreak=2,
            careerAssists=i%2==0 and 3 or 2,albumLate=true,albumPoints=500,albumTargets=2},
            {type="StatisticsApplied",finishedMissions={{tier="easy"},{tier="two_day"}}})
    end
    awards.credit(data,{box=1},{type="PlaytimeBoxTaken"})
    assert(not book.owned(data).album_card_boat)
    awards.credit(data,{box=16},{type="PlaytimeBoxTaken"})
    for i=1,9 do stats(i) end
    assert(not book.owned(data).album_card_lava and book.owned(data).album_stamp_lava)
    stats(10)
    local view=awards.view(data)
    assert(view.counts.planets==5 and view.counts.secrets==5 and view.counts.dailies==10)
    assert(#awards.album>=17)
    -- New categories and extra goals can be appended without changing the
    -- old order. A fourth Explorer card cannot displace a Space card.
    local testRows={}
    for i=1,7 do
        table.insert(testRows,{group="Explorer",id="e"..i})
        if i==2 then table.insert(testRows,{group="Space",id="s1"}) end
    end
    table.insert(testRows,{group="Later",id="m1"})
    local rows=awards.albumRows(testRows)
    assert(#rows==5 and #rows[1].items==3 and #rows[2].items==3 and #rows[3].items==1)
    assert(rows[2].items[1].id=="e4" and rows[3].items[1].id=="e7")
    assert(rows[4].items[1].id=="s1" and rows[5].items[1].id=="m1")
    local seen={}
    for _,section in awards.albumRows(awards.album) do
        assert(#section.items>0 and #section.items<=3)
        for _,item in section.items do
            assert(item.group==section.group and not seen[item.id])
            seen[item.id]=true
        end
    end
    for _,item in awards.album do assert(seen[item.id],item.id) end
    for _,goal in awards.album do
        assert(book.owned(data)[goal.id],goal.id)
        assert(not awards.equip(data,goal.id))
    end
    assert(schema.validate(data,catalogue))
    return combinations.." combinations, page boundaries, equip, remove, rejection and replay passed"
end
