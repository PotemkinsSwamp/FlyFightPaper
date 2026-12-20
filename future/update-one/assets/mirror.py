"""Pin pre-beta input, merge reviewed changes and keep the original Studio tests intact."""
from dataclasses import dataclass
from pathlib import Path
from xml.etree import ElementTree as ET
import hashlib
import io
import re
import subprocess
import tarfile

from refresh_beta import TARGET, merge
from prebeta import REPO

HERE = Path(__file__).resolve().parent
ROOTS = {
    'client': 'StarterPlayer/StarterPlayerScripts/FlyFightPaper',
    'server': 'ServerScriptService/FlyFightPaper',
    'first': 'ReplicatedFirst/FlyFightPaper',
    'shared': 'ReplicatedStorage/FlyFightPaper/Shared',
    'generated': 'ReplicatedStorage/FlyFightPaper/Generated',
    'tests': 'ServerStorage/FlyFightPaperTests',
}
CLICK_FIXES = '843a13af252ed9e3afa59be1e76a6094412a08c0'
RETIRED = ('StarterPlayer/StarterPlayerScripts/RocketSmokeTest', 'ReplicatedStorage/RocketSmokeModule')
TAGS = re.compile(rb'<Item class="([^"]+)"[^>]*>|</Item>')
SOURCE = re.compile(rb'<ProtectedString name="Source">.*?</ProtectedString>', re.S)


def clean(text):
    return text.replace('\r', '').strip('\n')


def digest(text):
    return hashlib.sha256(clean(text).encode()).hexdigest()


def key(path):
    group, file = path.removeprefix('src/').split('/', 1)
    name = file.removesuffix('.luau').removesuffix('.server').removesuffix('.client')
    if group == 'client' and name == 'PilotCard':
        name = 'RivalCard'
    return ROOTS[group] + '/' + name


@dataclass
class Script:
    kind: str
    text: str
    disabled: bool
    item: int
    end: int
    span: tuple


def inspect_place(raw):
    scripts, folders, stack = {}, {}, []
    end = 0
    for token in TAGS.finditer(raw):
        if token.start() < end:
            continue
        if not token[1]:
            stack.pop()
            continue
        kind = token[1].decode()
        end = raw.index(b'</Properties>', token.end()) + len(b'</Properties>')
        name = re.search(rb'<string name="Name">([^<]*)</string>', raw[token.end():end])
        stack.append(name[1].decode() if name else kind)
        if kind == 'Folder' and stack[0] == 'ServerStorage':
            folders['/'.join(stack)] = end
        if kind not in ('ModuleScript', 'LocalScript', 'Script'):
            continue
        path = '/'.join(stack)
        if path in scripts:
            raise ValueError('duplicate script: ' + path)
        body = SOURCE.search(raw, token.end(), end)
        if not body:
            raise ValueError('missing source: ' + path)
        scripts[path] = Script(kind, clean(ET.fromstring(body[0]).text or ''),
            b'<bool name="Disabled">true</bool>' in raw[token.end():end],
            token.start(), end, body.span())
    if stack or len(scripts) != raw.count(b'<ProtectedString name="Source">'):
        raise ValueError('incomplete place inventory')
    return scripts, folders


