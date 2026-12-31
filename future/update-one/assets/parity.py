"""Read-only pre-beta vs saved ThreeMaps audit. No command to accept arbitrary differences."""
import hashlib
import json
import re
from mirror import HERE, REPO, ROOTS, digest, inspect_place, key

RULES = HERE / 'reviewed.json'
ALL_ROOTS = dict(ROOTS, trial='ReplicatedStorage/FlyFightPaper/Trial', starter='StarterPlayer/StarterPlayerScripts')
DISABLED = {'server/DirectorRelay'}  # Studio marketing is intentionally absent from the trial.


def short(path):
    for group, root in ALL_ROOTS.items():
        if path.startswith(root+'/'):
            return group + path[len(root):]
    return path


def current():
    data = {}
    for sub in ('src','tests'):
        for path in (REPO/sub).rglob('*.luau'):
            rel = path.relative_to(REPO).as_posix()
            dest = key(rel)
            if dest in data:
                raise ValueError('Duplicate pre-beta destination: '+dest)
            kind = ('Script' if rel.endswith('.server.luau') else
                    'LocalScript' if rel.endswith('.client.luau') else 'ModuleScript')
            data[dest] = kind, digest(path.read_text(encoding='utf-8-sig'))
    return data


def inputs():
    files = set((REPO/'config').rglob('*.json'))
    for file in ('default.project.json', 'serve.project.json'):
        project = REPO/file
        files.add(project)
        for rel in re.findall(r'"\$path":\s*"([^"]+)"', project.read_text(encoding='utf8')):
            if not rel.startswith('assets/'):
                continue
            path = REPO/rel
            if path.is_dir():
                files.update(f for f in path.rglob('*') if f.is_file())
            else:
                files.add(path)
    for path in sorted(files):
        with path.open('rb') as f:
            h = hashlib.sha256()
            for block in iter(lambda: f.read(1048576), b''):
                h.update(block)
        yield path.relative_to(REPO).as_posix(), h.hexdigest()


def changes(base, actual):
    results = {}
    errors = []
    equal = 0
    for path in sorted(set(base) | set(actual)):
        name = short(path)
        if path not in actual:
            errors.append('Missing: '+name)
            continue
        script = actual[path]
        if script.disabled != (name in DISABLED):
            errors.append('Unexpected enabled state: '+name)
        saved = digest(script.text)
        if path in base:
            kind, original = base[path]
            if kind != script.kind:
                errors.append('Wrong script type: '+name)
            if original == saved:
                equal += 1
                continue
        else:
            original = None
        if name.startswith('tests/'):
            errors.append('Test does not match pre-beta: '+name)
            continue
        results[name] = [original, saved, script.kind]
    return results, errors, equal


def check(rows, approved, group):
    failures = []
    for key in sorted(set(rows) | set(approved)):
        if key not in approved:
            failures.append('Unreviewed '+group+': '+key)
        elif key not in rows:
            failures.append('No longer present: '+key)
        elif rows[key] != approved[key]:
            if group == 'script':
                sides = ', '.join(n for n,x,y in zip(('pre-beta','FlightTest','type'),rows[key],approved[key]) if x!=y)
                failures.append(f'Changed {sides}: {key}')
            else:
                failures.append('Changed '+group+': '+key)
    return failures


def layout(raw):
    # A second guard for changes outside script sources, including settings, assets
    # and map geometry. A Studio re-save can change serialization and needs review.
    result = hashlib.sha256()
    cursor = 0
    for match in re.finditer(rb'<ProtectedString name="Source">.*?</ProtectedString>', raw, re.S):
        result.update(memoryview(raw)[cursor:match.start()])
        cursor = match.end()
    result.update(memoryview(raw)[cursor:])
    return result.hexdigest()


def published_sources():
    from sync_beta import archive
    from release_2520 import PIN
    result = {}
    for rel,text in archive(PIN).items():
        kind = ('Script' if rel.endswith('.server.luau') else
                'LocalScript' if rel.endswith('.client.luau') else 'ModuleScript')
        assert key(rel) not in result
        result[key(rel)] = kind, digest(text)
    return result


def published_inputs():
    import subprocess
    from release_2520 import PIN
    def git(*args):
        return subprocess.check_output(['git','-C',str(REPO),*args])
    projects = ['default.project.json','serve.project.json']
    paths = set(projects)
    for name in projects:
        paths.update(re.findall(r'"\$path":\s*"(assets/[^"]+)"', git('show',PIN+':'+name).decode()))
    files = git('ls-tree','-r','--name-only',PIN,'--','config',*sorted(paths)).decode().splitlines()
    assert all(any(f==p or f.startswith(p+'/') for f in files) for p in paths)
    for f in files:
        if f.startswith('config/') and not f.endswith('.json'):
            continue
        yield f, hashlib.sha256(git('show',PIN+':'+f)).hexdigest()


def audit(raw, report=False, *, published=False):
    rules = json.loads(RULES.read_text(encoding='utf8'))
    approved = {}
    for reason, entries in rules['groups'].items():
        if not reason.strip() or not entries or set(approved) & set(entries):
            raise ValueError('Each exception needs a single named reason')
        approved.update(entries)
    actual,_ = inspect_place(raw)
    base = published_sources() if published else current()
    rows, errors, equal = changes(base, actual)
    errors.extend(check(rows,approved,'script'))
    errors.extend(check(dict(published_inputs() if published else inputs()),rules['inputs'],'pre-beta input'))
    if layout(raw) != rules['layout']:
        errors.append('ThreeMaps structure or non-code data changed. Inspect the saved export.')
    if report:
        print('Checked',len(base),'pre-beta scripts including tests against',len(actual),'saved scripts')
        print(equal,'matching,',sum(v[0] is not None for v in rows.values()),'modified,',
              sum(v[0] is None for v in rows.values()),'added')
    if errors:
        raise ValueError('Review required:\n'+'\n'.join(errors))
    if report:
        print('All tests identical. No unreviewed differences against the recorded inputs.')


if __name__ == '__main__':
    from bind import PLACE
    import argparse
    cli=argparse.ArgumentParser()
    cli.add_argument("--published",action="store_true")
    audit(PLACE.read_bytes(),True,published=cli.parse_args().published)
