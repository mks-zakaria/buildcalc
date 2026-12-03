import urllib.request, urllib.parse, json, time, re, statistics, sys, os, html
from terms import TERMS
CC,SF=sys.argv[1],sys.argv[2]
OUT=f"score_{CC}.json"
out=json.load(open(OUT)) if os.path.exists(OUT) else {}
def hints(t):
    u="https://search.itunes.apple.com/WebObjects/MZSearchHints.woa/wa/hints?clientApplication=Software&term="+urllib.parse.quote(t)
    for i in range(4):
        try:
            x=urllib.request.urlopen(urllib.request.Request(u,headers={"X-Apple-Store-Front":SF+"-1,29"}),timeout=20).read().decode()
            time.sleep(1.5); return [html.unescape(h).lower() for h in re.findall(r"<key>term</key>\s*<string>([^<]*)",x)]
        except Exception: time.sleep(8*(i+1))
    return []
def search(t):
    u="https://itunes.apple.com/search?"+urllib.parse.urlencode({"entity":"software","country":CC,"term":t,"limit":25})
    for i in range(5):
        try: r=json.load(urllib.request.urlopen(u,timeout=30))["results"]; time.sleep(3); return r
        except Exception: time.sleep(15*(i+1))
    return None
for t in TERMS:
    if t in out: continue
    depth=pos=None
    # depth: shortest prefix (at word granularity first, then chars) where term is suggested
    for k in range(2,len(t)+1):
        h=hints(t[:k])
        if t in h: depth=k; pos=h.index(t)+1; break
        if k>14 and k<len(t)-1 and not any(x.startswith(t[:k]) for x in h): pass
    r=search(t)
    if r is None: print("FAIL",t); continue
    top=[{"id":x["trackId"],"name":x["trackName"],"ratings":x.get("userRatingCount",0),"rating":x.get("averageUserRating"),
          "released":x.get("releaseDate","")[:10],"updated":x.get("currentVersionReleaseDate","")[:10],"price":x.get("price"),"seller":x.get("sellerName")} for x in r[:10]]
    out[t]={"len":len(t),"depth":depth,"pos":pos,"top":top}
    print(t,depth,pos,[x["ratings"] for x in top[:3]],flush=True)
    json.dump(out,open(OUT,"w"),indent=1)
