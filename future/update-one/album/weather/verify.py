"""Check the seven approved sources against the registered pictures in ThreeMaps."""
from pathlib import Path
import hashlib,sys
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/'assets'))
sys.path.insert(0,str(root))
import bind
from mirror import ROOTS,inspect_place
from flight_album import check_cards

def files():
    for name in ['snack','cold','storm']:
        yield 'Banner_'+name+'.png',root/'album/banners'/(name+'.png')
        yield 'Profile_'+name+'.png',root/'album/worlds'/(name+'.png')
    yield 'Weather.png',root/'album/Weather.png'


if __name__=='__main__':
    check_cards(root)
    raw=bind.PLACE.read_bytes()
    bind.checkpoint(raw)
    script=inspect_place(raw)[0][ROOTS['client']+'/PilotCard'].text
    for name,image in files():
        entry=bind.records['images']['Album'+name]
        assert hashlib.sha256(image.read_bytes()).hexdigest()==entry['sha256'],name
        assert f'["{name}"]="rbxassetid://{entry["id"]}"' in script,name
    print('All seven registered weather images match the saved album and the approved sources.')
