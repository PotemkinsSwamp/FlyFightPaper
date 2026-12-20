"""Generate the deterministic Studio client comparison. Never write a place."""
from pathlib import Path
from xml.etree import ElementTree
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]


def earlier():
    # The original ThreeMaps overlay already had the ordinary spare-part pool.
    s = (ROOT / 'src/client/FireShot.luau').read_text(encoding='utf-8')
    assert s.count('table.remove(pool)') == 2
    return (s.replace('table.remove(pool)', 'spares:take(pool)')
            .replace('local FireShot = {}', 'local FireShot = {}\nlocal spares = require(script.Parent.EffectSpares).new()')
            .replace('\t\temberBudget = EMBER_POOL', '\t\tspares:step(now)\n\t\temberBudget = EMBER_POOL'))


def installed():
    raw = (ROOT.parents[1] / 'science-lab/FlightTest/ThreeMaps-FlightTest.rbxlx').read_bytes()
    name = b'<string name="Name">FireShot</string>'
    assert raw.count(name) == 1
    at = raw.index(name)
    start = raw.rindex(b'<Properties>', 0, at)
    end = raw.index(b'</Properties>', at) + len(b'</Properties>')
    props = ElementTree.fromstring(raw[start:end])
    result = props.findtext("ProtectedString[@name='Source']").replace('\r', '')
    assert 'function FireShot.beginFrame()' in result
    return result


def isolate(source):
    # Keep the real drawing logic. Own the render step and isolate the models,
    # clock and random stream so identical inputs can be compared in one frame.
    for old, new in (
        ('local rng = Random.new()', 'local rng = Random.new(48293)'),
        ('RunService.RenderStepped:Connect(function()', 'tickShot=function()'),
        ('\tend)\nend\n\n-- Does this plane', '\tend\nend\n\n-- Does this plane'),
        ('a.Parent = workspace.Terrain', 'a.Parent = carrier'),
        ('folder.Name, folder.Parent = "FireShots", workspace', 'folder.Name, folder.Parent = "CostCheck", scene'),
        ('a.Embers:Emit(1)', 'table.insert(events,{a.WorldCFrame,a.Embers.Color,a.Embers.Speed.Min,a}) a.Embers:Emit(1)'),
        ('return FireShot\n', 'FireShot.brief=brief return FireShot\n'),
    ):
        assert source.count(old) == (2 if old.startswith('a.Parent') else 1), old
        source = source.replace(old, new)
    return source


def build():
    test = (HERE / 'CheckShots.luau').read_text(encoding='utf-8')
    return test.replace('-- BEFORE_BODY', isolate(earlier())).replace('-- AFTER_BODY', isolate(installed()))


if __name__ == '__main__':
    sys.stdout.buffer.write(build().encode('utf-8'))
