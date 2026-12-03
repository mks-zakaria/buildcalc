"""A word is evidenced when at least one autocomplete suggestion contains it together with
another construction / calculator word (from the same country's candidate list or a calc word)."""
import json, re, unicodedata
v = json.load(open('verify.json')); jobs = json.load(open('verify_jobs.json'))
CALC = ['calc','rechner','calcul','calcol','berek','kalkul','حاسب','حساب','estimat','measure','metre','mètre','planner','pro ']
def n(s): return unicodedata.normalize('NFC', s.lower())
res = {}
for cc, ws in v.items():
    dom = [n(w) for w in jobs[cc]] + CALC
    res[cc] = {}
    for w, hs in ws.items():
        nw = n(w); good = []
        for h in hs:
            rest = n(h).replace(nw, ' ')
            if any(d in rest for d in dom if d != nw and len(d) > 2): good.append(h)
        res[cc][w] = good
json.dump(res, open('evidence.json', 'w'), ensure_ascii=False, indent=1)
for cc, ws in res.items():
    yes = {w: h for w, h in ws.items() if h}
    print(f'\n== {cc}: {len(yes)}/{len(ws)}')
    print('  YES: ' + '; '.join(f'{w} [{h[0]}]' for w, h in yes.items()))
    print('  no:  ' + ', '.join(w for w, h in ws.items() if not h))
