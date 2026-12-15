"""Validate the paired pilot art and connect the album to the local trial."""
from pathlib import Path
import re


def check_cards(here):
    """Catch a missing or incomplete ID before either install path touches Studio."""
    from PIL import Image
    folder=here/'album'/'worlds'
    source=(here/'PilotCollection.luau').read_text(encoding='utf8')
    rows=re.findall(r'^\s*card\s*\(([^\n]+)\)',source,re.M)
    seen=set()
    if not rows:
        raise ValueError('Missing card catalogue')
    for row in rows:
        match=re.fullmatch(r'\s*"([a-z]+)"\s*,\s*"[^"]+"\s*,\s*(\d+)\s*',row)
        if not match:
            raise ValueError('Expected a unique card key, name and title inset: '+row)
        key,inset=match.groups()
        if key in seen or not 0<=int(inset)<=149:
            raise ValueError('Duplicate key or insufficient title space: '+key)
        seen.add(key)
        file=folder/(key+'.png')
        if not file.is_file():
            raise ValueError('Missing full-height pilot art: '+str(file))
        with Image.open(file) as im:
            if im.format!='PNG' or im.size!=(760,630) or im.mode!='RGBA':
                raise ValueError('Need a 760 x 630 RGBA pilot sheet: '+key)
            alpha=im.getchannel('A')
            if alpha.crop((0,432,760,440)).getbbox():
                raise ValueError('Keep the 8 px gutter transparent: '+key)
            # The torn top and sides are irregular. Exclude the physical
            # edge and allow the paper's grain in the opaque middle.
            for region in [(54,48,706,430),(70,480,690,587)]:
                interior=im.crop(region)
                if interior.getchannel('A').getextrema()[0]<240:
                    raise ValueError('Missing header or banner coverage: '+key)
                if not any(hi-lo>12 for lo,hi in interior.getextrema()[:3]):
                    raise ValueError('Empty pilot art: '+key)
            for y in (0,440):
                if alpha.getpixel((0,y))>10:
                    raise ValueError('Missing transparent outer edge: '+key)
    if seen!={file.stem for file in folder.glob('*.png')}:
        raise ValueError('Card sheets and catalogue must match')
    return len(seen)


if __name__=='__main__':
    print('Complete pilot sheets:',check_cards(Path(__file__).resolve().parent))

