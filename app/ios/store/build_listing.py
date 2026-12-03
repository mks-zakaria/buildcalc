"""Adds the non-US localizations to listing.json, from the storefront autocomplete research in
~/projects/apps/buildcalc-aso/locales.json. Drops keyword words already in that locale's name or
subtitle, and stops at 100 NFC code points (Apple's count). python3 build_listing.py"""
import json, collections, re, unicodedata as u
P = "listing.json"
L = json.load(open(P), object_pairs_hook=collections.OrderedDict)
n = lambda s: len(u.normalize("NFC", s))
def words(s): return set(re.split(r"[\s:,&·،.\-]+", s.lower())) - {""}

LOC = collections.OrderedDict()
EN_GB = dict(
  name="Truss: Construction Calculator", subtitle="Concrete, Stair, Roof, Timber",
  kw="rafter,roofing,pitch,cut,list,optimiser,plasterboard,brick,block,tile,paint,gravel,builder,carpenter,joiner,drywall",
  promo="Every calculator free, no subscription, nothing locked. Concrete, stairs, rafters, roofing, plasterboard and a cut list optimiser, with a 3D model of the job.",
  desc="""Truss is a construction calculator for the site and the weekend project. Enter your measurements in metric or feet and inches, and get what to buy, what it costs, and a 3D model of the job, drawn to scale.

Every calculator is free. No subscription, no trial, nothing locked.

• Concrete: slabs, footings, round columns and steps, in m³ and ready-mix bags
• Stairs: risers, going, stringer length, angle and the boards to buy
• Rafters: length, rise and cut angles, with overhang and ridge board
• Roofing: roof area from pitch, tiles or shingles and underlayment
• Wall framing, plasterboard, block and brick walls, rebar
• Tiles, paint, gravel, sand, topsoil and mulch
• Cut list optimiser: parts laid out on sheets or boards, with saw kerf and grain
• Timber volume and cost, plus a length, area and volume converter

A live 3D model of every calculation, cost from your own prices, saved history and a shareable picture of each result. Metric or imperial, your currency, light and dark mode. Every calculation runs on the phone, so it works with no signal.

Free, with ads. Results are estimates: check local building regulations and your supplier's figures before you order or build.""")
LOC["en-GB"] = EN_GB
LOC["en-AU"] = dict(EN_GB)
LOC["en-CA"] = dict(name=L["en-US"]["name"], subtitle=L["en-US"]["subtitle"], kw=L["en-US"]["keywords"],
                    promo=L["en-US"]["promotionalText"], desc=L["en-US"]["description"])

FR = dict(
  name="Truss : calcul béton, escalier", subtitle="Charpente, toiture, carrelage",
  kw="calculatrice,chantier,batiment,calculateur,débit,calepinage,bois,placo,peinture,limon,chevron,parpaing,gravier,menuiserie,metre,btp",
  promo="Tous les calculs gratuits, sans abonnement ni option payante. Béton, escalier, charpente, placo, toiture et débit de panneaux, avec un modèle 3D du chantier.",
  desc="""Truss est une calculatrice de chantier pour les pros comme pour les travaux du week-end. Entrez vos mesures en mètres ou en pieds et pouces : Truss donne les quantités à acheter, le coût et un modèle 3D à l'échelle.

Tout est gratuit. Pas d'abonnement, pas d'essai, rien de bloqué.

• Béton : dalle, semelle, poteau rond, marches, en m³ et en sacs de prêt-à-l'emploi
• Escalier : nombre de marches, hauteur, giron, longueur du limon, angle et planches à acheter
• Charpente : longueur des chevrons, hauteur et angles de coupe
• Toiture : surface selon la pente, tuiles ou bardeaux et écran sous-toiture
• Ossature, plaques de plâtre, murs en parpaing, armatures
• Carrelage, peinture, gravier, sable, terre et paillage
• Débit de panneaux et de planches : pièces placées à l'échelle, avec trait de scie et sens du fil
• Volume et prix du bois, et convertisseur de longueurs, surfaces et volumes

Modèle 3D en direct, coût selon vos prix, historique et image partageable de chaque résultat. Métrique ou impérial, votre devise, mode clair et sombre. Tout se calcule sur le téléphone, même sans réseau.

Gratuit, avec publicités. Les résultats sont des estimations : vérifiez les règles de construction locales et les données de votre fournisseur avant de commander.""")
LOC["fr-FR"] = FR
LOC["fr-CA"] = dict(FR)

