"""Merge the December 21 shared game after the older ThreeMaps rehearsal.

Use the exact beta implementation for shared drawing paths. Only insert the
trial-specific effects, never stack two generations of throttling together.
"""
from pathlib import Path
import io
import re
import subprocess
import tarfile

from mirror import CLICK_FIXES, REPO, clean, inspect_place, key, source
from parity import short
from refresh_beta import LAB, merge

BASE = 'ba3f5a9708c8d3cf5f952a67c284ee5f4fc59cd0'
HERE = Path(__file__).resolve().parent
CONFLICT = re.compile(r'^<<<<<<< TEST\n(.*?)^=======\n(.*?)^>>>>>>> BETA\n',re.M|re.S)


def archive(commit):
    data = subprocess.check_output(['git','-C',str(REPO),'archive',commit,'src','tests'])
    with tarfile.open(fileobj=io.BytesIO(data)) as tf:
        return {f.name:clean(tf.extractfile(f).read().decode('utf-8-sig'))
                for f in tf if f.name.endswith('.luau')}


def one(s,a,b):
    assert s.count(a)==1,(a,s.count(a))
    return s.replace(a,b)


def between(s,a,b):
    i=s.index(a)
    return s[i:s.index(b,i)]


def trails(beta,trial):
    # Pre-beta owns every original effect, visibility, distance, rotating
    # redraw budget, ride, pooling and batch flush. Add only the six extras.
    s=beta
    for start,end in [('local RushHour = (function()', 'local function makeBeam('),
                      ('local SnapAttack=(function()', 'local function jaws(')]:
        s=one(s,end,between(trial,start,end)+end)
    start=between(trial,'    if kind=="gravity_well" then','\tif kind == "pencil" then')
    s=one(s,'\tif kind == "pencil" then',start+'\tif kind == "pencil" then')
    extras=between(trial,'    if s.kind=="rush_hour" then RushHour.step','\tif s.rocket then')
    s=one(s,'\tif s.rocket then\n\t\tRocket.atOutlet','''    s.pixelsPerStud=s.pixels or math.huge
    if s.drawPaper then s.drawPaper(now,frame) return end
    if s.drawGravity then s.drawGravity(now,frame,past) return end
    if s.drawCaptured then s.drawCaptured(now,frame,past) return end
'''+extras+'\tif s.rocket then\n\t\tRocket.atOutlet')
    close=between(trial,'    if s.kind=="loose_threads" then LooseThreads.stop','\tif s.closeSpirit')
    s=one(s,'function Effects.destroy(s)\n','function Effects.destroy(s)\n    if s.closePaper then s.closePaper() end\n'+close)
    return s


