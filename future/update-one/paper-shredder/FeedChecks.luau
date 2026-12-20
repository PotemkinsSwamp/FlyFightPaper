-- Run inside the local study with preview.py --check. No objects enter the match.
local function check()
    local pilots={}
    local function pilot(id,skin,team,state,inHand)
        local model=Instance.new("Model")
        model.Name=id
        model:SetAttribute("Skin",skin)
        model:SetAttribute("Team",team)
        model:SetAttribute("State",state or "FLYING")
        model:SetAttribute("InHand",inHand)
        table.insert(pilots,model)
        return model
    end
    pilot("me","digital_camo")
    pilot("desk","lava","","DESK")
    pilot("held","eight_bit","",nil,true)
    local _,empty=pick(pilots,"me",0)
    assert(empty,"Included a grounded or local plane")
    local opponent=pilot("a","tie_dye")
    pilot("b","tie_dye")
    pilot("c","","team:1")
    pilot("d","","team:2")
    pilot("e","","")
    local snapshot=pick(pilots,"me",0)
    for i,key in {"tie_dye","Red","Blue","Red & blue","tie_dye"} do
        local match,demo=pick(pilots,"me",i-1)
        assert(not demo and match.id==key,key)
    end
    opponent:SetAttribute("Skin","toybox_playmat")
    assert(snapshot.id=="tie_dye" and pick(pilots,"me",0).id=="toybox_playmat")
    for _,p in pilots do p:Destroy() end
    for key in shapes do
        local style=printFor(key,"")
        assert(style.id==key and style.texture:find("rbxassetid://",1,true),key)
    end
    -- Actual editable vertices must stay inside the rollers, even on the
    -- first frame of a fresh print. At least the nose is always past the bite.
    for _,mirror in {false,true} do
        for _,center in {1,.5,-1.5} do
            local item=if center<0 then scrap else dart
            local high=-math.huge
            for step=0,60 do
                feed.route(item,period*step/60,center,mirror)
                local low=math.huge
                for _,v in item.points do
                    local p=item.mesh:GetPosition(v.id)
                    assert(math.abs(p.Z)<.91 and p.Y<.61 and p.Y> -1.02,"escaped cutter")
                    low=math.min(low,p.Y)
                    high=math.max(high,p.Y)
                end
                assert(low<-.095,"floating above the teeth")
            end
            assert(high>.18,"no paper visible over the cutter")
        end
    end
    for i=0,10 do
        local start=i*period
        motion(start+feed.exitDelay*.5)
        local selected=dart.sheet:GetAttribute("Print")
        assert(selected and returns.sheet.Transparency==1)
        motion(start+period*.48)
        for _,item in {dart,scrap,returns} do
            assert(item.sheet:GetAttribute("Print")==selected and item.sheet.TextureID==dart.sheet.TextureID)
        end
        assert(returns.sheet.Transparency==0)
    end
    active=nil
    lastStep=-1
    return "Passed feed checks"
end
checks=check()
