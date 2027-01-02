-- A spot is assigned from a server sample of a standing visitor. A full
-- court needs the same lineup across the whole countdown. No client claims.
local Courts={}
local slots={}
for _,side in {-1,1} do
    local start=if side<0 then 0 else 2
    for n,t in {-1,1} do
        local x=9.55*side+t*4.35
        for row,z in {-10.15,1.31,9.69} do
            slots[#slots+1]={x=x,z=z,team=n,court=start+(if row==1 then 1 else 2),size=if row==1 then 1 else 2}
        end
    end
end
Courts.slots=slots
function Courts.spot(x,y,z)
    if y<1 or y>5.5 then return nil end
    for i,p in slots do
        if (p.x-x)^2+(p.z-z)^2<3.83^2 then return i end
    end
end
function Courts.new()
    return {held={},deadline={},blocked={},lastSample=0}
end
function Courts.sample(state,now,visitors)
    local held,claims={},{}
    for player,place in visitors do
        if slots[place] then
            claims[place]=claims[place] or {}
            table.insert(claims[place],player)
        end
    end
    for i,p in slots do
        local old=state.held[i]
        if old and visitors[old]==i then
            held[i]=old
        elseif claims[i] then
            held[i]=claims[i][1]
        end
        if old~=held[i] or now-state.lastSample>.6 then
            state.deadline[p.court]=nil
        end
    end
    state.lastSample=now
    state.held=held
    local lineups={}
    for court=1,4 do
        local teams={{},{}}
        local full=true
        for i,p in slots do
            if p.court==court then
                if not held[i] then full=false;break end
                table.insert(teams[p.team],held[i])
            end
        end
        if not full then
            state.deadline[court]=nil
            state.blocked[court]=nil
        elseif not state.blocked[court] then
            state.deadline[court]=state.deadline[court] or now+3
            if now>=state.deadline[court] then
                state.blocked[court]=true
                state.deadline[court]=nil
                table.insert(lineups,teams)
            end
        end
    end
    local status={}
    for slot,player in held do
        local member=slots[slot]
        local count=0
        for index in held do
            if slots[index].court==member.court then count+=1 end
        end
        status[player]={slot=slot,count=count,limit=2*member.size,untilTime=state.deadline[member.court]}
    end
    return lineups,status
end
return Courts