def combine(name,trial,old,beta):
    if trial in (old,beta):return beta
    if name in ('client/MythicalTrailEffects','client/DeskPieces'):
        return beta
    if name=='client/LegendaryTrailEffects':
        return trails(beta,trial)
    if name=='client/FireShot':
        # Trial already batches its visible themed shots and skips hidden
        # trails. Bring over the remaining old-style shot moves verbatim.
        start='\tif old and old.unit then'
        stop='\telseif fire.kind == "petal"'
        trial=one(trial,between(trial,start,'\telse\n\t\tdrawTheme('),between(beta,start,stop).replace('move(fire.core','place(fire.core'))
        return trial
    if name=='generated/Gameplay':
        # The exported default is Lab. The two moved targets belong to the
        # town world table, swapped by MapSettings when the map changes.
        return one(trial,'["rookie_qualifying_matches"] = 5','["rookie_qualifying_matches"] = 2')
    s=merge(trial+'\n',old+'\n',beta+'\n')
    def join(m):
        a,b=m.groups()
        if name in ('client/Bootstrap','server/Bootstrap'): return a+b
        if name=='client/DeskTally':
            if 'watched' in a:return a.replace('carving, set ','carving, sets ')
            return b.replace('carving.Parent = workspace','carving.Parent = desk')
        if name=='client/FanSpin':return b.splitlines(True)[0]+a
        if name=='client/Hangar':return a.replace('state.direct','try')
        if name=='client/HangarWalls':
            return a.replace('parkedIn~=hangar and not here and resting and not shown then return','parkedIn~=hangar and resting and not shown then here=false return')
        if name=='client/MenuController':return a[:a.index(' function Menu.show')]+b
        if name=='client/SpeedPickups':
            return b.replace('if here and InView.sees(marker.Position, 12) then bolt.CFrame = CFrame.new(marker.Position) * turn end',
                '''if here and InView.sees(marker.Position, math.max(12,bolt.Size.Magnitude)) then
                local i=#parts+1
                parts[i],poses[i]=bolt,CFrame.new(marker.Position)*turn
            end''')+'        if #parts>0 then workspace:BulkMoveTo(parts,poses,Enum.BulkMoveMode.FireCFrameChanged) end\n'
        if name=='client/CombatEffects':
            if 'shot.soundOnly' in a:return a[:a.index('    local pose=')]+b
            if 'FireShot.flush()' in a:return b
            return '  FireShot.beginFrame()\n'+b
        if name=='client/FlightHUD':
            if 'local pcRows' in b:
                return b+'''    local frost=require(Root.Trial.FrostBars)
    local pcSnow=frost(left,{pcRows.health,pcRows.lift,pcRows.boost},PaperUI,UIArt)
    local phoneSnow=frost(barsTouch,{touchRows.health,touchRows.lift,touchRows.boost},PaperUI,UIArt)
'''
            return b.replace('local pinned = plane:', 'local pinned = votePhase or plane:')+'        if touchNow then phoneSnow(plane,true,boostMax>0) else pcSnow(plane,false,boostMax>0) end\n'
        if name=='shared/DuctRules':return a.splitlines(True)[0].replace('return 1 end','return 1,false end')+b
        if name=='server/CombatService':
            if 'function Service:hit' in b:return b.replace('soak,locked)','soak,locked,fragment)')
            return b.splitlines(True)[0]+a.split('\n',1)[1]
        if name=='server/RoundRuntime':
            if 'beginnerChoice' in b or 'self:note("life"' in b:return a+b
            if 'Balance.apply' in b:
                start=' assert(self.engine:startRound(mode or "FFA"))\n'
                return b[:b.index(start)]+a.replace(start,b[b.index(start):])
            if 'watchRings' in b:return b.split('\nend\n')[0].replace('if self.engine:vote','if self.joined[player] and self.engine:vote')+'\n'
            if 'local first=finisher' in b:
                return b[:b.index('   self:reward')]+a.replace('rating=ratingChange,missions','rating=ratingChange,first=first,missions')
        raise ValueError((name,a[:90],b[:90]))
    s=CONFLICT.sub(join,s)
    assert '<<<<<<<' not in s,name
    if name=='client/WinnersSound':
        s=one(s,'== track then WinnersSound.jackGain','== track.id then WinnersSound.jackGain')
    if name=='client/DeskTally':
        s=one(s,'local watched={}','local watched=setmetatable({},{__mode="k"})')
    if name=='client/SpeedPickups':
        s=s.replace('local tokens, ready = {}, {}','local tokens, ready = {}, setmetatable({},{__mode="k"})')
        s=s.replace('    local shown=setmetatable({},{__mode="k"})\n','')
    if name=='client/CombatEffects':
        s=s.replace(' local shotParts,shotFrames={},{}\n','')
    return clean(s)

def update_world(k,s,old,new):
    if k in ('trial/TownSettings','trial/LabSettings'):
        s=one(s,'["rookie_qualifying_matches"] = 5','["rookie_qualifying_matches"] = 2')
        if k.endswith('TownSettings'):
            def targets(t):
                return between(t,'        ["paper_targets"] =','        ["paper_targets_comment"] =')+next(
                    line for line in t.splitlines(True) if '["paper_targets_comment"]' in line)
            s=one(s,targets(old),targets(new))
    elif k in ('trial/EventHorizon','trial/ShredderFlight') and 'GetAttribute("Still")' not in s:
        stop='Nova' if k=='trial/EventHorizon' else 'Skin'
        cleanup=f'if not model.Parent or not s.body.Parent then {stop}.clear(model) continue end'
        s=one(s,cleanup,cleanup+'\n        if model:GetAttribute("Still") then continue end')
    elif k=='trial/FrostBars':
        s=one(s,'touch and 244','touch and (boost and -62 or -6)')
    elif k=='trial/HazardBurst':
        s=one(s,'piece.weapon,false,false,reason)','piece.weapon,false,false,nil,reason)')
    elif k=='shared/LabEvents':
        s=lab(s)
    elif k=='trial/IceDisplay':
        s=ice(s)
    return s


