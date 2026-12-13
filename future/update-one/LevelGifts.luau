-- Practice rewards. Each destination level pays once in a climb.
local plan={}
local chests={[35]="Sticker",[45]="Blue Ribbon"}
for level=2,50 do
    local paper=if level==50 then 250 else 10*(1+math.floor(level/10))
    plan[level]=table.freeze({paper=paper,chest=chests[level]})
end
return table.freeze(plan)