def pinned():
    # The December 20 click/feedback fixes are now committed together in pre-beta.
    changed = subprocess.check_output(['git','-C',str(REPO),'diff','--name-only',
                                      TARGET,CLICK_FIXES,'--','src']).decode().splitlines()
    def read(commit):
        data = subprocess.check_output(['git','-C',str(REPO),'archive',commit,'tests',*changed])
        with tarfile.open(fileobj=io.BytesIO(data)) as tf:
            return {f.name:clean(tf.extractfile(f).read().decode('utf-8-sig'))
                    for f in tf if f.name.endswith('.luau')}
    old,new = read(TARGET),read(CLICK_FIXES)
    # Carry the reviewed follow-up taps until the next pre-beta pin.
    new['src/client/FeedbackScreen.luau'] = new['src/client/FeedbackScreen.luau'].replace('\tbox:GetPropertyChangedSignal("TextBounds"):Connect(fit)\n', '\tbox:GetPropertyChangedSignal("TextBounds"):Connect(fit)\n\tbox:GetPropertyChangedSignal("CursorPosition"):Connect(fit) -- (typing moves it after the words have grown)\n')
    new['src/client/Tutorial.luau'] = new['src/client/Tutorial.luau'].replace(' boardCover.BackgroundTransparency,boardCover.BackgroundColor3=.45,Color3.fromRGB(20,14,8) -- the game dims behind the board\n', " boardCover.BackgroundTransparency,boardCover.BackgroundColor3=.45,Color3.fromRGB(20,14,8) -- the game dims behind the board\n boardCover.Active=true -- (a tap on the board stops here: on a lesson's picture it pressed the main menu under it, 2026-12-20)\n")
    new['src/client/Tutorial.luau'] = new['src/client/Tutorial.luau'].replace('  local tickMark=PaperUI.image(paper,"Tick",BoardArt.tick,297,332,110,100,-4);tickMark.Visible=false\n', '  local tickMark=PaperUI.image(paper,"Tick",BoardArt.tick,297,332,110,100,-4);tickMark.Visible=false\n  local whole=Instance.new("TextButton");whole.Name="Whole";whole.Text="";whole.BackgroundTransparency=1;whole.Size=UDim2.fromScale(1,1);whole.ZIndex=0;whole.Parent=paper -- the whole card starts its lesson, not only its Play\n  whole.Activated:Connect(function() go(card.key) end)\n')
    return old,new


def source(text):
    if ']]>' in text:
        raise ValueError('unexpected CDATA terminator')
    return b'<ProtectedString name="Source"><![CDATA[' + text.encode() + b'\n]]></ProtectedString>'


def apply(raw):
    scripts, folders = inspect_place(raw)
    if not all(key(path) in scripts for path in ('src/client/Deals.luau','tests/unit/TestRunner.luau')) or \
            'ReplicatedStorage/FlyFightPaper/Trial/MapRotation' not in scripts:
        raise ValueError('expected the isolated ThreeMaps build')
    old, new = pinned()
    edits = []
    for path, text in new.items():
        dest = key(path)
        script = scripts.get(dest)
        if path.startswith('tests/'):
            if script is None:
                parent, name = dest.rsplit('/', 1)
                at = folders[parent]
                tag = f'<Item class="ModuleScript" referent="Test_{name}"><Properties><string name="Name">{name}</string>'
                edits.append((at, at, tag.encode() + source(text) + b'</Properties></Item>'))
                continue
            if script.kind != 'ModuleScript':
                raise ValueError(dest)
        elif script.text == text:
            continue
        elif path in ('src/client/FeedbackScreen.luau','src/client/Tutorial.luau') and script.text == clean(
                subprocess.check_output(['git','-C',str(REPO),'show',CLICK_FIXES+':'+path]).decode('utf-8-sig')):
            # The installed file can already be at the intermediate pin.
            pass
        else:
            text = clean(merge(script.text+'\n',old[path]+'\n',text+'\n'))
            # A short-lived Studio export already had the first onPress prototype.
            early = 'function PaperUI.onPress(target, callback)\n\tlocal press = {}\n'
            conflict = '<<<<<<< TEST\n' + early + '=======\n'
            if path == 'src/client/PaperUI.luau' and conflict in text:
                left, tail = text.split(conflict)
                updated, right = tail.split('>>>>>>> BETA\n', 1)
                assert updated in new[path] and 'function PaperUI.onPress(target, answer, button)' in updated
                text = left + updated + right
            if '<<<<<<<' in text:
                raise ValueError('review overlap: ' + dest)
        if script.text != text:
            edits.append((*script.span, source(text)))
    from bridges import extend
    extend(scripts, edits)
    for path in RETIRED:
        if path in scripts:
            script = scripts[path]
            end = raw.index(b'</Item>',script.end) + len(b'</Item>')
            if raw[script.end:end].strip() != b'</Item>':
                raise ValueError('unexpected children: ' + path)
            edits.append((script.item, end, b''))
    if not edits:
        return raw
    pieces, cursor = [], 0
    for a,b,data in sorted(edits):
        if a < cursor:
            raise ValueError('overlapping edits')
        pieces.extend((raw[cursor:a], data))
        cursor = b
    pieces.append(raw[cursor:])
    return b''.join(pieces)
