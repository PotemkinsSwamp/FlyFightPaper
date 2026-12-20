-- Prepend the production flight clock, pattern, candidate function and
-- Burst.trace as described in the checks. Only disposable Studio sessions.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local rand=Random.new(7962)
local filter=Events.candidates
local comparisons,contacts,banked,scans,misses=0,0,0,0,0
local gravity=-Vector3.yAxis*2*HALF_G
local function unit()
    return rand:NextUnitVector()
end
local function runCase(now,dt,index)
    local last=math.min(COUNT,1+math.floor((now-epoch-WARN)/INTERVAL))
    local first=math.max(1,last-math.ceil((MAX_AIR+dt)/INTERVAL))
    local i=if index%13==0 then last else rand:NextInteger(first,last)
    local rock=stoneList[i]
    local age=now-rock.birth
    local target=point(rock,math.max(0,age-dt*.5))
    local delta=unit()*rand:NextNumber(4,if index%17==0 then 670 else 60)
    local middle=target+unit()*(if index%2==0 then 2 else rand:NextNumber(10,170))
    local shot={born=now-dt,position=middle-delta*.5,radius=rand:NextNumber(.05,5)}
    local cap=if index%9==0 then .36 else 1
    local function fire()
        return Burst.trace(shot,delta,now,cap,nil,stoneList,first,last,vent,gravity)
    end
    Events.candidates=function() return nil end
    local original=fire()
    Events.candidates=filter
    local actual=fire()
    comparisons+=1
    if original then
        assert(actual and actual.index==original.index and actual.u==original.u,"different first impact")
        contacts+=1
    else
        assert(not actual,"false contact")
        misses+=1
    end
    -- Test the same relative swept chord as near(), prior to its spherecast.
    local pose=CFrame.new(target+unit()*rand:NextNumber(0,60))
    local previous=CFrame.new(pose.Position+unit()*rand:NextNumber(0,16))*CFrame.fromAxisAngle(unit(),rand:NextNumber(0,2.089))
    local reach=14
    local bucket=filter(stoneList,first,last,now,dt,pose.Position,reach+(pose.Position-previous.Position).Magnitude,true)
    if not bucket then scans+=1 return end
    local prev=0
    for _,candidate in bucket do assert(candidate>prev) prev=candidate end
    for j=first,last do
        local item=stoneList[j]
        local t=now-item.birth
        local lo,hi=math.max(0,t-dt),math.min(t,item.life)
        if item.hit or hi<lo then continue end
        local function relative(a)
            local root=previous:Lerp(pose,math.clamp(1-(t-a)/dt,0,1))
            return root:PointToObjectSpace(point(item,a))
        end
        local a=relative(lo)
        local d=relative(hi)-a
        local closest=a+d*math.clamp(-a:Dot(d)/math.max(1e-6,d:Dot(d)),0,1)
        if closest.Magnitude<=reach+12*item.scale then
            assert(table.find(bucket,j),"banking contact culled")
            banked+=1
        end
    end
end
for pass=1,3 do
    epoch=100+pass*.123
    stoneList=pattern(epoch)
    for _,stone in stoneList do stone.life=rand:NextNumber(3,9.1) end
    for k=1,1550 do
        local dt=({.016,.03,.067,.081,.116,.009,.02})[k%7+1]
        runCase(epoch+WARN+(.011*k+pass*5),dt,k)
        if k%50==0 then
            stoneList[k%300+1].hit=true
            task.wait()
        end
    end
end
assert(contacts>500 and banked>500 and scans>0 and misses>500)
return {cases=comparisons,shotHits=contacts,shotMisses=misses,planeCandidates=banked,fullScans=scans}
