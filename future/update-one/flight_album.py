"""Connect the album only in the two temporary combined Studio places."""

def install(here,folder,client,module,patch,add):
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

    # Only the combined My Profile uses PracticeID. Keep the menu's existing ID.
    anchor='nameCut.set(player.DisplayName, P(AREA_R - AREA_L))'
    edit('PracticeID',anchor,anchor+'''
    nameCut.holder.Visible=false
    card.PinTop.Visible=false
    local photo=Instance.new("Frame")
    photo.BackgroundTransparency=1
    photo.Size=UDim2.fromOffset(175,165)
    photo.Position=UDim2.fromOffset(12,68)
    photo.Parent=card
    Instance.new("UIScale",photo).Scale=.55
    for _,part in {"sky","Face","photoFrame","clipFront","clipBack"} do
        card:FindFirstChild(part).Parent=photo
    end
    rankRow.Position=UDim2.fromOffset(237,116)
    Instance.new("UIScale",rankRow).Scale=.79''')
    edit('ProfileView','local id=Card.new(sheet,194,262)','''local id=Card.new(sheet,194,262)
    local album=require(script.Parent.PilotAlbum).new(cover,request,change)''')
    anchor='id.frame.Visible=tab<=2'
    edit('ProfileView',anchor,anchor+'''
        if tab==10 then album.open(pageRoot,state,detail) return end
        if tab<=2 then album.identity(pageRoot,state) end''')
    edit('ProfileView','1432,344,184','1454,303,140')
    edit('ProfileView','1312,568,430,74','1312,449,430,74')
    edit('ProfileView','strip(pageRoot,"Rank badges"', '''if tab==1 then strip(pageRoot,"Pilot album",1314,540,422,96,"green",function() change(10) end) end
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
