"""Compose the offline Update 1 trial with either isolated FlightTest map."""
from pathlib import Path
import json
import base64
import subprocess
import sys
from xml.etree import ElementTree as ET

HERE=Path(__file__).resolve().parent
WORK=HERE.parents[2]
assert WORK.name=='update-one'
LAB=WORK.parent/'science-lab'/'FlightTest'
town='--classroom' in sys.argv
source_map='FlightTest.rbxlx' if town else 'ScienceLab-FlightTest.rbxlx'
stage_name='trial-classroom.rbxlx' if town else 'trial-room.rbxlx'
local_name='UpdateOne-Classroom-FlightTest.rbxlx' if town else 'UpdateOne-FlightTest.rbxlx'
OUT=(WORK/'Vault'/stage_name) if '--stage' in sys.argv else LAB/local_name
assert not OUT.with_suffix('.rbxlx.lock').exists(), 'Combined test is open'
subprocess.run([sys.executable,'-B',str(HERE/'build.py'),'--stage',*(['--current'] if '--current' in sys.argv else [])],check=True)
trial=ET.parse(WORK/'Vault'/'staged.rbxlx').getroot()
current='--current' in sys.argv
if current: assert '--stage' in sys.argv
doc=ET.parse(WORK/'Vault'/'current-classroom.rbxlx' if current and town else LAB/source_map)
base=doc.getroot()
# Unmute only this combined preview. The source lab and its no-bots setting stay intact.
attrs=base.find('Item[@class="Workspace"]/Properties/BinaryString[@name="AttributesSerialize"]')
flags=base64.b64decode(attrs.text)
mute=b'\x07\x00\x00\x00DevMute\x03\x01'
assert b'DevNoBots\x03\x01' in flags
if mute in flags:
    assert flags.count(mute)==1
    attrs.text=base64.b64encode((int.from_bytes(flags[:4],'little')-1).to_bytes(4,'little')+flags[4:].replace(mute,b'')).decode()
def key(i):
    return i.findtext('Properties/string[@name="Name"]')
def named(parent,name,kind=None):
    choices=[o for o in parent.iter('Item') if (not kind or o.get('class')==kind) and key(o)==name]
    assert len(choices)==1,(name,len(choices))
    return choices[0]
def source(obj):
    return obj.find('Properties/ProtectedString[@name="Source"]')
def module(name):
    return source(named(base,name,'ModuleScript'))
def patch(field,old,new):
    assert field.text.count(old)==1,(old,field.text.count(old))
    field.text=field.text.replace(old,new)
def add(parent,kind,name,body=None):
    assert not any(key(c)==name for c in parent.findall('Item')),name
    o=ET.SubElement(parent,'Item',{'class':kind,'referent':'UPDATEONE_'+name})
    props=ET.SubElement(o,'Properties')
    ET.SubElement(props,'string',name="Name").text=name
    if body is not None:
        ET.SubElement(props,'ProtectedString',name="Source").text=body
    return o
server=base.find('Item[@class="ServerScriptService"]')
client=named(base.find('Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]'),'FlyFightPaper','Folder')
root=named(base.find('Item[@class="ReplicatedStorage"]'),'FlyFightPaper','Folder')
folder=add(root,'Folder','Trial')
add(folder,'RemoteEvent','AwardEarned')
add(client,'ModuleScript','AwardNotice',(HERE/'AwardNotice.luau').read_text('utf8'))
start=source(named(client,'Bootstrap','LocalScript'))
patch(start,'local Menu=require(script.Parent.MenuController)','require(script.Parent.AwardNotice)()\nlocal Menu=require(script.Parent.MenuController)')
for name in ('Ladder','Progress','Samples','Checks','RankSheet','LevelGifts'):
    add(folder,'ModuleScript',name,source(named(trial,name)).text)
add(folder,'ModuleScript','FlightBadge',(HERE/'FlightBadge.luau').read_text())
for name in ('PrestigeFrame','PrestigeBoard','ProfileView','BadgeShelf','Ceremony','AwardBoard'):
    add(client,'ModuleScript',name,(HERE/(name+'.luau')).read_text(encoding='utf8'))
