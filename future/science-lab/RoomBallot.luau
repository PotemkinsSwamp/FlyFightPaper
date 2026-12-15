-- A mode appears once. Its map is assigned by the lobby and never taken from a client.
-- Six slates use both rooms. Consecutive votes cannot repeat the whole slate.
local Ballot={}
local winter=script.Parent:FindFirstChild('GiantPose')~=nil
Ballot.names={Lab="Science Lab",Town="Classroom City"}
if winter then Ballot.names.Snow="Snow Day" end
Ballot.modes={"FFA","TDM","CONTROL"}
function Ballot.deal(random,previous,three)
    local mask=random:NextInteger(1,previous and 5 or 6)
    if previous and mask>=previous then mask+=1 end
    if three==true or (three==nil and winter) then
        local locations={"Lab","Town","Snow"}
        local first=table.remove(locations,math.ceil(mask/2))
        return {FFA=first,TDM=locations[1+(mask%2)],CONTROL=locations[2-(mask%2)]},mask
    end
    local pairs={}
    for i,mode in Ballot.modes do
        pairs[mode]=if bit32.btest(mask,2^(i-1)) then "Lab" else "Town"
    end
    return pairs,mask
end
function Ballot.resolve(options,mode)
    assert(options and Ballot.names[options[mode]],"Missing lobby ballot")
    return options[mode]
end
return Ballot
