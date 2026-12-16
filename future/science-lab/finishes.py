"""Apply First Fold's existing finishes to the Update 1 props only."""
from collections import Counter
import re
import xml.etree.ElementTree as ET

SURFACES=[
    ('Pages',r'pages?|paper (?:block|stack|edges?)'),
    ('Cloth',r'cloth|felt|fabric|pennant|ribbon|canvas|yarn'),
    ('Cardboard',r'cardboard|corrugated|kraft|box flap'),
    ('Carton Gloss',r'carton|juice box|cereal box'),
    ('Wax',r'crayon|wax'),
    ('Paper',r'paper|newspaper|poster|flyer|label|torn end|index card|card stock'),
    ('Wood',r'maple|birch|oak|wood|wooden|boxwood|pencil|ruler|dowel|shelf board|drawer front'),
    ('Metal',r'chrome|steel|aluminum|aluminium|hinge|screw|faucet|stainless|locker door'),
]
RULES=[(v,re.compile(r'\b(?:'+rule+r')\b',re.I)) for v,rule in SURFACES]

def apply(base,scenes,name):
    materials={name(m):m.findtext('Properties/token[@name="BaseMaterial"]')
               for m in base.findall('Item[@class="MaterialService"]/Item[@class="MaterialVariant"]')}
    counts=Counter()
    for scene in scenes:
        for part in scene.iter('Item'):
            if part.get('class') not in ('Part','WedgePart','CornerWedgePart'):continue
            p=part.find('Properties')
            m=p.find('token[@name="Material"]')
            if m is None or p.find('string[@name="MaterialVariantSerialized"]') is not None:continue
            label=name(part)
            alpha=float(p.findtext('float[@name="Transparency"]','0'))
            if alpha>=1 or m.text not in ('272','512','1088'):continue
            shine=None
            if label=='Worktop':shine='.15'
            elif label=='Floor':shine='.2'
            elif re.search(r'\b(?:pane|glass|glazing|lens)\b',label,re.I):shine='.25'
            elif re.search(r'\b(?:plastic|toy|stud|brick|enamel|bead)\b',label,re.I):shine='.08'
            if shine and p.find('float[@name="Reflectance"]') is None:
                ET.SubElement(p,'float',name='Reflectance').text=shine
                counts['shine']+=1
            if alpha>0 or shine:continue
            finish={'512':'Wood','1088':'Metal'}.get(m.text)
            if not finish:finish=next((v for v,r in RULES if r.search(label)),None)
            if not finish:continue
            variant='FFP '+finish
            m.text=materials[variant]
            ET.SubElement(p,'string',name='MaterialVariantSerialized').text=variant
            counts[finish]+=1
    assert counts['Wood'] and counts['Paper'] and counts['shine']
    print('Lab and winter finishes',dict(counts))