add(client,'ModuleScript','PracticeID',source(named(trial,'ProfileCard')).text)
patch(module("ProfileView"),'require(script.Parent.ProfileCard)','require(script.Parent.PracticeID)')
# Use the room's mock flight account for both menus and flight.
boot=source(named(server,'Bootstrap','Script'))
boot.text='assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio(),"Local FlightTest only")\n'+boot.text
patch(boot,'child.Name ~= "Assets"','child.Name ~= "Assets" and child.Name ~= "Trial"')
patch(boot,'flight.active=false','flight.active=false\nrequire(root.Trial.FlightBadge)(root,flight)')
rank=module('Ranks')
patch(rank,'local player = p and p.player','''local player = p and p.player
    if typeof(player)=="Instance" and player:GetAttribute("TrialTier") then
        return player:GetAttribute("TrialLevel"),player:GetAttribute("TrialTier")
    end''')
patch(rank,'badge.Image = UIAssets.ranks[Ranks.of(level)]','''if prestige and prestige>0 then
        require(script.Parent.Parent.Trial.RankSheet)(badge,Ranks.of(level),prestige)
        return badge
    end
    badge.ImageRectSize, badge.ImageRectOffset = Vector2.zero, Vector2.zero
    badge.Image = UIAssets.ranks[Ranks.of(level)]''')
assert 'local mock=Run:IsStudio()' in module('ProfileRuntime').text
if town:
    assert 'LabFog.step' not in module('FlightService').text
    assert sum(key(i)=='Cup_Cup_0' for i in base.iter('Item'))==6
else:
    assert 'LabFog.step' in module('FlightService').text and 'LabStart' in module('RoundRuntime').text
    assert 'LabFog).watch' in source(named(client,'Bootstrap','LocalScript')).text
assert named(base,'RocketSmokeTest','LocalScript').findtext('Properties/bool[@name="Disabled"]')=='true'
menu=module('MenuController')
patch(menu,' local board=Board.new(gui.Parent,{',''' function Menu.playLab()
  home()
  Loading.town(function()action:FireServer("join")end)
 end
 local board=Board.new(gui.Parent,{
  profile=function() Menu.updateOne(1) end,''')
patch(menu,'play=function()Loading.town(function()action:FireServer("join")end)end,','play=Menu.playLab,')
patch(menu,' local pauseScreen=PauseScreen.new(gui.Parent,{',''' local pauseScreen=PauseScreen.new(gui.Parent,{
  profile=function() Menu.updateOne(1) end,''')
patch(menu,' function Menu.show(screen,fromDesk,page,slot,part)',''' function Menu.updateOne(tab)
  if not paper.updateOne then
   local preview=assert(Root.Trial:WaitForChild("Preview",12),"Practice checks failed")
   paper.updateOne=require(script.Parent.ProfileView)(gui.Parent,function(verb,rev,title)
    return preview:InvokeServer(verb,rev,title)
   end,true,home)
   Menu.practice=paper.updateOne
  end
  paper.updateOne.show(tab or 1)
  Menu.show("updateOne")
 end
 function Menu.show(screen,fromDesk,page,slot,part)''')
# Skip the automatic gift overlay on the disposable room's first menu.
patch(menu,'if state.giftAsked~=today and','if not game:GetService("RunService"):IsStudio() and state.giftAsked~=today and')
patch(module('MenuBoard'),'buttons.Parent = sheet','''buttons.Parent = sheet
    table.insert(pieces,button(buttons,"MyProfile",Art.strip.green,"My profile",CARD_X+20,111,392,91,0,actions.profile,53))''')
patch(module('PauseScreen'),'local pieces = { board, title, note,','''local pieces = { board, title, note,
        button(sheet, "MyProfile", strip.blue, "My profile", 155, 410, 410, 108, -2, api.profile, 60),''')
