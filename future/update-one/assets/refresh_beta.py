"""Bring the December 19 ThreeMaps composition forward without replacing vault features."""
from pathlib import Path
import re
import sys

LAB = Path(__file__).resolve().parents[5] / "science-lab/FlyFightPaper/future/science-lab"
sys.path.insert(0, str(LAB))
from prebeta import BETA, revision, merge, one

TARGET = 'f8c58b54d5b58fae52f0259165c3651abbefd8b2'
SOURCE = re.compile(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>', re.S)
NAME = re.compile(rb'<string name="Name">([^<]+)</string>')

def modules(raw):
    found = {}
    for tag in re.finditer(rb'<Item class="(ModuleScript|Script|LocalScript)" ', raw):
        start = tag.start()
        end = raw.index(b'</Properties>', start)
        name = NAME.search(raw, start, end)[1].decode()
        field = SOURCE.search(raw, start, end)
        if field:
            found.setdefault((tag[1].decode(), name), []).append((start, field))
    return found

def resolve(label, text):
    """Only resolve the specific overlaps in the two pinned revisions."""
    def trial(t, b):
        return t

    conflicts = {
        'Hangar': [
            trial,
            lambda t,b: t[:t.rindex('\t\t\t\tif displayed')] + b,
            lambda t,b: t + b.splitlines(True)[1],
        ],
        'HangarCustomize': [trial],  # the vault has its own Looks controls below
        'MatchTips': [lambda t,b: b + t.splitlines(True)[1]],
        'PlaneLooks': [lambda t,b: one(t, '        look.Parent=part',
                                        '        look:SetAttribute("SkinLook",true)\n        look.Parent=part')],
        'RoomLook': [
            lambda t,b: 'local tileLights = {}\n' + t,
            lambda t,b: ('\tlocal panels = {}\n' + t +
                '\t\tif part.Name == "Tile trim" and part.Position.Y > 500 then\n'
                '\t\t\tpart.LocalTransparencyModifier = 1 -- old Lab ceiling grid only\n'
                '\t\tend\n'),
            lambda t,b: t + '\tfor _, light in tileLights do light(on) end\n',
        ],
        'RoundEnd': [trial],  # keep the three-room desk vote
        'Bootstrap': [lambda t,b: b[:b.index('require(script.Parent.ComebackNotes)')] + t],
        'FlightService': [lambda t,b: one(b, 'Velocity,elapsed,cruise', 'Velocity,FlightWindow.elapsed(p,now),cruise')
                          + '    FlightWindow.checked(p,now,not wrong)\n'],
        'ProfileRuntime': [lambda t,b: one(t, '"prestige"}', '"prestige","boosts","keptBoosts"}')],
        'ProfileService': [
            lambda t,b: one(t, 'boostIntent=true,', 'boostIntent=true,useBoost=true,'),
            lambda t,b: ' local passGrant=self.mock and op.kind=="trialPass" and FlightPass.boost(s.profile.Data,op)\n' + b,
        ],
    }
    handlers = list(conflicts.get(label, []))
    text = re.sub(r'<<<<<<< TEST\n(.*?)=======\n(.*?)>>>>>>> BETA\n',
                  lambda m: handlers.pop(0)(*m.groups()), text, flags=re.S)
    assert not handlers and '<<<<<<< TEST' not in text, label
    if label == 'RoomLook':
        text = one(text, 'table.insert(ceiling, part)', 'table.insert(panels, part)')
        text = one(text, 'setCeiling = CeilingLook.build(ceiling)',
                   'local light = CeilingLook.build(panels)\n\ttable.insert(tileLights, light)\n\treturn light')
        text = one(text, '        ceilingAndDucts(fixtures,ceiling)',
                   '        local light = ceilingAndDucts(fixtures,ceiling)\n        light(state)')
    if label == 'HangarCustomize':
        text = one(text, 'Prices.robux("look_"..chosen,selected.robux)', '(Deals.price(chosen))')
        text = one(text, 'or "buyProduct","look_"..chosen', 'or "buyProduct",Deals.buyKey(chosen)')
        text = one(text, '    local paper=ui.image(content,"Info",Art.card,323,687,600,183)',
                   '    if selected and not owned and slot~="fold" and Deals.on(chosen) then\n'
                   '        local price,usual=Deals.price(chosen)\n'
                   '        note="Weekly deal: "..price.." instead of "..usual.."."\n'
                   '    end\n    local paper=ui.image(content,"Info",Art.card,323,687,600,183)')
    if label == 'ProfileService':
        # The new gift/playtime sources wait in keptBoosts. Only explicit pass activation
        # spends passBoosts, on the same transactional clock preview as an inventory boost.
        text = one(text, 'if forever or op.kind=="useBoost" then', 'if forever or passGrant or op.kind=="useBoost" then')
        text = one(text, '  else\n   local resource,seconds=Commerce.boostOf(op.boost)',
                   '  elseif passGrant then\n'
                   '   ok,err=clock:grantVerifiedTemporary(passGrant.xp_seconds and "xp" or "paper",passGrant.xp_seconds or passGrant.paper_seconds,self.mono())\n'
                   '  else\n   local resource,seconds=Commerce.boostOf(op.boost)')
    return text

def prepare(raw):
    scripts = modules(raw)
    assert BETA == '255c131579df35339fba5caf4627cd38264f01d7', 'Rebase the ThreeMaps merge before changing the lab pin'
    old, new = revision(BETA), revision(TARGET)
    for path in sorted(old.keys() | new.keys()):
        if old.get(path) == new.get(path):
            continue
        _, group, file = path.split('/')
        label = file.split('.')[0]
        kind = "Script" if file.endswith(".server.luau") else "ModuleScript"
        if path not in old:
            yield group, label, None, None, new[path]
            continue
        candidates = scripts[kind, label]
        if label in ("SkinShapes", "UIAssets"):
            candidates = [pair for pair in candidates if pair[1][1][:32] == old[path][:32].encode()]
        (start, field), = candidates
        trial = field[1].decode().replace('\r','')
        result = resolve(label, merge(trial, old[path], new[path]))
        yield group, label, start, field, result

NEW = {
    "client": ("Hangar", ("BoostsScreen","CeilingLook","Deals","FeedbackScreen","PaperPieces")),
    "server": ("ProfileRuntime", ("Feedback","WeeklyDeals")),
    "shared": ("ProfileSchema", ("DealRules",)),
}

def check(raw):
    scripts = modules(raw)
    for _, labels in NEW.values():
        for label in labels:
            assert len(scripts["ModuleScript",label]) == 1, label
    for label, markers in {
        "ProfileRuntime": ["local mock=Run:IsStudio()", "store=mock and store.Mock", "FlightEconomy).previewAll"],
        "ProfileService": ["FlightPass.boost", "useBoost=true", "trialAlbum=true", "dailyGiftReward(row,p.prestige)"],
        "Feedback": ["not studio and game:GetService"],
        "Commerce": ['["live_sales_authorized"] = false'],
        "RoomLook": ["CeilingLook.build(panels)", "Lab shell"],
        "Hangar": ["PreviewFold", "corner = PaperUI.isPhone()", "Perks.lock"],
        "HangarCustomize": ["Deals.buyKey(chosen)", "WearLook", "BookBack"],
        "FlightService": ["FlightWindow.checked(p,now,not wrong)", "self:putBack(p,wrong,now)"],
    }.items():
        (_, field), = scripts["ModuleScript", label]
        for marker in markers:
            assert marker.encode() in field[1], (label, marker)
    assert b'<<<<<<< TEST' not in raw

def apply(raw):
    if b'<string name="Name">WeeklyDeals</string>' in raw:
        raw = feedback(raw)
        check(raw)
        return raw
    assert b'ApprovedPlushMaterial' in raw and b'name="Name">MapRotation<' in raw
    edits = []
    added = {}
    anchors = {}
    count = 0
    for group,label,start,field,text in prepare(raw):
        assert ']]>' not in text, label
        count += 1
        if group in NEW and label == NEW[group][0]:
            anchors[group] = start
        if field:
            edits.append((*field.span(1), text.encode()))
        else:
            assert label in NEW[group][1]
            added[label] = (
                f'<Item class="ModuleScript" referent="BETA_{group}_{label}"><Properties>'
                f'<string name="Name">{label}</string><ProtectedString name="Source"><![CDATA['
                f'{text}]]></ProtectedString></Properties></Item>\n'
            ).encode()
    assert count == 64, count
    for group, (_, labels) in NEW.items():
        pos = anchors[group]
        edits.append((pos,pos,b''.join(added.pop(label) for label in labels)))
    assert not added
    pieces, cursor = [], 0
    for a,b,data in sorted(edits):
        assert a >= cursor
        pieces.extend((raw[cursor:a], data))
        cursor = b
    pieces.append(raw[cursor:])
    result = b''.join(pieces)
    result = feedback(result)
    check(result)
    return result

def feedback(raw):
    """Apply both halves of the longer form together, including to the earlier export."""
    if b'local MOST = 2000 -- letters' in raw and b'LEAST = 3, MOST = 2000,' in raw:
        return raw
    import subprocess
    import tempfile
    scripts = modules(raw)
    paths = {'FeedbackScreen':'src/client/FeedbackScreen.luau', 'Feedback':'src/server/Feedback.luau'}
    with tempfile.TemporaryDirectory() as folder:
        root = Path(folder)
        fields = {}
        for name,path in paths.items():
            (_,field), = scripts['ModuleScript',name]
            fields[path] = field
            (root/path).parent.mkdir(parents=True, exist_ok=True)
            (root/path).write_bytes(field[1].replace(b'\r', b''))
        patch = Path(__file__).with_name('feedback.patch').read_bytes().replace(b'\r\n', b'\n')
        subprocess.run(['git','apply','--unidiff-zero','-'], input=patch, cwd=root, check=True)
        for path,field in sorted(fields.items(),key=lambda pair:pair[1].start(),reverse=True):
            a,b=field.span(1)
            text=(root/path).read_bytes()
            assert b']]>' not in text and b'MOST = 2000' in text
            raw=raw[:a]+text+raw[b:]
    return raw
