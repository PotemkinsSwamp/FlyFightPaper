"""Adversarial checks for the read-only gate. Operates on inventory copies only."""
from dataclasses import replace
import json

from bind import PLACE
from parity import RULES, changes, check, current, inspect_place, key, layout


def run():
    rules = json.loads(RULES.read_text(encoding='utf8'))
    expected = {k: row for group in rules['groups'].values() for k,row in group.items()}
    raw = PLACE.read_bytes()
    saved,_ = inspect_place(raw)
    beta = current()

    def compare(game=saved, pre=beta):
        diff, errors, _ = changes(pre,game)
        return errors + check(diff, expected, 'script')

    assert not compare()
    path = key('src/server/FlightService.luau')
    kind, before = beta[path]
    assert compare(pre={**beta, path:(kind,before+'changed')})
    assert compare({**saved,path:replace(saved[path],text=saved[path].text+'\n-- drift')})
    assert compare({k:v for k,v in saved.items() if k!=path})
    assert compare({**saved,'ServerScriptService/Surprise':saved[path]})
    for name in ('src/server/Telemetry.luau','tests/unit/Feedback.spec.luau'):
        path = key(name)
        assert compare({**saved,path:replace(saved[path],text='return {}')})
    path = key('src/server/DirectorRelay.server.luau')
    assert compare({**saved,path:replace(saved[path],disabled=False)})
    path = 'ReplicatedStorage/FlyFightPaper/Trial/FlightEconomy'
    assert compare({**saved,path:replace(saved[path],kind='Script')})
    assert check({},rules['inputs'],'missing inputs')
    assert check({'config/gameplay.json':'new'},rules['inputs'],'change')
    assert layout(raw) == rules['layout']
    assert layout(raw.replace(b'name="StreamingEnabled">true',b'name="StreamingEnabled">false',1)) != rules['layout']
    print('Parity gate rejects changed, absent, extra, disabled and retyped scripts, stale tests and changed settings.')


if __name__=='__main__':
    run()
