-- Run on the local ThreeMaps server. No player, DataStore or developer overrides.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local root=game.ReplicatedStorage.FlyFightPaper
    local schema=require(root.Shared.ProfileSchema)
    local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
    local service=require(game.ServerScriptService.FlyFightPaper.ProfileService)
    local pass=require(root.Trial.FlightPass)
    local looks=require(root.Shared.LooksRules)
    local expected={dragon="dragonfire",origami_crane="blossom_break",pixel_invader="pixel_panic",
        ufo="moofo",crystal_jet="crystallized",phantom="soul_snare",noob_blade="oof",
        toybox_cursed_plush="toybox_stuffing_burst"}
    local id,now="60524",os.time()
    local store,record
    local function attach(data)
        if store then store:detach(id) end
        record={Data=assert(schema.copy(data)),IsActive=function()return true end}
        store=service.new({mock=true,catalog=catalog,unix=function()return now end,random=function(n)return n end})
        local result=store:attach(id,record,{connected=true,mapLoaded=true})
        assert(result.status=="ok",tostring(result.code))
    end
    local function send(input,reason)
        local op=assert(store:prepare(id,input))
        local result=store:apply(id,op)
        if reason then assert(result.status=="error" and result.code==reason,tostring(result.code)) return end
        assert(result.status=="ok",tostring(result.code))
        assert(store:apply(id,op).replayed,"duplicate write")
    end
    local function choose(effect,reason)
        send({kind="trialPass",mode="fold",effect=effect,rev=pass.view(record.Data,now).rev},reason)
        if not reason then assert(pass.foldSet(record.Data).equipped==effect,effect) end
    end
    local function check(skin,effect)
        local p=record.Data
        local set=pass.foldSet(p)
        assert(set.classic and set[effect] and set.equipped=="classic",skin)
        assert(looks.owns(p,skin) and looks.owns(p,looks.item(skin).trail))
        for _,other in expected do assert(set[other]==(other==effect),other) end
        assert(not set.toybox_mint_condition and not set.toybox_jack_in_the_box)
        choose(effect)
        attach(record.Data)
        assert(pass.foldEffect(record.Data)==effect and pass.view(record.Data,now).foldEffect==effect)
        choose("classic")
    end
    for skin,effect in expected do
        local old=schema.defaults(catalog)
        old.looks.owned[skin]=true
        old.looks.owned[looks.item(skin).trail]=true
        attach(old)
        check(skin,effect)
        attach(schema.defaults(catalog))
        choose(effect,"effect_locked")
        send({kind="lookUnlock",lookID=skin})
        check(skin,effect)
    end
    -- The Legendary career set is never awarded by a chest or a purchase.
    local cut="cut_to_pieces"
    local shred=schema.defaults(catalog)
    shred.looks.owned.trail_ink=true
    attach(shred)
    choose(cut,"effect_locked")
    shred.extensions={awards={counts={},earned={ink_legend=true},wear=""}}
    attach(shred)
    assert(looks.owns(record.Data,"skin_ink") and pass.foldSet(record.Data)[cut])
    assert(pass.foldEffect(record.Data)=="classic")
    choose(cut)
    attach(record.Data)
    assert(pass.foldEffect(record.Data)==cut)
    send({kind="lookWear",slot="skin",lookID="skin_ink",planes={"loadout1"}})
    choose("classic")
    assert(record.Data.looks.worn.loadout1.skin=="skin_ink")
    attach(record.Data)
    assert(pass.foldEffect(record.Data)=="classic")
    choose(cut)
    send({kind="lookWear",slot="skin",lookID="",planes={"loadout1"}})
    assert(pass.foldEffect(record.Data)==cut)
    local existing=schema.defaults(catalog)
    existing.looks.owned.skin_ink=true
    attach(existing)
    assert(pass.ownsFold(record.Data,cut) and pass.foldEffect(record.Data)=="classic")
    local royal="royal_stamp"
    local chess=schema.defaults(catalog)
    chess.looks.owned.trail_crown=true
    attach(chess)
    choose(royal,"effect_locked")
    chess.extensions={awards={counts={},earned={crown_legend=true},wear=""}}
    attach(chess)
    assert(looks.owns(record.Data,"skin_crown") and pass.foldSet(record.Data)[royal])
    assert(pass.foldEffect(record.Data)=="classic")
    choose(royal)
    attach(record.Data)
    assert(pass.foldEffect(record.Data)==royal)
    send({kind="lookWear",slot="skin",lookID="skin_crown",planes={"loadout1"}})
    choose("classic")
    assert(record.Data.looks.worn.loadout1.skin=="skin_crown")
    local existingQueen=schema.defaults(catalog)
    existingQueen.looks.owned.skin_crown=true
    attach(existingQueen)
    assert(pass.ownsFold(record.Data,royal) and pass.foldEffect(record.Data)=="classic")
    local nova=schema.defaults(catalog)
    nova.extensions={awards={counts={},earned={nova_rush=true},wear=""}}
    attach(nova)
    assert(looks.owns(record.Data,"trail_nova") and not looks.owns(record.Data,"skin_nova"))
    choose("singularity","effect_locked")
    nova.extensions.awards.earned={nova_legend=true}
    attach(nova)
    assert(looks.owns(record.Data,"skin_nova") and looks.owns(record.Data,"trail_nova"))
    assert(pass.foldEffect(record.Data)=="classic")
    choose("singularity")
    send({kind="lookWear",slot="trail",lookID="trail_nova",planes={"loadout1"}})
    attach(record.Data)
    assert(pass.foldEffect(record.Data)=="singularity")
    choose("classic")
    assert(record.Data.looks.worn.loadout1.trail=="trail_nova")
    local fresh=schema.defaults(catalog)
    fresh.chests.stock.golden_star=2
    attach(fresh)
    for _,bad in {"dragon","equipped","toybox_jack_in_the_box","toybox_mint_condition","unknown"} do
        choose(bad,"effect_locked")
    end
    local function chest()
        send({kind="openChest",source="earned",chest="golden_star",opened=record.Data.chests.opened})
    end
    chest()
    assert(record.Data.chests.lastSkin=="phantom")
    check("phantom","soul_snare")
    choose("soul_snare")
    chest()
    assert(record.Data.chests.lastRefund==looks.duplicateRefund("phantom",record.Data.prestige))
    send({kind="lookUnlock",lookID="dragon"})
    choose("oof","effect_locked")
    send({kind="lookWear",slot="skin",lookID="dragon",planes={"loadout1"}})
    assert(pass.foldEffect(record.Data)=="soul_snare")
    choose("dragonfire")
    assert(record.Data.looks.worn.loadout1.skin=="dragon")
    local function step(mode)
        send({kind="trialPass",mode=mode,rev=pass.view(record.Data,now).rev})
    end
    step("finish")
    assert(pass.foldSet(record.Data).toybox_stuffing_burst and not looks.owns(record.Data,"toybox_cursed_plush"))
    assert(not pass.foldSet(record.Data).toybox_jack_in_the_box and pass.foldSet(record.Data).toybox_mint_condition)
    step("premium")
    assert(looks.owns(record.Data,"toybox_cursed_plush") and looks.owns(record.Data,"toybox_loose_threads"))
    assert(pass.foldSet(record.Data).toybox_stuffing_burst and pass.foldSet(record.Data).toybox_jack_in_the_box)
    assert(pass.foldEffect(record.Data)=="dragonfire")
    record.Data.extensions.flightPass=nil
    attach(record.Data)
    assert(pass.foldEffect(record.Data)=="dragonfire")
    choose("toybox_stuffing_burst")
    assert(not pass.ownsFold({looks={owned={spirit_wake=true,toybox_wind_up_rex=true}}},"soul_snare"))
    assert(pass.foldEffect({extensions={foldChoice="oof"}})=="classic")
    store:detach(id)
    return "Event Horizon, Checkmate, Shredder, standalone effects, Classic, 8 existing + 8 new, rejoin, chest, duplicate, loadout, season rollover, pass and locked choices OK"
end