# Also show the selected badge on the local ID and level bar.
# Never replace XP or rank attributes with a simulated value.
card=module("ProfileCard")
practice=module("PracticeID").text
card.text=practice.replace('profile.paper or 0','player:GetAttribute("Paper") or 0').replace('profile.prestige or 0','player:GetAttribute("Prestige") or 0')
assert 'player:GetAttribute("Paper")' in card.text and 'player:GetAttribute("Prestige")' in card.text
patch(card,'local rank = Ranks.name(at)','local rank = require(script.Parent.BadgeShelf).fit(badge,at,prestige)')
patch(module("LevelBar"),'Ranks.set(badge, at, prestige)','Ranks.set(badge, at, prestige)\n        require(script.Parent.BadgeShelf).fit(badge,at,prestige)')
from flight_perks import connect
connect(module,patch,boot,root,named,source,add,HERE)
add(folder,'ModuleScript','Achievements',(HERE/'Achievements.luau').read_text(encoding='utf8'))
shore=json.loads((HERE.parents[1]/'assets/rug/replan-v4.json').read_text(encoding='utf8'))['pond']['coordinates'][0]
assert shore[0]==shore[-1]
routes=(HERE/'AlbumRoutes.luau').read_text(encoding='utf8').replace('POND_POLYGON',json.dumps(shore))
add(named(server,'FlyFightPaper','Folder'),'ModuleScript','AlbumRoutes',routes)
from flight_awards import install
install(module,patch)
# Keep the full wooden frame on a desktop. Studio can resize the viewport
# during startup and while a menu is hidden. Read the live safe area on show.
ui=module('PaperUI')
patch(ui,'if full.X < 2 or room.X < 2 or not sheet.Parent',
      'if math.min(full.X,full.Y,room.X,room.Y) < 2 or not sheet.Parent')
patch(ui,'backdrop.UIScale.Scale = math.max(full.X / PaperUI.W, full.Y / PaperUI.H)',
      '''if (name=="MenuBoard" or name=="MyProfile") and not PaperUI.isPhone() then
                cover.BackgroundColor3=Color3.fromRGB(58,43,36)
                backdrop.AnchorPoint=Vector2.new(.5,.5)
                backdrop.Position=sheet.Position
                backdrop.UIScale.Scale=sheet.UIScale.Scale
                return
            end
            backdrop.UIScale.Scale = math.max(full.X / PaperUI.W, full.Y / PaperUI.H)''')
patch(ui,'for _, gui in { layer, safe } do','''cover:GetPropertyChangedSignal("Visible"):Connect(function()
        if cover.Visible then
            fit()
            task.defer(fit)
        end
    end)
    for _, gui in { layer, safe } do''')
from flight_pass import connect_pass
connect_pass(HERE,module,patch,add,folder,client,boot)
from flight_album import install as attach_album
attach_album(HERE,folder,client,module,patch,add)
from flight_playmat import install as attach_playmat
def skin_module(name):
    if name=='SkinShapes':
        return source(named(client,name,'ModuleScript'))
    if name=='SkinMotion':
        return source(named(named(root,'Shared','Folder'),name,'ModuleScript'))
    return module(name)