def lab(s):
    # Never cull the server simulation, sound, or flight hazards. Keep
    # liquid motion analytic so the full current pose returns immediately.
    s=one(s,'local function bubbles(j,now,head,pressure)','''local Thrift,InView
local function bubbles(j,now,head,pressure)''')
    s=one(s,'local function fountains()\n','''local function fountains()
    local scripts=game.Players.LocalPlayer.PlayerScripts:WaitForChild("FlyFightPaper")
    Thrift=require(scripts.EffectThrift)
    InView=require(scripts.InView)
''')
    s=one(s,'        for _,j in jets do\n            local _,t,h=spout', '''        if workspace:GetAttribute("ActiveRoom")~="Lab" or not workspace.CurrentCamera then return end
        InView.look()
        for _,j in jets do
            local _,t,h=spout''')
    s=one(s,'            local depth=(j.origin.Y-j.level.Y+3)*pressure','''            -- The plume can reach 208 studs above the lip and spread
            -- beyond the vessel. Bound the resting solution separately.
            if not InView.sees(j.level,132) and not InView.sees(j.origin+Vector3.yAxis*106,167) then
                if j.running then j.foamRing.Rate=0 end
                continue
            end
            local depth=(j.origin.Y-j.level.Y+3)*pressure''')
    for size,alpha,pos in [
        ('size','1-.82*fade','j.level+Vector3.new(r*math.cos(a),y,r*math.sin(a))'),
        ('size','1-.94*math.min(1,pressure*3,(1-u)*4,u*7)','head+Vector3.new(r*math.cos(a),lift,r*math.sin(a))')]:
        s=one(s,f'v.Size=Vector3.one*{size}\n        v.Transparency={alpha}\n        v.Position={pos}',
              f'Thrift.pose(v,CFrame.new({pos}),Vector3.one*{size},{alpha})')
    s=one(s,'''            v.Transparency=1-.96*math.min(1,crest*3)
            v.Size=Vector3.one*math.max(.1,diameter)
            v.Position=head+Vector3.new(r*math.cos(a),3+wave*1.7,r*math.sin(a))''',
        '''            Thrift.pose(v,CFrame.new(head+Vector3.new(r*math.cos(a),3+wave*1.7,r*math.sin(a))),
                Vector3.one*math.max(.1,diameter),1-.96*math.min(1,crest*3))''')
    s=one(s,'''                drop.Transparency=h>0 and .09 or 1
                if h<=0 then continue end''','''                if h<=0 then Thrift.hide(drop) continue end''')
    s=one(s,'''                drop.Position=j.origin+Vector3.new(r*math.cos(a),4*u*(1-u)*peak,r*math.sin(a))
            end
        end
    end)''','''                Thrift.pose(drop,CFrame.new(j.origin+Vector3.new(r*math.cos(a),4*u*(1-u)*peak,r*math.sin(a))),nil,.09)
            end
        end
        Thrift.flush(false)
    end)''')
    return s


def ice(s):
    s=one(s,'return function(template,folder)\n','''return function(template,folder)
    local scripts=game.Players.LocalPlayer.PlayerScripts:WaitForChild("FlyFightPaper")
    local Thrift=require(scripts.EffectThrift)
''')
    s=one(s,'part.Transparency=1\n\t\t\tpart.Parent=group','part.Transparency=1\n\t\t\tpart.Material,part.Color=Enum.Material.Ice,white\n\t\t\tpart.Parent=group')
    s=one(s,'piece.part.Transparency=1','Thrift.hide(piece.part)')
    s=one(s,'chip.Transparency=(a/.42)^2\n\t\t\t\tchip.CFrame=data.cf*CFrame.Angles(8*a,0,5*a)+data.v*a-Vector3.yAxis*102*a*a',
        'Thrift.pose(chip,data.cf*CFrame.Angles(8*a,0,5*a)+data.v*a-Vector3.yAxis*102*a*a,nil,(a/.42)^2)')
    s=one(s,between(s,'\t\t\t\tpart.Size=Vector3.new(width,h,width)','\n\t\t\tend\n\t\t\tr.static='),'''                local frame=CFrame.new(piece.base+drop+Vector3.yAxis*inset)
                    *CFrame.Angles(0,r.yaw+j*1.7,tilt)*CFrame.new(0,-h*.5,0)
                -- Keep every size change, including the last growth frame.
                Thrift.pose(part,frame,Vector3.new(width,h,width),0,nil,0)''')
    return one(s,'\t\t\tr.static=not release and scale==1\n\t\tend','\t\t\tr.static=not release and scale==1\n\t\tend\n        Thrift.flush(false)')


