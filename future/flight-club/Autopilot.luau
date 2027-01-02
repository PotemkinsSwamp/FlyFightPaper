-- Offline simulator. A seat retains its appearance, but each controller lease
-- owns its events. Never infer the owner from the name printed on the plane.
local Auto = {}
Auto.__index = Auto
local stats={"points","rank","folds","deaths","assists","wins","losses","paper","xp","mission","pass","mastery","airTime","wear","repairs","achievement"}
local function record()
    local r = {}
    for _,k in stats do r[k]=0 end
    return r
end
function Auto.new(name,skill)
    return setmetatable({
        owner=name, skill=math.clamp(math.round(skill),1,4), role="Pilot", lease=1,
        pilot=record(), substitute=record(), asked=nil, returning=false, rematches=0,
    },Auto)
end
function Auto:request(reason,engaged)
    if self.role~="Pilot" or self.asked then return false end
    if reason~="Away" and reason~="Club" and reason~="Duel" then return false end
    if engaged then self.asked=reason;return false end
    self.lease+=1
    self.role=reason
    self.rematches=0
    return true
end
function Auto:credit(id,key,value)
    if self.lease~=id or self.role=="Vacant" or self.pilot[key]==nil then return false end
    local dest=if self.role=="Pilot" then self.pilot else self.substitute
    dest[key]+=value
    return dest==self.pilot
end
function Auto:resume()
    if self.role=="Vacant" then return false end
    if self.asked then self.asked=nil;return true end
    self.returning=self.role~="Pilot"
    return self.returning
end
function Auto:atDesk()
    if self.asked then
        local reason=self.asked
        self.asked=nil
        self:request(reason,false)
    elseif self.returning then
        self.lease+=1
        self.role="Pilot"
        self.returning=false
    end
end
function Auto:rematch()
    if self.role~="Duel" or self.returning or self.rematches>=3 then return false end
    self.rematches+=1
    return true
end
function Auto:depart()
    self.owner=nil
    self.role="Vacant"
    self.lease+=1
    self.returning=false
    self.asked=nil
end
return Auto
