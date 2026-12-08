# Come è costruito Nitro Underground

Questo documento spiega **come funziona il gioco dentro**: le scelte tecniche, perché sono state
fatte e come sono state verificate. È pensato per chi valuta il progetto (recruiter, sviluppatori,
game designer) e vuole capire cosa c'è dietro gli screenshot.

> Contesto: il gioco è stato ideato e diretto da Stefano Paglierani, che ha preso ogni decisione di
> prodotto e ha provato ogni build su telefono e PC. Il codice è stato scritto da Claude
> (assistente AI di Anthropic) sulle sue indicazioni. Vedi la [storia dello sviluppo](STORIA.md).

## Indice

1. [Numeri del progetto](#1-numeri-del-progetto)
2. [Architettura](#2-architettura)
3. [Fisica dell'auto](#3-fisica-dellauto)
4. [Avversari, traffico e polizia](#4-avversari-traffico-e-polizia)
5. [Circuiti scritti come mappe di testo](#5-circuiti-scritti-come-mappe-di-testo)
6. [Grafica: lo stile a fumetto 2.5D (spento dalla v0.13)](#6-grafica-lo-stile-a-fumetto-25d-spento-dalla-v013)
7. [Audio](#7-audio)
8. [Asset: fonti, licenze e ottimizzazione](#8-asset-fonti-licenze-e-ottimizzazione)
9. [Prestazioni su telefono](#9-prestazioni-su-telefono)
10. [Prove automatiche e strumenti](#10-prove-automatiche-e-strumenti)
11. [Build e distribuzione delle versioni di prova](#11-build-e-distribuzione-delle-versioni-di-prova)

---

## 1. Numeri del progetto

| | |
|---|---|
| Durata | 27 giorni, dal 27 ottobre al 22 novembre 2026 (concept → v0.31) |
| Versioni provate su telefono o PC | 38 (v0.1 → v0.31), più varianti di prova |
| Codice | ~11.900 righe di GDScript nel gioco, ~500 di shader, ~1.400 di strumenti e test |
| Circuiti | 8 in campagna (dalla v0.30): Isola tropicale (6,5 km), Isola X5, Costa, Città di notte, Deserto, Montagna, Costa X5, Isola piccola |
| Auto | 51 al dealer dalla v0.28 (le 14 del garage, 20 nuove, 13 del traffico e 4 della polizia, per la cernita di Stefano), 3 da scegliere nel garage iniziale; 4 volanti e 13 mezzi nel traffico |
| Asset di terze parti | oltre 120 voci nel registro licenze (modelli, texture, suoni), CC0 e CC BY più le eccezioni dichiarate |
| Budget | 0 €: solo strumenti e asset gratuiti |

## 2. Architettura

Il gioco è fatto con **Godot 4.7** in **GDScript**, renderer **Mobile (Vulkan)** sul PC (fino al 22/11/2026 anche **Compatibility (OpenGL)** sul telefono, tolto con la versione Android), fisica **Jolt**.
Una scelta presa al primo giorno: quasi tutto viene **costruito dal codice**. Le scene `.tscn`
sono tre file quasi vuoti (pagina START, garage e gara); strade, terreno, guardrail, alberi, auto, interfaccia e
materiali nascono dagli script. Così ogni cosa è testo leggibile, versionabile e modificabile senza
aprire l'editor, che era fondamentale per un progetto sviluppato in sessioni remote.

```mermaid
flowchart LR
    Title["title.gd<br/>pagina d'attesa: START"] --> Menu["menu.gd<br/>garage: auto, denaro,<br/>reputazione → GARA"]
    Menu <--> Dealer["dealer.gd + Tuning<br/>compra, vendi, colore,<br/>6 elaborazioni"]
    Save["SaveGame<br/>user://partita.cfg"] -.-> Menu
    Menu --> Main["main.gd<br/>regole di gara, checkpoint,<br/>tempo, polizia, telecamera"]
    Main --> Track["Track (track.gd)<br/>interfaccia comune dei circuiti"]
    Track --> Mountain["Mountain<br/>strada, terreno, guardrail,<br/>traiettoria ideale"]
    Mountain --> Coast & Night["NightCity"] & Desert
    Layout["TrackLayout<br/>tracks/*.txt"] --> Mountain
    Scenery["Scenery<br/>modelli realistici a bordo strada"] --> Mountain
    Main --> Car["Car (RigidBody3D)<br/>giocatore, avversari, polizia"]
    Car --> CarAudio["CarAudio"]
    Car --> CarModel["CarModel / CarCatalog"]
    Main --> Traffic["TrafficCar<br/>traffico urtabile"]
    Main --> Hud["Hud + Dashboard + Minimap<br/>cruscotto, minimappa,<br/>caricamento"]
    Main -.-> Save
    Comic["ComicStyle<br/>materiali toon + passata a schermo"] -.-> Main
```

- **`Track`** è l'interfaccia che il resto del gioco conosce: punti della strada, punto più
  vicino, corsie del traffico, velocità consigliata in curva, altezza del terreno. `Mountain`
  la implementa, e `Coast`, `NightCity` e `Desert` estendono `Mountain` ridefinendo solo dei
  "ganci" (terreno, materiali, dove crescono gli alberi, cosa c'è a bordo strada). Aggiungere
  un circuito vuol dire scrivere una mappa e, se serve, una sottoclasse di poche centinaia di righe.
- **`Car`** è la stessa classe per giocatore, avversari e polizia: un controllore riempie gli
  ingressi (`in_throttle`, `in_steer`...) e la fisica fa il resto. Le auto del computer guidano
  quindi con le stesse regole del giocatore, senza scorciatoie.
- **`CarCatalog`** descrive ogni auto (modello, velocità massima, trazione, nome) e il garage.

### Dalla pagina START alla gara, e i progressi (v0.17-v0.22)

- **Pagina d'attesa** (`scenes/title.tscn`, `scripts/title.gd`): è la prima scena del gioco,
  con l'immagine scelta da Stefano e un solo pulsante START, in basso al centro, che apre il garage.
- **Garage iniziale** (`scripts/menu.gd`): l'auto in 3D al centro, frecce per sfogliare tre auto
  di partenza (provvisorie, scelte da Stefano fra quelle del catalogo), SELEZIONA con conferma in
  due tocchi perché **la scelta è definitiva**, pannelli di denaro e reputazione, DEALER in basso a
  sinistra e INIZIO GARA in basso a destra, che apre la prossima gara della campagna. Si leggono dal disco solo le auto in offerta.
- **Salvataggio** (`scripts/save_game.gd`): auto possedute e quella guidata, colore ed
  elaborazioni di ognuna, denaro, reputazione e prossima gara della campagna stanno in un file
  `ConfigFile` (`user://partita.cfg`) sul telefono; il file ha un numero di versione, e un
  salvataggio della v0.17 (che partiva da 0) viene portato ai 2.000 di partenza della v0.18.
- **Economia** (`scripts/main.gd`, regole decise da Stefano): 2.000 di denaro all'inizio,
  5.000 per ogni gara portata al traguardo (non a tempo scaduto né con l'arresto); reputazione
  +1.000 per la vittoria, +100 per ogni inseguimento della polizia seminato, +20 per una derapata
  di almeno mezzo secondo, che raddoppia se la successiva comincia entro 3 secondi (fino a 16 volte,
  320). Il denaro va solo a chi arriva al traguardo; la reputazione guadagnata resta anche se si
  ricomincia la gara o si torna al garage prima della fine.
- **Campagna** (v0.19, `Main.CAMPAIGN`): le gare si susseguono in un ordine deciso da Stefano,
  Costa, Città, Deserto, Montagna; finita l'ultima si ricomincia.
- **Dealer** (v0.19, rifatto nella v0.20, `scripts/dealer.gd`): l'auto gira sul piatto della foto
  dello showroom, sempre centrata qualunque sia la forma dello schermo. Tre sezioni: LE MIE AUTO
  (guidare, verniciare, vendere se non è l'ultima), IN VENDITA (14 auto; le tre di partenza
  valgono 9.000, le altre hanno un prezzo provvisorio legato alla velocità massima) e TUNING.
- **Tuning** (`scripts/tuning.gd`): sei pezzi (motore, centralina, scarico, nitro, freni,
  sospensioni) a cinque livelli; portarli tutti al massimo costa circa due volte l'auto, e ogni
  livello costa più del precedente. Gli effetti si applicano all'auto del giocatore quando parte
  la gara: per esempio ogni livello di motore dà +12% di forza, ogni livello di freni +18% di
  frenata, ogni livello di sospensioni +7,5% di aderenza. Un'auto venduta rende circa metà del prezzo.
- **Pulsanti e icone** (`scripts/ui_kit.gd`, `scripts/neon.gd`): pezzi comuni a garage e
  dealer; dalla v0.22.2 le icone sono ritagliate da un foglio di icone fornito da Stefano.
- **Minimappa** (`scripts/minimap.gd`): il percorso visto dall'alto, nord in alto, freccia nera
  per il giocatore e rosse per i rivali. La pista si disegna una volta sola; ogni fotogramma si
  ridisegnano solo le frecce, quindi sul telefono non costa quasi nulla.
- **Caricamento con la serranda** (`scripts/hud.gd`): sopra l'immagine del garage vista dal cofano
  la serranda sale con la percentuale. Il caricamento aspetta al massimo 0,12 s per passo che la
  serranda arrivi (`Main.DOOR_WAIT`), quindi l'animazione aggiunge al più un paio di secondi.

## 3. Fisica dell'auto

`scripts/car.gd` · banco prova `tests/physics_bench.gd`

L'auto è un **`RigidBody3D`** portato da quattro ruote simulate a mano, non un `VehicleBody3D`
già pronto, per avere il controllo completo del comportamento:

- **Ruote come cilindri proiettati verso il basso** (shape cast), non semplici raggi: una ruota
  che incontra un cordolo ci sale sopra invece di sbatterci contro.
- **Sospensioni molla-smorzatore** per ruota, con estensione smorzata 1,8 volte più della
  compressione (come un ammortizzatore vero), così un atterraggio pesante non rilancia l'auto in aria.
- **Gomme con aderenza limitata dal carico** su quella ruota, spinta lungo e di traverso alla strada:
  in frenata il peso va avanti e il retro si alleggerisce, come nella realtà.
- **Trazione dalle ruote motrici**: anteriore, posteriore o integrale a seconda dell'auto
  (`front_drive` da 0 a 1). Le ruote anteriori sterzano davvero e l'auto va dove puntano.
- **Cambio automatico a 6 marce** con rapporti lunghi e forza che cala con la marcia
  (`forza ~ rapporto^0,55`), giri motore da 900 a 7.800 per cruscotto e audio.
- **Sterzo che si stringe con la velocità** (da 38° a passo d'uomo a 9° oltre 160 km/h), e il
  giocatore sterza il 30% più dolcemente degli avversari (richiesta di Stefano dopo le prove).
- **Freno a mano** che toglie parte dell'aderenza al posteriore (dal 100% al 65%) per la
  derapata, e un aiuto d'imbardata che resta attivo all'80% anche in derapata: l'auto scivola di
  traverso ma non va in testacoda (v0.22).
- **Freno con aiuto arcade** (v0.22): oltre ai freni sulle gomme, una decelerazione di 9 m/s²
  a pedale pieno che non dipende dall'aderenza. Le gomme dividono la loro presa tra frenare e
  girare, quindi in curva il solo pedale non frenava quasi niente.
- **Nitro** (v0.22): velocità massima +30%, motore 2,6 volte più forte e una spinta di 5,5 m/s²
  che non dipende dalla marcia.
- **Peso** (v0.22): le auto pesano 1.800 kg (1,5 volte prima). Motore, freni, molle,
  ammortizzatori, resistenza dell'aria e deportanza sono cresciuti dello stesso fattore, quindi la
  guida è la stessa, ma negli scontri l'auto viene spostata molto meno. Negli urti tra auto la
  spinta verso l'alto è limitata a 1 m/s e il rollio a 1,5 rad/s, e mentre l'auto sale in aria
  c'è 0,8 g di gravità in più: niente più voli di diversi metri.
- **Salti**: in aria lo sterzo non fa nulla (un'auto non ha contro cosa girare); l'auto si
  raddrizza da sola. Vengono contati decollo, rotazioni e qualità dell'atterraggio.
- **ABS e TCS** (v0.28, tasti R e T, accesi in una partita nuova; `scripts/car.gd`). Spenti,
  l'auto guida esattamente come prima. Il problema misurato: con la tastiera lo sterzo è tutto o
  niente, e l'aiuto alla rotazione chiedeva all'auto di girare fino a cinque volte più in fretta
  di quanto le gomme permettono a 180 km/h, quindi il retrotreno partiva (20-26° di scivolamento).
  - **TCS** (trazione e stabilità): la rotazione chiesta dallo sterzo è limitata a quella che
    l'aderenza può dare a quella velocità (aderenza laterale più deportanza, diviso la velocità);
    se l'auto scivola di oltre 4° il gas viene tolto e il muso riportato verso la direzione di
    marcia; una gomma motrice che non ha più presa non riceve più spinta di quella che resta dopo
    la curva. Il freno a mano spegne la parte di stabilità per 0,6 s, così la derapata voluta resta.
  - **ABS**: in frenata la gomma serve prima la curva e il freno prende il resto (mai meno della
    metà di quanto avrebbe avuto), e la stessa stabilità del TCS tiene l'auto in linea.
  - Ogni aiuto dice quanto sta lavorando (0-1): l'HUD (`scripts/aid_panel.gd`) fa lampeggiare il
    tasto, riempie la barra sotto, conta gli interventi e accende la scritta ambra accanto al cruscotto.

  Banco prova, nuove manovre (`--handling`), 5 auto, 60 tick, aiuti spenti → accesi:

  | Manovra a 180 km/h | Scivolamento massimo | Velocità |
  |---|---|---|
  | Slalom a sterzo pieno (0,8 s per lato) | 19-24° → 0,2-0,3° | 165-174 → 199-216 km/h dopo 5 s |
  | Curva lunga a sterzo pieno per 2 s | 24-26° → 0,2-0,3° | 141-145 → 179-184 km/h |
  | Frenata a fondo con sterzo pieno da 162 km/h | ~14° (sotto i 40 km/h) in entrambi i casi | arresto 61,6 → 55,8 m |

  Le altre prove (accelerazione, frenata dritta, salti, cordoli, cadute) danno gli stessi numeri con
  gli aiuti accesi o spenti. A 30 e 120 tick i risultati sono gli stessi (scivolamento 0,4° con gli
  aiuti). Effetto da sapere: a sterzo pieno sopra i 130 km/h l'auto gira meno stretta (raggio
  79 m invece di 40 m a 137 km/h), perché prima la curva più stretta era fatta scivolando.

**Verifica con numeri, non a sensazione.** Il banco prova guida un'auto di riferimento su un
terreno di test, misura e stampa tutto in JSON. Va lanciato a 30, 60 e 120 tick al secondo per
controllare che la fisica non cambi col frame rate. Risultati a 60 tick (v0.22):

| Prova | Risultato |
|---|---|
| 0-100 km/h | 3,55 s |
| Frenata da 144 km/h | 33,4 m in 1,7 s (v0.21: 62,9 m in 3,2 s) |
| Velocità massima (auto di riferimento) | 212,6 km/h |
| Nitro: velocità dopo 3 s da fermo | 146 km/h (v0.21: 91 km/h) |
| Derapata col freno a mano | angolo massimo 38°, esce a 95 km/h (v0.21: 84°, 38 km/h) |
| Curva stretta a 59 km/h / curva veloce a 101 km/h | 1,85 g / 2,09 g laterali |
| Salto da rampa a 15° a 90 km/h | 15,3 m (v0.21: 19,7 m; più corto apposta, gravità in salita) |
| Salto da rampa a 25° a 107 km/h | 33,5 m (v0.21: 45,1 m) |
| Inclinazione all'atterraggio | 1,1-3,0° (atterraggio pulito, auto dritta dopo 4 s) |
| Cordolo da 15 cm a 40 e 90 km/h | superato in entrambi i casi |
| Caduta da 8 m | rimbalzo 0,1 m, ferma in 0,2 s, resta dritta |
| Urto frontale contro un muro a 156 km/h | ferma in mezzo secondo |

La stessa prova a frame rate diversi dà risultati quasi identici, quindi la guida non cambia tra
un telefono lento e uno veloce:

| Tick al secondo | 0-100 km/h | Frenata da 144 km/h | Velocità massima | Salto a 25° |
|---|---|---|---|---|
| 30 | 3,60 s | 33,4 m | 212,7 km/h | 33,9 m |
| 60 | 3,55 s | 33,4 m | 212,6 km/h | 33,5 m |
| 120 | 3,52 s | 33,3 m | 212,8 km/h | 33,8 m |

## 4. Avversari, traffico e polizia

- **Avversari** (`car.gd`, `mountain.gd`): seguono la **traiettoria ideale** del circuito e
  frenano prima delle curve leggendo la velocità consigliata. Quando c'è traffico davanti
  calcolano uno spostamento laterale per sorpassarlo dal lato libero, poi tornano sulla linea.
  Dopo un urto perdono aderenza per un attimo (`_knocked`), così uno scontro li scompone davvero.
  Prendono le curve al 92% della velocità consigliata e, se non raggiungono il punto successivo
  del percorso per 8 secondi, vengono rimessi su quel punto.
  Dalla v0.29: per 6 s dopo il via restano nella corsia di griglia; non si spostano verso un'auto
  affiancata se resterebbero meno di 3,3 m tra i centri (`_keep_side_gap`) e alzano il piede se sono
  ruota a ruota; frenano in proporzione a quanto superano la velocità consigliata; controsterzano
  quando il posteriore scivola oltre 7° (`_catch_slide`); per decidere se c'è spazio per sorpassare
  contano solo le auto davanti sulla linea di sorpasso, così non si bloccano a vicenda.
- **Traffico** (`traffic.gd`): 18 auto civili (9 in modalità leggera; erano 24 e 12 fino alla v0.27) che sono **corpi rigidi con il peso di un'auto**.
  Mentre guidano, una spinta limitata le tiene in corsia alla loro velocità: un colpo più forte di
  quella spinta le sposta, uno molto forte le fa girare e sbandare sotto gravità. Qualsiasi urto da
  un'auto in gara le ferma per 3 secondi; poi ripartono da sole, aggirando di lato l'auto che le
  blocca, e tornano in corsia. Se sono ribaltate, fuori dalla vista dei piloti tornano in corsia. Livelli di collisione separati evitano che il traffico
  si comporti come una massa infinita (in Jolt le collisioni sono "a senso unico").
  Dalla v0.29 ogni auto civile prevede dove passerà ogni auto in gara nei prossimi 2,5 s: se
  passerà a meno di 3,4 m si sposta di 1,4 m dalla parte opposta e, se arriva contromano, rallenta.
- **Polizia** (`main.gd`): chiamata dopo 20 secondi di gara; gli incidenti alzano un livello di
  allerta e più è alto, più volanti compaiono. Ogni volante insegue la prima auto in gara che
  incontra e passa al giocatore quando lui le passa entro 35 m. Arresto se il giocatore resta sotto
  i 5 km/h accanto a una volante per 5 secondi; seminata se resta oltre 110 m per 10 secondi.
- **Pausa** (`main.gd`, `hud.gd`): pulsante MENU e finestra del gioco che perde il fuoco
  fermano l'albero della scena (`get_tree().paused`); solo l'interfaccia resta attiva.
- **Tempo a scalare**: per ogni tratto tra due checkpoint il gioco calcola il tempo ideale sulla
  traiettoria ideale e concede `tempo ideale × 1,55 + 4 s`. Un tratto pieno di tornanti dà più
  tempo di un rettilineo, e il tempo avanzato si somma al tratto dopo.
- **Mondo chiuso**: dalla v0.13.1 non ci sono più guardrail; un'auto che resta fuori strada per
  3 secondi, o cade dalla montagna,
  viene rimessa in strada.

## 5. Circuiti scritti come mappe di testo

`scripts/track_layout.gd` · mappe in `tracks/*.txt` · guida per non programmatori in [`tracks/COME_FARE.md`](../tracks/COME_FARE.md)

Stefano voleva circuiti più vari **e poterli disegnare lui senza programmare**. La soluzione è un
piccolo linguaggio in italiano che si legge come un navigatore, un pezzo di strada per riga:

```text
# ROUTE 66 - mappa del circuito "Deserto"
PARTENZA
DRITTO 520            # il lunghissimo rettilineo della Route 66
DESTRA 60 220         # curvone velocissimo
SALITA 4
ESSE SINISTRA 45 70   # dentro il canyon
TORNANTE DESTRA 24    # tornante in fondo al canyon
GOMITO SINISTRA       # entrata in paese
...
```

![Le mappe dei quattro circuiti disegnate da tools/map_preview.gd](immagini/mappe-circuiti.png)

*Montagna (2,8 km), Costa (2,0 km), Città di notte (2,2 km), Deserto (1,7 km), disegnati dalle loro
mappe di testo. Il colore indica l'altitudine, dal giallo (punto più basso) al rosso (più alto); il quadrato bianco è la partenza.*

Dalla mappa al circuito giocabile:

```mermaid
flowchart LR
    A["tracks/deserto.txt"] --> B["TrackLayout<br/>legge i comandi,<br/>chiude l'anello"]
    B --> C["linea centrale<br/>un punto ogni 2 m<br/>+ pendenza"]
    C --> D["strada, banchine,<br/>segnaletica"]
    C --> E["terreno a blocchi<br/>raccordato alla strada"]
    C --> G["traiettoria ideale<br/>+ velocità per tratto"]
    G --> H["IA avversari,<br/>tempo dei checkpoint,<br/>linea colorata a terra"]
```

- **Chiusura automatica dell'anello**: le curve vengono ritoccate perché sommino a un giro
  completo e i rettilinei allungati o accorciati di poco perché la fine incontri la partenza.
  Chi scrive la mappa non deve fare conti.
- **Traiettoria ideale**: una fascia "tirata" dentro la carreggiata con 220 passaggi di
  rilassamento (prima larghi per dare forma alla curva, poi fini per lisciarla), così allarga prima
  della curva, tocca l'interno e riallarga. La velocità lungo la linea viene dal raggio di curvatura
  (`v = √(μ·g·r)`), poi da un passaggio all'indietro con la frenata e uno in avanti con
  l'accelerazione, ripetuti due volte perché il giro si chiuda. Sull'asfalto diventa una linea
  tratteggiata verde (accelera), gialla (molla) o rossa (frena).
- **Controllo della mappa**: `tools/map_preview.gd` disegna la mappa in PNG e misura la distanza
  minima tra tratti di strada diversi (sotto ~33 m si sovrapporrebbero), così un errore si vede
  prima di avviare il gioco.

### Mondi generati (v0.23)

`scripts/baked_world.gd` è un circuito che non costruisce nulla: apre un file già pronto
(`assets/worlds/isola_gara.scn`) con terreno, strade, villaggi, oggetti e collisioni. Il file
contiene anche i dati `terrain_data`, tra cui il percorso e le altezze delle strade: la prima è la
gara. Il gioco non usa il codice degli strumenti che lo hanno creato.

Dal percorso della strada il circuito ricava partenza, checkpoint, percorso dei rivali, traffico,
polizia e rientro in pista, come fanno gli altri `Track`. Si avvia con `--level=isola`
(isola piccola), `--level=x5` (isola grande) o `--level=x5costa` (Costa sull'isola grande); nel
gioco normale non era in campagna, solo nell'APK di prova (dalla v0.30 l'Isola X5 e l'isola piccola sono nella campagna). Con il profilo telefono mostra a schermo FPS (attuale e minimo), memoria, memoria
video, triangoli e chiamate di disegno, letti dai monitor `Performance` di Godot.

Dalla v0.24 un mondo troppo grande per stare tutto in memoria arriva a tessere
(`scripts/tiled_world.gd`): ogni tessera da 320 m ha una mesh dettagliata, una leggera oltre 480 m
e la sua collisione. Le tessere attorno alla telecamera si leggono in sottofondo, al massimo tre per
volta, e se ne aggiunge una per fotogramma. Sul telefono sono 5×5, sul PC 7×7.
Dalla v0.25 le tessere usano `shaders/terrain.gdshader` come i circuiti fatti a mano: il colore
rosso dei vertici dice quanto il terreno è vicino alla strada (ghiaia). Gli oggetti del mondo hanno
versioni leggere preparate dagli strumenti (LOD), scelte dal motore in base alla distanza.
Dalla v0.26 una strada del mondo può essere un anello chiuso: la gara allora è un giro, con il
traguardo sulla partenza, e il cronometro stima i tempi dalle curve (`BakedWorld.drive_time`).

**Isola tropicale (v0.30)** · `scripts/tropical_island.gd` · `tools/import_isola_tropicale.gd`.
L'isola del periodo Unreal (8×8 km, vulcano di circa 600 m, 79 strade per 114 km, 250.000 piante e
rocce) era già generata dal nostro generatore: lo strumento la porta nello stesso formato a tessere
dell'Isola X5. 256 tessere da 512 m, ognuna con il terreno dettagliato (maglia di 4 m) fino a 760 m e
uno leggero (16 m) oltre, la collisione a mappa di altezze, i pezzi di strada che cadono nella tessera
con la loro collisione, e piante e rocce in quadrati da 128 m: un MultiMesh per tipo e quadrato, con
versioni leggere (LOD) scelte dal motore. Le piante sono salvate in ordine casuale, così il gioco ne
disegna una parte (`visible_instance_count`) senza rifare i file. Sul PC si leggono 5×5 tessere attorno
alla telecamera. La gara sono i primi 6,5 km della Strada Costiera (2:07-2:23 col pilota automatico).
Lo strumento va lanciato **con** una finestra: senza renderer le posizioni dei MultiMesh non vengono salvate.

Misure sul PC di Stefano (i5-8365U, Intel UHD 620, 1920×1080, gara automatica completa):

| Isola tropicale | FPS medi (min-max) | Triangoli medi |
|---|---|---|
| Senza piante | 26,9 (23-30) | 526 mila |
| Tutte le 250.000 piante | 14,3 (11-17) | 692 mila |
| Quota scelta (palme e pini 35%, alberi 20%, erba 25%, rocce 35%) con ombre | 20,3 (17-26) | 678 mila |
| **Quota scelta senza ombre delle piante (in gioco)** | **21,6 (19-25)** | 615 mila |
| Per confronto: Isola X5 | 21,6 (19-24) | 578 mila |

Caricamento della gara: circa 4,5 s. File: 80 MB di tessere nel repository.

## 6. Grafica: lo stile a fumetto 2.5D (spento dalla v0.13)

`scripts/comic_style.gd` · `shaders/stylize.gdshader` e altri 12 shader

> **Dalla v0.13 (4 novembre 2026) questo stile è spento** (`ComicStyle.ENABLED = false`): sul
> telefono di Stefano il gioco si bloccava al caricamento e lui ha deciso di tornare alla grafica
> realistica, partendo dalle impostazioni di base di Godot. La descrizione qui sotto resta come
> documentazione di come funzionava.

Dopo aver provato uno stile realistico, uno anime e uno a fumetto, Stefano ha scelto il **fumetto
2.5D** (in stile film d'animazione recenti) come unico stile. Il gioco resta 3D, ma viene
"disegnato":

- **Materiali toon**: ogni materiale che entra in scena, anche aggiunto dopo (auto, detriti,
  l'auto del garage), viene convertito in luce a bande con ombre nette.
- **Contorno a inchiostro** sulle auto.
- **Passata a schermo intero** (`stylize.gdshader`): colori appiattiti in bande, linee
  d'inchiostro dove la profondità salta, retino a puntini nelle ombre, tratteggio nelle zone più
  scure, e lastre di colore rosse e blu leggermente sfasate che crescono con la distanza al posto
  della sfocatura (effetto "stampa fuori registro").
- **Cielo pop-art** dipinto da shader, **linee di velocità** ad alta velocità e col nitro.
- **Ambientazioni realistiche disegnate**: alberi, palazzi, palme, motel sono modelli 3D
  realistici (CC BY) che passano dentro lo stile, così il risultato è ricco ma coerente.
- **Città di notte luminosa**: finestre accese da uno shader di facciata, pozze di luce sull'asfalto,
  neon e 8 luci vere che seguono la telecamera (la prima città notturna era stata scartata perché troppo buia).
- **Menu Route 66** (fino alla v0.16): illustrazione originale disegnata in SVG (`tools/art/route66.svg`) e
  trasformata in immagine con Chromium. Dalla v0.17 il garage e il caricamento usano un'immagine
  fornita da Stefano.

## 7. Audio

`scripts/car_audio.gd` · `tools/audio/make_engine_sounds.py`

- **Motore V8 sintetizzato da zero** in Python: 6 registrazioni ad anello a 1.000, 2.000, 3.200,
  4.500, 6.000 e 7.600 giri, ognuna a gas aperto e a gas chiuso. Nessun campione esterno, quindi
  nessun problema di licenza.
- **Miscelazione in tempo reale**: a ogni fotogramma i due anelli più vicini ai giri attuali
  vengono dissolti l'uno nell'altro e intonati ai giri esatti, e le versioni gas aperto/chiuso
  vengono miscelate secondo l'acceleratore. Verificato registrando un video della partita: la
  frequenza degli scoppi segue i giri.
- **Eventi**: cambiata con soffio del turbo, scoppiettii in rilascio, gomme che stridono in frenata
  e in derapata, nitro, vento, urti di tre intensità, tonfo dell'atterraggio, sirena. Le
  registrazioni sono CC0 (Freesound, OpenGameArt), tagliate e normalizzate con uno script.
- Le altre auto sono suoni 3D posizionati e si spengono oltre una certa distanza, per risparmiare
  calcolo sul telefono. Un limitatore sul bus principale evita la distorsione.

## 8. Asset: fonti, licenze e ottimizzazione

- **Budget zero e licenze tracciate**: ogni file in `assets/` è registrato in
  [`assets/LICENSES.md`](../assets/LICENSES.md) con fonte, autore, link, licenza alla data del
  download e modifiche. Le eccezioni non commerciali sono dichiarate in [`CREDITI.md`](../CREDITI.md).
- **Fonti**: Poly Haven (cieli, texture PBR), Kenney, OpenGameArt, Freesound (CC0) e
  Sketchfab (CC BY). Dalla v0.14 tutte le auto sono modelli Sketchfab
  dettagliati; dalla v0.15 solo CC BY (vendibili), con nomi inventati e i loghi separati nascosti
  dal catalogo (`"hide"`).
- **`Scenery`**: ogni modello viene scalato all'altezza reale, appoggiato a terra e **fuso in una
  sola mesh con una superficie per materiale**. Un modello fatto di 123 pezzi passava da oltre
  1.000 chiamate di disegno a una manciata.
- **Texture** dei nuovi paesaggi compresse per la GPU (VRAM) e limitate a 512-1024 px.
- **`Roadside`** (v0.21, `scripts/roadside.gd`): ogni circuito ha un "kit" di modelli d'ambiente
  (`assets/scenery/env/`) con numero di copie, altezza e distanza dalla strada. Le copie sono
  sparse lungo il tracciato dove c'è posto (griglia di occupazione che conosce anche le collisioni
  già presenti), disegnate come MultiMesh raggruppate in quadrati di 128 m, con distanza di
  visibilità proporzionale all'altezza e senza ombre per piante e oggetti piccoli. Prima di entrare
  nel progetto i modelli passano da `gltf-transform` (semplificazione con meshoptimizer, texture
  ridotte e in JPEG). Il palo della luce viene diviso in palo e cavi, e i cavi sono tesi da un palo
  al successivo. `tools/piece_grid.gd` mostra i pezzi di un pacchetto numerati, per sceglierli.
- **Libreria separata**: i modelli scaricati ma non usati restano fuori dal gioco esportato grazie ai filtri
  di esportazione (`export_presets.cfg`), e la libreria completa vive fuori dal repository.

## 9. Prestazioni su telefono

Fino al 22/11/2026 il bersaglio era un telefono Android di fascia media (ora il gioco è solo per PC,
ma queste scelte restano e lo tengono leggero anche su un PC modesto). Alcune vengono da problemi veri
segnalati da Stefano:

- **Blocco al 69% del caricamento (v0.10)**: risolto costruendo solo il circuito scelto invece di
  tutto, caricando i modelli delle auto **in thread paralleli** mentre si costruisce il livello,
  spegnendo il 3D durante la costruzione e correggendo due cause trovate nel codice: un cielo che
  ricalcolava la mappa dei riflessi a ogni fotogramma e un panorama 2K inutilizzato che finiva nell'APK.
- **Barra di caricamento sempre visibile**, perché il giocatore deve capire se il gioco lavora o è bloccato.
- **Memoria**: tornando al menu i modelli delle auto della gara vengono liberati.
- **Auto pre-cotte (v0.14)**: `tools/bake_cars.gd` prepara ogni auto sul computer di sviluppo
  (girata, scalata, ruote separate in quattro perni, pezzi saldati per materiale, triangoli ridotti
  con il generatore di LOD di Godot fino a circa 45 mila in garage e 18 mila nel traffico, v0.16) e la salva
  in `assets/cars_baked/<id>.res` (`BakedCar`). Il telefono carica solo quel file: la preparazione
  passa da 50-350 ms a circa 10 ms per auto nel banco prova, e i modelli originali restano fuori
  dall'APK. Il menu tiene in memoria l'auto in mostra, la precedente e la successiva, e legge queste ultime in sottofondo.
  Dopo aver cambiato o aggiunto un'auto nel catalogo va rilanciato lo strumento.
- **Auto lontane leggere (v0.16)**: dalla v0.14 anche avversari, polizia e 24 mezzi del traffico
  sono modelli dettagliati, e il telefono è tornato a scattare. Ogni auto pre-cotta ha ora anche una
  copia da circa 4.000 triangoli in un solo pezzo (ruote comprese, per materiale); con le
  `visibility_range` di Godot oltre 25 m si vede quella, senza ombra, mentre l'auto del giocatore resta
  sempre dettagliata. Tetti da vicino: 45 mila triangoli in garage, 30 mila polizia, 18 mila traffico.
- **Terreno a blocchi** (32×32 celle) e alberi disegnati con MultiMesh; guardrail raggruppati in
  pochi corpi fisici, così la rottura di un tratto ricostruisce solo un pezzo piccolo.
- **Profilo telefono (v0.22, `scripts/perf.gd`)**: la v0.21 sul Galaxy A51 scattava molto. Dal
  22/11/2026 il profilo si attiva solo a mano, sul PC con `-- --mobile` (utile per PC deboli): il 3D è calcolato al 62% della risoluzione, senza MSAA e
  senza glow. L'ombra del sole è una sola mappa fino a 45 m. La vista arriva a metà distanza con
  nebbia lineare. Decorazioni, alberi ed erba sono la metà e spariscono al 60% della distanza. Il
  traffico è di 12 auto, il faro del giocatore è acceso solo di notte e i lampioni accesi in
  città sono 3 invece di 8 (nel renderer Compatibility ogni luce ridisegna ciò che illumina).
  Nelle stesse inquadrature i triangoli calano del 25-39% e le chiamate di disegno del 21-32%.
- **Isola generata (v0.23)**: con il profilo telefono il PC disegna circa un milione di triangoli,
  quasi il doppio della Costa, e il file del mondo pesa 45 MB. Non ancora provata sul telefono.
- **Misure**: lo strumento di screenshot stampa triangoli e chiamate di disegno per inquadratura,
  per controllare il costo di ogni ambientazione prima della prova sul telefono.

## 10. Prove automatiche e strumenti

| Strumento | A cosa serve |
|---|---|
| `tests/physics_bench.gd` | Banco prova della fisica (tabella sopra), risultati in JSON |
| `--autotest` | L'auto del giocatore corre da sola l'intera gara con seme fisso e stampa un registro; con `--shots=` salva screenshot |
| `--autotest` (v0.29) | Conta i contatti tra auto in gara (al via, in gara, contro il giocatore, con la polizia, col traffico) nella riga `CONTACTS`; `--seed=N` cambia il seme, `--testtime=N` la durata. Al via il pilota automatico tiene la sua corsia per 8 s |
| `tools/map_preview.gd` | Disegna le mappe e controlla le distanze minime |
| `tools/shot.gd` | Screenshot di un circuito da punti scelti, con statistiche di rendering |
| `tools/pack_sheet.gd`, `inspect_glb.gd` | Mostrano i pezzi dentro un pacchetto di modelli |
| `tools/air_test.gd` | Prove del comportamento in volo |

Ogni versione è stata controllata con questi strumenti prima di essere consegnata, e poi provata
da Stefano sul telefono: le sue impressioni sono la base della versione successiva.

## 11. Build e distribuzione delle versioni di prova

- **Solo PC dal 22/11/2026**: la versione Android è stata tolta (niente più APK, preset di
  esportazione Android, workflow `apk-prova` e `tools/build_android.sh`). L'unico preset di
  esportazione è "Windows Desktop" (`build/NitroUnderground.exe`, x86_64). Fino alla v0.26 gli APK
  erano costruiti in un container cloud con i template ufficiali e firmati con `apksig`.
- **Prova su PC senza installare niente**: `tools/windows/Gioca-Nitro.bat` scarica Godot e
  l'ultima build dal ramo `prova-pc`, la importa e la avvia; riscarica solo quando il ramo cambia.
  È nato perché spostare ogni volta un APK di 300 MB sul telefono era la parte più scomoda delle prove.
- **APK di prova nel cloud (v0.23-v0.26, tolto il 22/11/2026 con la versione Android)**: a ogni aggiornamento di
  `prova-pc` GitHub Actions scarica Godot 4.7.2 e i template Android, crea una chiave di firma usa e
  getta e costruisce l'APK (circa 2 minuti e mezzo). L'app si chiama "Nitro Prova", si installa
  accanto al gioco vero e ha l'isola come prima gara: queste modifiche valgono solo per questa build.
  Visto che la chiave cambia ogni volta, per aggiornarla va prima disinstallata.
- **Pull request per ogni versione**, con descrizione in italiano di cosa cambia e come è stato verificato.