def journal_sources():
    from bind import bind
    from runpy import run_path
    journal=run_path(str(HERE.parent/'flight_perks.py'))['journal']
    pages={k:clean((HERE.parent/(k+'.luau')).read_text(encoding='utf8'))
           for k in ('ProfileView','PrestigeBoard')}
    def edit(name,before,after):
        assert pages[name].count(before)==1,(name,before)
        pages[name]=pages[name].replace(before,after)
    edit('ProfileView','require(script.Parent.ProfileCard)','require(script.Parent.PracticeID)')
    journal(edit,lambda name,before,added:edit(name,before,before+chr(10)+added))
    pages['ProfileView']=bind('ProfileView',pages['ProfileView'])
    return {'client/'+name:src for name,src in pages.items()}


def token_button(text):
    """Route the existing parts binder to the shared FlightTest wallet."""
    start=text.index('local playerPilot = Players.LocalPlayer' if 'Board.hangarTokens(ctx)' in text
                     else 'local title = image(content, "TitleTape"')
    end=text.index('-- Your Paper,',start)
    return one(text,text[start:end],'''local playerPilot = Players.LocalPlayer
    local kind=state.slot=="weapons" and "gear" or "part"
    local balance=ctx.profile and ctx.profile.tokenBalance
    local tokens = not ctx.classes and not ctx.range and not ctx.dev and not playerPilot:GetAttribute("InMatch")
        and balance and (balance[kind] or 0)>0
    local width = tokens and 610 or 900
    local title = image(content, "TitleTape", Assets.ingame.tapeLabel, 400, tokens and 37 or 21, width, tokens and 85 or 123)
    PaperUI.loud(words(title, "Label", ctx.classes and "Skins & trails" or ctx.range and "Range Customize" or "Customize",
        0, 0, width, tokens and 85 or 123, tokens and 67 or ctx.range and 72 or 88)).TextXAlignment = Enum.TextXAlignment.Center
    if tokens then
        local Board=require(script.Parent.PrestigeBoard)
        local b=button(content,"HangarTokens",Assets.mainmenu.strip.green,"Tokens",1038,22,348,119,-1,function()
            Board.hangarTokens(ctx)
        end,50)
        b.Label.Position,b.Label.Size=UDim2.fromOffset(96,0),UDim2.fromOffset(229,119)
        local old=b:FindFirstChild("Coin")
        if not old or old:GetAttribute("Kind")~=kind then
            if old then old:Destroy() end
            local coin=Board.tokenArt(b,kind,66,57,85)
            coin.Name="Coin"
            coin:SetAttribute("Kind",kind)
        end
    end

    ''')


