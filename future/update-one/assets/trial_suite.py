"""Run the unmodified Studio suite and the six revised expectations in a local ThreeMaps Play server."""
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


EXPECTED = {
    'Commerce.spec/all immutable configured offers and generated null sentinel',
    'Looks.spec/looks config and item identities are cached frozen and match the approved prices',
    'Looks.spec/printed cells stay unique across skins and trails, including pending bundles',
    'Looks.spec/every flight trail can be drawn or unlocked from a skin and worn using its saved ID',
    'Missions.spec/strict validation rejects malformed saves, cards and lists',
    'Ranks.spec/a badge carries one gold star per prestige',
    'Trails.spec/every trail row is one the game can draw',
    'WeeklyDeals.spec/the looks fewest players own come first, and the best seller takes its place',
}


def variant(name, text):
    for before,after in CHANGES[name]:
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


def main():
    studio=studio_id()
    from parity import audit
    raw_place = PLACE.read_bytes()
    audit(raw_place)
    scripts,_=inspect_place(raw_place)
    raw=run(studio,'return game.HttpService:JSONEncode(require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run())')
    print('Original checks:',raw['passed'],'passed,',raw['failed'],'differences')
    actual = {s.split(': ',1)[0] for s in raw['failures']}
    failed = actual!=EXPECTED or raw['failed']!=len(EXPECTED) or raw['suites']!=76 or raw['passed']+raw['failed']!=1120
    if failed:
        print('Unexpected suite result:',raw)
    revised=0
    for name in CHANGES:
        result=run(studio,variant(name,scripts[ROOTS['tests']+'/unit/'+name+'.spec'].text))
        print(name,result)
        failed |= result['failed']!=0
        revised+=result['passed']
    if revised != 106:
        raise ValueError('Recheck the changed suites and their expected totals')
    if failed:
        raise SystemExit(1)


if __name__=='__main__':
    main()