LOC["de-DE"] = dict(
  name="Truss: Baurechner & Beton", subtitle="Treppenrechner & Zuschnitt",
  kw="betonrechner,rechner,treppe,treppen,dach,trockenbau,holzrechner,holz,sparren,dachneigung,fliesen,farbe,kies,rigips,schnittplan,platten,zimmerer",
  promo="Alle Rechner kostenlos, ohne Abo, nichts gesperrt. Beton, Treppe, Sparren, Trockenbau, Dach und Zuschnitt, mit einem 3D-Modell deines Projekts.",
  desc="""Truss ist ein Baurechner für die Baustelle und das Heimwerkerprojekt. Gib deine Maße in Metern oder in Fuß und Zoll ein: Truss zeigt, was du kaufen musst, was es kostet, und ein maßstabsgetreues 3D-Modell.

Alles ist kostenlos. Kein Abo, keine Testphase, nichts gesperrt.

• Beton: Platte, Fundament, Rundsäule, Stufen, in m³ und Fertigmörtel-Säcken
• Treppe: Steigungen, Auftritt, Wangenlänge, Winkel und benötigte Bretter
• Sparren: Länge, Höhe und Schnittwinkel, mit Dachüberstand und Firstbrett
• Dach: Dachfläche aus der Neigung, Ziegel oder Schindeln und Unterspannbahn
• Ständerwerk, Trockenbauplatten, Mauersteine, Bewehrung
• Fliesen, Farbe, Kies, Sand, Mutterboden und Mulch
• Zuschnitt-Optimierer: Teile maßstabsgetreu auf Platten oder Bretter verteilt, mit Schnittfuge und Faserrichtung
• Holzvolumen und Preis, dazu ein Umrechner für Länge, Fläche und Volumen

Live-3D-Modell, Kosten nach deinen Preisen, Verlauf und ein teilbares Bild jedes Ergebnisses. Metrisch oder imperial, deine Währung, heller und dunkler Modus. Alles wird auf dem Telefon berechnet, auch ohne Netz.

Kostenlos, mit Werbung. Die Ergebnisse sind Schätzungen: Prüfe die örtlichen Bauvorschriften und die Angaben deines Händlers vor dem Bestellen.""")

LOC["es-ES"] = dict(
  name="Truss: Calculadora de Obra", subtitle="Hormigón, escaleras y tejados",
  kw="construccion,construcción,despiece,azulejos,pladur,madera,carpintería,pintura,materiales,albañil,m3,grava,cubierta,ladrillo,cortes,vigas",
  promo="Todas las calculadoras gratis, sin suscripción ni funciones bloqueadas. Hormigón, escaleras, tejado, pladur y despiece de tableros, con un modelo 3D de la obra.",
  desc="""Truss es una calculadora de construcción para la obra y los proyectos de casa. Introduce tus medidas en metros o en pies y pulgadas y Truss te dice qué comprar, cuánto cuesta y te muestra un modelo 3D a escala.

Todo es gratis. Sin suscripción, sin prueba, nada bloqueado.

• Hormigón: losas, zapatas, pilares redondos y escalones, en m³ y en sacos
• Escaleras: número de peldaños, tabica, huella, longitud de la zanca, ángulo y tablas a comprar
• Cabios: longitud, altura y ángulos de corte, con alero y cumbrera
• Tejado: superficie según la pendiente, tejas y lámina
• Entramado, placas de yeso, muros de bloque, armadura
• Azulejos, pintura, grava, arena, tierra y mantillo
• Despiece: piezas colocadas a escala sobre tableros o tablas, con grosor de corte y veta
• Volumen y precio de la madera, y conversor de longitud, superficie y volumen

Modelo 3D en vivo, coste según tus precios, historial e imagen para compartir cada resultado. Métrico o imperial, tu moneda, modo claro y oscuro. Todo se calcula en el teléfono, incluso sin cobertura.

Gratis, con anuncios. Los resultados son estimaciones: consulta la normativa local y los datos de tu proveedor antes de comprar.""")

