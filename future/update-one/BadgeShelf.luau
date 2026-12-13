-- Local art selector. Never changes level, inventory, perks or saved progress.
local root=game.ReplicatedStorage.FlyFightPaper
local ranks=require(root.Shared.Ranks)
local A=require(root.Shared.UIAssets)
local UI=require(script.Parent.PaperUI)
local medal=require(script.Parent.PrestigeFrame)
local preview={tier=10}
function preview.select(index,tier)
    preview.index,preview.prestige=index,tier
    root.Trial.TryBadge:FireServer(index or 0,tier or 0)
end

function preview.draw(parent,go,word,strip,note)
    local function refresh() go(5) end
    local function shift(by)
        preview.tier=(preview.tier+by-1)%10+1
        refresh()
    end
    local n=preview.tier
    strip(parent,"My profile",167,120,343,94,"blue",function() go(1) end)
    strip(parent,"Previous",570,124,247,84,"green",function() shift(-1) end)
    note(parent,"Prestige "..n.."   /   "..medal.label(n),830,120,571,90,nil,48)
    strip(parent,"Next",1424,124,282,84,"green",function() shift(1) end)
    for i,title in ranks.NAMES do
        local x=176+(i-1)%5*315
        local y=i<=5 and 242 or 531
        local card=UI.image(parent,"Badge"..i,A.shop.itemSquare,x,y,286,273)
        card.ScaleType=Enum.ScaleType.Stretch
        local selected=preview.index==i and preview.prestige==n
        if selected then card.ImageColor3=Color3.fromRGB(255,218,108) end
        local face=UI.image(card,"RankBadge","",37,9,212,212)
        medal.paint(face,math.max(1,(i-1)*5),n)
        word(card,title,18,214,250,48,45)
        local hit=Instance.new("TextButton")
        hit.Name="Try"..title
        hit.BackgroundTransparency=1
        hit.Text=""
        hit.Size=UDim2.fromScale(1,1)
        hit.ZIndex=10
        hit.Parent=card
        hit.Activated:Connect(function()
            preview.select(i,n)
            refresh()
        end)
    end
    local message=preview.index and ("Flight preview   /   "..ranks.NAMES[preview.index].." at Prestige "..preview.prestige) or "Tap a badge to try it on your flight ID and plane."
    note(parent,message,176,838,1115,100,nil,48)
    strip(parent,"Clear preview",1335,838,359,97,"red",function()
        preview.select(nil,nil)
        refresh()
    end)
end

function preview.fit(badge,level,prestige)
    if preview.index then
        medal.apply(badge,math.max(1,(preview.index-1)*5),preview.prestige)
        return ranks.NAMES[preview.index]
    end
    medal.apply(badge,level,prestige)
    return ranks.name(level)
end
return preview
