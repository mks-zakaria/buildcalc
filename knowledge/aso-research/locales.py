"""Autocomplete discovery for the other storefronts the app's languages cover. python3 locales.py"""
import urllib.request, urllib.parse, re, time, json, html, os
STORES = {  # storefront id, language code for X-Apple-Store-Front, seeds
 "gb": ("143444", "2", ["construction calc", "concrete calc", "timber calc", "stair calc", "roof calc", "plasterboard", "builders calc", "cut list", "tile calc", "brick calc", "decking calc", "rafter calc", "building calc", "gravel calc", "paint calc"]),
 "au": ("143460", "27", ["construction calc", "concrete calc", "timber calc", "stair calc", "roof calc", "builders calc", "cut list", "tile calc", "rafter calc"]),
 "fr": ("143442", "3", ["calcul beton", "calcul béton", "calculatrice chantier", "calculatrice batiment", "calcul escalier", "escalier", "calcul toiture", "calcul charpente", "calcul placo", "calcul carrelage", "calcul peinture", "metre batiment", "débit bois", "calepinage", "calcul gravier", "calcul materiaux", "btp"]),
 "de": ("143443", "4", ["beton rechner", "betonrechner", "bau rechner", "baurechner", "treppen", "treppenrechner", "dach rechner", "sparren", "fliesen rechner", "farbrechner", "zuschnitt", "holz rechner", "material rechner", "trockenbau", "estrich"]),
 "es": ("143454", "8", ["calculadora construccion", "calculadora de obra", "calcular hormigon", "hormigon", "calculadora escaleras", "escaleras", "calculadora tejado", "pladur", "azulejos", "calculadora pintura", "despiece", "materiales obra", "calculadora albañil"]),
 "mx": ("143468", "28", ["calculadora construccion", "calculadora de obra", "concreto", "calculadora concreto", "escaleras", "calculadora escaleras", "techo", "tablaroca", "azulejo", "calculadora pintura", "materiales construccion", "albañil"]),
 "it": ("143450", "7", ["calcolo calcestruzzo", "calcolatrice edile", "calcolo scale", "scale", "calcolo tetto", "cartongesso", "piastrelle", "calcolo pittura", "calcolo materiali", "cantiere", "edilizia"]),
 "pt": ("143453", "24", ["calculadora construção", "calculadora construcao", "calcular betão", "betão", "escadas", "calculadora escadas", "telhado", "pladur", "azulejos", "tinta", "obra"]),
 "br": ("143503", "15", ["calculadora construção", "calculadora de obra", "concreto", "escada", "calculadora escada", "telhado", "drywall", "piso", "tinta", "materiais de construção", "pedreiro"]),
 "nl": ("143452", "10", ["beton berekenen", "bouw calculator", "bouwrekenmachine", "trap berekenen", "trap", "dak berekenen", "gipsplaat", "tegels", "verf berekenen", "materiaal", "zaaglijst"]),
 "pl": ("143478", "2", ["kalkulator budowlany", "beton", "kalkulator betonu", "schody", "kalkulator schodów", "dach", "płyty g-k", "płytki", "farba", "materiały budowlane", "rozkrój"]),
 "sa": ("143479", "2", ["حاسبة بناء", "حاسبة خرسانة", "خرسانة", "حاسبة مواد", "درج", "سلالم", "حاسبة دهان", "بلاط", "مقاول", "كميات", "construction calc"]),
}
def hints(sf, lang, t):
    u = "https://search.itunes.apple.com/WebObjects/MZSearchHints.woa/wa/hints?clientApplication=Software&term=" + urllib.parse.quote(t)
    for i in range(4):
        try:
            x = urllib.request.urlopen(urllib.request.Request(u, headers={"X-Apple-Store-Front": f"{sf}-{lang},29"}), timeout=20).read().decode()
            time.sleep(1.5); return [html.unescape(h) for h in re.findall(r"<key>term</key>\s*<string>([^<]*)", x)]
        except Exception: time.sleep(8 * (i + 1))
    return []
out = json.load(open("locales.json")) if os.path.exists("locales.json") else {}
for cc, (sf, lang, seeds) in STORES.items():
    if cc in out: continue
    res = {}
    for s in seeds:
        res[s] = {}
        for k in range(3, len(s) + 1):                # shortest prefix that suggests each hint
            for i, h in enumerate(hints(sf, lang, s[:k])):
                res[s].setdefault(h, (k, i + 1))
            if k >= 6 and k < len(s) - 1: k = len(s) - 1
            if k >= 8: break
    out[cc] = res
    json.dump(out, open("locales.json", "w"), ensure_ascii=False, indent=1)
    print(cc, sum(len(v) for v in res.values()), flush=True)
