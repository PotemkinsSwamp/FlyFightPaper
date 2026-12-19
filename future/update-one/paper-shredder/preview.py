"""Show the approved wing study on the existing local ThreeMaps client."""
from pathlib import Path
import sys, json, subprocess, time, shutil, hashlib
here=Path(__file__).resolve().parent
repo=here.parents[2]
out=repo.parent/'Vault'/'Shredder'
def connect():
    env={'__name__':'studio_link'}
    exec((repo/'tools/studio_cli.py').read_text().split('if sys.argv[1] ==')[0],env)
    counter=iter(range(10,300))
    def ask(tool,**args):
        reply=env['call'](next(counter),'tools/call',dict(name=tool,arguments=args),95)
        if not reply or 'result' not in reply or reply['result'].get('isError'):
            raise RuntimeError(str(reply)[:500])
        return reply['result']['content'][0]['text']
    def local(mode=None):
        for _ in range(45):
            studios=json.loads(ask('list_roblox_studios'))['studios']
            rows=[s for s in studios if s.get('file')=='ThreeMaps-FlightTest.rbxlx'
                  and not s.get('placeId') and not s.get('persistedToCloud')]
            if len(rows)>1: raise RuntimeError('Ambiguous local FlightTest')
            if rows and (not mode or rows[0]['mode']==mode): return rows[0]
            time.sleep(.4)
        raise RuntimeError('Local ThreeMaps FlightTest unavailable')
    def call(tool,**args):
        return ask(tool,studio_id=local()['id'],**args)
    def lua(side,code):
        guard='assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())\n'
        return call('execute_luau',datamodel_type=side,code=guard+code)
    return local,call,lua,env['p']

def cache_hull():
    exe=Path(subprocess.check_output(['powershell','-NoProfile','-Command',
        '(Get-Process RobloxStudioBeta | Select-Object -First 1).Path'],text=True).strip())
    assert exe.is_file() and exe.name.lower()=='robloxstudiobeta.exe'
    source=out/'Hull.mesh'
    version=hashlib.sha256(source.read_bytes()).hexdigest()[:12]
    name='textures/firstfold_vault_paper/ShredderStudy/'+version+'/Hull.mesh'
    target=exe.parent/'content'/name
    target.parent.mkdir(exist_ok=True,parents=True)
    shutil.copyfile(source,target)
    (out/'hull-uri.txt').write_text('rbxasset://'+name)

def main():
    fly='--fly' in sys.argv
    if fly and '--install' in sys.argv:
        subprocess.run([sys.executable,'-B',str(here/'hull.py')],check=True)
    if '--install' in sys.argv:
        subprocess.run([sys.executable,'-B',str(here/'check.py')],check=True)
    local,call,lua,link=connect()
    try:
        if '--install' in sys.argv:
            if local()['mode']=='Play':
                call('start_stop_play',is_start=False)
                time.sleep(1.3)
            local('Edit')
            if fly:cache_hull()
            assert lua('Edit','workspace:SetAttribute("DevMute",true) return workspace:GetAttribute("DevMute")').strip()=='true'
            call('start_stop_play',is_start=True)
            time.sleep(5)
        local('Play')
        if fly:
            source=(here/'Flight.luau').read_text(encoding='utf8')
            source=source.replace('HULL_DATA',(out/'Hull.json').read_text()).replace('HULL_SOURCE',(out/'hull-uri.txt').read_text())
            reply=lua('Client',source)
            if 'PaperShredderFlight' not in reply: raise RuntimeError(reply)
            print(reply)
            return
        source=(here/'show.luau').read_text(encoding='utf8')
        if '--check' in sys.argv:
            checks=(here/'FeedChecks.luau').read_text(encoding='utf8')
            source=source.replace('-- OPTIONAL_FEED_CHECKS',checks)
        reply=lua('Client',source)
        if '--check' in sys.argv and 'Passed feed checks' not in reply:
            raise RuntimeError(reply)
        if str(json.loads((out/'index.json').read_text())['triangles']) not in reply:
            raise RuntimeError(reply)
        print(reply)
    finally:link.kill()
if __name__=='__main__':main()
