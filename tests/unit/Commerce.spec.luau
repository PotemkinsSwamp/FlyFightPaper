local Root=game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules=require(Root.Shared.CommerceRules)
local JSON=require(Root.Generated.JSONTypes)
local Config=require(Root.Generated.Commerce)
local Catalog=require(Root.Shared.Catalog)
local Economy=require(Root.Shared.EconomyRules)
local Emotes=require(Root.Shared.EmoteRules)
local EconomyConfig=require(Root.Generated.Economy)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
local function copy(v)
    if v==JSON.Null or type(v)~="table" then return v end
    local t={}; for k,x in pairs(v) do t[k]=copy(x) end; return t
end
-- The practice (mock) catalog the preview tests read: the real one is live since 2026-12-09 (Alan).
local Mock=copy(Config); Mock.mode="mock"; Mock.live_sales_authorized=false
for _,p in ipairs(Mock.products) do p.enabled=false end
-- Counted from the config, so adding a skin or trail never needs a number changed here.
local function lookProducts() local n=0;for _,p in ipairs(Config.products) do if p.benefit=="look_unlock" then n+=1 end end;return n end
local function emoteProducts() local n=0;for _,emote in Emotes.list() do if Emotes.price(emote.id) then n+=1 end end;return n end
local function boosts() return {xpSeconds=1800,paperSeconds=900,permanentXP=false,permanentPaper=false} end
function Spec.run()
    local result,test=Suite.new()
    test("all immutable configured offers and generated null sentinel",function()
        local c=assert(Rules.catalog(Config)); assert(#c.offers==#Config.products and #c.offers>15)
        assert(c.mode=="live" and c.authorized) -- the shop went live on Alan's word (2026-12-09)
        -- Every offer is on Roblox and enabled, but the plane parts (free since 2026-12-25, their old receipts still count)
        -- and the token and the Unfold until they are made on Roblox.
        local parts=Catalog.new(require(Root.Generated.Catalog))
        for _,p in ipairs(Config.products) do
            local plane=p.catalog_id and parts:get(p.catalog_id).slot~=nil
            local new=p.key=="upgrade_token" or p.key=="unfold"
            assert(new or p.enabled~=plane and (p.enabled or plane),p.key)
            assert((new or p.roblox_product_id~=JSON.Null) and p.approved_robux_price~=JSON.Null,p.key)
        end
        for _,o in ipairs(c.offers) do if o.skipIDs then for _,id in ipairs(o.skipIDs) do assert(c.byID[id]==o) end end end
        for _,r in ipairs({"xp","paper"}) do
            for _,m in ipairs({15,30,60,180,300}) do assert(c.byKey[r.."_boost_"..m.."m"].amount==m*60) end
        end
        for _,n in ipairs({1500,5000,7500,15000,40000}) do assert(c.byKey["paper_pack_"..n].amount==n) end
        local starter=c.byKey.starter_pack
        assert(starter.kind=="developer_product" and starter.benefit=="starter_pack" and starter.amount==nil)
        local jar=c.byKey.paper_jar
        assert(jar.kind=="developer_product" and jar.benefit=="paper_jar" and jar.amount==nil)
        for days=1,7 do -- the paid streak save, 25 R$ a paid day
            local save=c.byKey["streak_save_"..days]
            assert(save.benefit=="streak_save" and save.amount==days and save.approvedPrice==25*days)
            assert(Rules.operation(save).kind=="streakSave" and Rules.operation(save).days==days)
        end
        assert(c.byKey.permanent_2x_xp.kind=="pass" and c.byKey.permanent_2x_paper.amount==2)
        for _,step in ipairs(Rules.MATCH_DOUBLE_STEPS) do
            local offer=assert(c.byKey["match_double_"..step])
            assert(offer.kind=="developer_product" and offer.benefit=="match_double" and offer.amount==step)
        end
    end)
    test("match doubling prices follow the nearest step with lower ties and a 299 cap",function()
        assert(table.isfrozen(Rules.MATCH_DOUBLE_STEPS))
        local steps={10,15,25,35,49,69,99,149,199,249,299}
        assert(#Rules.MATCH_DOUBLE_STEPS==#steps)
        for i,step in ipairs(steps) do assert(Rules.MATCH_DOUBLE_STEPS[i]==step) end
        for _,example in ipairs({{75,10,10},{90,10,12},{250,25,33},{500,49,67},
            {1000,99,133},{2000,199,267},{10000,299,1333},{125,10,17},{200,15,27},{420,35,56}}) do
            local price,worth=Rules.matchDoublePrice(example[1])
            assert(price==example[2] and worth==example[3],tostring(example[1]))
        end
        assert(Rules.matchDoublePrice(nil)==nil)
        for _,paper in ipairs({74,0,-1,75.5,"500",false,{},math.huge,0/0,9007199254740992}) do
            assert(Rules.matchDoublePrice(paper)==nil)
        end
    end)
    test("match doubling grants carry only a real price key without boost ownership",function()
        local catalog=assert(Rules.catalog(Mock));local b=boosts();b.permanentXP=true;b.permanentPaper=true
        local dto=Rules.preview(catalog,b)
        for _,step in ipairs(Rules.MATCH_DOUBLE_STEPS) do
            local offer=catalog.byKey["match_double_"..step];local op=Rules.operation(offer,"unused",7)
            local fields=0;for _ in pairs(op) do fields+=1 end
            assert(op.kind=="matchDouble" and op.key==offer.key and fields==2 and table.isfrozen(op))
            assert(Rules.isMatchDoubleKey(op.key)==true)
            assert(Rules.resource(offer)==nil and not Rules.owned(offer,b))
            local preview;for _,p in ipairs(dto.offers) do if p.key==offer.key then preview=p end end
            assert(preview and preview.available and not preview.ownedPermanent and not preview.onlineTime)
        end
        assert(not Rules.isMatchDoubleKey(nil))
        for _,key in ipairs({false,{},49,"match_double_049","match_double_50","match_double_300","paper_pack_1500","match_double_49extra"}) do
            assert(Rules.isMatchDoubleKey(key)==false)
        end
    end)
    test("part offers cover exactly the guns and boosters that cost Paper; the plane parts' old ones are off sale",function()
        local parts=Catalog.new(require(Root.Generated.Catalog));local starter=assert(Economy.starterOwnership(parts))
        local c=assert(Rules.catalog(Config));local count=0
        for id,definition in pairs(parts.byId) do
            local offer=c.byKey["part_"..id]
            if definition.slot and offer then
                count+=1;assert(not offer.enabled and offer.productID,id)
            elseif not starter[id] and definition.paper_price>0 then
                count+=1
                assert(offer and offer.catalogID==id and offer.kind=="developer_product" and offer.benefit=="part_unlock")
                assert(offer.amount==nil and table.isfrozen(offer))
            else assert(offer==nil) end
        end
        assert(#c.offers==69+count+lookProducts()+emoteProducts()) -- 69 fixed: 53 + the 7 streak saves + the 7 weekly deals + the token and the Unfold
        local fixed=0;for _,offer in ipairs(c.offers) do if offer.benefit~="part_unlock" and offer.benefit~="look_unlock" then fixed+=1 end end
        assert(fixed==69+emoteProducts())
    end)
    test("zero or additional part offers are accepted without a Catalog dependency",function()
        local raw=copy(Config)
        for i=#raw.products,1,-1 do if raw.products[i].benefit=="part_unlock" then table.remove(raw.products,i) end end
        assert(#assert(Rules.catalog(raw)).offers==69+lookProducts()+emoteProducts())
        table.insert(raw.products,{key="part_future_part",kind="developer_product",benefit="part_unlock",catalog_id="future_part",
            roblox_product_id=JSON.Null,approved_robux_price=JSON.Null,enabled=false})
        local offer=assert(Rules.catalog(raw)).byKey.part_future_part
        local op=Rules.operation(offer,"unused",7);local fields=0
        for _ in pairs(op) do fields+=1 end
        assert(op.kind=="partUnlock" and op.catalogID=="future_part" and fields==2 and table.isfrozen(op))
    end)
    test("every fixed offer is still required even when the array contains part offers",function()
        for i,p in ipairs(Config.products) do
            if p.benefit~="part_unlock" and p.benefit~="look_unlock" then
                local raw=copy(Config);table.remove(raw.products,i)
                local catalog,why=Rules.catalog(raw)
                assert(catalog==nil and why=="offer_count",p.key)
            end
        end
        local raw=copy(Config);raw.products[#raw.products+2]=copy(raw.products[16]);assert(Rules.catalog(raw)==nil)
        raw=copy(Config);raw.products[0]=copy(raw.products[16]);assert(Rules.catalog(raw)==nil)
    end)
    test("part keys ids kinds amounts and unknown fields are validated strictly",function()
        local changes={function(p)p.key="part_wrong"end,function(p)p.catalog_id=""end,function(p)p.catalog_id=7 end,
            function(p)p.catalog_id=nil end,function(p)p.kind="pass"end,function(p)p.amount=1 end,
            function(p)p.amount=JSON.Null end,function(p)p.enabled="false"end,function(p)p.extra=true end}
        for _,change in ipairs(changes) do
            local raw=copy(Config);change(raw.products[16]);assert(Rules.catalog(raw)==nil)
        end
        local raw=copy(Config);raw.products[1].catalog_id="staple";assert(Rules.catalog(raw)==nil)
        raw=copy(Config);table.insert(raw.products,copy(raw.products[16]));assert(Rules.catalog(raw)==nil)
    end)
    test("part offers share the fixed offers' mapping price enabled and duplicate id rules",function()
        for _,field in ipairs({"roblox_product_id","approved_robux_price"}) do
            for _,value in ipairs({0,-1,1.5,"12",{}}) do
                local raw=copy(Config);raw.products[16][field]=value;assert(Rules.catalog(raw)==nil)
            end
            local raw=copy(Config);raw.products[16][field]=nil;assert(Rules.catalog(raw)==nil)
        end
        local raw=copy(Config);raw.products[16].roblox_product_id=JSON.Null;raw.products[16].approved_robux_price=JSON.Null
        raw.products[16].skip_product_ids=nil;raw.products[16].enabled=true;assert(Rules.catalog(raw)==nil)
        raw=copy(Config);raw.products[16].approved_robux_price=JSON.Null;assert(Rules.catalog(raw)==nil)
        for _,skips in ipairs({{},{0},{1,2,3,4,5,6,7,8,9,10,11},{1.5},"12",{[2]=5}}) do
            raw=copy(Config);raw.products[16].skip_product_ids=skips;assert(Rules.catalog(raw)==nil)
        end
        raw=copy(Config);raw.products[16].skip_product_ids={raw.products[1].roblox_product_id};assert(Rules.catalog(raw)==nil)
        for _,other in ipairs({1,17}) do
            raw=copy(Config)
            for _,i in ipairs({16,other}) do raw.products[i].roblox_product_id=99;raw.products[i].approved_robux_price=10 end
            assert(Rules.catalog(raw)==nil)
        end
    end)
    test("mock disabled offers preview without a real price or fabricated entitlement",function()
        local dto=Rules.preview(assert(Rules.catalog(Mock)),boosts())
        assert(dto.label=="DEVELOPMENT ONLY - no real purchase" and dto.remainingTimeBasis=="last_durable")
        assert(#dto.offers==#Config.products)
        for _,p in ipairs(dto.offers) do
            assert(p.available==(p.benefit~="part_unlock") and p.robuxPrice==nil and p.productID==nil and p.label==dto.label)
            if p.benefit=="part_unlock" then assert(p.key=="part_"..p.catalogID and not p.onlineTime and not p.ownedPermanent) end
        end
        assert(dto.xp.remainingSeconds==1800 and dto.paper.remainingSeconds==900)
    end)
    test("permanent disables redundant resource offers while preserving dormant indicators and two cap",function()
        local b=boosts(); b.permanentXP=true
        local dto=Rules.preview(assert(Rules.catalog(Mock)),b)
        assert(dto.xp.multiplier==2 and dto.paper.multiplier==2 and dto.xp.remainingSeconds==1800)
        for _,p in ipairs(dto.offers) do
            if p.benefit=="xp_seconds" or p.benefit=="permanent_xp" then assert(not p.available and p.reason=="permanent_owned")
            else assert(p.available==(p.benefit~="part_unlock")) end
        end
    end)
    test("nil and arbitrary empty tables do not impersonate generated JSON null",function()
        for _,field in ipairs({"roblox_product_id","approved_robux_price"}) do
            local c=copy(Config); c.products[1][field]=nil; assert(Rules.catalog(c)==nil)
            c=copy(Config); c.products[1][field]={}; assert(Rules.catalog(c)==nil)
        end
    end)
    test("unknown malformed duplicate keys and immutable changes fail closed",function()
        local changes={function(c) c.products[1].key="unknown" end,
            function(c) c.products[1].amount=901 end,function(c) c.products[1].kind="pass" end,
            function(c) c.products[1].benefit="paper_seconds" end,function(c) c.products[1].enabled="false" end,
            function(c) c.products[2]=copy(c.products[1]) end,function(c) c.products[1].extra=true end,
            function(c) c.products[16]=copy(c.products[1]) end,function(c) c.products[1]=false end,
            function(c) c.unknown=true end,function(c) c.multiplier_cap_per_resource=4 end}
        for _,change in ipairs(changes) do local c=copy(Config); change(c); assert(Rules.catalog(c)==nil) end
    end)
    test("bad partial enabled and duplicate platform mappings fail closed",function()
        for _,id in ipairs({0,-1,1.5,math.huge,0/0,"12",{}}) do
            local c=copy(Config); c.products[1].roblox_product_id=id; c.products[1].approved_robux_price=10
            assert(Rules.catalog(c)==nil)
        end
        local c=copy(Config); c.products[1].roblox_product_id=JSON.Null; c.products[1].approved_robux_price=JSON.Null
        c.products[1].enabled=true; assert(Rules.catalog(c)==nil)
        c=copy(Config); c.products[1].approved_robux_price=JSON.Null; assert(Rules.catalog(c)==nil)
        c=copy(Config)
        for i=1,2 do c.products[i].roblox_product_id=12; c.products[i].approved_robux_price=10 end
        assert(Rules.catalog(c)==nil)
    end)
    test("catalog detaches mutable configuration and freezes identities",function()
        local raw=copy(Config); local c=assert(Rules.catalog(raw)); raw.products[1].amount=1
        assert(c.offers[1].amount==900 and table.isfrozen(c) and table.isfrozen(c.offers[1]))
        assert(not pcall(function() c.offers[1].amount=1 end))
    end)
    test("only paid emotes have product keys, each mapped to its product at its group's price, all on sale",function()
        local c=assert(Rules.catalog(Config))
        local profile={emotes={owned={Nap=true}}}
        for _,emote in Emotes.list() do
            local key="emote_"..emote.id
            local offer=c.byKey[key]
            if Emotes.price(emote.id) then
                assert(offer and offer.emoteID==emote.id and offer.benefit=="emote_unlock" and offer.kind=="developer_product")
                assert(offer.enabled and type(offer.productID)=="number" and offer.approvedPrice==Emotes.price(emote.id).robux)
                local grant=Rules.operation(offer)
                assert(grant.kind=="emoteUnlock" and grant.emoteID==emote.id)
                assert(Rules.owned(offer,boosts(),profile)==(emote.id=="Nap"))
            else assert(offer==nil) end
        end
    end)
    test("typed semantic operations contain no XP for purchased Paper and no client CAS or amount path",function()
        local c=assert(Rules.catalog(Config))
        local paper=Rules.operation(c.byKey.paper_pack_5000,"mock-purchase:abc",7)
        assert(paper.kind=="purchasedPaper" and paper.wholePaper==5000 and paper.packKey=="paper_pack_5000" and paper.points==nil and paper.multipliers==nil)
        local duration=Rules.operation(c.byKey.xp_boost_300m,"mock-purchase:def",8)
        assert(duration.kind=="boostIntent" and duration.resource=="xp" and duration.seconds==18000)
        local pass=Rules.operation(c.byKey.permanent_2x_paper,"mock-purchase:ghi",9)
        assert(pass.action=="permanent" and pass.seconds==nil and table.isfrozen(pass))
        local starter=Rules.operation(c.byKey.starter_pack)
        assert(starter.kind=="starterPack" and starter.wholePaper==nil and starter.resource==nil and table.isfrozen(starter))
        local jar=Rules.operation(c.byKey.paper_jar,"unused",7);local fields=0
        for _ in pairs(jar) do fields+=1 end
        assert(jar.kind=="paperJar" and fields==1 and table.isfrozen(jar))
    end)
    test("new packs bundle and jar reject mismatched benefits amounts and unexpected fields",function()
        for _,key in ipairs({"paper_pack_7500","paper_pack_40000","starter_pack","paper_jar"}) do
            for _,change in ipairs({function(p)p.kind="pass"end,function(p)p.benefit="xp_seconds"end,
                function(p)p.amount=1 end,function(p)p.catalog_id="wings_1"end,function(p)p.extra=true end}) do
                local raw=copy(Config)
                for _,p in ipairs(raw.products) do if p.key==key then change(p) end end
                assert(Rules.catalog(raw)==nil,key)
            end
        end
    end)
    test("live DTO cannot initiate checkout or display fixture prices",function()
        local c=copy(Config); c.mode="live"; c.live_sales_authorized=true
        for i,p in ipairs(c.products) do p.roblox_product_id=100+i; p.approved_robux_price=10; p.enabled=true end
        local dto=Rules.preview(assert(Rules.catalog(c)),boosts())
        for _,p in ipairs(dto.offers) do assert(not p.available and p.robuxPrice==nil) end
    end)
    test("Prestige warning on a Robux part: the skip sentence only when a skip is being sold",function()
        local own="You own this part forever. After Prestige, reach Level 20 to use it again for free."
        assert(Rules.prestigeWarning(20,20)==own and Rules.prestigeWarning(20,31)==own)
        assert(Rules.prestigeWarning(20,19)==own.." Only the level skip expires.")
    end)
    test("part Robux: the part's price, plus 10% a level away to skip, capped at the part's price, ending in 9",function()
        local function is(t,b,s,total,base,skip) assert(total==t and base==b and skip==s,("%d %d %d"):format(total,base,skip)) end -- (the call goes last: only a last call passes all its answers)
        is(799,799,0,Rules.partRobux(18500,20,20)) -- capped at 799 (Alan 2026-12-06)
        is(799,799,0,Rules.partRobux(18500,20,25))
        is(879,799,80,Rules.partRobux(18500,20,19))
        is(1199,799,400,Rules.partRobux(18500,20,15))
        is(1599,799,800,Rules.partRobux(18500,20,10))
        is(1599,799,800,Rules.partRobux(18500,20,1)) -- capped at double
        is(59,49,10,Rules.partRobux(700,3,2)) -- a small skip still costs something
        assert(Rules.partBaseRobux(32000)==799 and Rules.partBaseRobux(13000)==599)
        -- "Cheaper than Paper packs" stays true: every part's Robux is below the cheapest packs that cover its Paper
        -- (pack prices: ShopScreen PRICE).
        local packs={{1500,99},{5000,299},{7500,549},{15000,799},{40000,1999}}
        local cost={[0]=0} -- cheapest Robux for each 100 Paper needed
        for n=1,400 do
            cost[n]=math.huge
            for _,p in packs do cost[n]=math.min(cost[n],p[2]+cost[math.max(0,n-p[1]//100)]) end
        end
        local function cheapest(need) return cost[math.ceil(need/100)] end
        for _,part in pairs(Catalog.new(require(Root.Generated.Catalog)).byId) do
            if (part.paper_price or 0)>0 then
                assert(Rules.partBaseRobux(part.paper_price)<cheapest(part.paper_price),part.id)
            end
        end
    end)
    return result
end
return Spec
