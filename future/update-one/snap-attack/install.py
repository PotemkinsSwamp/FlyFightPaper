"""Snap Attack is paired with the local trial's Rex, outside the normal pools."""
def install(here,module,patch):
    folder=here/'snap-attack'
    for name in ('Cog.mesh','Spring.mesh','Brass.png','Card.png'):
        assert (folder/name).stat().st_size>1000
    def edit(name,anchor,new):
        patch(module(name),anchor,new)
    def after(name,anchor,text):
        edit(name,anchor,anchor+'\n'+text)
    after('LooksRules','byID[rex.id]=rex','''    local snap={id="toybox_snap_attack",name="Snap Attack",kind="trail",tier="legendary",passStage=50,sold=false}
    assert(not byID[snap.id])
    rex.trail,rex.matchingTrail=snap.id,snap.id
    raw.skins[#raw.skins].trail=snap.id
    table.insert(raw.trails,{id=snap.id,name=snap.name,tier=snap.tier,sold=false})
    byID[snap.id]=snap''')
    after('ChestOpening','function Opening.print(id)','''    if id=="toybox_snap_attack" then
        return "rbxasset://textures/firstfold_vault_paper/SnapAttack/Card.png",Vector2.new(512,256),Vector2.zero
    end''')
    # In Rex's 479-unit plan, the outlet face is 446.4 aft and 2 below centre.
    after('Trails','["trails"] = JSONTypes.map({','''        ["toybox_snap_attack"]=JSONTypes.map({
            ["effect"]="snap_attack",["pieces"]=JSONTypes.array({}),
            ["preview_skin"]="toybox_wind_up_rex",["tail"]=JSONTypes.array({-2/479,445.8/479}),
        }),''')
    edit('PlaneTrails','local span = 8.4 -- every whole skin was built 8.4 studs nose to tail (the Ninja\'s scarf trails past that)',
         'local span = if skin=="toybox_wind_up_rex" then 16.83 else 8.4')
    edit('HangarTrailPreview','if trail.effect == "rush_hour" then 2.1',
         'if trail.effect == "rush_hour" or trail.effect=="snap_attack" then 2.1')
    fx='LegendaryTrailEffects'
    code=(folder/'SnapAttack.luau').read_text(encoding='utf8')
    anchor='local function jaws(s, now)'
    edit(fx,anchor,'local SnapAttack=(function()\n'+code+'\nend)()\n\n'+anchor)
    after(fx,'if kind=="rush_hour" then RushHour.start(s) end',
          '    if kind=="snap_attack" then SnapAttack.start(s,plane) end')
    after(fx,'if s.kind=="rush_hour" then RushHour.step(s,now,frame) return end','''    if s.kind=="snap_attack" then
        SnapAttack.step(s,now,frame,previewEye or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position))
        return
    end''')
    after(fx,'function Effects.destroy(s)','    if s.kind=="snap_attack" then SnapAttack.stop(s) end')
