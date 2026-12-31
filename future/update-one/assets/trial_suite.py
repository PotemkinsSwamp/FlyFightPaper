"""Run the unmodified Studio suite and the isolated Update 1 checks in a local ThreeMaps Play server."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from bind import PLACE
from mirror import inspect_place, ROOTS

CLI = Path(__file__).resolve().parents[3] / 'tools/studio_cli.py'
# Replace only assertions or fixtures whose contracts changed. The original suites
# stay byte-for-byte available in Studio and run first. Never edit the live services.
CHANGES = {
    'LightMode': [
        ('local wall, lamp, sign = part("Wall"), part("Wall"), part("Wall")',
         'local wall, lamp, sign = Instance.new("MeshPart"), part("Wall"), part("Wall")\n        wall.Name="Wall"'),
    ],
    'MockShop': [
        ('assert(f.calls==2);f.player:Destroy()',
         'assert(f.calls==4 and f.input.resource=="paper" and f.input.action=="duration" and f.input.seconds==900);f.player:Destroy()'),
    ],
    'PartUpgrades': [
        ('p.tokensBought==0 and p.unfolds==0 and f:tokens()==0',
         'p.tokensBought==2 and p.unfolds==0 and f:tokens()==2'),
    ],
    'ProfileRuntime': [
        ('assert(Emotes.owns(data.emotes,emote.id),emote.id)',
         'assert(Emotes.owns(data.emotes,emote.id)==(not emote.id:match("^toybox_")),emote.id)'),
        ('==(look.tier~="secret"),look.id)', '==(look.tier~="secret" and not Looks.item(look.id).achievement and not Looks.item(look.id).passStage),look.id)'),
    ],
    'Commerce': [
        ('assert(c.mode=="live" and c.authorized)', 'assert(c.mode=="mock" and not c.authorized)'),
    ],
    'Missions': [
        ('function(s) s.dailySwaps = 5 end', 'function(s) s.dailySwaps = 7 end'),
    ],
    'Ranks': [
        ('assert(stars == 2 and badge.Image ~= "")', '''assert(stars == 0 and badge.ImageRectSize == Vector2.new(256,256))
        assert(badge.Image=="rbxassetid://122671521377713" and badge.ImageRectOffset==Vector2.new(256,256))
        local unique={}
        for rank=1,10 do
            Ranks.set(badge,27,rank)
            assert(badge.Image~="" and not unique[badge.Image] and badge.ImageRectSize==Vector2.new(256,256))
            unique[badge.Image]=true
        end'''),
        ('assert(#badge:GetChildren() == 0)', 'assert(#badge:GetChildren() == 0 and badge.ImageRectSize==Vector2.zero)'),
    ],
    'WeeklyDeals': [
        ('if skin.tier == "rare" then rare = skin.id elseif skin.tier == "legendary" then legendary = skin.id end',
         '''if Rules.slot(skin.id)=="skin_rare" then rare=skin.id
            elseif Rules.slot(skin.id)=="skin_legendary" then legendary=skin.id end'''),
    ],
    'Trails': [
        ('or trail.effect == "spirit_wake")', '''or trail.effect == "spirit_wake" or
            (id=="trail_ink" and trail.effect=="paper_scraps") or
            (id=="trail_nova" and trail.effect=="gravity_well") or
            (id=="trail_crown" and trail.effect=="captured_pieces") or
            (id=="toybox_loose_threads" and trail.effect=="loose_threads") or
            (id=="toybox_snap_attack" and trail.effect=="snap_attack") or
            (id=="toybox_rush_hour" and trail.effect=="rush_hour"))'''),
    ],
    'Looks': [
        ('#cfg.skins == 44 and #cfg.trails == 34', '#cfg.skins == 50 and #cfg.trails == 40'),
        ('local prices = cfg.tiers[item.tier] or {}', 'local prices = if item.passStage or item.achievement then {} else cfg.tiers[item.tier] or {}'),
        ('if entry.tier == "secret" then {} else', 'if entry.tier == "secret" or item.passStage or item.achievement then {} else'),
        ('local slot = entry.card', '''local slot = entry.card
                local item=assert(Looks.item(entry.id))
                if item.achievement then
                    assert(not item.sold and not slot)
                    assert((item.id=="trail_nova" and item.achievement=="nova_rush") or
                        (item.id=="trail_crown" and item.achievement=="crown_rush") or
                        (item.id=="trail_ink" and item.achievement=="ink_rush") or
                        (item.id=="skin_ink" and item.achievement=="ink_legend") or
                        (item.id=="skin_nova" and item.achievement=="nova_legend") or
                        (item.id=="skin_crown" and item.achievement=="crown_legend"))
                    continue
                end
                if item.passStage then
                    assert(slot==nil and not item.sold and entry.id:match("^toybox_"))
                    continue
                end'''),
        ('local purchase = if item.sold then id else assert(bundles[id], id)', '''local p
            if item.achievement then
                p=fresh(60000000)
                assert((id=="trail_ink" or id=="trail_crown" or id=="trail_nova") and not Looks.owns(p,id))
                p.extensions={awards={earned={[item.achievement]=true},counts={},wear=""}}
                require(game.ReplicatedStorage.FlyFightPaper.Trial.Achievements).restoreLooks(p)
                assert(Looks.owns(p,id))
            elseif item.passStage then
                p=fresh(60000000)
                local pass=require(game.ReplicatedStorage.FlyFightPaper.Trial.FlightPass)
                local function advance(mode)
                    assert(pass.apply(p,{mode=mode,rev=pass.view(p,os.time()).rev},os.time()))
                end
                if item.premium then advance("premium") end
                assert(not Looks.owns(p,id))
                for step=1,item.passStage do advance("next") end
                assert(Looks.owns(p,id))
            else
                local purchase = if item.sold then id else assert(bundles[id], id)'''),
        ('local p = assert(Looks.grant(fresh(60000000), purchase, "buy")).profile',
         '    p = assert(Looks.grant(fresh(60000000), purchase, "buy")).profile\n            end'),
    ],
}


PUBLIC_FAILURES = {
    'AimHelp.spec/a pilot pushing hard away from the plane gets away about as fast as with no guide: never a lock',
    'AimHelp.spec/four planes overlapping: the guide stays on the one it hooked (Alan 2026-12-15)',
    'FlightRules.spec/a full loop is never rolled: fast, slow, with the mouse lifted on the way, or pushed under',
}

EXPECTED = {
    'Commerce.spec/all immutable configured offers and generated null sentinel',
    'LightMode.spec/a painted piece may leave for the hidden world, one that holds a lamp, a sign or another piece may not',
    'Looks.spec/looks config and item identities are cached frozen and match the approved prices',
    'Looks.spec/printed cells stay unique across skins and trails, including pending bundles',
    'Looks.spec/every flight trail can be drawn or unlocked from a skin and worn using its saved ID',
    'Missions.spec/strict validation rejects malformed saves, cards and lists',
    'MockShop.spec/practice timed and permanent products keep their correct resources and refuse permanent coverage',
    'PartUpgrades.spec/a prestige starts upgrades over',
    'ProfileRuntime.spec/a listed creator gets everything but the Secret look once, on the real save, at their own level',
    'Ranks.spec/a badge carries one gold star per prestige',
    'Trails.spec/every trail row is one the game can draw',
    'WeeklyDeals.spec/the looks fewest players own come first, and the best seller takes its place',
}


def variant(name, text):
    for before,after in CHANGES.get(name, ()):
        if text.count(before) != 1:
            raise ValueError((name,before))
        text = text.replace(before,after)
    return ('local script=game.ServerStorage.FlyFightPaperTests.unit["'+name+'.spec"]\n'
            'local spec=(function()\n'+text+'\nend)()\n'
            'local r=spec.run() local failures={} for _,c in r.results do if not c.passed then '
            'table.insert(failures,c.name.." "..tostring(c.message)) end end '
            'return game.HttpService:JSONEncode({passed=r.passed,failed=r.failed,failures=failures})')


def tool(name, args):
    out = subprocess.check_output([sys.executable, str(CLI), name, json.dumps(args)],
                                  env={**os.environ,'FULL':'1','PYTHONIOENCODING':'utf-8'}, timeout=160)
    try:
        return json.loads(out.decode())
    except ValueError as e:
        raise RuntimeError(out.decode()[:500]) from e


def studio_id():
    studio, = [s for s in tool('list_roblox_studios', {})['studios'] if s.get('file') == PLACE.name
               and not s.get('placeId') and not s.get('persistedToCloud') and s['mode']=='Play']
    return studio['id']


def run(studio,code):
    with tempfile.TemporaryDirectory() as tmp:
        file=Path(tmp,'check.luau')
        file.write_bytes(('assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())\n'
            'assert(workspace:GetAttribute("ActiveMap")=="Town","Switch to Classroom City for map-specific checks")\n'
            'require(game.ReplicatedStorage.FlyFightPaper.Trial.MapSettings).apply("Town")\n'+code).encode())
        return tool('execute_luau',dict(code=str(file),datamodel_type='Server',studio_id=studio))


def public_controls(studio):
    """Use the published mechanics and settings to distinguish existing failures from drift."""
    from sync_beta import archive
    from release_2520 import PIN
    files = archive(PIN)
    found = set()
    for name in ('AimHelp','FlightRules'):
        module = files['src/shared/'+name+'.luau']
        source = files['tests/unit/'+name+'.spec.luau']
        code = ('local Root=game.ReplicatedStorage.FlyFightPaper\n'
                'local settings=(function(script)\n'+files['src/generated/Gameplay.luau']+
                '\nend)(Root.Generated.Gameplay)\nlocal pure=(function(script)\n'+
                module.replace('require(script.Parent.Parent.Generated.Gameplay)','settings')+
                '\nend)(Root.Shared.'+name+')\n')
        for root in ('game.ReplicatedStorage.FlyFightPaper','Root'):
            source=source.replace('require('+root+'.Generated.Gameplay)','settings')
            source=source.replace('require('+root+'.Shared.'+name+')','pure')
        result=run(studio,code+variant(name,source))
        print('Published control',name,result)
        for error in result['failures']:
            found.add(name+'.spec/'+error.split(' AssistantCommand:',1)[0])
    return found


def main():
    studio=studio_id()
    from parity import audit
    raw_place = PLACE.read_bytes()
    audit(raw_place,published=True)
    scripts,_=inspect_place(raw_place)
    raw=run(studio,'return game.HttpService:JSONEncode(require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run())')
    print('Original checks:',raw['passed'],'passed,',raw['failed'],'differences')
    actual = {s.split(': ServerStorage.')[0].split(': SurfaceAppearance')[0] for s in raw['failures']}
    upstream = public_controls(studio)
    print('Still failing on published code:',len(upstream))
    failed = (upstream!=PUBLIC_FAILURES or actual!=EXPECTED|upstream or raw['failed']!=len(actual)
              or raw['suites']!=87 or raw['passed']+raw['failed']!=1309)
    if failed:
        print('Unexpected suite result:',raw)
    revised=0
    for name in CHANGES:
        result=run(studio,variant(name,scripts[ROOTS['tests']+'/unit/'+name+'.spec'].text))
        print(name,result)
        failed |= result['failed']!=0
        revised+=result['passed']
    if revised != 187:
        raise ValueError('Recheck the changed suites and their expected totals')
    if failed:
        raise SystemExit(1)


if __name__=='__main__':
    main()
