"""Strip the two isolated groups 700 and 11554 from Champagne's sixty-round certificate.
Usage: python -I strip.py path/to/sixty/iter.json strip2.json
Checks the input SHA-256, confirms 700 and 11554 are the only groups of the certificate's pool (seed and public
leaves, 1,017 groups) with no other pool group in their closed C7^5 neighbourhood, removes them from every seed and
public leaf, and checks the output SHA-256."""
import sys, json, hashlib
from itertools import product
src, out = sys.argv[1:3]
raw = open(src, 'rb').read()
assert hashlib.sha256(raw).hexdigest() == 'dad90ea64e743179d330dd71f912039b5b73c518c6a666e78426b9ceadfa4013', 'not the pinned iter.json'
d = json.loads(raw)
hood = lambda x: {sum(y) for y in product(*[[(x // p + e) % 7 * p for e in (-1, 0, 1)] for p in (1, 7, 49, 343, 2401)])}
pool = set().union(*map(set, d['seed'].values())) | set().union(*(set(n) for n in d['public'] if type(n[0]) == int))
iso = sorted(x for x in pool if not (hood(x) & pool) - {x})
print('pool', len(pool), 'isolated', iso)
assert iso == [700, 11554]
drop = set(iso)
for k in d['seed']: d['seed'][k] = [x for x in d['seed'][k] if x not in drop]
d['public'] = [[x for x in n if x not in drop] if type(n[0]) == int else n for n in d['public']]
assert all(len(n) > 0 for n in d['public'])
s = json.dumps(d).encode()
open(out, 'wb').write(s)
h = hashlib.sha256(s).hexdigest(); print(out, 'sha256', h)
assert h == '9346ce4d77e46a3754e61b9d6da9f73085b006498e95d663d949a0adcf0f7846'
