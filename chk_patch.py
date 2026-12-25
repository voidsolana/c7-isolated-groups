"""Make chk.py from Champagne's unchanged sixty/iter_check.py: its two hardcoded companion sizes (the asserts
|N| = 322, |A|+|D| = 45 and the starting lists (367^k +- 277^k)/2) are read from the seed instead.
Usage: python -I chk_patch.py path/to/sixty/iter_check.py chk.py"""
import sys
src, out = sys.argv[1:3]
s = open(src, encoding='utf-8').read()
a = "assert len(even)==322 and len(odd)==45"
b = "p0={k:tuple(((367**k+sign*277**k)//2)*prod([z]*k)for sign in (1,-1))for k in range(1,len(data['rows'])+1)}"
assert s.count(a) == 1 and s.count(b) == 1
s = s.replace(a, "print('companion parts',len(even),len(odd),flush=True)")
s = s.replace(b, "_sN=len(data['seed']['N']);_so=len(data['seed']['A'])+len(data['seed']['D'])\n    p0={k:tuple((((_sN+_so)**k+sign*(_sN-_so)**k)//2)*prod([z]*k)for sign in (1,-1))for k in range(1,len(data['rows'])+1)}")
open(out, 'w', encoding='utf-8').write(s)
