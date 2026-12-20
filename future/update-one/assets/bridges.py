"""Keep pre-beta records valid and attach Update 1 behavior to the features that own it."""
from mirror import HERE, clean, key, source

TRIAL = 'ReplicatedStorage/FlyFightPaper/Trial/'

EDITS = {
    'src/shared/ProfileSchema.luau': [
        ('    p.presets[6]={name="Loadout 6",loadout=catalog:starterLoadout()}\n', ''),
        ('assert(#p.presets == 6, "six_presets_required")',
         'assert(#p.presets == Gameplay.menus.saved_loadouts or #p.presets == 6, "invalid_loadout_count")'),
        ('for i=1,6 do p.looks.worn', 'for i=1,#p.presets do p.looks.worn'),
    ],
    'src/server/ProfileRuntime.luau': [
        ('   require(Root.Trial.FlightEconomy).seed(profile.Data)',
         '   if typeof(player)=="Instance" then require(Root.Trial.FlightEconomy).seed(profile.Data) end'),
    ],
    'src/server/ProfileService.luau': [
        ('        Benefits.markPaid(p,op.catalogID)',
         '        if p.extensions and p.extensions.flightTest then Benefits.markPaid(p,op.catalogID) end'),
    ],
    'src/server/CombatService.luau': [
        (' p.model:SetAttribute("FoldOwner",killer)\n p.model:SetAttribute("FoldFinish",effect)',
         ' if p.model then\n  p.model:SetAttribute("FoldOwner",killer)\n  p.model:SetAttribute("FoldFinish",effect)\n end'),
        ('   local breakAt=Burst.find(self,shot,delta,now,limit)',
         '   local breakAt=self.weather and Burst.find(self,shot,delta,now,limit)'),
        (' Burst.step(self,now)\n',' if self.weather then Burst.step(self,now) end\n'),
    ],
    'src/server/FlightService.luau': [
        (' if p.player then\n  local title=Instance.new("TextLabel")',
         ' if typeof(p.player)=="Instance" then\n  local title=Instance.new("TextLabel")'),
    ],
    'src/server/RoundRuntime.luau': [
        ('  if player:GetAttribute("DevAll") and player:GetAttribute("MintTrial") then',
         '  if typeof(player)=="Instance" and player:GetAttribute("DevAll") and player:GetAttribute("MintTrial") then'),
        ('\n Desk.finish(self)\n', '\n if self.ballot then Desk.finish(self) end\n'),
    ],
    'src/client/PlaneDeaths.luau': [
        ('local myId=tostring(me.UserId)', 'local myId=me and tostring(me.UserId) or ""'),
    ],
    'src/server/Bootstrap.server.luau': [
        ('\nlocal flight = require(script.Parent.FlightService).new()',
         '\ntask.spawn(require(root.Shared.LabEvents).start)\nlocal flight = require(script.Parent.FlightService).new()'),
    ],
    'src/shared/LabFog.luau': [
        ('\ntask.spawn(Events.start)\n','\nif game:GetService("RunService"):IsClient() then task.spawn(Events.start) end\n'),
        ('{"{v} stayed in the fog too long"}','{"{v} stayed in the fog too long","{v} got lost in the fog"}'),
    ],
    'src/shared/LabEvents.luau': [
        ('{"{v} got caught in the eruption"}','{"{v} got caught in the eruption","A meteor caught {v}"}'),
        ('{"{v} got soaked by the fountain"}','{"{v} got soaked by the fountain","A lab fountain folded {v}"}'),
    ],
    'src/shared/LabGerbil.luau': [
        ('{"{v} got snatched by the class gerbil"}','{"{v} got snatched by the class gerbil","The class gerbil grabbed {v}"}'),
    ],
    'src/shared/Lines.luau': [
        ('{"{v} got snowballed"}','{"{v} got snowballed","{v} caught a snowball"}'),
        ('{"{v} flew into the snowman"}','{"{v} flew into the snowman","{v} clipped the snowman"}'),
        ('{"{v} got swatted by the snowman"}','{"{v} got swatted by the snowman","The snowman caught {v}"}'),
        ('{"{v} caught a snowball fragment"}','{"{v} caught a snowball fragment","A flying snow chunk folded {v}"}'),
        ('{"{v} flew into a meteor fragment"}','{"{v} flew into a meteor fragment","A meteor chip caught {v}"}'),
    ],
}


def extend(scripts, edits):
    for path, replacements in EDITS.items():
        script = scripts[key(path)]
        text = script.text
        for old,new in replacements:
            if (new and new in text) or (not new and old not in text):
                continue
            if text.count(old) != 1:
                raise ValueError((path,old))
            text = text.replace(old,new)
        if text != script.text:
            edits.append((*script.span,source(text)))
    economy = scripts[TRIAL+'FlightEconomy']
    updated = clean((HERE.parent/'FlightEconomy.luau').read_text(encoding='utf-8-sig'))
    if updated != economy.text:
        edits.append((*economy.span,source(updated)))
