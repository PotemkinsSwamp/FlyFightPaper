-- A mode appears once. Its map is assigned by the lobby and never taken from a client.
-- Six slates use both rooms. Consecutive votes cannot repeat the whole slate.
local Ballot={}
Ballot.names={Lab="Science Lab",Town="Classroom City"}
Ballot.modes={"FFA","TDM","CONTROL"}
function Ballot.deal(random,previous)
    local mask=random:NextInteger(1,previous and 5 or 6)
    if previous and mask>=previous then mask+=1 end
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
