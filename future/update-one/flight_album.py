"""Validate the paired pilot art and connect the album to the local trial."""
from pathlib import Path
import re


def check_cards(here):
    """Require both views and an accessible palette before touching Studio."""
    from PIL import Image
    album=here/'album'
    def luminance(hex_color):
        channels=[int(hex_color[i:i+2],16)/255 for i in (0,2,4)]
        rgb=[x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in channels]
        return sum(a*b for a,b in zip(rgb,(.2126,.7152,.0722)))
    def validate(file,size,regions):
        if not file.is_file():
            raise ValueError('Missing pilot art: '+str(file))
        with Image.open(file) as im:
            if im.format!='PNG' or im.size!=size or im.mode!='RGBA':
                raise ValueError(f'Need a {size} RGBA PNG: {file}')
            alpha=im.getchannel('A')
            if alpha.getpixel((0,0))>10 or alpha.getpixel((0,size[1]-1))>10:
                raise ValueError('Missing transparent paper edge: '+str(file))
            for region in regions:
                interior=im.crop(region)
                if interior.getchannel('A').getextrema()[0]<240:
                    raise ValueError('Incomplete art: '+str(file))
                if not any(hi-lo>12 for lo,hi in interior.getextrema()[:3]):
                    raise ValueError('Empty pilot art: '+str(file))
    source=(here/'PilotCollection.luau').read_text(encoding='utf8')
    rows=re.findall(r'^\s*card\s*\(([^\n]+)\)',source,re.M)
    seen=set()
    if not rows:
        raise ValueError('Missing card catalogue')
    for row in rows:
        match=re.fullmatch(r'\s*"([a-z]+)"\s*,\s*"[^"]+"\s*,\s*(\d+)'+r'\s*,\s*"([0-9A-Fa-f]{6})"'*3+r'\s*',row)
        if not match:
            raise ValueError('Expected key, name, inset, ink, paper and accent: '+row)
        key,inset,ink,paper,accent=match.groups()
        if key in seen or not 0<=int(inset)<=149:
            raise ValueError('Duplicate key or insufficient title space: '+key)
        # Check the darker of the two papers, including the XP accent wash.
        level=''.join(f'{round(int(paper[i:i+2],16)*.9+int(accent[i:i+2],16)*.1):02x}' for i in (0,2,4))
        light=min(luminance(level),luminance(paper))
        if len({ink.lower(),paper.lower(),accent.lower()})!=3 or (light+.05)/(luminance(ink)+.05)<4.5:
            raise ValueError('Check ink contrast and three distinct colors: '+key)
        seen.add(key)
        validate(album/'worlds'/(key+'.png'),(760,1018),[(54,48,706,430),(54,430,706,970)])
        validate(album/'banners'/(key+'.png'),(760,190),[(70,40,690,147)])
    for folder in ('worlds','banners'):
        if seen!={file.stem for file in (album/folder).glob('*.png')}:
            raise ValueError(folder+' and catalogue must match')
    validate(album/'Crayons.png',(760,620),[(49,54,650,158),(40,260,300,320),(410,260,710,320),
              (40,430,310,491),(420,430,708,494),(32,565,594,598)])
    return len(seen)


if __name__=='__main__':
    print('Complete pilot themes:',check_cards(Path(__file__).resolve().parent))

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