LOC["it"] = dict(
  name="Truss: Calcolatrice Edilizia", subtitle="Calcestruzzo, scale e tetto",
  kw="calcolo,edile,edilizia,cantiere,piastrelle,cartongesso,legno,travi,pittura,ghiaia,mattoni,muratura,preventivi,taglio,pannelli,falegname",
  promo="Tutti i calcoli gratis, senza abbonamento e senza funzioni bloccate. Calcestruzzo, scale, travi, cartongesso, tetto e taglio pannelli, con un modello 3D del lavoro.",
  desc="""Truss è una calcolatrice per l'edilizia, per il cantiere e per i lavori di casa. Inserisci le misure in metri o in piedi e pollici: Truss ti dice cosa comprare, quanto costa e mostra un modello 3D in scala.

Tutto è gratis. Nessun abbonamento, nessuna prova, niente di bloccato.

• Calcestruzzo: platee, plinti, pilastri tondi e gradini, in m³ e in sacchi
• Scale: numero di alzate, pedata, lunghezza del cosciale, angolo e tavole da comprare
• Travi del tetto: lunghezza, altezza e angoli di taglio, con sporto e colmo
• Tetto: superficie dalla pendenza, tegole e guaina
• Struttura in legno, lastre di cartongesso, murature in blocchi, armatura
• Piastrelle, pittura, ghiaia, sabbia, terriccio e pacciame
• Ottimizzatore di taglio: pezzi disposti in scala su pannelli o tavole, con spessore lama e venatura
• Volume e prezzo del legname, e convertitore di lunghezza, area e volume

Modello 3D dal vivo, costo secondo i tuoi prezzi, cronologia e immagine da condividere per ogni risultato. Metrico o imperiale, la tua valuta, tema chiaro e scuro. Tutto si calcola sul telefono, anche senza rete.

Gratis, con pubblicità. I risultati sono stime: verifica le norme locali e i dati del fornitore prima di ordinare.""")

PT = dict(
  name="Truss: Calculadora de Obra", subtitle="Betão, escadas e telhados",
  kw="calculadora,construção,construcao,obras,cimento,azulejos,tinta,pladur,madeira,telhas,tijolos,inclinação,carpintaria,orçamento,corte,vigas",
  promo="Todas as calculadoras grátis, sem subscrição nem funções bloqueadas. Betão, escadas, telhado, pladur e plano de corte, com um modelo 3D da obra.",
  desc="""O Truss é uma calculadora de construção para a obra e para os projetos em casa. Introduza as medidas em metros ou em pés e polegadas e o Truss diz o que comprar, quanto custa e mostra um modelo 3D à escala.

Tudo é grátis. Sem subscrição, sem período de teste, nada bloqueado.

• Betão: lajes, sapatas, pilares redondos e degraus, em m³ e em sacos
• Escadas: número de degraus, espelho, cobertor, comprimento da pernas, ângulo e tábuas a comprar
• Varas do telhado: comprimento, altura e ângulos de corte, com beiral e cumeeira
• Telhado: área a partir da inclinação, telhas e subtelha
• Estrutura em madeira, placas de gesso, paredes de bloco, armadura
• Azulejos, tinta, gravilha, areia, terra e casca
• Plano de corte: peças dispostas à escala em painéis ou tábuas, com espessura de corte e veio
• Volume e preço da madeira, e conversor de comprimento, área e volume

Modelo 3D ao vivo, custo pelos seus preços, histórico e imagem partilhável de cada resultado. Métrico ou imperial, a sua moeda, modo claro e escuro. Tudo é calculado no telefone, mesmo sem rede.

Grátis, com anúncios. Os resultados são estimativas: confirme as regras locais de construção e os dados do fornecedor antes de encomendar.""")
LOC["pt-PT"] = PT
LOC["pt-BR"] = dict(PT, subtitle="Concreto, escada e telhado",
  kw="calculadora,construção,construcao,drywall,piso,azulejo,tinta,material,laje,madeira,tijolo,pedreiro,obra,telha,corte,viga,cimento",
  promo="Todas as calculadoras grátis, sem assinatura nem recursos bloqueados. Concreto, escada, telhado, drywall e plano de corte, com um modelo 3D da obra.",
  desc=PT["desc"].replace("Betão", "Concreto").replace("betão", "concreto").replace("subscrição", "assinatura")
        .replace("Introduza", "Digite").replace("diz o que comprar", "mostra o que comprar").replace("e mostra um modelo", "e um modelo")
        .replace("placas de gesso", "drywall").replace("partilhável", "para compartilhar").replace("pelos seus preços", "com os seus preços")
        .replace("da pernas", "da longarina").replace("encomendar", "comprar"))