def career_pages(raw, *, published=False):
    """Use the reviewed award pages and the same registered album in both layouts."""
    from bind import bind
    from town_sync import replace
    from runpy import run_path
    pages=journal_sources()
    score=run_path(str(HERE.parent/'paper-shredder/integrate.py'))['score_sound']
    edits=[]
    for dest,entry in inspect_place(raw)[0].items():
        name=short(dest)
        if name in pages:
            updated=pages[name]
        elif not published and name=='server/RoundRuntime':
            anchor='self.profileView:FireClient(player,{paper='
            replacement='self.profileView:FireClient(player,{tokenBalance=require(Root.Trial.FlightEconomy).tokenBalance(profile),paper='
            updated=entry.text if replacement in entry.text else one(entry.text,anchor,replacement)
        elif not published and name=='client/Hangar':
            anchor='newProfile.ownership, newProfile.looks, newProfile.foldSet'
            replacement='newProfile.tokenBalance, '+anchor
            updated=entry.text if replacement in entry.text else one(entry.text,anchor,replacement)
        elif name=='server/ProfileService':
            # A deliberate save supersedes a shelved recipe, even if the
            # player explicitly saved the temporary starter configuration.
            before='Benefits.advance(data)\n Awards.credit(data,op,result)'
            after='Benefits.advance(data,op)\n Awards.credit(data,op,result)'
            updated=entry.text if after in entry.text else one(entry.text,before,after)
        elif name in ('trial/Progress','trial/Ladder','trial/Checks','trial/FlightEconomy',
                    'trial/FlightProgress','client/Ceremony',
                    'trial/Achievements','trial/PilotCollection','client/AwardBoard',
                    'client/AwardNotice','client/RewardScene','client/PilotCard','client/PilotAlbum'):
            updated=clean((HERE.parent/(name.split('/')[-1]+'.luau')).read_text(encoding='utf8'))
            if name in ('client/PilotCard','client/PilotAlbum'):
                updated=bind(name.split('/')[-1],updated)
        elif name in ('client/Audio','client/CombatEffects','client/DevTools'):
            updated=score(name.split('/')[-1],entry.text)
        elif name=='trial/Checkmate/CapturedPieces':
            # Already synced places retain the existing chess meshes and skip model assembly.
            updated=clean((HERE.parent/'checkmate/CapturedPieces.luau').read_text(encoding='utf8'))
        elif name=='trial/WeatherAwards':
            # Rebind older ThreeMaps exports from the same source used by rotation.py.
            updated=clean((LAB/'WeatherAwards.luau').read_text(encoding='utf8'))
        elif name in ('client/HangarCustomize','shared/LooksRules'):
            updated=entry.text.replace('Inkstorm','Paper Slicer').replace('Eclipse Reaper','Master Shredder')
            if not published and name=='client/HangarCustomize':
                updated=token_button(updated)
        else:
            continue
        if updated!=entry.text:
            edits.append((*entry.span,source(updated)))
    return replace(raw,edits) if edits else raw


def apply(raw):
    from town_sync import town,replace,lab_board
    if b'<string name="Name">PartUpgrades</string>' in raw and b'<string name="Name">DeskBallot</string>' in raw:
        return career_pages(raw, published=True)
    old,new=archive(CLICK_FIXES),archive(BASE)
    assert not old.keys()-new.keys()
    scripts,folders=inspect_place(raw)
    assert 'ReplicatedStorage/FlyFightPaper/Trial/MapRotation' in scripts
    if key('src/client/EffectThrift.luau') in scripts:
        assert all(key(path) in scripts for path in new)
        for name in ('MythicalTrailEffects','EffectThrift','InView','DeskPieces','BoardDetail'):
            path=f'src/client/{name}.luau'
            assert scripts[key(path)].text==new[path],name
        # Files already synced before the tutorial and Range music change.
        music='src/client/Audio.luau'
        track=scripts[key(music)]
        if 'local function placeList()' not in track.text:
            previous=archive('2e26e884c14aae75172f7f8ee7d63b9c7ca73062')[music]
            updated=combine('client/Audio',track.text,previous,new[music])
            raw=replace(raw,[(*track.span,source(updated))])
        return career_pages(lab_board(raw))
    edits=[]
    for path,b in sorted(new.items()):
        if old.get(path)==b:continue
        dest=key(path)
        current=scripts.get(dest)
        if current is None:
            assert path not in old and not path.endswith(('.client.luau','.server.luau')),path
            parent,label=dest.rsplit('/',1)
            i=folders.get(parent) or min(v.item for k,v in scripts.items() if k.rsplit('/',1)[0]==parent)
            start=f'<Item class="ModuleScript" referent="BetaSync_{short(dest).replace("/","_")}"><Properties><string name="Name">{label}</string>'
            edits.append((i,i,start.encode()+source(b)+b'</Properties></Item>'))
        else:
            s=combine(short(dest),current.text,old[path],b)
            if current.text!=s:edits.append((*current.span,source(s)))
    for dest,entry in scripts.items():
        path='src/generated/Gameplay.luau'
        text=update_world(short(dest),entry.text,old[path],new[path])
        if text!=entry.text:edits.append((*entry.span,source(text)))
    out=career_pages(lab_board(town(replace(raw,edits))))
    saved,_=inspect_place(out)
    for path in new:
        if path.startswith('tests/'):assert saved[key(path)].text==new[path],path
    return out
