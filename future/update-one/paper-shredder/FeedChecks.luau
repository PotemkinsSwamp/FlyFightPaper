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
    assert(not feed.creditedPrint(nil))
    assert(feed.creditedPrint("|team:1").id=="Red")
    assert(feed.creditedPrint("|team:2").id=="Blue")
    assert(feed.creditedPrint("|").id=="Red & blue")
    assert(feed.creditedPrint("tie_dye|team:1").id=="tie_dye")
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
    -- Exercise the live trail too. The study's intake only draws the print.
    local origin=returns.sheet.CFrame
    local track,draw=feed.motion(false)
    local chips={}
    for _,v in returns.points do
        chips[v.chip]=(chips[v.chip] or 0)+1
    end
    for i=1,18 do assert(chips[i]>=10,"missing paper chip") end
    local byId={}
    for _,v in returns.points do byId[v.id]=v.chip end
    local bridges={}
    for _,id in returns.mesh:GetFaces() do
        local f=returns.mesh:GetFaceVertices(id)
        if byId[f[1]]~=byId[f[2]] or byId[f[2]]~=byId[f[3]] then table.insert(bridges,f) end
    end
    assert(#bridges>0)
    for _,sign in {-1,1} do
        local side={plume=returns,side=sign,sizes={}}
        for i=0,60 do
            local cf=CFrame.Angles(0,i*.045,0)*CFrame.new(23,0,0)*CFrame.Angles(0,0,i*.035)
            track(cf,1/30,1)
            draw(side,i/30,cf,false)
            for _,face in bridges do
                local a,b,c=returns.mesh:GetPosition(face[1]),returns.mesh:GetPosition(face[2]),returns.mesh:GetPosition(face[3])
                assert((b-a):Cross(c-a).Magnitude<.0001,"ribbon between chips")
            end
            for _,v in returns.points do
                assert(returns.mesh:GetPosition(v.id).Magnitude<28,"paper escaped the turn")
            end
        end
    end
    returns.sheet.CFrame=origin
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
