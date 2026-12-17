"""Only the Update 1 builder adds this pair. No ordinary trail pool or product."""
def install(here,module,patch,felt):
    folder=here/'loose-threads'
    for name in ('Button.mesh','Polish1.png','Polish2.png','Polish3.png','Wool.png','Curse.png','Cord.mesh','Roving.mesh','FarCord.mesh','FarRoving.mesh','Card.png'):
        assert (folder/name).stat().st_size>1000
    def edit(name,a,b):
        patch(module(name),a,b)
    def after(name,a,b):
        edit(name,a,a+'\n'+b)
    after('LooksRules','byID[plush.id]=plush','''    local yarn={id="toybox_loose_threads",name="Loose Threads",kind="trail",tier="secret",
        premium=true,passStage=50,sold=false,line="Unravels with Cursed Plush. Premium Stage 50."}
    assert(not byID[yarn.id] and raw.skins[#raw.skins].id==plush.id)
    plush.trail,plush.matchingTrail=yarn.id,yarn.id
    raw.skins[#raw.skins].trail=yarn.id
    table.insert(raw.trails,{id=yarn.id,name=yarn.name,tier=yarn.tier,line=yarn.line,sold=false})
    byID[yarn.id]=yarn''')
    after('ChestOpening','function Opening.print(id)','''    if id=="toybox_loose_threads" then
        return "rbxasset://textures/firstfold_vault_paper/LooseThreads/Card.png",Vector2.new(512,256),Vector2.zero
    end''')
    after('Trails','["trails"] = JSONTypes.map({','''        ["toybox_loose_threads"]=JSONTypes.map({
            ["effect"]="loose_threads",["pieces"]=JSONTypes.array({}),
            ["preview_skin"]="toybox_cursed_plush",["tail"]=JSONTypes.array({-6/465,463/465}),
        }),''')
    edit('PlaneTrails','local span = if skin=="toybox_wind_up_rex" then 16.83 else 8.4',
         'local span = if skin=="toybox_wind_up_rex" or skin=="toybox_cursed_plush" then 16.83 else 8.4')
    edit('HangarTrailPreview','or trail.effect=="snap_attack" then 2.1',
         'or trail.effect=="snap_attack" or trail.effect=="loose_threads" then 2.1')
    fx='LegendaryTrailEffects'
    code=(folder/'LooseThreads.luau').read_text(encoding='utf8').replace('CursedPlush/SET/','CursedPlush/'+felt+'/')
    anchor='local function jaws(s, now)'
    edit(fx,anchor,'local LooseThreads=(function()\n'+code+'\nend)()\n\n'+anchor)
    after(fx,'if kind=="snap_attack" then SnapAttack.start(s,plane) end',
          '    if kind=="loose_threads" then LooseThreads.start(s,plane) end')
    after(fx,'if s.kind=="rush_hour" then RushHour.step(s,now,frame) return end','''    if s.kind=="loose_threads" then
        LooseThreads.step(s,now,frame,previewEye or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position))
        return
    end''')
    after(fx,'function Effects.destroy(s)','    if s.kind=="loose_threads" then LooseThreads.stop(s) end')
