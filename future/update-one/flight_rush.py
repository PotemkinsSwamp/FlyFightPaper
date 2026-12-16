"""Add the Toybox Stage 25 trail to the local FlightTest build after Playmat."""


def install(here, module, patch):
    art = here / 'rush-hour'
    for name in ('Road', 'Icon', 'Card'):
        assert (art / (name + '.png')).stat().st_size > 3000

    def edit(name, anchor, replacement):
        patch(module(name), anchor, replacement)

    def after(name, anchor, extra):
        edit(name, anchor, anchor + '\n' + extra)

    after('LooksRules', 'byID[playmat.id]=playmat', '''    local rush={id="toybox_rush_hour",name="Rush Hour",kind="trail",tier="rare",
        passStage=25,premium=true,sold=false}
    assert(not byID[rush.id])
    table.insert(raw.trails,{id=rush.id,name=rush.name,tier=rush.tier,sold=false})
    byID[rush.id]=rush''')
    edit('HangarCustomize', '("Free Stage "..item.passStage)',
         '((item.premium and "Premium Stage " or "Free Stage ")..item.passStage)')
    edit('HangarCustomize', 'return "Earn on the free Flight Pass at Stage "..item.passStage.."."',
         'return "Earn on the "..(item.premium and "Premium" or "free").." Flight Pass at Stage "..item.passStage.."."')
    after('ChestOpening', 'function Opening.print(id)', '''    if id=="toybox_rush_hour" then
        return "rbxasset://textures/firstfold_vault_paper/RushHour/Card.png",Vector2.new(512,256),Vector2.zero
    end''')
    after('Trails', '["trails"] = JSONTypes.map({', '''        ["toybox_rush_hour"]=JSONTypes.map({
            ["effect"]="rush_hour", ["pieces"]=JSONTypes.array({}),
        }),''')
    edit('HangarTrailPreview', 'local run = if trail.effect == "shard_dust"',
         'local run = if trail.effect == "rush_hour" then 2.1 elseif trail.effect == "shard_dust"')
    fx = 'LegendaryTrailEffects'
    anchor = 'local function makeBeam(s, name, colors, fade)'
    source = (art / 'RushHour.luau').read_text(encoding='utf8')
    edit(fx, anchor, 'local RushHour = (function()\n' + source + '\nend)()\n\n' + anchor)
    after(fx, 'if kind == "leaves" then s.sprigs,s.air = {},{} end',
          '    if kind=="rush_hour" then RushHour.start(s) end')
    after(fx, 'if s.previewSpeed then s.now, s.frame = now, frame else remember(s, now, frame, growth) end',
          '    if s.kind=="rush_hour" then RushHour.step(s,now,frame) return end')
    after(fx, 'function Effects.destroy(s)', '    if s.kind=="rush_hour" then RushHour.stop(s) end')