LOC["nl-NL"] = dict(
  name="Truss: Bouwrekenmachine", subtitle="Beton, trap, dak en zaagplan",
  kw="bouwrekenaar,betoncalculator,berekenen,gipsplaat,tegels,verf,zaaglijst,hout,dakhelling,spanten,fundering,klus,timmerman,bouw,calculator",
  promo="Alle calculators gratis, zonder abonnement en zonder geblokkeerde functies. Beton, trap, spanten, gipsplaat, dak en zaagplan, met een 3D-model van de klus.",
  desc="""Truss is een bouwrekenmachine voor de bouwplaats en de klus thuis. Voer je maten in meters of in voet en inch in: Truss vertelt wat je moet kopen, wat het kost en toont een 3D-model op schaal.

Alles is gratis. Geen abonnement, geen proefperiode, niets geblokkeerd.

• Beton: vloeren, funderingen, ronde kolommen en treden, in m³ en zakken
• Trap: aantal optreden, aantrede, lengte van de trapboom, hoek en planken om te kopen
• Spanten: lengte, hoogte en zaaghoeken, met overstek en nokbalk
• Dak: dakoppervlak uit de helling, pannen en folie
• Houtskeletbouw, gipsplaten, blokmuren, wapening
• Tegels, verf, grind, zand, teelaarde en mulch
• Zaagplan: onderdelen op schaal op platen of planken, met zaagsnede en draadrichting
• Houtvolume en prijs, plus een omrekenaar voor lengte, oppervlakte en volume

Live 3D-model, kosten volgens jouw prijzen, geschiedenis en een deelbare afbeelding van elk resultaat. Metrisch of imperiaal, jouw valuta, licht en donker. Alles wordt op de telefoon berekend, ook zonder bereik.

Gratis, met advertenties. De uitkomsten zijn schattingen: controleer de lokale bouwregels en de gegevens van je leverancier voor je bestelt.""")

LOC["pl"] = dict(
  name="Truss: Kalkulator Budowlany", subtitle="Beton, schody, dach, rozkrój",
  kw="kalkulator,betonu,płytki,farba,płyty,karton,gips,drewno,więźba,krokwie,materiały,budowa,stolarz,ciesielski,remont,pustaki,zbrojenie",
  promo="Wszystkie kalkulatory za darmo, bez abonamentu i blokad. Beton, schody, krokwie, płyty g-k, dach i rozkrój płyt, z modelem 3D tego, co budujesz.",
  desc="""Truss to kalkulator budowlany na budowę i do domowych remontów. Wpisz wymiary w metrach albo w stopach i calach, a Truss pokaże, co kupić, ile to kosztuje, oraz model 3D w skali.

Wszystko za darmo. Bez abonamentu, bez okresu próbnego, nic nie jest zablokowane.

• Beton: płyty, ławy, słupy okrągłe i stopnie, w m³ i w workach
• Schody: liczba stopni, wysokość, głębokość, długość policzka, kąt i deski do kupienia
• Krokwie: długość, wysokość i kąty cięcia, z okapem i kalenicą
• Dach: powierzchnia z kąta nachylenia, pokrycie i membrana
• Szkielet ścian, płyty g-k, ściany z pustaków, zbrojenie
• Płytki, farba, żwir, piasek, ziemia i kora
• Rozkrój: elementy rozmieszczone w skali na płytach lub deskach, z rzazem piły i kierunkiem włókien
• Objętość i cena drewna oraz przelicznik długości, powierzchni i objętości

Model 3D na żywo, koszt według Twoich cen, historia i obraz każdego wyniku do udostępnienia. Jednostki metryczne lub imperialne, Twoja waluta, jasny i ciemny motyw. Wszystko liczy się w telefonie, także bez zasięgu.

Za darmo, z reklamami. Wyniki są szacunkowe: sprawdź lokalne przepisy budowlane i dane dostawcy przed zamówieniem.""")

