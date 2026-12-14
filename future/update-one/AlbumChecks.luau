-- Run on local Play server only. This file does not ship in the place.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local book=require(root.Trial.PilotCollection)
    local profiles=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local schema=require(root.Shared.ProfileSchema)
    local flight=require(root.Trial.FlightEconomy)
    local catalogue=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    assert(#book.cards==15 and #book.stamps==15)
    local combinations=0
    for i,c in book.cards do
        for j=0,#book.stamps do
            local k=c.key..":"..(j>0 and book.stamps[j].key or "none")
            local a,b=book.indices(k)
            assert(a==i and b==j)
            combinations+=1
        end
    end
    for _,total in {1,3,4,5,6,8,9,15,30,101} do
        for _,per in {6,8,9} do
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
    local function try(choice,ok)
        local op=assert(service:prepare("101",{kind="trialAlbum",choice=choice}))
        local result=service:apply("101",op)
        if ok then
            assert(result.status=="ok" and flight.describe(holder.Data).album==choice)
            assert(service:apply("101",op).replayed)
        else
            assert(result.status=="error" and result.code=="invalid_album")
        end
    end
    assert(book.current(holder.Data)=="train:claw")
    try("bloom:bear",true)
    for _,bad in {"","train:bear:claw","none:claw","train:nothing","train:blocks","bogus:bee",string.rep("x",128)} do
        try(bad,false)
        assert(book.current(holder.Data)=="bloom:bear")
    end
    try("bloom:none",true)
    try("plane:plane",true)
    assert(holder.Data.paperMilli==balance)
    return combinations.." combinations, page boundaries, equip, remove, rejection and replay passed"
end
