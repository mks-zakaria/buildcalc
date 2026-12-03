"""Collect every App Store autocomplete hint reachable from construction seeds (US store)."""
import urllib.request, urllib.parse, re, time, json, sys
SF=sys.argv[1] if len(sys.argv)>1 else "143441"
def hints(t):
    u="https://search.itunes.apple.com/WebObjects/MZSearchHints.woa/wa/hints?clientApplication=Software&term="+urllib.parse.quote(t)
    for i in range(4):
        try:
            x=urllib.request.urlopen(urllib.request.Request(u,headers={"X-Apple-Store-Front":SF+"-1,29"}),timeout=20).read().decode()
            time.sleep(1.6); return re.findall(r"<key>term</key>\s*<string>([^<]*)",x)
        except Exception: time.sleep(8*(i+1))
    return []
seeds=["construction calc","construction calculator","contractor calc","concrete calc","concrete calculator","drywall calc","roofing calc","framing calc","stair calc","board feet","lumber calc","feet inch","tape measure calc","carpenter","carpentry","material calc","material estimator","building calc","gravel calc","mulch calc","tile calc","paint calc","rafter calc","rebar calc","cut list","cutlist","plywood","sheet goods","deck calc","fraction calc","inch calc","construction master","handyman","builder calc","home improvement calc","estimate calc","cubic yard","square footage","sq ft","yards of"]
found={}
for s in seeds:
    for h in hints(s): found.setdefault(h,s)
    for l in " abcdefghijklmnoprstuvw":
        if s.endswith(" ") : continue
    print(s,len(found),flush=True)
# second pass: expand each seed with a space + letter for the core ones
for s in ["construction","concrete","calculator for","contractor","carpenter","stair","roof","drywall","lumber","framing"]:
    for l in "abcdefghiklmnoprstuw":
        for h in hints(s+" "+l): found.setdefault(h,s)
    print("exp",s,len(found),flush=True)
json.dump(found,open(f"hints_{SF}.json","w"),indent=1)
