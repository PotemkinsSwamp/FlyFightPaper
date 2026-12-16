"""Rebuild the isolated rehearsal with the current local game, never the cloud."""
import hashlib
import subprocess
import sys
from refresh import WORK, VAULT, MAIN, HERE, published_source

one=WORK.parent/'update-one'/'FlyFightPaper'/'future'/'update-one'
out=WORK/'FlightTest'/'UpdateOne-FlightTest.rbxlx'
assert WORK.name=='science-lab' and out.parent==WORK/'FlightTest'
def inputs():
    h=hashlib.sha256()
    for root in (MAIN,one,HERE,HERE.parent/"snow-day"):
        for f in sorted(root.rglob('*')):
            if f.suffix in {'.py','.luau','.rbxmx','.npz','.json'}:
                h.update(f.relative_to(root).as_posix().encode())
                h.update(f.read_bytes())
    return h.digest()
def run(script,*options):
    subprocess.run([sys.executable,'-B',str(script),*options],check=True)
def main():
    stage_only='--stage' in sys.argv
    if not stage_only: assert not out.with_suffix('.rbxlx.lock').exists(),'Close only the local combined rehearsal or use --stage'
    published_source()
    initial=inputs()
    run(HERE/'build.py')
    for args in [('--classroom',),()]:
        run(one/'flight_test.py','--current','--stage',*args)
    run(HERE/'rotation.py')
    if '--three' in sys.argv:
        assert stage_only, 'Use --three with --stage to keep the open test intact'
        run(HERE.parent/'snow-day'/'build.py')
        run(HERE/'rotation.py','--three','--stage')
        assert inputs()==initial,'Source changed while staging the three rooms'
        return
    assert inputs()==initial,'Source changed during composition. Rerun before installing.'
    combined=VAULT/'trial-room.rbxlx'
    if stage_only:
        print('Staged privately',combined)
        return
    temp=out.with_suffix('.building')
    temp.write_bytes(combined.read_bytes())
    assert not out.with_suffix('.rbxlx.lock').exists(),'Rehearsal is open'
    temp.replace(out)
    print('Updated only',out)
if __name__=='__main__': main()