def install(here,folder,client,module,patch,add):
    check_cards(here)
    for name in ('PilotCollection','PilotCard','PilotScenes','PilotAlbum'):
        parent=folder if name=='PilotCollection' else client
        add(parent,'ModuleScript',name,(here/(name+'.luau')).read_text(encoding='utf8'))
    def edit(name,old,new):
        patch(module(name),old,new)
    edit('ProfileService','local allowed={trialPass=true','local allowed={trialAlbum=true,trialPass=true')
    anchor='if self.mock and op.kind=="trialTitle" then return Awards.equip(p,op.title) end'
    edit('ProfileService',anchor,anchor+'''
    if self.mock and op.kind=="trialAlbum" then
        return require(game.ReplicatedStorage.FlyFightPaper.Trial.PilotCollection).apply(p,op.choice)
    end''')
    anchor='e.player:SetAttribute("FlightTitle",Awards.worn(e.snapshot))'
    edit('ProfileRuntime',anchor,anchor+'''
 e.player:SetAttribute("PilotAlbum",require(game.ReplicatedStorage.FlyFightPaper.Trial.PilotCollection).current(e.snapshot))''')

    # Only the isolated export gets the themed ID. Use the same header in both views.
    for name in ('PracticeID','ProfileCard'):
        anchor='nameCut.set(player.DisplayName, P(AREA_R - AREA_L))'
        edit(name,anchor,anchor+'\n    require(script.Parent.PilotCard).attachID(card,player,cutout)')
        edit(name,'piece(card, "card", 0, 0, nil, SEAM, true).ImageRectSize = Vector2.new(796, SEAM)','')
        edit(name,'FULL - (CARD_H + 2 * PAD)','FULL - (CARD_H + 124 + 2 * PAD)')
        # Leave room between the widest Prestige wings and the rank name.
        edit(name,'P(144), P(47)','P(144), P(31)')
        edit(name,'P((AREA_L + 48 + AREA_R) / 2)','P((AREA_L + 24 + AREA_R) / 2)')
        edit(name,'P(AREA_R - AREA_L - 48)','P(AREA_R - AREA_L - 32)')
    edit('ProfileView','local id=Card.new(sheet,194,262)','''local id=Card.new(sheet,194,246)
    local album=require(script.Parent.PilotAlbum).new(cover,request,change)''')
    anchor='id.frame.Visible=tab<=2'
    edit('ProfileView',anchor,anchor+'''
        if tab==10 then album.open(pageRoot,state,selected) return end
        if tab<=2 then album.identity(pageRoot) end''')
    edit('ProfileView','1432,344,184','1454,303,140')
    edit('ProfileView','1312,568,430,74','1312,449,430,74')
    edit('ProfileView','strip(pageRoot,"Rank badges"', '''if tab==1 then
                strip(pageRoot,"Pilot album",1314,535,240,100,"green",function() change(10,1) end)
                strip(pageRoot,"Titles",1560,535,181,100,"yellow",function() change(10,3) end)
            end
            strip(pageRoot,"Rank badges"''')
    edit('ProfileView','if not cover.Visible then cancel() end','if not cover.Visible then cancel() album.close() end')
    # Keep the normal refold timing and shop row anchored to the real box.
    edit('FoldCam','local BOX_W, BOX_H = 700, 166','local BOX_W, BOX_H = 700, 210')
    edit('FoldCam','local WHO, AGAIN = 0, 68','local AGAIN = 112')
    edit('FoldCam','local NameLine = require(script.Parent.NameLine)','local PilotCard = require(script.Parent.PilotCard)')
    edit("FoldCam","local WHITE, YELLOW = Color3.new(1, 1, 1), Color3.fromRGB(255, 222, 40)","local WHITE = Color3.new(1, 1, 1)")
    fold=module('FoldCam')
    start=fold.text.index('local function floating(key, text')
    end=fold.text.index('local AGAIN_W',start)
    # Newer refold and purchase buttons share on(). Keep the helper behind the old name.
    helper=fold.text.find('local function on(paper, key',start,end)
    if helper>=0: end=helper
    patch(fold,fold.text[start:end],'')
    start=fold.text.index('name.Text = who[1]')
    end=fold.text.index('for _, look in',start)
    patch(fold,fold.text[start:end],'''local pilot=PilotCard.pilot(folder:GetAttribute("OwnerId") or folder.Name,who[1],who[2],who[3])
        table.insert(made,PilotCard.draw(box,pilot,100,0,500,104,true))
        ''')
    # A projected plate never gets more than a third of the viewport.
    win=module('WinnersCutscene')
    patch(win,'local TV = Cutscene.tv','local TV = Cutscene.tv\nTV.albumBooks=stackBooks')
    patch(win,'local PLATE_W, PLATE_H = 290, 106','local PilotCard=require(script.Parent.PilotCard)\nlocal PLATE_W, PLATE_H = 458, 145')
    start=win.text.index('local function words(text, y, h, color, outline)',win.text.index('local function makePlates'))
    end=win.text.index('plate.Parent = gui',start)
    patch(win,win.text[start:end],'''plate.Image=""
        PilotCard.plate(plate,PilotCard.pilot(row.actorId,row.displayName,row.level,row.prestige),
            PLACES[place],row.contribution,STRIPS[place],PLATE_W)
        ''')
    patch(win,'plate.scale.Scale = screen.Y / 1080 * popIn(shown / 0.35)','''local fit=math.min(screen.Y / 1080,math.max(0,screen.X-52)/(3*PLATE_W)/1.11)
                plate.scale.Scale = fit * popIn(shown / 0.35)''')
    patch(win,'local half = PLATE_W / 2 * screen.Y / 1080 + 6','local half = math.min(screen.X/6-0.01,PLATE_W / 2 * plate.scale.Scale + 6)')
    patch(win,'math.clamp(at.X, half, screen.X - half), math.min(at.Y + 6, screen.Y - PLATE_H * screen.Y / 1080 - 8)',
          '''math.clamp(at.X, ({screen.X/3+half,half,2*screen.X/3+half})[place],
                    ({2*screen.X/3-half,screen.X/3-half,screen.X-half})[place]),
                    math.min(at.Y + 6, screen.Y - PLATE_H * plate.scale.Scale - 8)''')
