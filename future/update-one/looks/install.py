"""Compose the Looks pages into the isolated FlightTest after the fold renderers."""
from pathlib import Path
import hashlib
import json
import re
import struct

HERE=Path(__file__).resolve().parent


def print_index(book):
    sheets=json.loads((HERE/'prints.json').read_text())
    ids=set(re.findall(r'\{id="([^"]+)",name=',book.split('local function which')[0]))
    assert ids and ids==set(sheets['FoldPrints']), "Every fold needs a print"
    approved=json.loads((HERE.parent/'assets'/'registry.json').read_text())['images']
    cells={}
    for name,items in sheets.items():
        data=(HERE/(name+'.png')).read_bytes()
        width,height=struct.unpack('>II',data[16:24])
        assert width==1024 and height==((len(items)+2)//3)*172 and height<=1024
        digest=hashlib.sha256(data).hexdigest()
        entry=approved['Looks/'+name+'.png']
        if entry['sha256']==digest:
            uri='rbxassetid://'+entry['id']
        else:
            # Draft changes stay local until the replacement sheet is approved.
            uri=f'rbxasset://textures/looks_review/{name}-{digest[:12]}.png'
        for i,key in enumerate(items):
            assert key not in cells
            cells[key]='['+json.dumps(key)+']={'+json.dumps(uri)+f',{i%3*340+2},{i//3*172+2}'+'}'
    return book.replace('LOOKS_PRINT_INDEX','{\n    '+',\n    '.join(cells.values())+'\n}')


def install(module,patch,read=lambda field:field.text):
    def lua(name):
        return (HERE/(name+'.luau')).read_text(encoding="utf8").rstrip()
    def change(name,old,new):
        patch(module(name),old,new)
    def before(name,anchor,body):
        change(name,anchor,body+'\n'+anchor)
    def after(name,anchor,body):
        change(name,anchor,anchor+'\n'+body)
    def span(name,start,end,body):
        text=read(module(name))
        a=text.index(start)
        change(name,text[a:text.index(end,a)],body+'\n')

    # The client never supplies prices, ownership or account IDs.
    before('RoundRuntime','  elseif action=="devMintTrial" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then',lua("WearFold"))
    after('RoundRuntime','   player:SetAttribute("MintTrial",not player:GetAttribute("MintTrial"))','   self:sendProfile(player)')
    before('RoundRuntime','  self.profileView:FireClient(player,{paper=math.floor(profile.paperMilli/1000)', '''  local all=player:GetAttribute("DevAll")==true
  local trial=all and player:GetAttribute("Dev")==true
  local owned=profile.extensions and profile.extensions.collectibles or {}
  local foldSet={classic=true,oof=trial,soul_snare=trial,crystallized=trial,moofo=trial,pixel_panic=trial,blossom_break=trial,dragonfire=trial,toybox_jack_in_the_box=all or owned.toybox_jack_in_the_box==true,
   toybox_stuffing_burst=all or owned.toybox_stuffing_burst==true,toybox_mint_condition=all or owned.toybox_mint_condition==true,
   equipped=trial and player:GetAttribute("SignatureTrial") or trial and player:GetAttribute("MintTrial") and "toybox_mint_condition" or require(Root.Trial.FlightPass).foldEffect(profile,all)}''')
    change('RoundRuntime','ownership=profile.ownership,looks=profile.looks,','ownership=profile.ownership,foldSet=foldSet,looks=profile.looks,')
    before('ProfileService','   if not pilot or pilot:GetAttribute("InMatch") or (pilot:GetAttribute("DevAll") and op.mode~="wear"', '''   local desk=false
   if pilot and op.binder and (op.mode=="classic" or op.mode=="burst" or op.mode=="jack" or op.mode=="mint") then
    local planes=workspace:FindFirstChild("Planes")
    local plane=planes and planes:FindFirstChild(tostring(pilot.UserId))
    desk=plane and plane:GetAttribute("State")=="DESK"
   end''')
    change('ProfileService','if not pilot or pilot:GetAttribute("InMatch") or (pilot:GetAttribute("DevAll") and op.mode~="wear"',
           'if not pilot or (pilot:GetAttribute("InMatch") and not desk) or (pilot:GetAttribute("DevAll") and op.mode~="wear"')

    # Use the actual effect factories. A WorldModel never fires match cues,
    # moves the player's camera, samples arena walls or touches match slots.
    D='PlaneDeaths'
    change(D,'local function pieces(model,keep)','local function pieces(model,keep,parent)')
    change(D,'copy.Parent = folder','copy.Parent = parent or folder')
    text=read(module(D))
    cubes=text[text.index('\tlocal printed = {}',text.index('local function ball(model')):text.index('\treturn add(model, { part = cubes')]
    change(D,cubes,'\tlocal cubes=paperCubes(model,parts,folder)\n')
    before(D,'local function ball(model, at, velocity, parts)','local function paperCubes(model,parts,parent)\n'+cubes.replace('cube.Parent = folder','cube.Parent = parent')+'\treturn cubes\nend')
    after(D,'    function props.put(p)','        if props.preview then p:Destroy() return end')
    after(D,'local function home(stage)','    if props.preview then return stage*at(0,-.83,0) end')
    change(D,'local look=if camera then camera.CFrame.LookVector else cf.LookVector','local look=if props.preview then -Vector3.zAxis elseif camera then camera.CFrame.LookVector else cf.LookVector')
    after(D,'local function locate(cf)','    if props.preview then return CFrame.identity,15 end')
    change(D,'local hit=delta.Magnitude>.001 and workspace:Spherecast','local hit=not props.preview and delta.Magnitude>.001 and workspace:Spherecast')
    change(D,'local floor=workspace:Raycast(cf.Position,vec(0,-300,0),solid)','local floor=not props.preview and workspace:Raycast(cf.Position,vec(0,-300,0),solid)')
    change(D,'local snd=a.play(cue[1],v.ball.pos,155)','local snd=not props.preview and a.play(cue[1],v.ball.pos,155)')
    for begin,stop in [('function Jack.advance','return Jack\n'),('function Mint.advance','return Mint\n')]:
        text=read(module(D))
        seq=text[text.index(begin):text.index(stop,text.index(begin))]
        change(D,seq,seq.replace('if (not v.cheap or model.Name==myId)','if not props.preview and (not v.cheap or model.Name==myId)'))
    before(D,'return Effects\n',lua('FoldPreview'))

    H='Hangar'
    change(H,'newProfile.looks, newProfile.presets','newProfile.looks, newProfile.foldSet, newProfile.presets')
    change(H,'skin, trailID, mystery)','skin, trailID, mystery, foldID)')
    change(H,'under or 0, trailPage})','under or 0, trailPage, foldID or ""})')
    before(H,'\t\tlocal ready = displayed and displayed:GetAttribute("PlaneKey") == key','''        if displayed then displayed:SetAttribute("PreviewFold",foldID) end''')
    after(H,'\t\t\tlocal effect, currentTrail','            local demo,replay')
    before(H,'\t\t\t\tif displayed ~= view or not cover.Visible then return end','''                if foldID then
                    if displayed~=view or not cover.Visible or view.Parent==nil or view:GetAttribute("PreviewFold")~=foldID then
                        if demo then demo.destroy() demo=nil end
                        return
                    end
                    if not demo then
                        demo=require(script.Parent.PlaneDeaths).binder(view,world,model,camera,foldID,skin,HttpService:JSONEncode(draft))
                        replay=state.replay
                    elseif replay~=state.replay then
                        replay=state.replay
                        demo.replay()
                    end
                    demo.step()
                    return
                end''')
    after(H,'\t\t\tview.Destroying:Connect(function()','                if demo then demo.destroy(true) demo=nil end')
    after(H,'\t\t\tview:SetAttribute("PreviewReady", false)','            view:SetAttribute("PreviewFold",foldID)')
    change(H,'classes and "Skins & trails" or "Customize"','classes and "Looks" or "Customize"')
    change(H,'local looks = slot == "skin" or slot == "trail"','local looks = slot == "skin" or slot == "trail" or slot == "fold"')
    change(H,'elseif state.direct then\n\t\t\tstate.trying = Catalog:get(part)','elseif state.direct and slot=="fold" then state.focusLook=part\n        elseif state.direct then\n\t\t\tstate.trying = Catalog:get(part)')
    change(H,'\t\tlocal shrink = binder:FindFirstChildOfClass', '''        local inBook=state.slot=="skin" or state.slot=="trail" or state.slot=="fold"
        back.Visible=not inBook
        local shrink = binder:FindFirstChildOfClass''')
    before(H,'\t\tif state.page == "shelf" then\n\t\t\tlocal class =','        back.Visible=true')
    change(H,'local back = PaperUI.button(sheet, "Back", Assets.range.stripRed, "Back", 22, 47, 300, 66, -3, function()', 'local function backAction()')
    change(H,'\tend, 54)\n\tback.ZIndex = 5','\tend\n\tlocal back=PaperUI.button(sheet,"Back",Assets.range.stripRed,"Back",22,47,300,66,-3,backAction,54)\n\tback.ZIndex = 5')
    change(H,'\t\t\tui = ui, side = content,','\t\t\tui = ui, side = content, back=backAction,')
    change(H,'if trailPage then\n\t\t\t-- Keep the ruled','if trailPage and not bare then\n\t\t\t-- Keep the ruled')
    B='HangarCustomize'
    span(B,'\t-- Skins and Trails (','}\n\n-- Binder layout','\t{ slot = "skin", label = "Looks", tint = Color3.fromRGB(70, 195, 185) },')
    span(B,'local function collectionLayout','-- An unowned Secret','')
    span(B,'local function lookCards','function Customize.draw(content, ctx)',print_index(lua('Book')))
    after(B,'\tChests.receive(ctx)','    if state.slot=="skin" or state.slot=="trail" or state.slot=="fold" then drawLooks(content,ctx) return end')
    change(B,'local looks = state.slot == "skin" or state.slot == "trail"\n\tlocal definitions = looks and {} or','local definitions =')
    span(B,'\tif looks then\n\t\tlookCards','\tlocal cardH,','')
    span(B,'\t-- An empty trail ID still','\tlocal valid, reason','\tctx.preview(candidate or draft, PHOTO, diagram, true, nil, content, Customize.shownSkin(ctx))')
    change(B,'\telseif mystery then\n\t\tsaveY = capsuleSheet(ctx, ctx.range or ctx.atDesk())\n','')
    span(B,'\tif looks then\n\t\t-- One short line','\tlocal problem =','')
    change(B,'\tif state.chestPanel and looks then Chests.draw(ctx) end\n','')
    change(B,'if tab.slot == state.slot then return end','if tab.slot == state.slot then return end\n                if tab.slot=="skin" then state.lookRestore=true end')

    span(B,'\tlocal spare = phone and','\tlocal key = tostring(Capsule.earned', '''    local s=math.min(562/w,740/h)
    local saveY=0''')
    change(B,'ctx.ui.instance(ctx.side, "CapsuleSheet"','ctx.ui.instance(ctx.side.BinderSide, "CapsuleSheet"')
    change(B,'UDim2.fromOffset(STATS_X + STATS_W + spare - w * s, top)','UDim2.fromOffset(623-w*s/2,225)')
    change(B,'holder.BackgroundTransparency, holder.ZIndex = 1, 2','holder.BackgroundTransparency, holder.ZIndex = 1, 5')
    change(H,'if last and not diagram and','if last and not foldID and not diagram and')
    change(H,'local distance = math.max(size.X, size.Z) / 2 * 1.05','local distance = math.max(size.X, size.Z) / 2 * (if state.slot=="skin" and state.page=="customize" then .95 else 1.05)')
    change(H,'Presets have fixed parts. You can wear skins and trails on them.', 'Presets have fixed parts. Customize them in Looks.')
    change(H,'if displayed then displayed.Parent = nil end','if displayed then displayed:SetAttribute("PreviewFold",nil) displayed.Parent = nil end')
