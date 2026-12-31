"""Cross-check all three pre-beta rendering changes in the saved trial."""
import difflib
import re
import subprocess

from bind import PLACE
from mirror import REPO, inspect_place, key
from sync_beta import archive
from release_2520 import PIN

BEFORE = '905797dcd28fc6b3e10d6402b8da1f4454596b8e'
AFTER = 'a21badd07dde1fb5f440bfbb7daf89d1c3775aa6'


def compact(s):
    return re.sub(r'\s+', '', re.sub(r'--[^\n]*', '', s))


def run():
    files = subprocess.check_output(['git', '-C', str(REPO), 'diff', '--name-only',
                                     BEFORE, AFTER, '--', 'src']).decode().splitlines()
    assert len(files) == 27
    initial, final = archive(BEFORE), archive(AFTER)
    public = archive(PIN)
    saved, _ = inspect_place(PLACE.read_bytes())
    same, extended = [], []
    for path in files:
        if path == 'src/client/InView.luau':
            assert path not in public and key(path) not in saved
            path = 'src/shared/InView.luau'
        text = saved[key(path)].text
        if text == public[path]:
            same.append(path)
            continue
        extended.append(path)
        body = compact(text)
        upstream = compact(public[path])
        name = path.split('/')[-1]
        # These three use a different owner or batching implementation.
        if name == 'FireShot.luau':
            assert body.count('workspace:BulkMoveTo(') == 1
            assert re.findall(r'\w+\.CFrame\s*=(?!=)', text) == ['part.CFrame =']
            assert 'part.CFrame=FAR' in body
            assert all('place('+arg+',' in body for arg in
                       ('fire.core', 'fire.shell', 'fire.tail[1]', 'b', 'q.part'))
            continue
        variants = {}
        if name == 'SpeedPickups.luau':
            variants = {
                'local tokens, ready = {}, {}': 'local tokens, ready = {}, setmetatable({},{__mode="k"})',
                'if here and InView.sees(marker.Position, 12) then bolt.CFrame = CFrame.new(marker.Position) * turn end':
                    'if here and InView.sees(marker.Position, math.max(12,bolt.Size.Magnitude)) then '
                    'local i=#parts+1 parts[i],poses[i]=bolt,CFrame.new(marker.Position)*turn end',
            }
            assert 'workspace:BulkMoveTo(parts,poses,' in body
        if name == 'HangarWalls.luau':
            variants['if not parked and resting and not shown then here = false; return end'] = (
                'if parkedIn~=hangar and resting and not shown then here=false return end')
        for line in difflib.unified_diff(initial.get(path,'').splitlines(), final[path].splitlines(), n=0):
            if line.startswith('+') and not line.startswith('+++'):
                expected = line[1:].split('--')[0].strip()
                # A later public edit supersedes older line-level changes.
                # Exact public and integrated source fingerprints are checked separately.
                if compact(expected) in upstream:
                    assert compact(variants.get(expected,expected)) in body, (path, line)
    effects = saved[key('src/client/LegendaryTrailEffects.luau')].text
    step = effects.split('function Effects.step(',1)[1].split('function Effects.destroy(',1)[0]
    assert step.count('Effects.due(') == 1
    for call in ('drawPaper','drawGravity','drawCaptured','RushHour.step','LooseThreads.step','SnapAttack.step'):
        assert step.index(call) > step.index('Effects.due(')
    print(len(same), 'identical rendering modules,',len(extended),'checked with trial additions')


if __name__ == '__main__':
    run()
