"""Stage local review assets. Reuse the Crane paper layout for both inks."""
from pathlib import Path
import argparse
import shutil

HERE=Path(__file__).resolve().parent
CRANE=HERE.parents[3]/'.planning/skins/crane/gun/stem'

def rose():
    # Share the pen paths. Substitute the palette before drawing any faces.
    source=(CRANE/'paper.py').read_text().split('for name,a in')[0]
    anchor='def fan(p,mid,colors,w):'
    assert source.count(anchor)==1
    source=source.replace(anchor,anchor+"""
 colors=[(min(255,148+int(1.55*r)),min(219,2*g-18),min(239,round(1.26*b))) for r,g,b in colors]""")
    source=source.replace('edge=(226,240,255)','edge=(255,244,236)').replace('(134,158,221)','(255,192,197)')
    env={'__file__':str(CRANE/'paper.py')}
    exec(compile(source,'crane_paper','exec'),env)
    env['im'].resize((512,512),env['Image'].Resampling.LANCZOS).save(HERE/'Rose.png')

def stage(content):
    assert content.name=='content' and (content.parent/'RobloxStudioBeta.exe').is_file()
    dest=content/'textures'/'crane_folds'
    dest.mkdir(exist_ok=True)
    shutil.copyfile(CRANE/'color.png',dest/'Indigo.png')
    for name in ('Bud.mesh','Half.mesh','Bloom.mesh','Rose.png'):
        shutil.copyfile(HERE/name,dest/name)

if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('--local-content',type=Path,required=True)
    cli.add_argument('--draw-rose',action='store_true')
    args=cli.parse_args()
    if args.draw_rose: rose()
    stage(args.local_content)
