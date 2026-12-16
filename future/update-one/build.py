"""Export the Update 1 preview beside this checkout. No place or upload APIs."""
from pathlib import Path
from itertools import count
import xml.etree.ElementTree as ET
import shutil
import json
import math
import argparse
from index_page import build_index

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
OUT = REPO.parent / "Vault"
assert (REPO.parent.name, REPO.name)==("update-one","FlyFightPaper")
OUT.mkdir(exist_ok=True)
parser=argparse.ArgumentParser()
parser.add_argument("--stage",action="store_true",help="Check the export while the trial is open")
parser.add_argument("--current", action="store_true",help="Use the pinned First Fold UI in the offline rehearsal")
current=parser.parse_args().current
if current: assert parser.parse_args().stage
place = OUT / ("staged.rbxlx" if parser.parse_args().stage else "UpdateOne-Profile.rbxlx")
assert not place.with_suffix(".rbxlx.lock").exists(), "Close only the vault preview before rebuilding"
root=ET.Element("roblox", version="4")
ids=count(1)
for label in ("null","nil"): ET.SubElement(root,"External").text=label

def node(parent,kind,name):
    obj=ET.SubElement(parent,"Item",{"class":kind,"referent":f"V{next(ids)}"})
    props=ET.SubElement(obj,"Properties")
    ET.SubElement(props,"string",name="Name").text=name
    return obj

def script(parent,source,kind="ModuleScript"):
    name=source.name.split(".")[0]
    code=source.read_text(encoding="utf-8")
    if name=="ProfileCard":
        # Give the sandbox card an explicit balance and rank. It must never
        # read a real account or need a change to beta profile attributes.
        for old,new in [('player:GetAttribute("Paper")','profile.paper'),
                        ('player:GetAttribute("Prestige")','profile.prestige'),
                        # Reserve space around the original icon for paper wings and stars.
                        ('"Name", T(100)', '"Name", T(82)'),
                        ('P(104))','P(81))'),
                        ('P(160), P(-8)','P(144), P(47)'),
                        ('P((AREA_L + AREA_R) / 2), P(244)), card','P((AREA_L + 48 + AREA_R) / 2), P(218)), card'),
                        ('rank, P(AREA_R - AREA_L)', 'rank, P(AREA_R - AREA_L - 48)'),
                        ('Everything unlocked!', 'All level requirements met')]:
            assert code.count(old)==1
            code=code.replace(old,new)
    obj=node(parent,kind,name)
    ET.SubElement(obj.find("Properties"),"ProtectedString",name="Source").text=code

def modules(parent,folder,names):
    for name in names.split():
        script(parent,(OUT/"FirstFold-2019" if current else REPO)/"src"/folder/(name+".luau"))

first=node(node(root,"ReplicatedFirst","ReplicatedFirst"),"Folder","FlyFightPaper")
modules(first,"first","UIAssets UISheets BoardPlate")
rs=node(node(root,"ReplicatedStorage","ReplicatedStorage"),"Folder","FlyFightPaper")
modules(node(rs,"Folder","Generated"),"generated","JSONTypes Gameplay Catalog Economy")
modules(node(rs,"Folder","Shared"),"shared","FlightRules CombatRules EconomyRules Catalog UIAssets Ranks")
trial=node(rs,"Folder","Trial")
for name in ("Ladder","Progress","Samples","Checks","RankSheet","LevelGifts"):
    script(trial,HERE/(name+".luau"))
server=node(root,"ServerScriptService","ServerScriptService")
script(server,HERE/"Preview.server.luau","Script")
player=node(root,"StarterPlayer","StarterPlayer")
client=node(player,"StarterPlayerScripts","StarterPlayerScripts")
modules(client,"client","PaperUI ProfileCard LevelBar ScreenFit")
for name in ("PrestigeFrame","PrestigeBoard","ProfileView","Ceremony"):
    script(client,HERE/(name+".luau"))
script(client,HERE/"Practice.client.luau","LocalScript")
players=node(root,"Players","Players")
ET.SubElement(players.find("Properties"),"bool",name="CharacterAutoLoads").text="false"
for entry in root.iter("ProtectedString"):
    for forbidden in ("DataStoreService","MarketplaceService","MessagingService","MemoryStoreService","HttpService:Post","AnalyticsService","TeleportService"):
        assert forbidden not in entry.text,forbidden
ET.ElementTree(root).write(place,encoding="utf-8")
package=OUT/"Profile"
package.mkdir(exist_ok=True)
for file in ("Progress.luau","Ladder.luau","PrestigeFrame.luau","PrestigeBoard.luau","ProfileView.luau","RankSheet.luau","BadgeShelf.luau","LevelGifts.luau","Ceremony.luau",
             "README.md","PRESTIGE-PLAN.md","HANGAR-PLAN.md","COSMETICS.md"):
    if (HERE/file).is_file(): shutil.copyfile(HERE/file,package/file)
economy=json.loads((REPO/"config/economy.json").read_text(encoding="utf-8"))
levels=[dict(n=n,xp=economy["xp_next_level_base"]+math.floor(economy["xp_next_level_step"]*(n-2)**economy["xp_next_level_power"]),
             gap=29<=n<=39 or 41<=n<=50) for n in range(2,economy["level_cap"]+1)]
assert len(levels)==49 and sum(row["xp"] for row in levels)==153928, "Review planner groups against the changed curve"
import sys
from types import SimpleNamespace
sys.path.insert(0,str(REPO/"tools"))
import pacing

# Reuse the project's daily missions, free boost coverage and map assumptions.
# Only the length of a Treasure Map stop varies. Base bonuses never multiply boosts.
args=SimpleNamespace(**dict.fromkeys("match boxes treasure gift missions weekly xp".split(),1))
scenarios=[]
play=pacing.econ["playtime"]
for profile in pacing.PROFILES:
    name,minutes,missions,weekly=profile
    rows=[]
    for rate in (0,5,10):
        play["box_seconds"]=economy["playtime"]["box_seconds"]/(1+rate/100)
        result=pacing.day(profile,args)
        missionXP=sum(pacing.missions["tiers"][t]["reward"]["xp"] for t in ["easy","medium","hard"][:missions])
        rows.append(dict(**result,missionXP=missionXP))
    scenarios.append(dict(name=name,minutes=minutes,rows=rows,missions=missions))
play["box_seconds"]=economy["playtime"]["box_seconds"]
assert sum(l["xp"] for l in levels)==pacing.level_xp()[50]
calendar=economy["daily_gift"]["rewards"]
daily_extra=sum((row.get("paper",0)+5)//10 for row in calendar)/len(calendar)
data=dict(levels=levels,days=scenarios,matchXP=pacing.MATCH_XP,paper=pacing.AVG["paper"],dailyExtra=daily_extra,
          seconds=pacing.MATCH_SECONDS,mapSeconds=play["box_seconds"]*len(play["boxes"]),
          treasure=play["chest"]["paper"]["paper"],rare=pacing.looks["tiers"]["rare"]["paper"],
          refund=pacing.looks["duplicate_refund_percent"])
template=(HERE/"RewardPlan.html").read_text(encoding="utf-8")
(OUT/"RewardPlan.html").write_text(template.replace("__INPUT__",json.dumps(data)),encoding="utf-8")
build_index(HERE,OUT)
print(place, len(list(root.iter("ProtectedString"))),"isolated scripts")
