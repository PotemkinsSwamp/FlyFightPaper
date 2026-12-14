"""Connect only the combined preview to trusted flight and profile events."""
def install(module, patch):
    def edit(name,old,new):
        patch(module(name),old,new)

    edit('MatchService','killer.kills += 1','killer.kills += 1; killer.lastFoldAt = event.at')
    edit('MatchService','p[pointsField] += points; p.contribution += points',
         'if kind=="target" then p.albumTargets=(p.albumTargets or 0)+1 end\n    p[pointsField] += points; p.contribution += points')
    # Capture the same immutable result as statistics. Do not depend on a
    # missions payload, which the base server can drop independently.
    edit('RoundRuntime','kind="statistics",trialPlace=row.place,deltas={matches=',
         '''kind="statistics",trialPlace=row.place,
    careerMatch=row.completion==true and not row.devFull and #r.result.participants>1,
    albumRound=row.completion==true and not row.devFull,albumTargets=row.albumTargets or 0,
    albumPoints=row.contribution or 0,albumLate=row.lastFoldAt~=nil and row.lastFoldAt>=r.result.endedAt-60,
    careerFFA=r.mode=="FFA",careerAssists=row.assists or 0,careerStreak=row.bestStreak or 0,
    deltas={matches=''')

    rules='local Awards=require(game.ReplicatedStorage.FlyFightPaper.Trial.Achievements)\n'
    for name in ('ProfileService','ProfileRuntime','FlightService'):
        field=module(name)
        field.text=rules+field.text

    edit('ProfileService','local allowed={trialProgress=true',
         'local allowed={trialFlight=true,trialTitle=true,trialProgress=true')
    anchor='if self.mock and op.kind=="trialProgress" then return Benefits.apply(p,op) end'
    edit('ProfileService',anchor,anchor+'''
    if self.mock and op.kind=="trialTitle" then return Awards.equip(p,op.title) end
    if self.mock and op.kind=="trialFlight" then
        if not Awards.flightEvent(op.event) then return nil,"invalid_flight" end
        return {type="FlightRecorded"}
    end''')
    edit('ProfileService','Benefits.advance(data)\n valid,validation=Schema.validate(data,self.catalog)',
         '''Benefits.advance(data)
 Awards.credit(data,op,result)
 valid,validation=Schema.validate(data,self.catalog)''')
    anchor='e.player:SetAttribute("Prestige",e.snapshot.prestige or 0)'
    edit('ProfileRuntime',anchor,anchor+'\n e.player:SetAttribute("FlightTitle",Awards.worn(e.snapshot))')

    # A tap can be refused. Count the transition out of takeoff, never the
    # input event or an unfreeze after results. Landing counts after docking.
    anchor='flight.onLaunch=function(player) self:firstMinutes(player,4) end'
    edit('RoundRuntime',anchor,anchor+'''
 flight.onMilestone=function(p,event)
  local player=p.player
  if player and not p.practice and not p.drill and self.joined[player] and not player:GetAttribute("DevAll")
      and self.engine.phase=="ACTIVE" then
   return profiles:enqueue(player,{kind="trialFlight",event=event})
  end
 end
 local routes=require(script.Parent.AlbumRoutes)
 local markers=routes.new(workspace.Arena)
 local visited={}
 local lastRound
 flight.onRoute=function(p,a,b)
  if not p.player or p.practice or p.drill or not p.identity or p.player:GetAttribute("DevAll") then return end
  if self.engine.phase~="ACTIVE" or not self.joined[p.player] then return end
  if lastRound~=self.engine.round then lastRound=self.engine.round table.clear(visited) end
  local seen=visited[p.id] or {}
  visited[p.id]=seen
  if seen.life~=p.identity then seen.history={} seen.life=p.identity a=b end
  routes.trace(markers,seen.history,a,b,function(id)
   if not seen[id] and flight.onMilestone(p,id) then seen[id]=true end
  end)
 end''')
    edit('FlightService','  for _,marker in ipairs(self.pickups) do',
         '  if self.onRoute then self.onRoute(p,from,to) end\n  for _,marker in ipairs(self.pickups) do')
    edit('FlightService','if self.onPickup then self.onPickup(p) end',
         'if self.onPickup then self.onPickup(p) end\n    if self.onMilestone then self.onMilestone(p,"speed") end')
    edit('FlightService','if not leg then p.takeoff=nil;self:fly(p);return end',
         '''if not leg then
  p.takeoff=nil
  self:fly(p)
  if self.onMilestone then self.onMilestone(p,"launches") end
  return
 end''')
    anchor='if self.onLand then self.onLand(p) end'
    edit('FlightService',anchor,'if self.onMilestone then self.onMilestone(p,"landings") end\n   '+anchor)
    # Attach to the existing label so its hide and visibility rules still apply.
    anchor='badge.Parent=text'
    edit('FlightService',anchor,anchor+'''
 if p.player then
  local title=Instance.new("TextLabel")
  title.Name="PilotTitle"
  title.BackgroundTransparency=1
  title.Size=UDim2.new(1,0,0,16)
  title.AnchorPoint=Vector2.new(.5,0)
  title.Position=UDim2.new(.5,-11,1,-3)
  title.TextSize=13
  title.Font=Enum.Font.GothamBold
  title.TextColor3=Color3.fromRGB(255,231,145)
  title.TextStrokeTransparency=.15
  title.Parent=text
  local function refresh()
   title:ClearAllChildren()
   local name=Awards.title(p.player:GetAttribute("FlightTitle"))
   local art=require(game.ReplicatedStorage.FlyFightPaper.Trial.PassTitles).picture(title,name,0,0,126,20)
   if art then
    art.AnchorPoint=Vector2.new(.5,0)
    art.Position=UDim2.fromScale(.5,0)
   end
   title.Text=art and "" or name
   title.Visible=name~=""
  end
  refresh()
  local connection=p.player:GetAttributeChangedSignal("FlightTitle"):Connect(refresh)
  title.Destroying:Once(function() connection:Disconnect() end)
 end''')
    edit('ProfileView','local tab,busy,message=1,false,nil',
         'local tab,busy,message=1,false,nil\n    local seenTitles={}')
    edit('ProfileView','for i,title in {"My profile","Level rewards","Prestige"} do',
         '''local firstNew
        local newGroups={}
        if not game.Players.LocalPlayer:GetAttribute("DevAll") then
            for i,row in require(root.Trial.Achievements).rows do
                if state.awards.earned[row.id] and not seenTitles[row.id] then
                    local group=math.ceil(i/3)
                    firstNew=firstNew or group
                    newGroups[group]=true
                end
            end
        end
        if tab==9 then
            selected=selected or firstNew or 1
            require(script.Parent.AwardBoard)(pageRoot,state.awards,selected,change,word,strip,note,newGroups,seenTitles,function(id)
                if busy then return end
                busy=true
                local ok,data=pcall(request,"wear",state.rev,id)
                busy=false
                if ok and data then state=data end
                draw()
            end)
            return
        end
        -- Layout order is independent of routing. Page 4 is the reset review.
        local tabs={{"My profile",1},{"Level rewards",2},{"Prestige",3},{"Achievements",9}}
        for i,entry in tabs do
            local title,destination=entry[1],entry[2]''')
    edit('ProfileView','({196,755,1310})[i],113,433,106,tab==i and "yellow" or "blue",function() change(i) end',
         '''({164,565,966,1367})[i],113,389,106,
                tab==destination and "yellow" or (destination==9 and firstNew) and "green" or "blue",
                function() change(destination) end''')
