"""Apply the same two client substitutions on fresh vault builds and the existing ThreeMaps file."""
import json,hashlib
from pathlib import Path
here=Path(__file__).resolve().parent
def key():
    return 'paw-'+hashlib.sha256(b''.join(f.read_bytes() for f in sorted([*here.glob('*.mesh'),here/'Fleece.png',here/'Core.png',here/'Aura.png',*(here/'ghost').glob('*.mesh'),here/'ghost/Spirit.png']))).hexdigest()[:12]
def install(module,patch,folder):
    d=json.loads((here/'dimensions.json').read_text())
    b=json.loads((here.parent/'fit.json').read_text())['body']
    catalog=json.loads((here.parents[3]/'config/catalog.json').read_text())
    # In Play the unscaled open mesh measured 0.8841 studs on the starter.
    # Convert the three hand-width targets once and retain proportional fitting.
    fit={k:v/d['starterOpenWidth'] for k,v in d['scales'].items()}
    spec=dict(defaultScale=fit['light'],mesh=json.loads((here/'pieces.json').read_text()),anchors=d['anchors'],
        scale={r['id']:fit[r['class']] for r in catalog['weapons']},
        middle=[(a+c)/2 for a,c in zip(b['min'],b['max'])],length=b['max'][2]-b['min'][2])
    spec['poses']=spec['mesh'].pop('poses')
    assert len(spec['scale'])==10
    code=(here/'Paws.luau').read_text().replace('PAW_DATA',json.dumps(spec,separators=(',',':'))).replace('/SET/',f'/{folder}/').replace('paw/',key()+'/')
    def skin(a,b):patch(module('SkinShapes'),a,b)
    skin('local Plush=(function()','local Paws=(function()\n'+code+'\nend)()\nMythicalMotion.pawFired=Paws.fired\nlocal Plush=(function()')
    skin('function Plush.clear(model)','function Plush.clear(model)\n    Paws.clear(model)')
    skin('        pose(s,now,t,power)','        pose(s,now,t,power)\n        Paws.step(model,now,power,s.bank)')
    a='for mount, offset in fitted.offsets do model:SetAttribute("SkinGunMove" .. mount, offset) end'
    skin(a,a+'\n    local paws=id=="toybox_cursed_plush" and Paws.wear(model,appearance,fitted,attach,meshOf,preview)')
    skin('if fitted.themed and moves == fitted.guns then','if moves == fitted.guns and (fitted.themed or (paws and paws[tonumber(part.Name:match("^Mount(%d+)"))])) then')
    def fx(a,b):patch(module('CombatEffects'),a,b)
    start='local MythicalMotion=require(script.Parent.MythicalMotion)'
    fx(start,start+'\nlocal Ghost=(function()\n'+(here/'Ghost.luau').read_text().replace('PAW_GHOST',folder+'/'+key())+'\nend)()')
    fx('local function acquire(weapon)\n  local kind=weapon or "paper"','local function acquire(weapon,ghost)\n  local kind=ghost and ("Plush:"..weapon) or weapon or "paper"')
    fx('local part=acquire(weapon)','local ghost=shooter and shooter:GetAttribute("Skin")=="toybox_cursed_plush"\n  local part=acquire(weapon,ghost)')
    fx('if missile and not part:FindFirstChild("Smoke")','if missile and not ghost and not part:FindFirstChild("Smoke")')
    fx('if weapon=="paperclip" and not part:FindFirstChild("Glint")','if weapon=="paperclip" and not ghost and not part:FindFirstChild("Glint")')
    fx('  Audio.flight(part,weapon)','  if ghost then Ghost.apply(part,rotation,weapon) length=math.min(8,length*.8) end\n  Audio.flight(part,weapon)')
    fx('    if shot.fire then FireShot.place','    if shot.part:GetAttribute("Spectral") then Ghost.move(shot.part,now) end\n    if shot.fire then FireShot.place')
    fx('local flash=not FireShot.themed(plane,weapon.id) and acquire()', 'local flash=plane:GetAttribute("Skin")~="toybox_cursed_plush" and not FireShot.themed(plane,weapon.id) and acquire()')
    for a,b in [('Motion.fired(plane,mount.slot);MythicalMotion.fired(plane,mount.slot)','plane,mount.slot'),('MythicalMotion.fired(workspace.Planes:FindFirstChild(event.owner),event.slot)','workspace.Planes:FindFirstChild(event.owner),event.slot')]:
        fx(a,'if MythicalMotion.pawFired then MythicalMotion.pawFired('+b+') end\n    '+a)
if __name__=='__main__':print(key())
