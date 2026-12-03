"""Type each keyword (and candidate replacements) into that storefront's App Store autocomplete.
A word counts as searched when Apple suggests at least one query containing it. Resumable."""
import json, os, re, time, html, urllib.request, urllib.parse, unicodedata
SF = {'us':('143441','1'),'mx':('143468','28'),'gb':('143444','2'),'au':('143460','27'),'fr':('143442','3'),'de':('143443','4'),
      'es':('143454','8'),'it':('143450','7'),'pt':('143453','24'),'br':('143503','15'),'nl':('143452','10'),'pl':('143478','2'),'sa':('143479','2')}
def hints(cc, t):
    sf, lang = SF[cc]
    u = "https://search.itunes.apple.com/WebObjects/MZSearchHints.woa/wa/hints?clientApplication=Software&term=" + urllib.parse.quote(t)
    for i in range(4):
        try:
            x = urllib.request.urlopen(urllib.request.Request(u, headers={"X-Apple-Store-Front": f"{sf}-{lang},29"}), timeout=20).read().decode()
            time.sleep(1.2); return [html.unescape(h) for h in re.findall(r"<key>term</key>\s*<string>([^<]*)", x)]
        except Exception: time.sleep(6 * (i + 1))
    return None
jobs = json.load(open('verify_jobs.json'))          # {cc: [word, ...]}
out = json.load(open('verify.json')) if os.path.exists('verify.json') else {}
for cc, ws in jobs.items():
    out.setdefault(cc, {})
    for w in ws:
        if w in out[cc]: continue
        h = hints(cc, w)
        if h is None: continue
        n = unicodedata.normalize('NFC', w.lower())
        out[cc][w] = [x for x in h if n in unicodedata.normalize('NFC', x.lower())]
        json.dump(out, open('verify.json', 'w'), ensure_ascii=False, indent=1)
    print(cc, 'done', flush=True)
