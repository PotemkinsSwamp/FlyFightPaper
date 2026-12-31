-- Isolated post-refresh award tests. Never operates on a connected pilot.
return function()
    assert(game.PlaceId==133648410552438 and game.GameId==10797881360 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local album=require(root.Trial.PilotCollection)
    local goals=require(root.Trial.Achievements)
    local profiles=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local schema=require(root.Shared.ProfileSchema)
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local function run(reverse)
        local service=profiles.new({mock=true,catalog=catalog,unix=os.time,random=function()return 1 end})
        local holder={Data=schema.defaults(catalog),IsActive=function()return true end}
        assert(service:attach("123",holder,{connected=true,mapLoaded=true}).status=="ok")
        local function record(key)
            local op=assert(service:prepare("123",{kind="trialFlight",event=key}))
            assert(service:apply("123",op).status=="ok")
            assert(service:apply("123",op).replayed)
        end
        local checks={
            {"snack","gerbilCaught",1,"snack:none","paper"},
            {"thin_ice","iceFolds",5,"cold:pick","sticker"},
            {"snow_break","snowBroken",5,"graph:brain","paper"},
            {"meteor_break","rocksBroken",10,"graph:rock","paper"},
            {"survivor","lavaSurvived",5,"graph:crispy","sticker"},
            {"frostfire","snowSurvived",5,"graph:flame","sticker"}}
        if reverse then checks[5],checks[6]=checks[6],checks[5] end
        local initial=table.clone(holder.Data.chests.stock)
        for i,v in checks do
            local id,key,n,choice,chest=table.unpack(v)
            local before=table.clone(holder.Data.chests.stock)
            for _=1,n-1 do record(key) end
            assert(not goals.equip(holder.Data,id))
            assert(not album.apply(holder.Data,choice))
            assert(not album.apply(holder.Data,"storm:none"))
            assert(holder.Data.chests.stock[chest]==before[chest])
            record(key)
            assert(goals.equip(holder.Data,id) and album.apply(holder.Data,choice))
            assert(album.current(holder.Data)==choice)
            record(key)
            assert(holder.Data.chests.stock[chest]==before[chest]+1,id)
            assert(goals.view(holder.Data).earned.storm_chaser==(if i==6 then true else nil))
        end
        assert(goals.equip(holder.Data,"storm_chaser"))
        assert(album.apply(holder.Data,"storm:flame"))
        local rewards=album.owned(holder.Data)
        for _,row in goals.rows do
            for _,suffix in row.albumPrizes or {} do assert(rewards["album_"..suffix],suffix) end
        end
        local stocks=holder.Data.chests.stock
        assert(stocks.paper==initial.paper+3 and stocks.sticker==initial.sticker+3)
        assert(stocks.blue_ribbon==initial.blue_ribbon+1)
        assert(schema.validate(holder.Data,catalog))
    end
    run(false)
    run(true)
    return "7 titles, 8 collectibles, 3 Paper + 3 Sticker + 1 Blue Ribbon once in both orders, duplicate and lock checks passed"
end
