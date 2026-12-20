-- Ordered candidates for the original swept tests. Each cell includes all
-- eight neighbours. A stone omitted from this cell is at least CELL away
-- on X or Z at the sample time. Neither spin nor gravity moves it sideways.
local CELL,WINDOW=144,.080
local buckets,empty={},{}
local builtAt,source,fromIndex,toIndex
local maxHorizontal,maxRadius,maxSpeed
local function rebuild(now,first,last)
    table.clear(buckets)
    builtAt,source=now,stoneList
    fromIndex=math.max(1,first-4)
    toIndex=math.min(#stoneList,last+math.ceil(WINDOW/INTERVAL)+1)
    maxHorizontal,maxRadius,maxSpeed=0,0,0
    for i=fromIndex,toIndex do
        local stone=stoneList[i]
        if stone.hit then continue end
        local t=math.max(0,now-stone.birth)
        local p=point(stone,t)
        local v=stone.speed
        maxHorizontal=math.max(maxHorizontal,math.sqrt(v.X*v.X+v.Z*v.Z))
        local lastSpeed=v-Vector3.yAxis*(2*HALF_G*Events.arcTime(stone,t+WINDOW))
        maxSpeed=math.max(maxSpeed,v.Magnitude,lastSpeed.Magnitude)
        maxRadius=math.max(maxRadius,12*stone.scale)
        local x,z=math.floor(p.X/CELL),math.floor(p.Z/CELL)
        for j=x-1,x+1 do
            for k=z-1,z+1 do
                local key=j*4096+k
                local bucket=buckets[key]
                if not bucket then
                    bucket={}
                    buckets[key]=bucket
                end
                bucket[#bucket+1]=i
            end
        end
    end
end

function Events.candidates(stones,first,last,now,dt,center,reach,turn)
    if stones~=stoneList or not epoch or first>last or dt<0 or dt>WINDOW then return nil end
    if source~=stones or now<builtAt or now-builtAt>=WINDOW or first<fromIndex or last>toIndex then
        rebuild(now,first,last)
    end
    -- arcTime never advances faster than real time. A shot's segment is
    -- enclosed by reach. For a banking plane the inverse poses at the ends
    -- differ by at most 120 degrees, so their blend retains >= half the
    -- length of the same vector. Larger turns take the original full scan.
    -- In the plane's local frame, vertical travel also contributes.
    local span=math.max(dt,now-builtAt)
    local bound=if turn then 2*(reach+maxRadius+maxSpeed*dt)+maxHorizontal*span
        else reach+maxRadius+maxHorizontal*span
    if bound+.1>=CELL then return nil end
    local key=math.floor(center.X/CELL)*4096+math.floor(center.Z/CELL)
    return buckets[key] or empty
end