attach_playmat(HERE,skin_module,patch)
from flight_rush import install as attach_rush
attach_rush(HERE,module,patch)
from importlib.util import module_from_spec, spec_from_file_location
rex_spec=spec_from_file_location("flight_rex",HERE/"wind-up-rex"/"flight_rex.py")
rex=module_from_spec(rex_spec)
rex_spec.loader.exec_module(rex)
rex.install(HERE,skin_module,patch)
snap_spec=spec_from_file_location("snap_attack",HERE/"snap-attack"/"install.py")
snap=module_from_spec(snap_spec)
snap_spec.loader.exec_module(snap)
snap.install(HERE,module,patch)
plush_spec=spec_from_file_location("cursed_plush",HERE/"cursed-plush"/"install.py")
plush=module_from_spec(plush_spec)
plush_spec.loader.exec_module(plush)
plush.install(HERE,skin_module,patch)
voice_spec=spec_from_file_location("plush_sound",HERE/"cursed-plush"/"sound"/"connect.py")
voice=module_from_spec(voice_spec)
voice_spec.loader.exec_module(voice)
voice.install(skin_module,patch)
threads_spec=spec_from_file_location("loose_threads",HERE/"loose-threads"/"install.py")
threads=module_from_spec(threads_spec)
threads_spec.loader.exec_module(threads)
threads.install(HERE,module,patch,plush.material_dir(HERE/'cursed-plush'))
from flight_orbit import install as attach_orbit
attach_orbit(module,patch)
fold_spec=spec_from_file_location("fold_effects",HERE/"fold-effects"/"install.py")
fold=module_from_spec(fold_spec)
fold_spec.loader.exec_module(fold)
fold.install(module,patch)
cow_spec=spec_from_file_location("shared_cow",HERE/"fold-effects"/"cow_face.py")
cow=module_from_spec(cow_spec)
cow_spec.loader.exec_module(cow)
cow.fit_cow(named(root,"TrailCow","Model"))
looks_spec=spec_from_file_location("looks_book",HERE/"looks"/"install.py")
looks=module_from_spec(looks_spec)
looks_spec.loader.exec_module(looks)
looks.install(module,patch)
wind_spec=spec_from_file_location("wind_me_up",HERE/"wind-me-up"/"build.py")
wind=module_from_spec(wind_spec)
wind_spec.loader.exec_module(wind)
wind.install(root,client,named,add,module,patch)
yo_spec=spec_from_file_location("yo_yo_pro",HERE/"yo-yo-pro"/"build.py")
yo=module_from_spec(yo_spec)
yo_spec.loader.exec_module(yo)
yo.install(root,client,named,add,module,patch,wind)
robot_spec=spec_from_file_location("robot_mode",HERE/"robot-mode"/"build.py")
robot=module_from_spec(robot_spec)
robot_spec.loader.exec_module(robot)
robot.install(root,client,named,add,module,patch,wind)
bear_spec=spec_from_file_location("bear_hug",HERE/"bear-hug"/"build.py")
bear=module_from_spec(bear_spec)
bear_spec.loader.exec_module(bear)
bear.install(root,client,named,add,module,patch,wind)
jack_spec=spec_from_file_location("jack_attack",HERE/"jack-attack"/"build.py")
jack=module_from_spec(jack_spec)
jack_spec.loader.exec_module(jack)
jack.install(root,client,named,add,module,patch,wind)
from flight_pass import install_podium_rewards
install_podium_rewards(module,patch)
# Drafts stay in the authoring tools. Verify the source poses before replacing
# approved sequences with IDs. A changed pose must go back through review.
import hashlib
approved=json.loads((HERE/'assets/registry.json').read_text())['animations']
assets=named(root,'Assets','Folder')
for name,record in approved.items():
    clip=named(assets,name+'Clip','KeyframeSequence')
    assets.remove(clip)
    for item in clip.iter('Item'):
        item.attrib.pop('referent',None)
    digest=hashlib.sha256(ET.tostring(clip,encoding='utf-8')).hexdigest()
    assert digest==record['poseSha256'],name+' poses differ from the approved upload'
anchor='["emote_clips"] = JSONTypes.map({'
lines=''.join('\n            ["'+name+'"] = "rbxassetid://'+record['id']+'",' for name,record in approved.items())
gameplay=source(named(root,'Gameplay','ModuleScript'))
patch(gameplay,anchor,anchor+lines)
# Keep the regular desk, throw and flight controls on both maps.
assert not any(key(i) in ('DeskFit','DeskFitKit') for i in base.iter('Item'))
assert all('deskFitReturn' not in (p.text or '') for p in base.iter('ProtectedString'))
# Preserve all of the room's binary properties and shared collision data.
tmp=OUT.with_suffix('.building')
doc.write(tmp,encoding='utf-8')
assert not OUT.with_suffix('.rbxlx.lock').exists()
tmp.replace(OUT)
print(OUT,OUT.stat().st_size)