LOC["ar-SA"] = dict(
  name="Truss: حاسبة البناء والكميات", subtitle="خرسانة، سلالم، أسقف، بلاط",
  kw="مقاول,مقاولات,حاسبة,حاسبه,خرسانه,درج,دهان,حديد,تسليح,بلوك,طوب,جبس,بورد,نجارة,اخشاب,مواد,بناء,construction",
  promo="كل الحاسبات مجانية، بلا اشتراك ولا ميزات مقفلة. خرسانة، سلالم، أسقف، جبس بورد وتقطيع الألواح، مع نموذج ثلاثي الأبعاد لما تبنيه.",
  desc="""Truss حاسبة بناء للموقع ولمشاريع البيت. أدخل القياسات بالمتر أو بالقدم والبوصة، فيعطيك Truss الكميات التي تشتريها وتكلفتها ونموذجًا ثلاثي الأبعاد بمقياس حقيقي.

كل شيء مجاني. بلا اشتراك ولا فترة تجربة ولا شيء مقفل.

• الخرسانة: البلاطات والقواعد والأعمدة الدائرية والدرجات، بالمتر المكعب وبالأكياس
• السلالم: عدد القوائم وارتفاعها وعمق النائمة وطول الحامل والزاوية والألواح المطلوبة
• الروافد: الطول والارتفاع وزوايا القص، مع البروز وخشبة القمة
• الأسقف: المساحة حسب الميل، والقرميد أو الألواح، والعازل
• الهيكل الخشبي، ألواح الجبس، جدران البلوك، حديد التسليح
• البلاط، الدهان، الحصى والرمل والتربة
• تقطيع الألواح: القطع مرسومة بالمقياس على الألواح أو الأخشاب، مع سماكة المنشار واتجاه الألياف
• حجم الخشب وسعره، ومحوّل للطول والمساحة والحجم

نموذج ثلاثي الأبعاد مباشر، والتكلفة حسب أسعارك، وسجل محفوظ، وصورة لكل نتيجة تشاركها. وحدات مترية أو إمبراطورية، عملتك، ووضع فاتح وداكن. كل الحسابات تتم على الهاتف، حتى بلا تغطية.

مجاني مع إعلانات. النتائج تقديرية: راجع اشتراطات البناء المحلية وبيانات المورّد قبل الشراء.""")

for loc, d in LOC.items():
    taken = words(d["name"] + " " + d["subtitle"])
    kws, total = [], 0
    for k in dict.fromkeys(d["kw"].split(",")):
        if k.lower() in taken: continue
        add = n(k) + (1 if kws else 0)
        if total + add > 100: continue
        kws.append(k); total += add
    assert n(d["name"]) <= 30 and n(d["subtitle"]) <= 30, (loc, n(d["name"]), n(d["subtitle"]))
    assert n(d["promo"]) <= 170, (loc, n(d["promo"]))
    L[loc] = collections.OrderedDict(name=d["name"], subtitle=d["subtitle"], keywords=",".join(kws),
                                     promotionalText=d["promo"], description=d["desc"], whatsNew=None)
    dropped = [k for k in d["kw"].split(",") if k not in kws]
    print(f"{loc:6} name {n(d['name'])} sub {n(d['subtitle'])} kw {total} promo {n(d['promo'])} desc {n(d['desc'])} dropped {dropped}")
# Keywords come only from keywords_evidenced.json: words Apple's autocomplete actually suggests in
# that storefront (one proof suggestion stored per word). The kw= drafts above are not used.
EV = json.load(open("keywords_evidenced.json"))
for loc, v in L.items():
    if loc.startswith("_"): continue
    taken = words(v["name"] + " " + v["subtitle"])
    kws, total = [], 0
    for k in dict.fromkeys(EV[loc]["keywords"].split(",")):
        if k.lower() in taken: continue
        add = n(k) + (1 if kws else 0)
        if total + add > 100: print(f"{loc:6} no room for {k}"); continue
        kws.append(k); total += add
    v["keywords"] = ",".join(kws)
    print(f"{loc:6} evidenced keywords {len(kws)} ({total}/100)")
json.dump(L, open(P, "w"), ensure_ascii=False, indent=1)
