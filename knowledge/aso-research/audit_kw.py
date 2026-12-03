"""Which listing keywords are words that real App Store autocomplete hints contain?"""
import json, re, unicodedata, collections
L = json.load(open('/Users/mks/projects/apps/repos/buildcalc/app/ios/store/listing.json'))
loc = json.load(open('locales.json'))
us = json.load(open('hints_143441.json'))
SF = {'en-US':'us','en-CA':'us','es-MX':'mx','en-GB':'gb','en-AU':'au','fr-FR':'fr','fr-CA':'fr','de-DE':'de','es-ES':'es',
      'it':'it','pt-PT':'pt','pt-BR':'br','nl-NL':'nl','pl':'pl','ar-SA':'sa'}
def norm(s): return unicodedata.normalize('NFC', s.lower())
def words(s): return [w for w in re.split(r"[\s,:&/\-–!.()'’]+", norm(s)) if w]
def relevant(cc):
    out = []
    if cc == 'us':
        for h, seed in us.items():
            stem = max(words(seed), key=len)[:5]
            if stem in norm(h): out.append(h)
        return out
    for seed, hs in loc[cc].items():
        stem = max(words(seed), key=len)[:5]
        out += [h for h in hs if stem in norm(h)]
    return out
for l, v in L.items():
    if l.startswith('_'): continue
    cc = SF[l]; hints = relevant(cc)
    cnt = collections.Counter(w for h in hints for w in set(words(h)))
    used = words(v['name']) + words(v['subtitle']) + words(v['keywords'])
    kw = words(v['keywords'])
    miss = [w for w in kw if cnt[w] == 0]
    top = [w for w, n in cnt.most_common(60) if w not in used and len(w) > 2][:20]
    print(f"\n{l} ({cc}, {len(hints)} relevant hints)  keywords with ZERO hint support: {len(miss)}/{len(kw)}")
    print("   unsupported:", ', '.join(miss))
    print("   searched but unused:", ', '.join(f'{w}({cnt[w]})' for w in top))
