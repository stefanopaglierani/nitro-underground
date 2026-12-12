# Storia dello sviluppo

Il diario di bordo di Nitro Underground, dalla prima idea alla v0.12, in 7 giorni e 13 versioni.

Ogni versione segue lo stesso ciclo: **Stefano prova la build** sul telefono Android o sul PC,
scrive cosa non va e cosa vuole, **Claude la costruisce** e la verifica con le prove automatiche,
poi la consegna come APK e come pull request. Per ogni voce trovi:

- **Richiesta**: cosa ha chiesto Stefano, spesso con le sue parole.
- **Come è stato costruito**: le soluzioni tecniche, con i file dove stanno.
- **Verifica ed esito**: come è stato controllato e cosa ne ha pensato Stefano alla prova.

Per l'architettura completa vedi [TECNICO.md](TECNICO.md). Le voci più recenti sono in fondo.

> Per aggiungere una voce a fine sessione: [AGGIORNARE_LA_STORIA.md](AGGIORNARE_LA_STORIA.md).

![Evoluzione del gioco dalla v0.1 alla v0.11.1](immagini/evoluzione.jpg)

## In sintesi

| Versione | Data | In una riga | PR |
|---|---|---|---|
| Concept | 27/10/2026 | L'idea, il piano in 4 passi, la scelta di Godot | — |
| v0.1 | 27/10/2026 | Primo prototipo: città notturna low poly, visuale dall'alto | — |
| v0.2 | 28/10/2026 | Fisica nuova: corpo rigido su quattro ruote, Vulkan, banco prova | [#1](https://github.com/stefanopaglierani/nitro-underground/pull/1), [#2](https://github.com/stefanopaglierani/nitro-underground/pull/2) |
| v0.3 | 29/10/2026 | Telecamera dietro l'auto, rampe, salti e atterraggi | [#3](https://github.com/stefanopaglierani/nitro-underground/pull/3), [#4](https://github.com/stefanopaglierani/nitro-underground/pull/4) |
| v0.4 | 29/10/2026 | Dalla città buia alla strada di montagna di giorno | [#5](https://github.com/stefanopaglierani/nitro-underground/pull/5), [#6](https://github.com/stefanopaglierani/nitro-underground/pull/6), [#7](https://github.com/stefanopaglierani/nitro-underground/pull/7) |
| v0.5 | 29/10/2026 | Garage nel menu, prime auto realistiche | [#8](https://github.com/stefanopaglierani/nitro-underground/pull/8) |
| v0.6 | 30/10/2026 | Guida dalle ruote, trazioni diverse, cruscotto, guardrail che si rompono | [#9](https://github.com/stefanopaglierani/nitro-underground/pull/9) |
| v0.7 | 30/10/2026 | Audio del motore, traffico urtabile, comandi a esagoni, stile fumetto | [#10](https://github.com/stefanopaglierani/nitro-underground/pull/10), [#11](https://github.com/stefanopaglierani/nitro-underground/pull/11), [#12](https://github.com/stefanopaglierani/nitro-underground/pull/12) |
| v0.8 | 30/10/2026 | Marce lunghe e 210+ km/h, garage da 20, tre circuiti | [#13](https://github.com/stefanopaglierani/nitro-underground/pull/13), [#14](https://github.com/stefanopaglierani/nitro-underground/pull/14) |
| v0.9 | 31/10/2026 | Il fumetto 2.5D diventa l'unico stile, paesaggio realistico | [#10](https://github.com/stefanopaglierani/nitro-underground/pull/10) |
| v0.10 | 31/10/2026 | Menu Route 66, caricamento leggero, tempo a scalare | [#16](https://github.com/stefanopaglierani/nitro-underground/pull/16) |
| v0.11 | 31/10/2026 | Circuiti scritti come mappe di testo, ambientazioni rifatte, Deserto | [#17](https://github.com/stefanopaglierani/nitro-underground/pull/17) |
| v0.11.1 | 31/10/2026 | Sterzo più dolce, niente ribaltamenti in aria, garage da 7 | [#17](https://github.com/stefanopaglierani/nitro-underground/pull/17) |
| v0.12 | 02/11/2026 | Stabilizzazione: pausa, polizia più giusta, rivali e traffico più furbi | [#19](https://github.com/stefanopaglierani/nitro-underground/pull/19) |
| v0.13.1 | 04/11/2026 | Il telefono si bloccava: auto e texture alleggerite, addio fumetto 2.5D (grafica realistica di base), via i guardrail, nuova polizia | ramo `claude/project-thread-8bmj8s` |
| v0.14 | 05/11/2026 | OpenGL sul telefono, nuovo garage di 5 auto guidato anche dai rivali, traffico con 9 auto dettagliate, auto "pre-cotte" per un menù più veloce, via tutte le auto low poly | ramo `claude/project-thread-8bmj8s` |
| v0.15 | 06/11/2026 | Solo auto "vendibili" (CC BY): 14 nel garage e per i rivali, 4 volanti, 13 mezzi nel traffico; nomi inventati e loghi tolti alle auto di marchi reali | ramo `claude/project-thread-8bmj8s` |
| v0.16 | 06/11/2026 | Auto lontane in versione leggera contro gli scatti, asfalto a filo del terreno, avviso rosso di contromano, Petalo Roadster non più sospesa | ramo `claude/project-thread-8bmj8s` |
| v0.17 | 07/11/2026 | Si entra direttamente nel garage (3 auto, scelta definitiva, denaro e reputazione), minimappa in gara, caricamento con la serranda del garage che si apre | ramo `claude/project-thread-v3cjse` |
| v0.18 | 07/11/2026 | Pagina d'attesa con START, denaro e reputazione che si guadagnano in gara, asfalto 10 cm sopra il terreno, traiettoria semitrasparente | ramo `claude/project-thread-v3cjse` |
| v0.19 | 08/11/2026 | Dealer con 14 auto, colore RGB ed elaborazioni a 5 livelli; nuova combo delle derapate; dopo la Costa la Città | ramo `claude/project-thread-v3cjse` |
| v0.21 | 08/11/2026 | Ambienti più ricchi: 51 modelli nuovi (boschi, rocce, case americane, arredo urbano, pali della luce, cartelli americani), neon della città ridotti a un terzo | ramo `claude/project-thread-u6ha4a` |
| v0.22 | 08/11/2026 | Profilo grafico leggero per il telefono; freno, freno a mano e nitro sistemati, auto più pesanti, rientro in pista nel verso giusto | ramo `claude/project-thread-u6ha4a` |
| v0.23 | 09/11/2026 | Prima gara su un mondo generato dagli strumenti: isola con strada, villaggi e collisioni in un solo file | ramo `claude/mondo-generato-isola` |
| v0.24 | 10/11/2026 | Isola x5 caricata a tessere; auto della polizia preparate durante il caricamento | ramo `claude/mondo-x5` |
| v0.25 | 11/11/2026 | Isola x5 con texture, mare, due villaggi, alberi e modelli leggeri da lontano | ramo `claude/mondo-x5-aspetto` |
| v0.26 | 11/11/2026 | Circuito Costa nel mondo unico, a giro chiuso, con villaggio e strada di collegamento | ramo `claude/mondo-x5-costa` |
| v0.27 | 22/11/2026 | Comandi da PC: WASD, telecamera con le frecce in 4 viste, schermo intero, primo eseguibile Windows | ramo `claude/controlli-pc-fullscreen` |
| v0.28 | 22/11/2026 | ABS e TCS (tasti R e T) con spia di intervento, pulsante EXIT, partita azzerata, tutte le 51 auto al Dealer | ramo `claude/abs-tcs-exit-dealer` |
| v0.29 | 22/11/2026 | Avversari più bravi: niente più spinta al giocatore in partenza, spazio a chi è affiancato, frenate dosate, traffico che si sposta, 25% di traffico in meno | ramo `claude/project-thread-vhvw0q` |
| v0.30 | 22/11/2026 | L'isola tropicale del periodo Unreal a tessere, prima gara della campagna; poi Isola X5 e tutti gli altri circuiti | ramo `claude/isola-tropicale` |
| v0.31 | 22/11/2026 | Telecamera col solo tasto V: via abitacolo e frecce, nuova vista a terra davanti al paraurti | ramo `claude/project-thread-2wp00z` |
| Dicembre | 4-9/12/2026 | 14 circuiti dal mondo con i loro kit, meteo a dado, niente più checkpoint, mappe segnate di Stefano, tagli, ora del giorno a scelta | ramo `prova-pc` (commit 3073322) |
| Dicembre | 10-11/12/2026 | 10 auto in gara con distacchi e danni (anche visibili), nome Nitro-Racers, stile "fumetto americano moderno" su tutti i circuiti, mappamondo con anteprime, cruscotto V3, suoni del via, pulsanti e scelta dell'ora disegnati da Stefano | ramo `prova-pc` |

## Le svolte principali

Il gioco di oggi è molto diverso dall'idea del primo giorno. Le svolte sono nate tutte dalle prove
di Stefano sul telefono:

1. **Dalla visuale dall'alto alla telecamera di inseguimento** (v0.3): dall'alto "non rende" e
   non dà il senso della velocità.
2. **Dalla città di notte buia alla montagna di giorno** (v0.4), e poi ritorno a una città di
   notte, ma **luminosa** (v0.8) e ricostruita con palazzi veri (v0.11).
3. **Dal low poly al fumetto 2.5D** (v0.7-v0.9): provati tre stili affiancati nello stesso gioco,
   scelto quello a fumetto come unico.
4. **Da circuiti generati con formule a circuiti scritti come mappe** (v0.11): ora i circuiti li
   può disegnare chiunque, anche senza programmare.
5. **Da 54 auto a 7** (v0.5 → v0.11.1): meno auto, ma dettagliate e scelte una per una.

---

## Concept (27 ottobre 2026)

**Richiesta:** un gioco di corse per telefono da pubblicare un giorno su App Store e Google Play.
Arcade, 3D, nello spirito delle gare clandestine su strada: tuning, corse illegali, inseguimenti
della polizia. I grandi titoli del genere sono solo un riferimento: nome, auto e mondo del gioco
devono essere originali.

**Scelte fatte:**
- **Godot 4** invece di Unity: gratuito, leggero sul telefono, e scene e script sono file di
  testo, quindi tutto si può costruire e rivedere senza aprire l'editor.
- **Tutto il codice lo scrive Claude**, Stefano decide e prova. Budget zero: solo asset gratuiti.
- **Piano in 4 passi**, approvato: 1) documento di concept, 2) prototipo da provare sul
  telefono ("guidare è divertente?"), 3) vertical slice, 4) produzione e pubblicazione.

## v0.1 — Il primo prototipo (27 ottobre)

![v0.1](immagini/v0.1-gara.jpg)

**Richiesta:** una prima versione da installare sul telefono, per capire se guidare è divertente.

**Come è stato costruito:**
- Città di 6×6 isolati **generata dal codice** (`city.gd`): strade, palazzi con uno shader che
  accende finestre a caso sulle facciate (`building.gdshader`), neon, lampioni.
- Auto arcade su `CharacterBody3D` (movimento calcolato dal codice, senza fisica dei corpi rigidi), con accelerazione
  automatica, derapata col freno a mano e nitro che si ricarica derapando.
- Avversari e polizia che seguono percorsi lungo le strade; traffico civile.
- Due modalità: **gara sprint** (7 checkpoint, 3 avversari) e **fuga dalla polizia** (stare a più
  di 110 m da tutte le volanti per 10 secondi), con livello di allerta che sale con gli incidenti.
- Una prova automatica (`--autotest`) fa guidare l'auto da sola per tutta la gara: è stata la
  base di tutti i controlli successivi.
- Script di build Android (`tools/build_android.sh`), eseguito in un container cloud senza Android SDK
  ufficiale, con un firmatario APK fatto apposta.

**Esito:** Stefano installa l'APK sul telefono e funziona. Primo traguardo raggiunto.

## v0.2 — Fisica vera (28 ottobre)

**Richiesta:** un salto di qualità: asset più realistici e una fisica arcade credibile, con salti,
atterraggi, urti e acrobazie. Prima viene fatta una revisione completa del progetto; Stefano
approva le scelte e l'ordine dei lavori.

**Come è stato costruito:**
- L'auto diventa un **`RigidBody3D`** con fisica **Jolt**: quattro ruote simulate con
  sospensioni a molla-smorzatore e aderenza per ruota limitata dal carico (`car.gd`).
- Passaggio al **renderer Mobile (Vulkan)**.
- **Banco prova della fisica** (`tests/physics_bench.gd`): misura accelerazione, frenata, curve,
  derapata, urto contro un muro e stampa i risultati in JSON, a 30, 60 e 120 tick al secondo
  per controllare che la fisica non dipenda dal frame rate.
- Primi asset **CC0 da Poly Haven**: cieli HDRI, asfalto, cemento, mattoni, lampioni, con un
  registro delle licenze (`assets/LICENSES.md`) avviato da subito.

**Esito:** la fisica gli piace molto, gli scontri con le altre auto sono "spettacolari", la
derapata funziona. Ma la velocità non si sente, la frenata quasi non si nota e soprattutto
**la visuale dall'alto non rende**.

## v0.3 — Telecamera di inseguimento e salti (29 ottobre)

![v0.3](immagini/v0.3-telecamera.jpg)

**Richiesta:** visuale dall'alto abbandonata per sempre. Telecamera dietro l'auto, vicina e un po'
alta, per vedere l'auto e la strada lontano.

**Come è stato costruito:**
- **Telecamera di inseguimento** a distanza costante, che guarda un punto davanti all'auto;
  il campo visivo si allarga un poco col nitro.
- Auto 3D **KayKit (CC0)** con vernice riverniciabile da shader (`car_paint.gdshader`) e luci.
- **Rampe curve** (`ramp.gd`) con raccordo all'inizio, segnali di decollo e atterraggio,
  conteggio delle rotazioni in aria e atterraggi più morbidi.
- Il banco prova confronta la lunghezza dei salti con la **traiettoria balistica teorica**
  (`d = v² sin 2θ / g`): oggi lo scarto è di circa il 2%.

## v0.4 — Dalla città di notte alla montagna di giorno (29 ottobre)

![v0.4](immagini/v0.4-montagna.jpg)

**Richiesta:** la città notturna è troppo buia e le luci non convincono. Una **strada di montagna
di giorno**, con luce piena, colori vivi e un aspetto più realistico.

**Come è stato costruito:**
- Una classe base **`Track`** separa il circuito dal resto del gioco: regole di gara, IA e
  traffico usano solo la sua interfaccia, così i livelli diventano intercambiabili.
- **`Mountain`** (`mountain.gd`): anello chiuso di 2,7 km generato da semi fissi (uguale a ogni
  partita), pendenze fino al 12%, carreggiata a due corsie, **terreno a blocchi** raccordato alla
  strada con uno shader che miscela erba e roccia, pareti di roccia dove la strada taglia il pendio,
  guardrail su entrambi i lati, cielo e rocce di Poly Haven.
- **Velocità consigliata in curva** calcolata dal raggio della strada: gli avversari la usano
  per frenare prima delle curve.
- Una **libreria di modelli CC0** da OpenGameArt (Kenney, rgsdev, Quaternius, Yughues e altri),
  tenuta fuori dall'APK con un file `.gdignore`.
- Auto rgsdev, pini e betulle Quaternius, ciuffi d'erba Yughues. Gli avversari scansano il traffico.

## v0.5 — Il garage (29 ottobre)

![v0.5](immagini/v0.5-garage.jpg)

**Richiesta:** scegliere l'auto prima della gara, e auto **realistiche**, anche di marchi veri.
Stefano stesso trova e scarica da Sketchfab una McLaren 600LT, un Ford F-150 Raptor R e un RAM TRX.

**Come è stato costruito:**
- **`CarCatalog`**: un catalogo di 54 veicoli con nome, modello e proprietà, e un menu iniziale
  con garage a scorrimento.
- **`CarModel.build_generic`**: carica qualsiasi modello glTF, ne trova da solo davanti e dietro
  (dai nomi di mesh e materiali), lo scala alla lunghezza reale, lo appoggia a terra e collega le
  ruote anteriori allo sterzo quando sono oggetti separati.

**Decisione sulle licenze:** i modelli di marchi reali e con licenza non commerciale vanno bene
finché il gioco è un prototipo e un portfolio; prima di una pubblicazione verranno sostituiti.
Sono tutti dichiarati in [CREDITI.md](../CREDITI.md).

## v0.6 — La struttura della guida (30 ottobre)

![v0.6](immagini/v0.6-cruscotto.jpg)

**Richiesta**, in 11 punti dopo la prova della v0.4: barra di caricamento (per capire se il gioco
lavora o è bloccato), niente sterzo in aria, spinta e sterzo dalle ruote con trazione anteriore,
posteriore e integrale diverse, telecamera a distanza sempre costante, cruscotto digitale,
**acceleratore manuale**, mondo chiuso, oggetti distruttibili, sospensioni che salgono sui
gradini, linea di traiettoria a terra e avversari più intelligenti.

**Come è stato costruito:** tutti e 11 i punti.
- **Ruote come cilindri proiettati** (shape cast) invece di raggi: salgono su un cordolo da
  15 cm anche a 90 km/h invece di sbatterci.
- **Spinta solo dalle ruote motrici** e ruote anteriori che sterzano davvero; trazione per auto in
  `CarCatalog` (`front_drive` da 0 a 1). Angolo di sterzo che si stringe con la velocità.
- **Cambio automatico a 6 marce** con giri motore; **cruscotto digitale** (`dashboard.gd`) con
  contagiri, velocità, marcia e nitro.
- **Guardrail distruttibili** (`guardrails.gd`): tratti da 4 m disegnati con MultiMesh e raggruppati
  in pochi corpi fisici; un urto oltre una soglia stacca il tratto e il palo, che volano via come
  pezzi liberi. I cartelli delle curve sono corpi appoggiati che un'auto fa volare.
- **Traiettoria ideale** tracciata sull'asfalto a trattini verdi (accelera), gialli (molla) e rossi
  (frena), calcolata con il metodo descritto in [TECNICO.md](TECNICO.md#5-circuiti-scritti-come-mappe-di-testo).
- **Mondo chiuso**: chi resta oltre il guardrail per 3 secondi torna in strada.

## v0.7 — Suoni, scontri e un nuovo stile (30 ottobre)

![v0.7](immagini/v0.7-scontri.jpg)

**Richiesta:**
- Suoni che seguono l'auto: giri del motore, cambiate, freni, scontri.
- Il traffico restava fermo quando lo colpivi: **scontri veri** e più traffico.
- Nitro a sinistra, pulsanti più piccoli, a esagono, con icone.
- Gli piace lo stile anime/cartoon e vuole provare un look **2.5D a fumetto**.

**Come è stato costruito:**
- **Audio** (`car_audio.gd`): motore V8 **sintetizzato da zero** in Python
  (`tools/audio/make_engine_sounds.py`), 6 anelli a gas aperto e 6 a gas chiuso, miscelati e
  intonati ai giri a ogni fotogramma. Cambiate con soffio del turbo, scoppiettii, gomme, nitro,
  vento, urti di tre intensità, sirena; registrazioni CC0 da Freesound tagliate da script.
  Verificato registrando un video della partita.
- **Traffico come corpi rigidi** (`traffic.gd`): una spinta limitata li tiene in corsia, un urto più
  forte li sposta, uno molto forte li fa girare e sbandare. 24 auto. Livelli di collisione
  separati, perché in Jolt una collisione "a senso unico" trasforma l'auto colpita in un muro.
- **Comandi touch a esagoni** disegnati in SVG alla dimensione dello schermo.
- **Tre stili grafici affiancati** (realistico, anime, fumetto 2.5D) con un pulsante per cambiarli,
  così Stefano poteva confrontarli sul telefono.

## v0.8 — Velocità, garage e circuiti (30 ottobre)

![v0.8](immagini/v0.8-circuiti.jpg)

**Richiesta:** le marce sono troppo corte (le auto si fermano a 160 km/h): almeno 210 km/h,
marce più lunghe e distanziate, garage di **al massimo 20 auto**. Poi, dopo l'auto, scegliere il
circuito tra **Montagna, Costa e Città di notte**.

**Come è stato costruito:**
- **Velocità massima per auto** (210-255 km/h) in `CarCatalog`; rapporti allungati
  (`GEAR_TOPS`) con forza che cala nelle marce alte (`forza ~ rapporto^0,55`). Misurato in pianura:
  McLaren 249 km/h, da 0 a 200 in 9,1 secondi.
- **Garage da 20 auto** approvato da Stefano, comprese 4 che ha scaricato lui.
- **Costa** (`coast.gd`) e **Città di notte** (`night_city.gd`) come sottoclassi di `Mountain` che
  ridefiniscono solo forma, terreno, materiali e decorazioni. La città, stavolta, è **luminosa**:
  luce ambiente forte, finestre accese, pozze di luce sull'asfalto, neon e 8 luci vere che
  seguono la telecamera.

## v0.9 — Solo fumetto 2.5D (31 ottobre)

![v0.9](immagini/v0.9-fumetto.jpg)

**Richiesta:** dopo aver provato i tre stili, il **fumetto 2.5D è l'unico stile** del gioco. Per
l'ambiente, i modelli più realistici disponibili gratis, ma disegnati in 2.5D.

**Come è stato costruito:**
- **`ComicStyle`** (`comic_style.gd`): converte in luce toon ogni materiale che entra in scena,
  anche dopo (auto, detriti), aggiunge un contorno a inchiostro alle auto e una **passata a schermo
  intero** (`stylize.gdshader`) con bande di colore, linee d'inchiostro sui salti di profondità,
  retino, tratteggio e lastre di colore sfasate. Cielo pop-art e linee di velocità.
- **`Scenery`** (`scenery.gd`): alberi, chalet, cartelli, coni e barriere realistici da Sketchfab
  (CC BY), scalati all'altezza reale e piazzati lungo la strada; lavori in corso con coni.

## v0.10 — Menu Route 66 e caricamento leggero (31 ottobre)

![Menu Route 66](immagini/menu-circuiti.jpg)

**Richiesta:** sul telefono il gioco si bloccava al 69% del caricamento ("luci e ombre"). Non
caricare tutto all'avvio; un menu nuovo con lo sfondo **Route 66** in 2.5D, un pannello unico
(prima il circuito, poi l'auto, poi VIA!); tempo **a scalare** fino al prossimo checkpoint; niente
più fuga dalla polizia, resta la gara sprint.

**Come è stato costruito:**
- **Menu** come scena separata (`menu.gd`) con un'illustrazione **originale** della Route 66
  disegnata in SVG (`tools/art/route66.svg`) e trasformata in immagine con Chromium.
- **Caricamento a passi**: si costruisce solo il circuito scelto, i modelli delle auto vengono letti
  **in thread paralleli** mentre si costruisce il livello, il 3D è spento finché il livello non è
  pronto e la barra avanza a ogni passo.
- **Cause del blocco** trovate nel codice e corrette: un cielo che ricalcolava la mappa dei riflessi
  a ogni fotogramma e un panorama 2K inutilizzato che finiva nell'APK.
- **Tempo a scalare**: ogni checkpoint aggiunge il tempo per arrivare al successivo, il tempo avanzato
  si somma; "+N s" sotto il cronometro, che diventa giallo sotto 10 secondi e rosso lampeggiante sotto 5.

## v0.11 — Mappe dei circuiti e ambientazioni rifatte (31 ottobre)

![Le quattro ambientazioni](immagini/ambientazioni.jpg)

**Richiesta:** ambientazioni sensate e fatte bene (i palazzi della città di notte erano
"inguardabili"), una grande ricerca di modelli 3D, circuiti molto più vari (tornanti, gomiti,
chicane, rettilinei) **o un modo per disegnarli da sé**, e un'immagine su ogni pulsante dei circuiti.

**Come è stato costruito:**
- **Linguaggio delle mappe** (`track_layout.gd`): un pezzo di strada per riga, in italiano
  (`DRITTO 300`, `TORNANTE DESTRA`, `CHICANE SINISTRA`, `SALITA 4`...). L'anello si chiude da solo
  ritoccando curve e rettilinei. Guida per non programmatori in [tracks/COME_FARE.md](../tracks/COME_FARE.md).
- **Controllo delle mappe** (`tools/map_preview.gd`): disegna ogni circuito e misura la distanza
  minima tra due tratti di strada, per scoprire sovrapposizioni prima di giocare.
- **Città di notte ricostruita** con palazzi veri (Sketchfab, CC BY) e uno shader che accende le
  finestre; skyline di torri, semafori agli incroci, neon sulle vetrine.
- **Nuovo circuito Deserto** (`desert.gd`): Route 66 con lunghissimo rettilineo, canyon di roccia
  rossa, tornante e un paese con distributore, motel con insegna, banca e torre dell'acqua.
- **Ottimizzazione**: `Scenery` fonde i pezzi di ogni modello in una mesh con una superficie per
  materiale (un modello da 123 pezzi passava da oltre 1.000 chiamate di disegno a poche); texture
  compresse per la GPU a 512 px.
- **Libreria di 58 modelli** divisa per ambientazione, per i prossimi lavori; il tempo dei
  checkpoint ora viene dal tempo ideale sulla traiettoria (× 1,55 + 4 s).

![Mappe dei circuiti](immagini/mappe-circuiti.png)

## v0.11.1 — Guida più dolce (31 ottobre)

![Garage da 7 auto](immagini/menu-auto.jpg)

**Richiesta:** sterzo del giocatore più dolce del 30%, niente più muso che si impenna quando si
frena in aria, e un garage di 7 auto: McLaren 600LT, Porsche 911 GT3, Mustang 1969, Skyline R34,
Charger 1970, F-150 Raptor R e RAM TRX.

**Come è stato costruito:** un coefficiente di sterzo solo per il giocatore (`PLAYER_STEER = 0.7`,
gli avversari restano uguali); in aria i pedali non ruotano più l'auto, che si raddrizza da sola;
garage da 7. Le auto escluse restano nel repository ma i filtri di esportazione le lasciano fuori
dall'APK, che scende a circa 310 MB.

**Verifica:** banco prova della fisica a 60 tick: 0-100 km/h in 3,48 s, frenata da 144 km/h in
62,9 m, salti entro il 2-2,5% della traiettoria balistica, atterraggi con 2-3° di inclinazione.

## v0.12 — Stabilizzazione: pausa, polizia, rivali e traffico (2 novembre)

![Gara in pausa](immagini/v0.12-pausa.jpg)

**Richiesta:** il 2 novembre Stefano ha fissato una direttiva di sviluppo: prima di aggiungere
cose nuove, **rendere stabile il gioco che c'è**. Dopo un controllo completo della v0.11.1 (codice,
prove automatiche, gara su tutti i circuiti) ha scelto le correzioni: una pausa vera, una polizia
meno esagerata ("arriva a 20 secondi e prima si occupa delle auto in gara che incontra"), rivali
più veloci del 20% e più attenti agli incidenti, e un traffico che dopo un urto si ferma
3 secondi e poi si libera da solo.

**Come è stato costruito:**
- **Pausa** (`hud.gd`, `main.gd`): pannello "GARA IN PAUSA" con *Riprendi gara* e *Menù*. Si apre
  con il pulsante MENU, con il tasto Indietro di Android (che prima chiudeva il gioco di colpo) e
  da sola quando il telefono manda il gioco in secondo piano (una chiamata, il tasto Home). Tutto si
  ferma: cronometro, auto, fisica. Nel menu, Indietro torna dalle auto ai circuiti.
- **Posizione in gara**: la scritta POSIZIONE poteva bloccarsi per tutta la gara se il giocatore
  saltava un punto del percorso (per esempio passando da un guardrail rotto); ora guarda anche i
  punti successivi.
- **Polizia**: chiamata a 20 secondi invece di 14; ogni volante insegue la prima auto in gara che
  incontra e passa al giocatore solo quando lui le passa vicino (35 m); arresto solo se fermo sotto
  i 5 km/h accanto alla polizia per 5 secondi.
- **Rivali** (`car.gd`, `main.gd`): +20% di velocità massima e spinta, curve prese al 92% della
  velocità consigliata, traffico guardato più lontano; se restano incastrati 8 secondi vengono
  rimessi sul percorso.
- **Traffico** (`traffic.gd`): qualsiasi urto da un'auto in gara ferma l'auto civile per
  3 secondi (si può ancora spingere); poi riparte da sola: se ha un'auto attaccata davanti fa un
  po' di retromarcia, la aggira di lato piano e torna in corsia.
- **Telecamera** (`main.gd`): alzata e allontanata del 20% (con i pickup l'auto copriva la strada);
  solo muri e rocce la fanno avvicinare, non più le auto che seguono, e mai a meno di 4 m.

**Verifica:** banco prova della fisica a 30, 60 e 120 tick con gli stessi numeri della v0.11.1
(la guida non è cambiata). La gara automatica, che con la v0.11.1 finiva sempre con l'arresto,
ora arriva al traguardo su tutti e 4 i circuiti. Pausa, Indietro, secondo piano, urti col traffico
e posizione in gara sono stati provati con script di prova. Da provare sul telefono.

## v0.13.1 — Il telefono si blocca: si torna alla grafica realistica (4 novembre)

**Richiesta:** Stefano ha provato la v0.12 sul suo Samsung Galaxy A51: al passo di caricamento
"Luci e ombre" il gioco restava fermo quasi 60 secondi e poi si chiudeva; anche l'anteprima
dell'auto nel menù era lenta. Dopo due tentativi di alleggerimento ha preso una decisione
"drastica, con effetto immediato": **via tutta la grafica 2.5D e cartoon, ritorno alle origini con
grafica realistica**, partendo da una versione con le impostazioni grafiche di base, senza filtri.
Nella stessa sera ha chiesto di **togliere i guardrail** ("danno veramente fastidio"), di eliminare
la Mustang 1969 e di usare due nuove auto della polizia scelte da lui.

**Come è stato costruito:**
- **Diagnosi misurata** (Montagna, McLaren): 407 texture su 661 erano salvate senza compressione
  per la scheda grafica e senza versioni ridotte per la distanza (circa 420 MB in gara); le auto del
  garage erano modelli da PC divisi in centinaia di pezzi (1.630 la Porsche, 766 la Skyline) e ogni
  pezzo veniva disegnato due volte per il contorno a fumetto: circa 2.900 disegni per fotogramma.
- **Auto saldate** (`scripts/car_model.gd`): quando un'auto si carica, i suoi pezzi vengono uniti in
  una mesh per materiale per la carrozzeria e una per ruota; i vetri restano separati, altrimenti
  spariscono i sedili dietro i finestrini. Porsche da 8.270 a 148 disegni, Skyline da 3.869 a 309.
  I modelli già fatti di pochi pezzi restano come sono e tengono le versioni leggere per la distanza.
- **Texture compresse**: tutte le texture 3D ora usano la compressione per la scheda grafica con le
  versioni ridotte per la distanza (mipmap); quelle delle auto al massimo 1024 px. In gara la memoria
  delle texture scende da 418 a 104 MB. Prima Stefano ha visto un confronto diretto (originale,
  ASTC, ETC2): auto identiche, asfalto anzi più pulito.
- **Stile fumetto spento** (`scripts/comic_style.gd`, `ENABLED = false`): niente luce a bande,
  contorni, retino, filtro a schermo intero e linee di velocità; il cielo è quello standard di
  Godot. Il codice resta, spento, come parte della storia. Senza lo stile la Montagna passa da circa
  1.200 a circa 200 disegni per fotogramma.
- **Niente guardrail** su tutti e 4 i circuiti (compresse le barriere della città): se si esce di
  strada interviene il "Torna in pista" che c'era già.
- **Polizia nuova**: Ford Mondeo Police e una berlina della polizia, scaricate da Stefano su
  Sketchfab (crediti in `assets/LICENSES.md`; la Mondeo è non commerciale). La Mustang 1969 è
  uscita dal garage, che ora ha 6 auto.
- **Due APK per ogni prova**: uno con Vulkan e uno con il motore "Compatibility" (OpenGL), per
  capire sul telefono se il blocco dipende da Vulkan sulla scheda Mali dell'A51.

**Verifica ed esito:** confronti di immagini prima/dopo per le auto saldate (identiche) e per le
texture; gara automatica su tutti e 4 i circuiti senza guardrail (1° in Montagna in 1:56, 1° sulla
Costa, 2° nel Deserto e in città). La v0.12.1 (solo auto saldate) sul telefono si bloccava ancora
nello stesso modo. Sul telefono la v0.13 e la v0.13.1 funzionano di nuovo bene. Tra i due motori
Stefano ha scelto **OpenGL "tutta la vita"**: con Vulkan la gara era "particolarmente ricca di lag,
quasi ingiocabile", con OpenGL "gira tutto in maniera fluida". Restava lenta l'anteprima dell'auto
nel menù: più di 20 secondi.

## v0.14 — Auto nuove e pronte all'uso (5 novembre)

**Richiesta:** fissare OpenGL sul telefono; per gli avversari "le stesse auto a disposizione del
giocatore", per il traffico solo i modelli della cartella "Auto-scaricate" del PC di Stefano,
eliminando "tutti i vecchi low-poly", sempre con le texture compresse; e risolvere l'anteprima del
menù, "quasi più di 20 s per vedere l'auto". Poco dopo Stefano ha scelto il nuovo garage: Dodge
Charger R/T 1970, Chevrolet Corvette Z06, BMW M3 GTR E46, Toyota Supra A80 e Mercedes Classe C W203.

**Come è stato costruito:**
- **OpenGL su Android** (`project.godot`): il telefono usa il motore "Compatibility", il PC resta su Vulkan.
- **Auto "pre-cotte"** (`tools/bake_cars.gd`, `scripts/baked_car.gd`, `assets/cars_baked/`): misurando,
  il tempo dell'anteprima non andava nel leggere i file ma nel lavoro fatto subito dopo (girare,
  scalare, separare le ruote, saldare i pezzi) e nel primo disegno di modelli molto pesanti (la
  Mercedes W203 aveva 645 mila triangoli). Ora questo lavoro si fa una volta sola sul computer di
  sviluppo: ogni auto viene salvata già pronta e alleggerita (al massimo circa 90 mila triangoli in
  garage, 30 mila nel traffico; le gomme meno, perché diventano subito poligonali). Il telefono
  legge solo il risultato; gli originali restano nel repository ma non entrano nell'APK.
- **Ruote che sterzano anche quando il modello le ha tutte in un pezzo** (BMW M3 GTR, Supra, Camaro,
  Impala): il pezzo viene tagliato in quattro, uno per angolo dell'auto.
- **Menù**: le auto già viste restano in memoria e, mentre si guarda la prima, le altre del garage
  vengono lette in sottofondo una alla volta.
- **Rivali** (`scripts/car.gd`, `scripts/main.gd`): i 3 avversari guidano le auto del garage, tranne
  quella scelta dal giocatore.
- **Traffico** (`scripts/traffic.gd`): 9 auto dettagliate (Corvette 1969, due Camaro, Impala 1967,
  GMC Sierra, Defender 90, BMW E46, Mercedes 190E, Jeep), texture a 512 px; il corpo che urta è
  lungo quanto l'auto.
- **Via le auto low poly**: rgsdev, Kenney, KayKit e le auto low poly della libreria sono state tolte
  dal repository. McLaren, Porsche, Skyline "Brian", Raptor e RAM non sono più nel garage.
- Crediti e licenze dei 13 nuovi modelli in `assets/LICENSES.md`; sono tutti marchi reali e 6 sono
  non commerciali (elenco in [CREDITI.md](../CREDITI.md)).

**Verifica ed esito:** foto di confronto originale/alleggerita per ogni auto (corretti così un
fondale da showroom nel modello BMW, la Mercedes girata al contrario e le gomme troppo poligonali);
nel banco prova con OpenGL il primo disegno di un'auto del menù passa da circa 1,4-6 secondi a circa
0,6-1,7, e la preparazione da 50-350 a circa 10 millisecondi. Gara automatica completata in Montagna
con la Supra. Da provare sul telefono.

## v0.15 — Solo auto che si potrebbero vendere (6 novembre)

**Richiesta:** Stefano ha deciso di sostituire tutte le auto che non si potrebbero usare in un
gioco in vendita. Dopo una ricerca fatta in un altro filone di lavoro ha scelto le auto inventate
(senza marchi) e quelle di marchi reali con licenza commerciale, chiedendo per queste ultime di
"eliminare il marchio e modificare il nome", e di usarle per giocatore, avversari, traffico e polizia.

**Come è stato costruito:**
- **22 modelli CC BY** scaricati da Sketchfab, in `assets/cars_cc/`. In gioco ne entrano 20: la Muscle
  Car Concept ha porte e cofano aperti nel modello e la RX-7 ha una posa sbagliata nel file.
- **Garage di 14 auto**, guidate anche dai rivali (3 scelti a caso per gara tra quelle che il
  giocatore non ha preso): Phoenix 455 '71, Tiara GT '83 Tuned, Saba V12 '95 e Goblin V12 (inventate),
  e Kaze R-34, Nova SX '90, Shiro 13, Shiro 14, Petalo Roadster, Zenith Proto, Falco Turbo '75, Kraft
  Sport '87, Sakura GT '78, Sterrato Evo (marchi reali con nome inventato).
- **Polizia**: Illinois '90, Negotiator '80, Interceptor '01 e la berlina della v0.13.
- **Traffico di città**: Carter '98, Conquer '89 Pickup, Monarch '71, Ace '11, Sigil '07, un'ambulanza,
  un carro attrezzi, un camion LCT 3000 e un autobus, più le auto CC BY che c'erano già (Cruiser '67,
  Ranger 90, Kraft Berlina '98, Trail 4x4). Il corpo che urta ora ha la misura del mezzo: l'autobus
  è lungo 11 metri.
- **In archivio per dopo**: 15 mezzi della seconda ricerca (fuoristrada, SUV, pick-up, buggy) per
  giocatore e avversari, come chiesto non sono nella versione di prova.
- **Loghi**: il catalogo (`scripts/car_catalog.gd`) può nascondere pezzi o materiali di un modello;
  così sono spariti gli stemmi di Kraft Sport, Sterrato Evo, Monarch e Shiro 13, le targhe "NSX" e la
  scritta sul cofano della Ranger. I loghi dipinti dentro le texture (per esempio sulla Zenith Proto)
  restano: servirà modificare le immagini.
- **Memoria del menù**: con 14 auto il menù tiene in memoria solo quella in mostra, la precedente e la
  successiva.
- Le auto non utilizzabili sono fuori dal gioco e dall'APK e, su richiesta di Stefano, i loro file
  sono stati cancellati dal repository (circa 290 MB in meno; restano nella cronologia git).

**Verifica ed esito:** foto davanti/dietro di ogni auto preparata (corrette così tre auto montate al
contrario o fuori scala); gare automatiche sulla Costa e nel Deserto con la Falco Turbo. Da provare
sul telefono.

---

## v0.16 — Più fluido, asfalto a filo e senso di marcia (6 novembre)

**Richiesta:** provata la v0.15 sul telefono, Stefano ha segnalato quattro cose: il gioco andava di
nuovo "veramente tanto a scatti"; le auto che uscivano di strada saltavano o si ribaltavano per lo
scalino tra asfalto e terreno ("terrei l'asfalto alla stessa altezza del mondo"); andare contromano
non aveva conseguenze ("un label in rosso al centro dello schermo"); la Petalo Roadster fluttuava,
anche nel menù, "come se ci fosse un blocco invisibile" sotto.

**Come è stato costruito:**
- **Perché scattava:** fino alla v0.13.1 solo l'auto del giocatore era un modello dettagliato; dalla
  v0.14 lo sono anche i 3 avversari, la polizia e i 24 mezzi del traffico, tutti disegnati sempre al
  massimo dettaglio.
- **Versione leggera da lontano:** `tools/bake_cars.gd` prepara per ogni auto anche una copia di
  circa 4.000 triangoli, ruote comprese, in un solo pezzo. Oltre 25 metri dalla telecamera il gioco
  mostra quella, senza ombra (`visibility_range` di Godot). L'auto del giocatore resta sempre dettagliata.
- **Meno triangoli da vicino:** tetto di 45.000 triangoli per le auto del garage (prima 70.000),
  30.000 per la polizia e 18.000 per il traffico; la berlina della polizia scende da 95.000 a 48.000.
- **Asfalto a filo:** il terreno ai lati della strada ora è alla stessa altezza dell'asfalto e della
  ghiaia (prima 40 cm sotto; resta un margine di 3 cm, solo perché le due superfici non tremolino sullo
  schermo), così uscire di strada e rientrare non fa più da trampolino. Stefano ha chiesto "zero"
  dopo una prima prova a 10 cm.
- **Contromano:** se il giocatore va contro il senso della gara per un secondo e mezzo sopra i 30 km/h, al centro
  dello schermo lampeggia in rosso "SENSO DI MARCIA SBAGLIATO".
- **Petalo Roadster:** il modello aveva un pannello verticale invisibile (lo sfondo della vetrina
  dell'autore) alto più del doppio dell'auto, che la sollevava. Il catalogo ora lo nasconde.

**Verifica ed esito:** nella stessa scena di partenza in montagna (render senza GPU nel cloud) si
passa da 1,19 milioni di triangoli e 982 chiamate di disegno a 0,93 milioni e 810; la Petalo
appoggia a terra; l'avviso rosso compare (provato forzandolo). Nelle gare automatiche su Costa e Montagna è comparso
solo dopo due testacoda, per poco: la soglia è stata alzata a 1,5 secondi e 30 km/h. Da provare sul telefono.

---

## v0.17 — Il garage, la minimappa e la serranda (7 novembre)

![Il nuovo garage iniziale](immagini/v0.17-garage.jpg)

**Richiesta:** Stefano ha chiesto "diverse modifiche strutturali". Niente più menù iniziale: "il
giocatore si troverà ad entrare direttamente nel garage", con un'auto "bella in grande" al centro,
nome e caratteristiche sotto, due frecce ai lati per scegliere fra 3 modelli, un pulsante
"Seleziona" sopra ("una volta selezionata l'auto il giocatore non potrà più cambiare"), denaro e
reputazione in alto a destra, il pulsante della mappa in alto a sinistra e "Inizio gara" in basso a
destra, che porta alla prima gara sulla costa. In gara, "una piccola mappa interattiva" con una
freccia nera per il giocatore e tre rosse per gli avversari. E al posto della barra di caricamento,
un'immagine sua: il garage visto dal cofano, con la serranda che si apre man mano che il
caricamento avanza.

**Come è stato costruito:**
- **Garage** (`scripts/menu.gd`): lo sfondo è la sua immagine senza il cofano in primo piano;
  l'auto è un modello 3D che gira lentamente su un'ombra morbida, in una finestra larga quasi metà
  schermo. Le frecce (disegnate in codice) scorrono le 3 auto di partenza, per ora segnaposto
  (`CarCatalog.STARTER`). "Seleziona" chiede una conferma con un secondo tocco, poi l'auto è
  salvata sul telefono (`scripts/save_game.gd`, file `user://partita.cfg`), le frecce spariscono
  e si sblocca "Inizio gara". Denaro e reputazione si leggono dallo stesso file e per ora restano a
  0: nessuna gara li cambia ancora. La mappa mostra solo "arriverà presto".
- **Minimappa** (`scripts/minimap.gd`): in alto a sinistra, il percorso della gara visto dall'alto,
  con partenza verde e arrivo bianco; le frecce seguono posizione e direzione delle auto. Il
  percorso è disegnato una volta sola, ogni fotogramma si ridisegnano solo le 4 frecce.
- **Caricamento** (`scripts/hud.gd`): `tools/art/garage_images.py` ritaglia dall'immagine la
  serranda e la allunga ripetendo le sue lamelle, così da chiusa arriva fino a terra. Il
  caricamento la fa salire dal pavimento fino a dove è nell'immagine, con un breve scorrimento;
  il pavimento e il cofano si illuminano man mano che entra la luce. In alto il titolo, la
  percentuale e la fase.

![La serranda del caricamento a 0, 35, 65 e 94%](immagini/v0.17-caricamento.jpg)

![La minimappa in gara](immagini/v0.17-minimappa.jpg)

**Verifica ed esito:** screenshot del garage prima e dopo la scelta e una gara automatica sulla
costa con le immagini del caricamento e della minimappa (render senza GPU nel cloud). Da provare
sul telefono. Stefano l'ha provata sul PC: "lavora molto bene, soprattutto il caricamento della
partita. Ottima la mappa. E anche la selezione del veicolo." Le tre auto segnaposto restano.

---

## v0.18 — START, denaro e reputazione (7 novembre)

![La pagina d'attesa](immagini/v0.18-start.jpg)

**Richiesta:** dopo la prova della v0.17 sul PC, Stefano ha fissato le regole: si parte con 2.000
di denaro e se ne guadagnano 5.000 a ogni gara; la reputazione parte da zero, +1.000 a ogni
vittoria, +20 a ogni derapata, "in combo raddoppia la vincita se la successiva derapata arriva
entro 3 s", +100 per ogni inseguimento della polizia vinto. Poi: asfalto 10 cm sopra il terreno
("avevi ragione tu", a filo spesso il terreno lo copriva), tratteggio della traiettoria trasparente
al 50%, e una pagina d'attesa con una sua immagine e solo un pulsante START in basso al centro.

**Come è stato costruito:**
- **Pagina d'attesa** (`scripts/title.gd`, `scenes/title.tscn`): è la prima scena del gioco;
  l'immagine copre lo schermo e START, che pulsa piano, apre il garage.
- **Denaro** (`scripts/main.gd`, `scripts/save_game.gd`): 5.000 a ogni gara portata al traguardo,
  qualunque sia il piazzamento; niente se scade il tempo o se arriva l'arresto. Le partite salvate
  dalla v0.17 con 0 passano a 2.000.
- **Reputazione:** la derapata conta quando finisce, se è durata almeno mezzo secondo; quella dopo,
  se comincia entro 3 secondi, vale il doppio (20, 40, 80... fino a 320). Ogni guadagno compare per
  un attimo sotto il pulsante MENU ("Derapata x4 +80 REP"); il totale della gara è nella schermata
  finale ed è salvato anche se si esce o si riparte a metà.
- **Asfalto e traiettoria** (`scripts/mountain.gd`, vale per tutti i circuiti): terreno 10 cm sotto
  la strada, trattini della traiettoria con trasparenza al 50%.

**Verifica ed esito:** screenshot della pagina d'attesa e del garage con 2.000 di partenza, gara
automatica sulla costa con i guadagni di reputazione scritti nel registro. Stefano l'ha provata e ha
deciso che raddoppiare ogni derapata era troppo: la combo è stata rifatta nella v0.19.

---

## v0.19 — Il dealer (8 novembre)

![Il dealer](immagini/v0.19-dealer.jpg)

**Richiesta:** "la parte fondamentale è costruire il dealer, ovvero l'autoconcessionaria", con una
sua immagine come sfondo: le altre auto in vendita, la possibilità di cambiare colore "con un RGB
classico", e un menù di modifiche su sei punti (motore, centralina, scarico, nitro, freni,
sospensioni), cinque livelli ciascuno a pallini, con prezzi tali che portare tutto al massimo costi
circa il doppio dell'auto; le tre auto di partenza valgono 9.000. Nel garage il pulsante per il
dealer; finita la prima gara si torna al garage e la gara dopo è la città. E una nuova combo: ogni
derapata vale 20, alla quinta di fila il totale raddoppia, dalla sesta ognuna vale 30, alla decima
il totale triplica.

**Come è stato costruito:**
- **Dealer** (`scripts/dealer.gd`, `scenes/dealer.tscn`): le 14 auto del garage girano una alla volta
  sul piatto dello showroom, con le frecce, il prezzo e "COMPRA"; quelle già possedute mostrano
  "GUIDA QUESTA". Si caricano dal disco solo l'auto in vista e le due vicine.
- **Colore:** tre cursori R, G, B; l'auto cambia colore mentre si muovono. Il gioco tinge solo il
  materiale della carrozzeria (indicato per ogni auto in `scripts/car_catalog.gd`), così le
  carrozzerie con texture tengono i dettagli. "ORIGINALE" torna al colore del modello.
- **Elaborazioni** (`scripts/tuning.gd`): sei righe con cinque pallini e il prezzo del livello dopo.
  Ogni parte ha una quota un po' diversa del totale (fissa per ogni auto) e i livelli alti costano
  di più. In gara, ad esempio, il motore dà +4% di spinta per livello, i freni +6% di frenata.
- **Salvataggio** (`scripts/save_game.gd`): auto possedute, auto in uso, colori, livelli, prossima
  gara. Nel garage le frecce ora scorrono le auto possedute; quella in vista è quella che si guida.
- **Campagna:** Costa, Città, Deserto, Montagna, poi di nuovo dall'inizio; il pulsante del garage
  dice quale gara aspetta. Si passa alla successiva arrivando al traguardo.
- **Combo** (`scripts/main.gd`): dieci derapate di fila valgono 1.050 punti reputazione.

**Verifica ed esito:** la combo è stata provata a parte (20, 20, 20, 20, +120, 30, 30, 30, 30, +730);
ogni auto è stata dipinta di fucsia per controllare che il colore prenda la carrozzeria giusta (la
Goblin ha due gusci sovrapposti: la vernice viene spinta fuori di un soffio); gara automatica sulla
costa con l'auto verde e tre elaborazioni. Da provare su PC e telefono.

---

## v0.20 — Il dealer rifatto (8 novembre)

![Il dealer rifatto](immagini/v0.20-dealer.jpg)

**Richiesta:** dopo la prova su PC della v0.19, Stefano ha trovato l'auto "decentrata rispetto
alla piattaforma" e "molto piccola": da raddoppiare. Poi un pulsante per dividere le auto del
garage, quelle da comprare e le elaborazioni; sull'auto in uso il pulsante deve diventare "acquista
nuova"; la vendita delle auto (mai l'ultima), pagata il 50% al massimo con un po' di valore in più
per ogni elaborazione; 15 colori al posto dell'RGB; elaborazioni come grandi icone che scorrono di
lato, con i pallini "stage 1-5" e il prezzo, ogni stage più caro del precedente. E i pulsanti,
"veramente orribili": icone con scritte moderne, un po' graffiti, colori al neon, una bomboletta per
la verniciatura, chiave inglese e cacciavite incrociati per il tuning, una casa con la serranda per
il garage.

**Come è stato costruito:**
- **Auto sul piatto** (`scripts/dealer.gd`): la finestra 3D ora copre tutto lo schermo e la camera
  viene calcolata dalla posizione del piatto nell'immagine di Stefano. Lo sfondo copre lo schermo
  tenendo le proporzioni, quindi il gioco rifà lo stesso conto (scala e ritaglio) e mette il centro
  dell'auto sul centro del piatto, lunga quasi quanto il piatto, su qualunque schermo (PC 16:9 o
  telefono 20:9). Camera leggermente dall'alto (7°) come la foto, obiettivo più "lungo" per non
  deformare l'auto.
- **Tre sezioni** in alto: LE MIE AUTO, IN VENDITA, TUNING. Le frecce scorrono solo le auto della
  sezione. Sull'auto in uso il pulsante centrale dice "ACQUISTA NUOVA" e porta alle auto in vendita;
  sulle altre auto possedute dice "GUIDA QUESTA"; tra quelle in vendita "COMPRA".
- **Vendita:** il pulsante VENDI compare solo con almeno due auto e chiede conferma al primo tocco.
  La richiesta era ambigua (50% più 0,2% per stage, ma "al massimo il 50%"); scelta: il 44% del
  prezzo più lo 0,2% per ogni stage montato, così un'auto con tutto a stage 5 (30 stage) arriva
  esattamente al 50%. Colore e tuning dell'auto venduta spariscono con lei.
- **Verniciatura:** 15 colori (dal bianco al nero, rossi, arancio, giallo, verdi, azzurri, blu,
  viola, rosa) e ORIGINALE.
- **Tuning a schede:** sei schede grandi, ognuna con la sua icona, il nome, cosa fa, i cinque
  pallini "stage 1-5" e il prezzo dello stage dopo; scorrono di lato. I prezzi ora salgono per
  forza a ogni stage (almeno 50 $ in più), anche dopo l'arrotondamento.
- **Stile neon** (`scripts/neon.gd`): icone disegnate nel codice come tubi al neon (casa con
  serranda, bomboletta, chiave e cacciavite, motore, centralina, scarico, bombola nitro, disco del
  freno, molla), pulsanti scuri con il bordo luminoso, scritte nel font Permanent Marker (stile
  pennarello, licenza Apache 2.0, `assets/fonts/`).

**Verifica ed esito:** screenshot del dealer in 16:9 e in 20:9 in tutte le sezioni; prova a parte di
vendita (l'ultima auto non si vende, vendendo quella in uso si passa all'altra) e dei prezzi degli
stage (nessuno stage costa meno o uguale al precedente, su tutte le 14 auto). Da provare su PC e
telefono.

---

## v0.20.1 — Pastello, catalogo e ombra (8 novembre)

![Il dealer della v0.20.1](immagini/v0.20.1-dealer.jpg)

**Richiesta:** dopo la prova su PC della v0.20, Stefano ha trovato il neon troppo forte: "teniamo un
colore pastello". Per il tuning ha chiesto una sola scheda in basso a destra, con due frecce per
sfogliare i pezzi "come se stessimo sfogliando un catalogo". E ha notato che l'auto sembrava
"appiccicata" sulla foto: niente ombre, quasi rialzata dietro.

**Come è stato costruito:**
- **Pastello** (`scripts/neon.gd`): stessi disegni e stesso font, ma colori tenui, nessun alone;
  icone e scritte hanno un bordo scuro per leggersi su qualunque sfondo.
- **Catalogo del tuning** (`scripts/dealer.gd`): una scheda (icona, nome, cosa fa, pallini stage
  1-5, prezzo, "1 / 6") con le frecce ai lati; l'auto resta sul piatto, più piccola e spostata a
  sinistra.
- **Auto appoggiata:** il modello viene abbassato finché le gomme toccano il piatto (prima ogni
  auto stava all'altezza del suo punto d'origine). Sotto l'auto c'è un'ombra morbida che gira con
  lei (prima disegnata in 2D, dalla v0.20.2 sostituita dal pavimento 3D).

**Verifica ed esito:** screenshot di tutte le sezioni. È un rimedio: per un'integrazione vera con
riflessi e luci coerenti serve uno showroom costruito in 3D. Da provare su PC.

---

## v0.20.2 — Il pavimento 3D dello showroom (8 novembre)

![Lo showroom con il pavimento 3D](immagini/v0.20.2-dealer.jpg)

**Richiesta:** l'auto della v0.20.1 sembrava ancora appoggiata sopra una foto. Tra tre strade
(pavimento 3D con la foto sullo sfondo, showroom tutto in 3D, lasciare così) Stefano ha scelto la
prima.

**Come è stato costruito** (`scripts/dealer.gd`):
- **Pavimento invisibile ma vero:** un piano 3D all'altezza del piatto, con uno shader che mostra
  in ogni punto esattamente il pixel della foto che c'è dietro (stesso conto di scala e ritaglio
  della camera). Non si vede come oggetto separato, ma essendo 3D riceve luci e ombre.
- **Ombra vera:** una luce che arriva dalla porta aperta, alle spalle del piatto, proietta l'ombra
  dell'auto verso chi guarda; le altre luci illuminano solo l'auto, così il pavimento resta del
  colore della foto. Sotto l'auto, una zona più scura che gira con lei la "appoggia" a terra.
- **Riflesso:** una copia capovolta dell'auto sotto il pavimento; il pavimento la lascia
  intravedere solo vicino all'auto, come sul cemento lucido della foto.
- Il tonemapping della scena del dealer è lineare, perché il pavimento deve restituire i colori
  della foto senza cambiarli.

**Verifica ed esito:** screenshot in 16:9 e 20:9 (il pavimento combacia con la foto, nessuna
cucitura visibile). Costo sul telefono: una copia in più dell'auto e una mappa d'ombra, solo in
questa schermata. Da provare su PC e telefono.

---

## v0.20.3 — Colori accesi, tuning sopra l'auto (8 novembre)

![Il tuning sopra l'auto](immagini/v0.20.3-tuning.jpg)

**Richiesta:** il catalogo del tuning va bene, ma l'auto non va rimpicciolita né spostata: la
scheda si mette sopra l'auto, un po' trasparente. E i pastello sono "troppo sciapi": rosso acceso
al posto del rosa, giallo limone, verde acceso, blu elettrico al posto dell'azzurro.

**Come è stato costruito:** in TUNING l'auto resta grande al centro del piatto e la scheda le sta
sopra con lo sfondo più trasparente; i colori di pulsanti, icone e scritte (`scripts/neon.gd`)
sono ora rosso fuoco, giallo limone, verde acceso, blu elettrico e arancio.

**Verifica ed esito:** screenshot delle sezioni. Da provare su PC.

---

## v0.20.4 — Pulsanti come la mappa, auto ferma, tuning che si sente (8 novembre)

![Il dealer della v0.20.4](immagini/v0.20.4-dealer.jpg)

**Richiesta:** Stefano ha provato la v0.20.3: niente riquadro scuro né bordo colorato sui
pulsanti, solo icona e scritta; e tutti i pulsanti, anche quelli del garage ("DEALER" e "INIZIO
GARA" erano "orribili"), allo stesso livello della piccola icona della mappa, la sua preferita.
L'auto non deve più girare da sola: ferma quasi di lato, verso il giocatore, e si gira col dito o
col mouse. Nel dealer si deve poter passare da un'auto all'altra anche nel tuning. E il tuning si
sentiva poco: "+4% di spinta per livello", da triplicare.

**Come è stato costruito:**
- **Figure colorate** (`scripts/neon.gd`): ogni icona è un piccolo disegno piatto a colori pieni
  con il contorno scuro, come la mappa: casa con la serranda, bomboletta, chiave inglese e
  cacciavite, auto, cartellino del prezzo, banconota, negozio con la tenda a strisce, bandiera a
  scacchi, chiave, spunta, motore, centralina, marmitta, bombola del nitro, disco del freno, molla.
  Il pulsante è solo figura e scritta; premuto si rimpicciolisce un attimo, la scheda scelta è
  sottolineata.
- **Garage** (`scripts/menu.gd`): SELEZIONA, DEALER (negozio) e INIZIO GARA (bandiera, con sotto il
  nome della gara) nello stesso stile.
- **Auto ferma:** dealer e garage mostrano l'auto quasi di lato con il muso un po' verso chi
  guarda; trascinando sullo schermo la si gira. Nel garage il trascinamento prima cambiava auto:
  ora per quello ci sono solo le frecce.
- **Tuning:** nella sezione TUNING compaiono due frecce accanto al nome per cambiare auto senza
  uscire. Effetti triplicati (`scripts/tuning.gd`): motore +12% di spinta per stage, centralina
  +6% e +4,5% di velocità massima, scarico +6% e +3%, nitro +18% di forza e +24% di durata, freni
  +18%, sospensioni +7,5% di aderenza.

**Verifica ed esito:** screenshot di garage e dealer; due gare automatiche sulla costa con la
stessa auto (Kaze R-34), di serie e con tutto a stage 5. Dopo 5 secondi di gara 59 contro 84
km/h, dopo 7 secondi 104 contro 164 km/h; i primi tre checkpoint arrivano a 11,7 / 22,7 / 29,5 s
di serie e a 10,3 / 20,0 / 27,9 s elaborata, nonostante il pilota automatico faccia più fatica a
tenerla (un salto con l'auto di traverso alla terza curva). Da provare su PC.

---

## v0.21 — Ambienti più pieni (8 novembre)

![La costa con le nuove case, palme e pali della luce](immagini/v0.21-costa.jpg)

**Richiesta:** usare i modelli d'ambiente appena scaricati (114, tutti vendibili: CC BY 4.0 o
CC0) per "migliorare la grafica dell'ambiente": la vegetazione tutta, "per riempire parecchio";
del resto una buona parte, ma senza doppioni ("abbiamo tre tipi di cassonetto... ne utilizziamo
uno solo"). Pali della luce sì; il ponte ad arco più avanti, quando ci sarà una mappa 3D completa.
Studiare i pezzi di strada (incrocio, strada in collina, strada con parcheggio). Poi, dopo la
prova della v0.20.3: i neon della città "sono veramente troppi... anche più che dimezzare".

**Come è stato costruito:**
- **51 modelli scelti** (`assets/scenery/env/`): tutta la vegetazione e le rocce (17 file), un
  solo modello per ogni tipo doppio (un cassonetto, un sacco, una cassetta postale, un parchimetro,
  una recinzione, un lampione, un container...), case americane, palazzi di mattoni, una fila di
  edifici da paese con la tavola calda, distributori, magazzini, pali della luce. Esclusi i
  doppioni, gli oggetti con marchi veri (una Coca-Cola dipinta, la benzina "Flying A") e le
  insegne in cinese. Elenco completo con autori e licenze in `assets/LICENSES.md`.
- **Alleggeriti per il telefono** prima di entrare nel progetto: texture ridotte (256-1024 px,
  JPEG quando non serve la trasparenza) e compresse a 512 px; i modelli più pesanti semplificati
  (un cespuglino da 27.000 triangoli ne ha ora 1.400, le rocce scansionate da 84.000 a 16.000).
  La libreria da 920 MB è diventata 65 MB.
- **Un "kit" per ogni circuito** in `scripts/roadside.gd`: una lista di modelli con quante copie,
  quanto grandi e a che distanza dalla strada. Lo script li sparge lungo il tracciato solo dove
  c'è posto (non sull'asfalto, non in mare, non addosso a case e alberi già presenti), gira le
  case verso la strada e le appoggia sul terreno in piano. Montagna: boschi, cespugli, rocce, una
  baita, una fattoria, tavoli da picnic. Costa: palme, case di legno con le cassette postali,
  lampioni, cabine telefoniche. Deserto: rocce e erba secca, edifici di paese, pompe di benzina,
  copertoni e bidoni. Città: cassonetti, parchimetri, cabine e centraline sui marciapiedi, cortili
  con container e magazzini, 7 palazzi nuovi tra quelli delle vie.
- **Pali della luce veri**: il modello ha palo e cavi insieme; il gioco li separa e tende i cavi
  da un palo al successivo, seguendo le curve e le salite.
- **Cartelli americani** (limite 55, Route 66, SLOW, strada tortuosa) al posto di quelli europei.
- **Prestazioni:** le copie sono disegnate a gruppi (MultiMesh) per zone di 128 m, così le zone
  lontane spariscono; cespugli e oggetti piccoli si vedono fino a 80-100 m e non fanno ombra.
- **Città:** neon delle facciate ridotti a circa un terzo (`scripts/night_city.gd`).

**Verifica ed esito:** screenshot dei quattro circuiti e autotest di gara in tutti e quattro.
Misurato sul PC di sviluppo (rendering software, quindi solo i conteggi valgono, non gli FPS),
nello stesso istante dopo la partenza: triangoli disegnati +13-22% e draw call +3-11% rispetto
alla v0.20.3. Stefano l'ha provata: sul PC "lavora tutto molto bene", sul telefono invece
scattava molto (vedi v0.22).

**I pezzi di strada (studio, non ancora nel gioco):** incrocio, incrocio in collina e strada con
parcheggio sono "piastrelle" fisse di 35-84 m con strade larghe circa 7 m (le nostre sono 12 m).
Per guidarci sopra servono: una collisione ricavata dall'asfalto del modello, un comando nella
mappa del circuito (es. `INCROCIO`) che faccia passare la nostra strada esattamente dentro la
piastrella e in piano, e la scala adattata alla nostra carreggiata. Proposta da approvare.

## v0.22 — Telefono leggero e guida sistemata (8 novembre)

**Richiesta:** dopo la prova della v0.21 Stefano scrive che sul PC "lavora tutto molto bene", ma
sul telefono ci sono "grossissimi problemi di lag... bisogna trovare il modo di alleggerire il
tutto, ma veramente, veramente tanto". E sulla guida: il freno "non lavora minimamente" (provato
con tre auto), il freno a mano "manda l'auto completamente fuori controllo", il nitro "sembra non
dare praticamente niente", negli scontri l'auto "vola per diversi metri" ("darei più peso, nel
senso di chili, più gravità"), e il rientro in pista "9 volte su 10 ci rimette nel senso sbagliato
di marcia".

**Come è stato costruito:**
- **Un profilo grafico solo per il telefono** (`scripts/perf.gd`); il PC resta com'era.
  - Il 3D viene calcolato al 62% della risoluzione e poi allargato: meno del 40% dei pixel.
    Pulsanti e scritte restano nitidi.
  - Niente antialiasing e niente bagliore (glow): il bagliore sfoca tutto lo schermo più volte
    a ogni fotogramma.
  - L'ombra del sole è una sola mappa invece di due, fino a 45 m dalla telecamera.
  - Si vede fino a metà distanza, e una nebbia nasconde il taglio.
  - Alberi, erba, rocce, case e oggetti a bordo strada sono la metà e spariscono prima.
  - Le auto del traffico sono 12 invece di 24 (ognuna è un corpo fisico con quattro ruote
    simulate).
  - Di giorno il faro dell'auto è spento. Ogni luce costringe il telefono a ridisegnare una
    seconda volta ciò che illumina, quindi in città le luci dei lampioni sono 3 invece di 8.
  - Per provarlo sul PC basta avviare il gioco con `--mobile`.
- **Freno** (`scripts/car.gd`): le gomme dividono la loro aderenza tra frenare e curvare, così in
  curva o con un po' di sbandata il pedale non frenava quasi niente. Ora i freni sono più forti
  del 20% e c'è un aiuto arcade di 9 m/s² che frena sempre.
- **Freno a mano**: il posteriore tiene il 65% dell'aderenza invece del 43%, frena di meno e
  l'aiuto allo sterzo resta attivo, quindi l'auto scivola di traverso senza girarsi.
- **Nitro**: velocità massima +30% invece di +20%, motore 2,6 volte più forte invece di 1,8, e
  una spinta in più che non dipende dalla marcia. Il tuning del nitro ora dà davvero +18% per
  stage, come scritto nel dealer.
- **Peso**: le auto pesano 1.800 kg invece di 1.200. Motore, freni e sospensioni sono cresciuti
  in proporzione, quindi la guida non cambia, ma il traffico la sposta molto meno. In più:
  - negli urti tra auto la spinta verso l'alto e il ribaltamento sono limitati;
  - mentre l'auto sale in aria c'è quasi una gravità in più.
- **Rientro in pista**: il gioco girava l'auto nel verso in cui puntava quando era uscita
  (spesso girata dopo un testacoda). Ora la mette nel verso della gara, verso il prossimo
  checkpoint (`scripts/main.gd`).

**Verifica ed esito:**
- **Prestazioni**, misurate sul PC di sviluppo con il profilo telefono, nelle stesse
  inquadrature della stessa gara automatica:

  | Circuito | Triangoli | Chiamate di disegno |
  |---|---|---|
  | Montagna | −37% | −29% |
  | Costa | −39% | −32% |
  | Deserto | −30% | −27% |
  | Città di notte | −25% | −21% |

  Il rendering lì è software, quindi gli FPS del PC non dicono niente sul telefono.
- **Banco prova** a 30, 60 e 120 tick, con risultati uguali a ogni frequenza:
  - frenata da 144 km/h in 33 m invece di 63 m;
  - derapata col freno a mano a 38° invece di 84° (testacoda), con uscita a 95 km/h invece
    di 38;
  - col nitro, 146 km/h dopo 3 s invece di 91;
  - salti dalle rampe più corti del 25%;
  - curve, accelerazione e velocità massima invariate.
- **Autotest:** 12 gare del pilota automatico, 3 per circuito. 9 arrivano al traguardo; le
  altre 3 finiscono con un arresto o con il tempo scaduto dopo un incidente nel traffico. Due di
  questi stessi casi finiscono male anche con la guida della v0.21. Il gioco va provato sul
  Galaxy A51.

---

## v0.22.1 — Il set di icone di Stefano (8 novembre)

![Il dealer con le icone del set](immagini/v0.22.1-icone.jpg)

**Richiesta:** Stefano ha preparato un pacchetto di 50 icone SVG per il gioco ("Nitro UI Icon
Pack v1": linee argento metallizzate con un accento blu, ambra, rosso o verde, sfondo
trasparente) e ha chiesto di usarlo come set d'interfaccia di garage e dealer.

**Come è stato costruito:**
- Le 18 icone che servono sono in `assets/ui/icons/` (importate al doppio della risoluzione, con
  mipmap, così restano nitide su ogni schermo); le altre 32 restano nel pacchetto per i menù futuri.
- `Neon.draw_icon` usa l'icona del set quando ne esiste una con quel nome; i sei pezzi del tuning
  (motore, centralina, ...), che il set non ha, tengono i disegni della v0.20.4.
- Garage: MAPPA, DEALER, INIZIO GARA, SELEZIONA / LA TUA AUTO. Dealer: GARAGE, LE MIE AUTO,
  IN VENDITA, TUNING, VERNICIATURA, COMPRA / ACQUISTA NUOVA, GUIDA QUESTA, VENDI, ORIGINALE, OK e il
  pulsante dello stage. Frecce (precedente / successiva) e pannelli di soldi e reputazione presi
  dal set. Le scritte usano i quattro colori d'accento del pacchetto.
- Il bagliore delle icone (un filtro SVG) non viene letto da Godot: restano linee e colori.

**Verifica ed esito:** screenshot di garage e dealer in tutte le sezioni. Da provare su PC.

---

## v0.22.2 — Le icone giuste, ritagliate dal foglio di Stefano (8 novembre)

![Il dealer con le icone del foglio](immagini/v0.22.2-icone.jpg)

**Richiesta:** subito dopo la v0.22.1 Stefano si è accorto che il pacchetto SVG non era quello
giusto e l'ha ritirato. Al suo posto ha mandato un'immagine con 50 icone lucide in stile racing
(garage, dealer, bandiera a scacchi, mappa, auto, cartellino del prezzo, chiave e cacciavite,
bomboletta, monete, stella, carrello, frecce...) e ha chiesto di ricavare da lì le icone di garage
e dealer.

**Come è stato costruito:**
- Le 17 icone necessarie sono state ritagliate dal foglio con uno script: lo sfondo scuro
  attorno a ogni icona diventa trasparente partendo dai bordi, si tolgono i frammenti delle
  targhette con le scritte e ogni icona viene centrata in un quadrato di 256 pixel.
- I file SVG della v0.22.1 sono stati tolti; `Neon` ora carica `assets/ui/icons/<nome>.png`.
  Stessi nomi e stessi pulsanti di prima, quindi garage e dealer non cambiano nel codice.
- Le icone sono a colori pieni e non vengono più tinte: VENDI usa le monete, lo stage del tuning il "+".
- I sei pezzi del tuning tengono ancora i disegni della v0.20.4, perché il foglio non li ha.

**Verifica ed esito:** screenshot di garage, dealer e tuning. Da provare su PC e telefono.

## v0.23 — La prima gara su un mondo generato (9 novembre)

![La gara sull'isola generata](immagini/v0.23-isola.jpg)

**Richiesta:** provare il mondo 3D fatto con gli strumenti in "una gara vera di Nitro". Stefano l'ha
provata sul PC e si è detto soddisfatto, e ha chiesto di pubblicare tutto.

**Come è stato costruito:** terreno, strada, due villaggi con le loro vie, alberi, rocce, arredi e
collisioni arrivano da un unico file, `assets/worlds/isola_gara.scn`, creato fuori dal gioco con
gli strumenti privati UPTG e UPRG: dentro il gioco non c'è il loro codice. `scripts/baked_world.gd`
è un circuito come gli altri (`Track`): apre il file, legge il percorso della strada e da lì ricava
partenza, checkpoint, percorso dei rivali, traffico, polizia e rientro in pista. Il mondo non è
ancora nella campagna: si avvia con `--level=isola`.

**Verifica ed esito:** gare complete con il pilota automatico, rivali, traffico e polizia, in
headless, in Vulkan e in OpenGL con il profilo del telefono. Stefano l'ha guidata sul PC e ne è
soddisfatto. Il telefono vero non è stato provato: con il profilo telefono il PC disegna circa un
milione di triangoli, quasi il doppio di Costa, e il file aggiunge 45 MB. I modelli sono elencati
in [`assets/LICENSES.md`](../assets/LICENSES.md).

## v0.24 — Un mondo cinque volte più grande, a tessere (10 novembre)

![L'isola x5](immagini/v0.24-isola-x5.jpg)

**Richiesta:** il progetto è un unico grande mondo con quattro zone, e l'isola deve essere almeno
cinque volte più grande. Prima di costruire i contenuti, Stefano ha voluto sapere se il telefono regge.

**Come è stato costruito:** gli strumenti tagliano il terreno in 80 tessere da 320 m, ognuna con
una versione dettagliata, una leggera per la distanza e la sua collisione
(`assets/worlds/isola_x5/`). `scripts/tiled_world.gd` le legge in sottofondo attorno alla
telecamera: 25 sul telefono, 49 sul PC. La strada di gara è di 5,4 km e, su richiesta di Stefano
dopo la prima prova, sale e scende meno: pendenza massima 5%. Le tre auto della polizia ora si
preparano durante il caricamento (`scripts/main.gd`): crearne una in piena gara costava 50 ms sul PC,
e sul telefono diventava un lag di qualche istante dopo uno scontro o un salto, cioè quando sale
l'allerta.

**Verifica ed esito:** sul Galaxy A51 Stefano ha misurato 37-42 FPS, minimo 26-33 e 200-230 mila
triangoli, contro i 910 mila dell'isola piccola. Ha giudicato la prova superata a pieni voti, a
parte il lag dopo scontri e salti, ora corretto ma non ancora riprovato sul telefono. Sul PC, con
il profilo telefono, non restano frame lenti quando arriva la polizia.

## v0.25 — L'isola grande prende colore (11 novembre)

![L'isola x5 con alberi e asfalto](immagini/v0.25-isola-x5.jpg)

**Richiesta:** dopo la prova della v0.24 sull'A51, "superata magnificamente", Stefano ha dato il
via alla tappa 2: texture, case, alberi e oggetti nel mondo grande.

**Come è stato costruito:** il terreno delle tessere usa lo stesso shader dei circuiti fatti a mano
(`shaders/terrain.gdshader`): erba, roccia sui pendii, sabbia sulle spiagge e ghiaia a bordo
strada, che gli strumenti segnano nel colore rosso dei vertici. Il mare è quello di Costa e la strada
ha l'asfalto di Città. Due villaggi con le loro vie e circa 6.100 tra alberi, cespugli, rocce e
arredi arrivano dagli strumenti, che ora preparano anche fino a sei versioni leggere di ogni modello:
il gioco usa da sola quella giusta per la distanza. Durante il caricamento compaiono per un attimo
fumo, fiamma del nitro e anello del checkpoint, per preparare la loro grafica prima della gara.

**Verifica ed esito:** gara completa sul PC con il profilo telefono, 240-470 mila triangoli e
300-490 chiamate di disegno, sotto i picchi di Costa. Il telefono non è ancora stato provato.

## v0.26 — Costa entra nel mondo unico (11 novembre)

![Costa sull'isola grande](immagini/v0.26-costa-x5.jpg)

**Richiesta:** tappa 3 del mondo unico, la prima zona completa. Stefano ha scelto di partire da Costa.

**Come è stato costruito:** il percorso è quello del circuito Costa, letto dalla sua mappa di testo
(`tracks/costa.txt`) e portato sulla costa ovest dell'isola grande, con il mare dal lato giusto.
Gli strumenti ora sanno fare strade ad anello chiuso: la gara è un giro, e il traguardo è la
partenza. Una strada con due incroci collega Costa all'anello principale, e accanto c'è un villaggio
con le sue vie. Nel gioco, `scripts/tiled_world.gd` sceglie quale strada del mondo è la gara (la
gara si chiama COSTA X5), e il cronometro calcola i tempi dalle curve, con 5 secondi in più per la
partenza da fermi.

**Verifica ed esito:** tre gare complete con il pilota automatico (1:07-1:26) e due sull'anello
principale. Con il profilo telefono il PC disegna 200-490 mila triangoli. Il telefono non è ancora
stato provato.

---

## Solo PC — addio alla versione Android (22 novembre)

**Richiesta:** dopo alcuni giorni di prove con Unreal Engine (troppo pesante per il suo PC),
Stefano ha deciso di restare su Godot e di fare il gioco **solo per PC**: il telefono era troppo
limitante per il progetto. La versione Android va tolta del tutto.

**Cosa è cambiato:** via il preset di esportazione Android (al suo posto "Windows Desktop", che crea
`build/NitroUnderground.exe`), il workflow che pubblicava l'APK di prova e lo script
`tools/build_android.sh`. Dalle impostazioni del progetto sono uscite le voci solo per il telefono
(renderer OpenGL per Android, compressione texture ETC2/ASTC, orientamento dello schermo, tasto
Indietro). Il gioco non gestisce più il tasto Indietro di Android; la gara va in pausa quando la
finestra perde il fuoco. Il profilo leggero nato per il telefono resta, ma si accende solo a mano
sul PC con `-- --mobile`. I comandi a schermo restano usabili col mouse, insieme alla tastiera.

**Verifica ed esito:** il progetto è stato aperto con Godot 4.7.2 e la gara è partita in prova
automatica (dettagli nella pull request). L'eseguibile Windows non è ancora stato esportato: servono i
template di esportazione di Godot.

---

## v0.27 — Comandi da PC e quattro telecamere (22 novembre)

![La vista dall'abitacolo](immagini/v0.27-abitacolo.jpg)

**Richiesta:** ora che il gioco è solo per PC, Stefano ha chiesto di togliere subito i pulsanti
touch, di guidare con **WASD** (Spazio freno a mano, **Shift sinistro** nitro) e di usare le
**quattro frecce per la telecamera**: destra e sinistra per guardare di lato, con la camera che torna
dietro al rilascio; su e giù per avvicinarla all'auto in più passi, fino al cofano e, se possibile,
al posto di guida. Il gioco deve partire **a schermo intero**.

**Come è stato costruito:**
- Via i sei pulsanti a esagono disegnati in SVG (`scripts/hud.gd`): durante la gara resta il
  cruscotto. Il pulsante MENU resta, cliccabile col mouse.
- I tasti sono letti per posizione fisica (`scripts/main.gd`, `_setup_input`), così WASD resta al
  suo posto anche con tastiere non italiane. Shift vale solo quello di sinistra.
- **Quattro viste** con ↑ e ↓, annunciate a schermo: base (quella di sempre), ravvicinata, cofano e
  abitacolo. Cofano e abitacolo sono agganciate all'auto e si piazzano misurando il modello
  dell'auto del giocatore, quindi l'occhio cade nel punto giusto su ogni modello. Dal posto di guida
  si spegne la luce colorata sotto l'auto, che altrimenti illuminava di rosa l'interno.
- ← e → tenute premute girano la vista di circa 80° verso quel lato, con un movimento morbido; al
  rilascio torna dietro.
- Schermo intero di default (`project.godot`, `window/size/mode`).

**Verifica ed esito:** gara completa col pilota automatico in Godot 4.7.2 a schermo intero
(1920×1080): 1° posto in 1:58.6, nessun errore. Foto di tutte e quattro le viste e dello sguardo
laterale. Primo eseguibile Windows esportato (template ufficiali di Godot 4.7.2) e provato con una
gara automatica completa. Stefano non l'ha ancora provato con la tastiera.

Stefano l'ha provata: "le prove hanno dato buoni risultati", mancava un pulsante per uscire.

## v0.28 — ABS e TCS, EXIT, partita nuova e tutte le auto al Dealer (22 novembre)

![ABS e TCS al lavoro](immagini/v0.28-abs-tcs.jpg)

**Richiesta:** un pulsante **EXIT**; sistemare la tenuta di strada con **ABS e TCS** "per aiutare il
giocatore a mantenere l'auto in strada e a non sbandare, cosa che succede abbastanza spesso ad alte
velocità", con un piccolo menù in basso a destra ("R - ABS", "T - TCS": rosso se inseriti, nero
trasparente se no) e, per le prime prove, le correzioni dei due sistemi ben visibili **mentre**
intervengono. Poi azzerare tutti i risultati e ripartire da capo, e trovare al Dealer **tutte** le
auto del progetto, per fare una cernita.

**Come è stato costruito:**
- **EXIT** sulla pagina iniziale, nel garage (accanto alla mappa) e nel pannello di pausa della
  gara, che prima salva quanto guadagnato.
- **Prima la misura**: nuove manovre nel banco prova (`tests/physics_bench.gd --handling`): a 180 km/h
  un colpo di sterzo da tastiera faceva scivolare il retrotreno di 20-26° su tutte e cinque le auto
  provate. La causa: l'aiuto alla rotazione chiedeva all'auto di girare molto più in fretta di quanto
  le gomme permettano a quella velocità.
- **TCS e ABS** (`scripts/car.gd`): il TCS limita la rotazione a quella che l'aderenza può dare,
  toglie gas e raddrizza il muso se l'auto scivola, e non dà alle ruote motrici più spinta di quella
  che resta dopo la curva; l'ABS fa lo stesso in frenata e lascia alla gomma la presa per sterzare.
  Il freno a mano spegne la stabilità per un attimo: la derapata voluta (e la sua reputazione) resta.
  Con gli aiuti spenti l'auto guida esattamente come nella v0.27. Dettagli e numeri in
  [TECNICO.md](TECNICO.md#3-fisica-dellauto).
- **Spia di intervento** (`scripts/aid_panel.gd`): i due tasti in basso a destra; quando un aiuto
  corregge, il suo tasto lampeggia in ambra come una spia del cruscotto, la barra sotto mostra quanto
  sta lavorando, un contatore conta gli interventi della gara e accanto al cruscotto si accende una
  scritta ambra "ABS" / "TCS". La scelta R/T resta salvata.
- **Partita nuova** (`scripts/save_game.gd`): al primo avvio della v0.28 il vecchio salvataggio viene
  copiato a parte (`partita-prima-del-riavvio-1.cfg`, niente viene cancellato) e si riparte dal garage
  con 2.000 $ e reputazione 0.
- **Dealer con 51 auto** (`scripts/car_catalog.gd`, `scripts/dealer.gd`): le 14 del garage, 20 nuove
  dalla cartella delle auto scaricate da Stefano, 13 del traffico e 4 della polizia. Le 20 nuove sono
  preparate da `tools/bake_cars.gd` (girate, riscalate, comprese quelle salvate in centimetri, e
  alleggerite) e nel repository c'è solo la versione leggera; al Dealer si caricano una alla volta,
  quando sono in vetrina. Tutte CC BY 4.0; quelle di marchi reali hanno un nome inventato (elenco in
  `assets/LICENSES.md`).

**Verifica ed esito:** banco prova a 30, 60 e 120 tick con aiuti spenti e accesi (5 auto per le
manovre nuove); quattro gare complete col pilota automatico in Godot 4.7.2 (Costa, Montagna, Città,
Deserto, tutte al 1° posto, nessun errore, da 44 a 57 interventi degli aiuti nelle gare in cui li
ho contati) e una gara
completa con l'eseguibile Windows esportato; prova dei tre pulsanti EXIT; prova dell'azzeramento su
una copia del salvataggio; foto al Dealer di tutte le 20 auto nuove. Stefano non l'ha ancora provata.

## v0.29 — Avversari più bravi e traffico più educato (22 novembre)

**Richiesta:** «il pilota della auto che parte in quarta posizione ogni singola gara alla partenza
si butta contro l'auto del giocatore e la spinge verso destra [...] anche durante tutta la gara le
auto dei concorrenti non sembrano dei gran piloti, diamogli più intelligenza, e anche al traffico,
che cercherà per quanto possibile anche di evitare scontri con le auto in gara. E va diminuita la
densità di traffico almeno del 20% o anche 25%.»

**Come è stato costruito:**
- **La causa dell'urto in partenza** (`scripts/main.gd`, `scripts/car.gd`): in griglia il rivale
  dietro a sinistra, accanto al giocatore, aveva come "sua" linea di corsa un punto 1,6 m a destra
  della traiettoria ideale. Al verde puntava subito lì, cioè attraverso la corsia del giocatore, e
  i rivali guardavano solo le auto davanti, non quelle affiancate. Ora ogni rivale ha la linea dal
  lato in cui parte e per i primi 6 secondi resta nella sua corsia di griglia, poi scivola piano
  sulla sua linea.
- **Spazio a chi è affiancato** (`_keep_side_gap`): un rivale non si sposta mai verso un'auto che gli
  corre accanto se resterebbero meno di 3,3 m tra i centri; se è già troppo vicino si allontana di
  un metro e, se non è davanti, alza il piede invece di appoggiarsi all'altra auto.
- **Frenata dosata e sbandate** (`_steer_towards`, `_catch_slide`): prima delle curve i rivali
  alzano il piede appena sotto la velocità consigliata e frenano tanto quanto sono sopra, invece di
  inchiodare; quando il posteriore scappa controsterzano e danno gas con dolcezza.
- **Niente più ingorghi** (`_avoid_traffic`): dietro un'auto ferma i tre rivali si toglievano a
  vicenda lo spazio per sorpassare (bastava un'auto entro 12 m) e restavano lì fermi finché il gioco
  non li spostava. Ora conta solo un'auto davanti sulla linea di sorpasso.
- **Traffico che si sposta** (`scripts/traffic.gd`, `_update_yield`): ogni auto civile calcola se
  un'auto in gara le passerà a meno di 3,4 m nei prossimi 2,5 secondi; se sì si sposta di 1,4 m dal
  lato opposto (verso il bordo strada se arriva dritta) e, se arriva contromano, rallenta.
- **Traffico −25%**: da 24 a 18 auto (`TRAFFIC_CARS`), da 12 a 9 nella modalità leggera.
- Il costo per frame è piccolo: ogni auto guarda solo le 4-8 auto in gara, e ci sono 6 corpi
  fisici del traffico in meno da simulare.

**Verifica ed esito:** la gara automatica ora conta i contatti (`--autotest`, riga `CONTACTS`), e
per la partenza il pilota automatico tiene la sua corsia per 8 secondi come farebbe una persona.
16 gare da 90 secondi (Costa, Città, Deserto e Montagna, due semi ciascuno), prima e dopo:

| | Prima | Dopo |
|---|---|---|
| Rivale accanto che urta il giocatore al via (entro 3 s) | 17 contatti, in 8 gare su 8 | **0** |
| Contatti tra auto in gara nei primi 6 s | 23 | **0** |
| Contatti tra auto in gara (polizia esclusa), tutta la gara | 100 | **50** |
| Rivali sotto i 5 m/s (campioni ogni 5 s) | 21% | **11%** |
| Rivali rimessi in pista perché bloccati | 17 | **10** |
| Urti tra auto in gara e traffico | 23 | **12** (con il 25% di auto in meno) |

Molti contatti rimasti sono del pilota automatico di prova, che non sa evitare le auto e tampona i
rivali in frenata. Gli FPS sul PC di Stefano non sono stati misurati (prove in cloud senza
grafica). Stefano non l'ha ancora provata.

## v0.30 — L'isola tropicale apre la campagna (22 novembre)

![L'isola tropicale](immagini/v0.30-isola-tropicale.jpg)

**Richiesta:** dopo il ritorno a Godot, Stefano ha chiesto di mettere come **prime gare** l'isola
importata dal periodo Unreal, poi l'Isola X5 e tutte le altre mappe fatte finora.

**Come è stato costruito:** l'isola (8×8 km, vulcano, 79 strade, 250.000 piante e rocce) era generata
da un nostro programma, quindi i dati si portano in Godot senza perdite e senza licenze di terzi.
`tools/import_isola_tropicale.gd` la taglia in 256 tessere da 512 m nello stesso formato dell'Isola X5:
terreno dettagliato e leggero, collisione, pezzi di strada e piante a quadrati con versioni leggere.
`scripts/tropical_island.gd` le legge in sottofondo attorno all'auto e ne disegna solo una parte delle
piante. La gara sono i primi 6,5 km della Strada Costiera, tra mare e colline. La campagna ora è:
Isola tropicale, Isola X5, Costa, Città, Deserto, Montagna, Costa X5, Isola piccola.

**Verifica ed esito:** prima di scegliere quante piante mostrare, gare automatiche complete sul PC di
Stefano con quantità diverse: senza piante 27 FPS, con tutte 14 FPS; la quota scelta, senza ombre delle
piante, fa 21,6 FPS come l'Isola X5 (tabella in [TECNICO.md](TECNICO.md#mondi-generati-v023)).
Gare complete anche su Costa X5 e Isola piccola, e con l'eseguibile Windows. Problemi noti dei dati
dell'isola: alcune strade di collina sono scavi profondi e qualche pendio è una parete a picco.
Stefano non l'ha ancora provata.

---

## v0.31 — Un solo tasto per la telecamera, vista dal paraurti (22 novembre)

![La vista a terra davanti al paraurti](immagini/v0.31-paraurti.jpg)

**Richiesta:** Stefano ha trovato la vista dall'abitacolo sempre troppo buia. Una prima prova con
una luce di cortesia dentro l'auto la schiariva, ma lui ha deciso di cambiare strada: per farla bene
bisognerebbe rifare a mano gli interni di ogni auto (volante che gira, luci, braccia del pilota).
Quindi **via la vista dall'abitacolo**, al suo posto una **camera a terra davanti al paraurti**, e
niente più frecce: **un solo tasto, V**, scorre tra le viste.

**Come è stato costruito:**
- `scripts/main.gd`: le viste ora sono base, ravvicinata, cofano e paraurti; V passa alla
  successiva e dopo l'ultima torna alla prima, con il nome della vista a schermo.
- La vista dal paraurti è agganciata all'auto come quella dal cofano e si piazza misurando il
  modello: 30 cm sopra il fondo del modello (il terreno sotto le ruote), 15 cm davanti al muso, in
  mezzo, così il paraurti resta fuori dall'inquadratura su ogni auto.
- Tolti i tasti freccia, compreso lo sguardo di lato, e l'aiuto di prova `--camlook` che lo usava.

**Verifica ed esito:** gare automatiche complete sull'isola tropicale in Godot 4.7.2 sul PC di
Stefano, nessun errore: con la vista dal paraurti (`--camview=3`) 1° posto in 2:16.5, con la vista
base 1° posto in 2:02.9. Stessi FPS medi con le due viste (11,7: il portatile andava a batteria,
quindi più lento del solito), cioè la nuova vista non costa niente in più. Stefano non l'ha ancora
provata.

---

## Prossimi passi

- Provare a mano ABS e TCS, e fare la cernita delle auto al Dealer.
- Provare in gara gli avversari della v0.29: partenza pulita, sorpassi e traffico che si sposta.
- Provare l'isola tropicale; sistemare le strade scavate in collina e le pareti a picco dei suoi dati; edifici e villaggi.
- Costa più fedele all'originale: palme, faro e lungomare.
- Tappa 4 del mondo unico: Città, Deserto e Montagna.

- Pezzi di strada (incrocio, strada con parcheggio) dentro i circuiti, se approvato; ponte ad arco con la mappa 3D completa.
- Gli altri pulsanti (garage, menù) nello stesso stile neon; gare che pagano in modo diverso, cosa mostra la mappa.
- Togliere i loghi dipinti nelle texture delle auto di marchi reali; aggiungere i mezzi della seconda ricerca (fuoristrada, pick-up, buggy, traffico di città).
- Costruire il nuovo aspetto realistico (luce, cielo, ombre, materiali) un passo approvato alla volta.
- Passo 3 del piano: **vertical slice**, cioè un circuito e un'auto rifiniti al livello del gioco finale.
- Prima di qualsiasi pubblicazione: sostituire i modelli non commerciali e di marchi reali
  (vedi [CREDITI.md](../CREDITI.md)) e aggiungere i titoli di coda con i crediti CC BY.

---

## 4 dicembre 2026, sera: 8 circuiti

Stefano ha chiesto nomi nuovi per i 4 circuiti e 4 circuiti nuovi. I vecchi ora si chiamano
**Puerto Rico** (costa), **Chicago Night** (città di notte), **Road 66** (deserto) e **Alpine Circuit**
(montagna). I nuovi:

- **Interstate 80**: autostrada americana di 9 km, poche curve larghissime e 5 checkpoint lontani.
  Doppia carreggiata: due strade del Road Generator a 4 corsie, doppio guardrail in mezzo, traffico in
  senso opposto sull'altra carreggiata e più veloce (70-100 km/h).
- **Italian Lakes**: giro di 3 km attorno a un lago, con due paesi delle nostre case sulla riva.
- **New Delhi**: si parte in una città fitta di case strette in due file, con più traffico (16 auto),
  si sale sulle colline al 4% e si torna giù in città.
- **Rally Finland**: 2,3 km pieni di curve, tutto innevato, bosco fitto di conifere e poche case di legno
  (ha preso il posto di un circuito quadrato di prova).

FPS misurati in gara (autopilota, 45-60 s): media 43-46, minimo 37-40 su tutti e quattro.
La fila delle carte nel menu ora scorre di lato (rotella, barra o frecce).

Ultime modifiche della sera: tolti il pulsante MAP (EXIT al suo posto) e la reputazione (niente punti
per le derapate, si vedono solo i soldi). I primi 3 circuiti sono aperti; il 4° si apre vincendo tutti e 3,
poi ognuno si apre vincendo quello prima (vittorie salvate in `partita.cfg`, chiave `wins`). Premi:
7.000 al primo, 5.000 al secondo, 3.000 al terzo, niente dal quarto. Gare a 6 auto (5 avversari).

Le carte del menu non mostrano più la minimappa dall'alto ma un'immagine del circuito scattata in gioco ad
altezza uomo (`tools/foto_carta.tscn` → `assets/carte_circuiti/`); su Road 66 c'è il cartello ROUTE 66.
I circuiti bloccati hanno un velo scuro con LOCKED.

Pulizia delle auto (stessa sera). Stefano ha mandato l'elenco delle auto che non si caricavano né al Dealer
né in gara. Tolte "senza pietà": Muscle Concept, Rotore FD, Bokaroo '67, El Alamo '78, Rancher '50 Custom,
Lightbody Lifted '85, Land Explorer, Militare M10 '86, Steppa 4x4 e Trail 4x4. Ambulanza, carro attrezzi, LCT 3000
e autobus restano solo nel traffico e non sono più in vendita (`CarCatalog.SERVICE`).
Il guasto delle altre era uno solo: le versioni preparate di 10 auto leggono le texture estratte dai modelli
originali (`assets/cars_new/*.png`), che non erano mai state messe nel repository. Ora ci sono (compresse, 1024 px)
e tutte e 13 le auto dell'elenco si vedono al Dealer e corrono in gara.

**Nuovo nome.** Stefano: "da ora in avanti, il gioco e il progetto prenderanno il nome di Nitro-Races". Cambiati il nome
del progetto Godot (titolo della finestra), il logo della schermata iniziale (NITRO RACES al posto di NITRO UNDERGROUND),
la scritta della schermata di caricamento e il nome dell'eseguibile. La cartella dei salvataggi resta `TropicalRace`, così la partita
di Stefano non si perde.

Seconda passata sulle auto: Stefano ha fatto togliere anche Pickup Hilo, Rancher '80 Lifted, Sakura 4x4, Stella G,
Off-Road Racer, Buggy Dune, Jump Buggy e Ranger 90. Delle auto aggiunte al Dealer nella v0.28 restano Corsaro ZL '12,
Stella 190 Evo, Stella C '00 e Pickup C10 '63.

**Verniciatura e ultime auto.** La verniciatura del Dealer non cambiava più colore: lo stile B2 trasforma i materiali
delle auto in materiali shader, e la vernice cercava ancora quelli vecchi. Ora `CarModel.paint_model` risale al materiale
originale (`b2_src`) e `CarModel.set_paint` cambia il colore anche nello stile B2. Si possono verniciare anche Corsaro ZL '12,
Stella 190 Evo, Stella C '00, Pickup C10 '63 e cinque auto del traffico in vendita (chiave `paint` nel catalogo).
Stella C '00 era girata al contrario e si guidava all'indietro: nuova chiave `flip` nel catalogo e auto preparata di nuovo.
Kraft Berlina '98 aveva tutta la carrozzeria in un unico materiale trasparente, che lo stile B2 lascia com'è: con la nuova
chiave `opaque` diventa solida e prende lo stile del gioco (contorno nero).

**Verniciatura con maschera.** Kraft Berlina '98 e Cruiser '67 hanno la carrozzeria dipinta nella stessa texture del resto
dell'auto. Ora hanno una maschera (`assets/cars_traffic/bmw_e46_vernice.png`, `impala_1967_vernice.png`, fatte in Python
dalle loro texture: bianco = carrozzeria, ruote e vetri esclusi) e lo shader toon (`arte/shader/toon.gdshader`) colora solo
il bianco della maschera, tenendo le ombre della texture. Chiavi nel catalogo: `paint_mask`, `paint_base`.

**Primo kit ambientale: Rally Finland.** Stefano ha approvato il piano "case, piante e texture per gli 8 circuiti": ogni
circuito avra' un suo kit fatto da noi al posto di quello tropicale, partendo dalla Finlandia (che aveva bungalow e pini
verdi nella neve). La macchina delle case ha tre tipi nuovi, `casa_finlandese` (legno rosso o giallo, bordi bianchi, uno o
due piani), `sauna` e `capanno`, tutti col tetto innevato; i muri usano assi verticali disegnate da noi, una texture per
colore. Le piante nuove sono l'abete innevato (palchi a cono con neve sopra e punte sotto), la betulla d'inverno (tronco
bianco a strisce nere, rametti spogli con la neve) e la catasta di legna. In gara: `Roadside.FINLAND` usa le case e gli
oggetti nuovi con la loro altezza vera, e `Mountain.scenery_trees` permette alla Finlandia di riempire i boschi con abeti
e betulle innevati. FPS a 720p uguali a prima (media 42,9 e 43,8 contro 43,5, minimo 39).

**Kit New Delhi e Chicago Night.** Stefano ha approvato la Finlandia ("si mi convince, andiamo avanti"). New Delhi ha ora
case di cemento intonacato e scolorito (zafferano, rosa, turchese...) a due-quattro piani con balconi, file di botteghe
con le saracinesche, tempietti di quartiere, i serbatoi neri dell'acqua sui tetti (messi da `NewDelhi._serbatoi`, che
trova il tetto di ogni casa) e neem e banyan nei boschi. Chicago Night ha palazzine e magazzini in mattoni (con le
finestre accese di notte) e due diner al posto delle case tropicali; restano torri, banca, casino' e supermercato.
Texture nuove disegnate da noi: intonaco (3 m), saracinesca e mattoni. Le scelte casuali della macchina delle case
restano quelle di prima per i tipi vecchi (`MURO_TROPICALE`, `LEGNO_TROPICALE`). FPS a 720p: New Delhi 40,4 e 40,9
(prima 39,9-44,2), Chicago Night 40,4 e 40,1 (prima 41,8 e 40,3), minimo di Chicago 31-33 (prima 35-36).

**New Delhi sporca, Interstate con 30 curve, auto a 250-270 km/h, kit Alpine e Italian Lakes.** Dopo la prova a mano di
tutti i circuiti Stefano ha approvato Chicago e chiesto New Delhi "molto sporca e polverosa": intonaco ridisegnato con
colature di smog sotto i cornicioni, polvere color terra che sale dal basso, toppe di cemento e mattoni e crepe;
saracinesche arrugginite, colori della palette spenti, aria piu' polverosa (nebbia 0,0019, saturazione 0,82).
L'Interstate 80 ha ora 30 curve invece di 10, tutte larghe (raggio 500-650 m), 11,8 km invece di 9, sei checkpoint;
strada ricotta e minimappa rifotografata (mappa di prima in `tracks/_backup_0412`). Tutte le auto del garage, di serie,
vanno ora da 250 a 270 km/h nello stesso ordine di prima (erano 175-265): misurate con `tools/velocita_test.gd`
(251-268 km/h); i rivali salgono in proporzione (+9%) per non restare indietro. Kit Alpine Circuit: chalet col piano terra
in pietra e i piani alti in larice con i balconi, fienili, chiesetta e campanile, tutti coi tetti di lose (chiave nuova
`muro_terra` nella macchina delle case), abeti rossi e larici, prato fiorito, fontane, cataste e staccionate (via lo
chalet scaricato). Kit Italian Lakes: ville e case di paese ocra, gialle, rosa e pesca coi tetti di coppi e le persiane
verdi, campanile lombardo, cipressi, ulivi, oleandri, limoni in vaso, lampioni di ghisa sul lungolago e a ogni paese un
pontile con le barche a remi (`ItalianLakes._porticciolo`). FPS a 720p: Alpine 43,2 (prima 41,3-43,2), Italian Lakes 41,2
(prima 44,8-46,1), Interstate 39,6 (prima 41,2-44,7), New Delhi 41,1.

## 5 dicembre 2026: freno a mano, New Delhi arida, luci tarate

**Richiesta:** Stefano ha approvato Alpine, Italian Lakes e New Delhi e chiesto tre cose: togliere il ritardo di 0,6 s
degli aiuti dopo il freno a mano; New Delhi con un terreno "più desertico" e "ancora un po' il traffico nella parte
cittadina"; e verificare la luce, perché "la luminosità è davvero troppa".

**Come è stato costruito:** in `scripts/car.gd` gli aiuti alla guida (TCS e stabilità) restano spenti solo finché il
freno a mano è tirato, non più per altri 0,6 s. New Delhi (`scripts/delhi.gd`) ha la terra color ocra al posto del
prato, i bordi della strada di terra battuta, la roccia color arenaria, i ciuffi d'erba secchi e dimezzati
(`Mountain.grass_color` e `grass_amount`) e 22 auto di traffico invece di 16. Per la luce le foto in gara di tutti gli
8 circuiti davano una luminosità media di 0,55-0,70 e fino al 24% di pixel bianchi bruciati: il sole era a 1,1-1,45 e
la luce del cielo a 0,8-1,0, quindi l'ombra riceveva quasi tre quarti della luce del sole (nella realtà un quarto), e la
luce "a fasce" dello stile B2 illumina in pieno ogni faccia rivolta al sole. Il nuovo `scripts/luce.gd`, chiamato da
`main.gd` dopo la luce del circuito, porta il sole al 75%, il cielo al 40% e l'esposizione all'85% (a Chicago di notte
80%, 70% e 80%), tenendo le differenze fra i circuiti; il garage (`ui_kit.gd`) ha luci più basse. Si prova un'altra
taratura senza toccare il codice con `-- --luce=sole,cielo,esposizione`, e `tools/foto_luce.tscn` fotografa la stessa
inquadratura con più tarature. Trovato strada facendo: le pareti di roccia scansionate (`rock_face_01`) prendevano il
contorno nero dello stile B2 e diventavano macchie nere; ora ne sono escluse (`stile_b2.gd`).

**Verifica ed esito:** freno a mano provato con `tools/freno_mano_test.gd` a 60-180 km/h con TCS acceso e spento: col TCS
acceso la scivolata dopo il rilascio scende (a 140 km/h da 86 a 49 gradi, a 180 km/h da 180 gradi, cioè testacoda, a 93), senza
TCS non cambia nulla. Dopo la taratura la luminosità media è 0,45-0,60 e i pixel bruciati sono 3-6% (la Finlandia resta
più chiara per la neve). Autotest in gara di tutti gli 8 circuiti senza errori, FPS medi a 720p 35-40, nessun calo (le misure di prima, fatte nelle stesse condizioni, davano 27-38).

## 5 dicembre 2026, mattina: meteo, parte 1 (dado, cieli e luce)

**Richiesta:** Stefano vuole il meteo in gara, deciso "come un dado a 100 facce": New Delhi 60% di pioggia, Rally Finland
60% di neve, Italian Lakes e Chicago 30% di pioggia, Alpine 40% di neve, Interstate 40% di pioggia, Route 66 e Puerto
Rico mai; a ogni gara la percentuale si sposta a caso al massimo di 10 punti. I cieli devono essere "indiscutibili"
(azzurro con poche nuvole bianche, grigio scuro con nuvole nere per la pioggia, grigio con nuvole grigie per la neve) e
cambiare la luce. Per il limite di utilizzo della settimana si è fatta solo la parte che si vede: aderenza, pioggia e neve
che cadono e asfalto bagnato vengono dopo.

**Come è stato costruito:** `scripts/meteo.gd` (chiamato da `main.gd` dopo la taratura delle luci) tira lo spostamento
(-10..+10), poi il dado 1-100: se esce la soglia o meno, c'è brutto tempo. Il cielo è `shaders/cielo_meteo.gdshader`, il
cielo a fumetti con la forza del sole e nuvole che possono coprire tutto; i colori dei tre cieli sono in `Meteo.CIELI`. Col
cielo coperto il sole scende al 30% (neve 45%), le ombre si fanno leggere, arriva una foschia grigia e i colori si
spengono. Anche col sereno tutti i circuiti di giorno hanno ora il cielo azzurro nuovo; Chicago col sereno tiene il suo
cielo stellato. Prova senza dado: `-- --meteo=pioggia`.

**Verifica ed esito:** `tools/meteo_test.gd` su 10.000 gare per circuito dà il brutto tempo nel 60,4% delle gare a
New Delhi, 60,0% in Finlandia, 30,9% ai Laghi, 29,9% a Chicago, 40,5% ad Alpine, 40,2% sull'Interstate, mai a Route 66 e
Puerto Rico. Gara di prova a New Delhi con la pioggia senza errori, 37,1 FPS a 720p come il giorno prima.

**Via le luci colorate sotto le auto.** Stefano: "quelle maledette luci colorate sotto e a volte dentro le auto". Erano
due luci vere: l'alone del colore della carrozzeria sotto l'auto del giocatore (`car.gd`, solo sul PC) e la luce blu
del nitro (`fiamma_nitro.gd`), che illuminava anche l'abitacolo. Tolte tutte e due; la fiamma del nitro resta.

### Nuovo HUD di gara

Via lo specchietto retrovisore (costava troppi FPS). Nella minimappa la freccia del giocatore diventa blu e compaiono le frecce rosse degli avversari. In alto a sinistra, senza riquadri, quattro righe: giro 1, giro 2, giro 3 e tempo totale (nelle gare a tappe al posto dei giri la percentuale di percorso). Il cruscotto perde l'arco: il contagiri diventa un rettangolo di tacche che si accendono una alla volta (verdi basse, gialle alte il doppio, rosse alte come gialle piu' verdi) e sotto, in fila, spie ABS e TCS, velocita' e marcia.

## 6 dicembre 2026: niente piu' checkpoint, circuiti a tre giri e percorsi veri

Stefano ha deciso di dividere le gare in due tipi. Alpine, Italian Lakes, New Delhi, Puerto Rico e Chicago sono circuiti e si corrono su tre giri; Rally Finland, Route 66 e Interstate diventano percorsi, da un punto a un altro. Con questo spariscono i checkpoint e il cronometro alla rovescia con i secondi in piu': vince semplicemente chi taglia per primo il traguardo.

Per i giri e' bastato poco: il percorso della gara ora contiene tre giri uno dopo l'altro, cosi' avversari, posizione e arrivo funzionano come prima. In alto a sinistra i tempi dei tre giri si riempiono uno alla volta, al passaggio compaiono "LAP 2/3" e "FINAL LAP", e la classifica a lato (piu' stretta, col nome in una casella senza fondo) mostra sotto ogni pilota il tempo del giro che sta facendo.

I percorsi hanno chiesto di piu': fino a oggi ogni strada del gioco si chiudeva da sola ad anello. Ora una mappa puo' dire APERTO (la strada non si chiude) e ARRIVO (dove sta il traguardo); ai due capi della strada c'e' una barriera bianca e rossa, e le auto del traffico che arrivano in fondo ripartono dall'inizio. Le tre mappe nuove le ha disegnate un piccolo generatore che sceglie rettilinei e curve a caso e scarta tutto quello che passerebbe a meno di 136-238 metri da un altro pezzo di strada: Rally Finland 13 km con 80 curve, Route 66 13 km con 37 curve larghe, Interstate 15 km a doppia carreggiata con 29 curvoni. Per non appesantire il gioco il terreno di questi percorsi e' a quadretti da 8 metri invece che da 4.

## 6 dicembre 2026, pomeriggio e sera: sette ambientazioni nuove dal mondo

![Dubai: il viale verso il mare con la torre a gradoni](immagini/circuito-dubai.jpg)

**Richiesta:** Stefano ha chiesto sette ambientazioni nuove, "ognuna deve avere le sue particolarita', le sue texture, e
rispecchiare il piu' fedelmente possibile l'ambientazione reale": due percorsi (Autobahn Black Forest e French Riviera) e
cinque circuiti a tre giri (Isle of Man, Grecia, Tokyo, Sydney e canyon, Dubai e deserto). Strada facendo: "togliamo
quella montagna da sotto il Partenone", "i templi di Tokio avvicinali di parecchio" e "Tokio la farei partire dalla citta'
moderna, e ci farei passare il 70% del giro".

**Come è stato costruito:** ogni ambientazione ha la sua mappa in testo (`tracks/`), il suo script (`scripts/riviera.gd`,
`greece.gd`, `japan_tokyo.gd`, `sydney.gd`, `dubai.gd`...) che disegna il terreno, la luce e i colori, e il suo kit in
`Roadside` (piante, case e arredi tutti nostri, elencati in `assets/LICENSES.md`). Le case vengono dalla nostra macchina
delle case (tipi nuovi in `regole_edifici.json`: case a graticcio, ville della Riviera, mas provenzali, case di pietra
dell'Isola di Man, case cicladiche, taverne greche, machiya, palazzine e grattacieli di Tokyo); le piante e i monumenti da
`arte/piante_nostre/costruisci_piante.gd`. I monumenti sono disegnati da noi, ispirati a quelli veri senza copiarli: un
tempio a colonne per la Grecia (su uno spiazzo alla quota della strada, con il corridoio libero dal via), torii e pagoda
per Tokyo, un teatro a vele curve per Sydney, una torre a gradoni a tre ali alta 300 m per Dubai. Hook nuovi per i kit:
`_kit_ok` (dove un oggetto puo' stare) e `_zona_ok` (quale oggetto in quale parte del giro: a Tokyo i palazzi solo in
citta', a Dubai i grattacieli in citta' e gli arbusti nel deserto), piu' `_rail_skip` per togliere il guardrail di
campagna in citta'. Tokyo ha marciapiedi con cordolo e le insegne RAMEN, KARAOKE e SUSHI (scritte 3D col font del
gioco). Sydney ha l'altopiano di arenaria rossa tagliato dalla strada come un canyon (`Mountain.slope_run` e
`blend_min` per pareti piu' ripide) e gli eucalipti; Dubai ha la citta' piana vicino al mare e dune di sabbia arancio
che crescono verso l'interno, con i bordi della strada di sabbia.

**Verifica ed esito:** gare di prova automatiche senza errori. Grecia su tre giri completi: 2° posto in 6:02. Un giro
di prova a Tokyo, Sydney e Dubai: arrivo regolare (Dubai 4° in 1:52,7). Gli FPS misurati oggi (16-26 a 720p) non sono
confrontabili con quelli dei giorni prima, perche' il PC era occupato da altri programmi: vanno rimisurati a PC libero.
Stefano ha visto e corretto Grecia e Tokyo; Sydney e Dubai aspettano il suo giudizio sulle foto.

## 6 dicembre 2026, sera: meteo, parte 2 (aderenza, pioggia e neve che cadono, strada bagnata)

![New Delhi sotto la pioggia: asfalto bagnato e pioggia che cade](immagini/meteo-pioggia.jpg)

**Richiesta:** finire il meteo della parte 1 (che cambiava solo cielo e luce): aderenza sul bagnato e sulla neve, pioggia
e neve che cadono, asfalto bagnato o innevato.

**Come è stato costruito:** `scripts/meteo.gd` ha ora l'aderenza del tempo della gara (`Meteo.ADERENZA`: asciutto 1,
pioggia 0,8, neve 0,65). `Car._grip_boost` la moltiplica per tutte le auto in gara, giocatore e avversari, freno a mano
compreso; gli avversari affrontano le curve a una velocità più bassa in proporzione (radice dell'aderenza) per non
finire fuori. La pioggia e la neve sono particelle sulla CPU in un blocco d'aria che segue la telecamera (2.600 gocce
sottili e veloci, oppure fiocchi che scendono piano). Lo shader dell'asfalto (`arte/shader/asfalto_manga.gdshader`) ha
due valori nuovi: `bagnato` (asfalto più scuro e lucido, pozzanghere più lisce nelle zone già usate per l'usura, e un
riflesso radente del cielo grigio finto, perché il renderer Compatibility non ha riflessi veri) e `neve` (strato bianco a
chiazze, righe coperte in parte). Con la neve anche il terreno diventa bianco. Prova senza dado:
`-- --meteo=pioggia`, aderenza a mano `-- --aderenza=0.7`.

**Verifica ed esito:** un giro di prova automatico a New Delhi: col sereno 1:35,5, sotto la pioggia 1:45,8, senza errori;
Alpine con la neve 2:26,3, senza errori. Le particelle costano circa 1,5 FPS (21,9 contro 23,4, misure col PC
occupato). Da provare a mano da Stefano: quanto si scivola davvero sul bagnato e sulla neve.

## 6 dicembre notte: ritocchi dopo le prove di Stefano

- **Riviera rossa** (Esterel, fra Cannes e Saint-Tropez): terra e roccia rosse, pareti verso l'interno, mare all'esterno, marciapiede lastricato con parapetto di pietra al posto dei guardrail (`Mountain._marciapiedi`).
- **Terreno sopra l'asfalto** (Stefano: "i piedi delle montagne che non vadano sopra l'asfalto"): con celle da 10 m e pareti ripide i triangoli del terreno arrivavano sulla strada. Strumento nuovo `tools/controlla_terreno.tscn -- --level=X` (headless) che conta i punti dove il terreno sta sopra o sotto la strada: Riviera 848 punti su 4001 (fino a 1,84 m), dopo la correzione 1 punto (1 cm). Correzione: `Mountain.senza_dossi` (i vertici entro `rail_offset + senza_dossi_extra + cella*1,42` non superano il letto della strada; sotto possono stare, cosi' i vuoti "a ponticello" restano). Erba e alberi: con `cella > 6` `_road_dist_at` usa la distanza vera dai punti del tracciato (`_dist_strada_vera`).
- Lo stesso strumento segnala la **Finlandia**: 95 punti col terreno sopra la strada, fino a 3,44 m (non corretto, `senza_dossi` li' non cambia nulla: da capire). Isola di Man 24 punti di 4 cm. Gli altri 11 circuiti: zero.
- **Isola di Man**: prima meta' del giro dentro il paese (case a filo strada, viuzze, marciapiede di sassi, niente guardrail). Il pave' sulla carreggiata non e' ancora fatto.
- **Grecia**: colline basse, tre villaggi con stradine, muretti di sassi veri, via la roccia piatta `rock_face_01`, Partenone con disegno scuro e tre templi minori. Un tempio era finito a 36 m dalla strada (Stefano: "un Partenone in mezzo alla strada"): `Greece._posto_libero` ora misura la distanza da ogni tratto e, se dritto non c'e' posto, gira intorno; nel log scrive "[greece] tempio a N m dalla strada".
- **Avversari**: stessa tenuta in curva del giocatore, margine 0.96, piu' velocita' e spinta. Con l'autopilota di prova: Delhi 4o, Grecia 3o, Isola di Man 6o, Riviera 6o (prima sempre 1o). I rivali urtano ancora molto (19-26 urti a gara).
- **Tasto B**: rimette l'auto in strada a mano (R e' l'ABS). Niente piu' rimessa automatica per il giocatore.
- **Cemento sotto le case** (Stefano: "le case appoggiano sopra al prato invece che su del cemento", su tutti i tracciati): `Roadside._piazzola` mette una lastra di cemento sotto ogni edificio del kit (flag solid+flat+face), su tutti i circuiti. In citta' il terreno stesso e' pavimentato: `Mountain._cemento(k, d, x, z)` (ridefinito da Tokyo e Dubai) scrive il canale verde del colore dei vertici e `shaders/terrain.gdshader` ci disegna lastre con i giunti (`cemento_tint`). `Mountain._road_k` = punto di strada piu' vicino a ogni vertice.
- **Tokyo, insegne** (Stefano: "ramen e sushi sono decisamente troppe, teniamone solo 4/5... ideogrammi giapponesi... luci al neon e schermi che proiettano immagini"): restano in inglese 2 RAMEN, 2 SUSHI e 1 KARAOKE; le altre sono parole giapponesi vere (`Roadside.PAROLE`), scritte con il font giapponese del sistema (`SystemFont`: Yu Gothic / Meiryo; nessun file di font aggiunto al gioco). E' l'unica eccezione voluta da Stefano alla regola "testo in inglese". Neon (`arte/shader/neon.gdshader`, un solo MultiMesh), insegne verticali, schermi giganti sui palazzi alti (`arte/shader/schermo.gdshader`, immagini in `assets/schermi/`, ridotte dalle nostre carte dei circuiti). Gara di prova a Tokyo: 2o posto, nessun errore.
- **Ora del giorno** (Stefano: "dopo la scelta del circuito, prima di iniziare la gara, 4 opzioni: giorno, notte, tramonto e alba... per il momento manuale"): `scripts/ora.gd` (`Ora.scelta`, tabella con sole, luce diffusa, foschia e cielo per ogni ora), applicata in `main.gd` dopo `Meteo` e prima dello stile B2. Nel menu, dopo la carta del circuito, la fascia "CHOOSE THE TIME OF DAY" (`Menu._mostra_ore`). Prove senza menu: `-- --ora=day|dawn|sunset|night` (anche in `tools/foto_luce`). Chicago puo' ora correre anche di giorno. E' una PROVA: se piace, Stefano pensa a una percentuale di probabilita' per ora (come il dado del meteo). Limiti noti: di notte fuori citta' non ci sono lampioni (solo i fari del giocatore), i rivali non hanno fari, il tramonto sulla Riviera rossa e' molto carico.
- **Ruota dell'ora** (Stefano, stessa sera: "invece delle scritte mettiamo delle fotografie... un tasto select, e poi sembrera' tipo la ruota della fortuna che fa il clic clic clic... e random viene fuori l'ora del giorno"; il meteo resta com'e'): le quattro carte hanno le foto dello stesso tratto della Grecia alle quattro ore (`assets/ore/ora_*.png`, fatte con `tools/foto_luce --ora=`); SELECT fa girare la ruota (`Menu._gira_ruota`: quattro giri, sempre piu' piano, suoni nostri `assets/audio/ruota_tick.wav` e `ruota_fine.wav`) e la gara parte con l'ora estratta. `Ora.scelta` vuota = ora propria del circuito (prove senza menu). Tramonto molto rosso e alba con foschia: approvati da Stefano.
- **Fari dei rivali** (Stefano: "fuori citta' e' molto buio durante la notte, mettiamo i fari alle auto degli avversari"): di notte (`Perf.night_level = Ora.buio(...)`) ogni rivale ha un fascio senza ombre e quattro fanali accesi (`Car._add_headlight(true)`). Gara di notte sulle Alpi: nessun errore, circa 48 FPS.

## 8 dicembre: Puerto Rico, dalla mappa segnata di Stefano

Metodo nuovo: Stefano prova ogni circuito e disegna sulla minimappa, un colore per tipo di modifica. Puerto Rico e' il primo.

- **Paesini** (segni rossi; Stefano: "le casine sparse non mi piacciono... dei paesini con le stradine che hanno accesso al circuito, con le stradine interne tra le case, i giardini fatti bellini... tornera' anche in tutti gli altri circuiti"): `scripts/paesino.gd` (`Paesino`, riusabile da ogni livello). Dato un confine in metri fa la via principale lungo il lato lungo, le traverse, due accessi fino all'asfalto con il varco nel guardrail (`Coast._rail_skip`), marciapiedi, lampioni, case della nostra libreria in fila sui due lati con la facciata sulla via, e per ogni casa vialetto, prato, siepe, palma e fiori. A Puerto Rico 4 paesini (`Coast.PAESI_COSTA`), 142 case; il terreno dentro i confini e' un ripiano alla quota del circuito (`Coast._natural`). Via le 40 case sparse e le case del kit (`Coast._zona_ok`).
- **Colline** (segni verdi, "dimezzate o lisciate"): le due colline tengono un terzo del rilievo (`COLLINE_COSTA`).
- **Isolotti** (segni color argilla): quello del faro non e' piu' una gobba tonda ma piu' gobbe fuse col bordo deformato dal rumore; due isolotti nuovi a ovest e a est, con palme e scogli (`LOBI_FARO`, `ISOLOTTI_COSTA`, `_build_isolotti`).
- **Cruscotto vecchio sopra quello nuovo**: `Hud.show_pause(false)` riaccendeva i comandi e il cruscotto del telefono; con `Hud.interfaccia_nuova` (messo da `main.gd`) restano spenti.
- Strumento: `tools/foto_luce.tscn -- --libera=x,alto,z,tx,talto,tz;...` per fotografare da dove si vuole.

**Verifica ed esito:** `controlla_terreno` su Puerto Rico: zero punti col terreno sopra la strada. Giro di prova automatico: 3o posto in 1:23,0, nessun errore, 37 FPS di mediana a 720p (minimo 25, massimo 42; PC non libero). Nelle foto della gara si vede solo l'interfaccia nuova. Non provato a mano: il caso esatto di Stefano (prima gara dopo l'avvio dal .bat) e l'entrata in un paesino dall'accesso.

- **Vie che non finiscono nel nulla** (Stefano, 8/12 sera: "le strade dei paesi si chiudono nel nulla... qualcosa che sia realistico"): in `Paesino.piano` un anello unisce i capi di tutte le traverse, la via principale va dalla prima all'ultima traversa (nei paesi larghi meno di 60 m non c'e'), fino a 3 accessi al circuito; un paese stretto e lungo ha una sola via che esce sul circuito dai due capi. Dove una via restasse senza sbocco nasce una piazzetta tonda con aiuola e palma. Tondi d'asfalto raccordano gli incroci. Ora 146 case. Giro di prova: nessun errore, terreno a posto; FPS non confrontabili (PC occupato: 18 di mediana sia con la versione nuova sia rimettendo quella di prima).

## 8 dicembre sera: USA City (ex Chicago Night), dalla mappa segnata di Stefano

- **Nomi nel menu**: Puerto Rico diventa CARIBBEAN, Chicago Night diventa USA CITY (`Main.CAMPAIGN`; gli id interni restano `coast` e `night`).
- **Palazzi fuori posto** (Stefano: "molti edifici non hanno le collisioni e la macchina si infila dentro, altri hanno qualcosa di invisibile davanti"; "neon fluttuanti nell'aria"): una sola causa. I palazzi della nostra libreria hanno l'origine su uno spigolo della facciata, ma `NightCity` li trattava come centrati: collisione, ingombro e neon stavano spostati di mezzo palazzo rispetto a cio' che si vede. `NightCity._xf_palazzo` mette ogni modello col centro della sua scatola dove deve stare. I neon sono raggruppati a quadrati e spariscono alla distanza dei loro palazzi.
- **Tagli e strade interne** (segni arancioni; "collegamenti di strade interne... dei piccoli tagli di percorso"): tre strade attraversano gli isolati da un punto del circuito a un altro (`NightCity.TAGLI`); le strade laterali finiscono su un'altra strada, e i capi rimasti ciechi si collegano fra loro senza attraversare il circuito. Palazzi in fila anche lungo le strade interne.
- **Tagli validi** (Stefano: "il sistema mi dice che il giro non e' valido... se un giocatore vuole tagliare e' libero di farlo"): in `Main._checkpoints_logic` chi lascia il circuito e ci rientra piu' avanti (fino a 6 decimi di giro, nel senso di gara) riprende da li': posizione e giri contano. Vale su tutti i circuiti. Niente piu' avvisi "Back on track!" e niente WRONG WAY quando si e' lontani dal tracciato; "Press B" solo ad auto ferma.
- **Parchi** (segni verdi; "alberi singoli in mezzo al cemento... zone di parco realistiche"): via gli alberi isolati del kit; quattro parchi con prato, cordolo, cancellata di ferro con cancelli aperti, vialetti in croce, fontana, alberi a filari, lampioni (`NightCity._build_parks`).
- **Ora del giorno a USA City**: la ruota estrae le quattro ore con la stessa probabilita' (25%) su tutti i circuiti, anche qui: nessuna preferenza per la notte.

**Verifica ed esito:** giro di prova automatico di notte senza errori, 38 FPS di mediana a 720p. Prova del taglio (`--provataglio=40`: l'auto spostata 4 decimi di giro piu' avanti): il gioco riconosce il taglio e la gara finisce regolare. Non provato a mano: guidare davvero lungo i tre tagli e urtare i palazzi uno per uno.
- **Neon di traverso** (Stefano, sulla foto: "continuo a vedere i neon di traverso appesi nel nulla"): c'era una seconda causa. Le misure del neon erano date con `Basis.scaled()`, che in Godot 4 scala lungo gli assi del mondo: sulle vie est-ovest tornava giusto, sulle vie nord-sud la striscia usciva perpendicolare al muro, lunga quanto il palazzo. Ora le misure sono date lungo gli assi del neon. Verificato rifacendo la stessa foto.

## 8 dicembre notte: Road 66, dalla mappa segnata di Stefano

- **Partenza nuova** (linea nera; Stefano: "visto che il finale esce fuori dalla mappa, fare la stessa cosa anche con la partenza... la accorciamo un pochettino, gli mettiamo magari una curva in piu'"): la strada arriva da nord, da fuori mappa, scende verso sud con una S e si innesta sul vecchio percorso poco prima della vecchia curva del 15%; il vecchio inizio in mezzo al deserto non c'e' piu'. In `tracks/deserto.txt` il comando nuovo `INIZIO x z gradi` (`TrackLayout.inizio_fisso`) fissa da dove parte la strada nel mondo: cosi' tutto il resto del percorso e' rimasto esattamente dov'era. Gara da 13,0 a 11,7 km.
- **Strada a livello del terreno** ("il nastro d'asfalto sta su una collinetta che segue il percorso... la riporterei a livello 0"): tolte tutte le salite e discese dal file del tracciato; la strada e' piana e le dune ondeggiano attorno alla sua quota. La banchina accanto all'asfalto e' sabbia (prima usciva verde prato). Asfalto ricotto (`assets/strade/desert.scn`) e minimappa rifatta.
- **Guardrail**: tolti su tutto il percorso.
- **Rocce 3D** (segno blu; "le rocce, i sassi che sono bidimensionali... dobbiamo creare degli oggetti 3D"): via dal kit del deserto le pareti e le scogliere scansionate (lastre aperte) e il pacchetto di sassi scaricato; al loro posto rocce nostre fatte nel codice (`Desert.roccia`: sfera deformata col rumore, chiusa da tutti i lati, a facce piatte), in 8 forme fra sassi, massi e piccole mesa, sparse nel deserto e a gruppetti lungo la strada.
- **Paese western** ("altre 2-3 file di case, texture, colori e materiali piu' western... le sue stradine interne, i suoi collegamenti"): `scripts/western_town.gd` (`WesternTown`), tutto nostro. Il paese REDROCK sta sul rettilineo da 450 m: la strada di gara e' la Main Street, con negozi a facciata finta, portico, marciapiede di assi e insegne in inglese (SALOON, HOTEL, BANK, SHERIFF...); dietro, due vie sterrate per parte con capanne di legno, case di adobe, fienili e recinti; cinque traverse attraversano tutto e chiudono le vie ad anello; in fondo alla traversa di mezzo la chiesetta e la torre dell'acqua; un arco col nome del paese ai due ingressi. Una sola mesh per materiale in tutto il paese. Texture nostre in `assets/western/`.
- Strumento: `tools/fotografa_circuito` non fa piu' uscire la foto dal terreno (niente fasce nere).

**Verifica ed esito:** `controlla_terreno`: zero punti col terreno sopra la strada. Gara di prova automatica di giorno: arrivo in circa 4 minuti, nessun errore di script, 44 FPS di mediana a 720p (minimo 19 a inizio gara, massimo 48); 191 edifici nel paese, 1693 rocce. Non provato a mano: guidare nelle vie interne del paese, urtare case, rocce e pali dell'arco, la gara di notte.

## 8 dicembre notte: rocce 3D in tutti i circuiti

Stefano: "il problema di rocce e sassi che sono piatti, in 2D, lo sto rilevando su tutti i circuiti... li sostituiamo in tutti i circuiti".

- Controllo dei modelli (`tools/controlla_piatti.gd`, nuovo: misura quanto una mesh e' sottile e quanti spigoli ha aperti): le pareti e le scogliere scansionate dei kit (`rock_face`, `rock_scan`, `cliff_rock`) sono lastre aperte dietro; il sasso scaricato `rock_09` e' una lastra sottile.
- `scripts/rocce.gd` (`Rocce`): le rocce nostre nate per Road 66 diventano comuni a tutti i circuiti. 8 forme chiuse da ogni lato, disegnate a pezzi di mappa con distanza di vista.
- `Roadside._entry`: ogni roccia, masso, parete o scogliera dei kit di bordo strada (`Rocce.KIT`) diventa una roccia nostra, con la sua collisione. `Mountain._build_rocks`: anche i massi caduti nelle trincee. Colore per circuito in `Mountain.tinta_rocce` (grigio di base; rosso a Road 66, Riviera e Sydney; chiaro in Grecia; sabbia a Dubai e New Delhi).

**Verifica ed esito:** foto sulle Alpi e a New Delhi con le rocce nuove; 75 secondi di gara automatica sulle Alpi senza errori, 38 FPS di mediana. Non provati uno per uno gli altri circuiti (usano lo stesso codice). Restano i modelli scaricati lontani dalla strada (le mesa rosse all'orizzonte di Road 66) e gli scogli degli isolotti di Caribbean, che sono gia' nostri.

## 8 dicembre notte: Road 66, case western su tutto il percorso

Stefano ha provato il paese di Redrock: lo stile delle case nuove gli piace e lo vuole su tutte le case del tracciato; i distributori di benzina isolati invece sono "ridicoli" senza un'area di servizio attorno, quindi per ora si tolgono.

- Tolti dal kit del deserto le pompe e le insegne dei distributori, le case e i capannoni moderni; tolte anche le due soste con supermercato, motel e la sua insegna.
- `WesternTown.sparse()` mette 44 fattorie isolate lungo tutto il percorso con gli stessi mattoni del paese: capanna di assi o casa di adobe, a volte fienile e recinto, ogni tanto un emporio con insegna (TRADING POST, CAFE, ROADHOUSE...). Solo su terreno piano, lontane dal paese e l'una dall'altra; cactus e rocce le evitano.
- Minimappa rifatta.

Verifica: terreno sopra la strada in 0 punti; gara automatica finita in 4:01 senza errori di script, 42 FPS di mediana a 720p (minimo 32); urti solo tra auto. Non provato a mano.

## 9 dicembre sera: Alpine con il taglio e le fattorie, ora del giorno a scelta, Autobahn, Italian Lakes

Quattro richieste di Stefano dalla stessa sera, tre dalle sue mappe segnate.

- **Alpine Circuit, taglio e fattorie** (Stefano, sulla minimappa: "ecco il taglio a cui pensavo... renderlo vivo insieme alla mappa... due zone agricole, campi coltivati con recinzioni in legno, casolare vecchio del 1950, trattori con rimorchio, silos"): `scripts/alpine.gd` (`AlpineCircuit`, ora il livello `mountain`). Una stradina di 373 m dall'uscita del quarto tornante al rettilineo in basso, appoggiata sul terreno spianato attorno, con collisione a due facce e il guardrail che si apre con i capi svasati (un'auto che lo tocca scivola via invece di incastrarsi). Ai due lati, dove Stefano ha disegnato i riquadri verdi, due fattorie con casolare, fienile, silos, aia di ghiaia, campi coltivati, recinti di legno, trattori con rimorchio, balle di fieno e animali.
- **Ora del giorno a scelta** (Stefano: "diamo la possibilita' al giocatore di decidere in quale ora del giorno vuole giocare... mettiamo comunque sempre la ruota della casualita'"): in `scripts/menu.gd` le cinque foto delle ore si cliccano (o si scelgono con le frecce e Invio); il tasto che fa girare la ruota ora si chiama RANDOM. Scritta in inglese: "PICK A PICTURE, OR SPIN THE WHEEL WITH RANDOM".
- **Autobahn Black Forest** (Stefano: "alberi e piante dentro la corsia di sinistra, soprattutto verso la fine"; "i dissuasori... uno o due attaccati e messi sparsi... 3-4 zone con 10-12 uno di fianco all'altro"; "aumentare decisamente il traffico"):
  - Alberi ed erba sulla carreggiata di sinistra: le piante si controllavano con celle da 8 m e la distanza vera solo dalla carreggiata di gara. `Interstate._road_dist_at` ora conta anche l'altra carreggiata.
  - Le barriere antirumore sparse del kit di bordo strada sono state tolte (`scripts/roadside.gd`). Al loro posto ci sono 4 zone fisse (a 20, 43, 64 e 86 centesimi del percorso, sul tratto piu' dritto lì vicino), ciascuna con 11 pannelli in fila per lato, con la collisione (`Interstate._barriere_antirumore`). Abbiamo inteso i "dissuasori sonori" come le barriere antirumore.
  - Traffico da 9 a 24 auto. Con 36 auto la media a 720p scendeva a 22 FPS.
- **Italian Lakes** (Stefano: "il segno rosso e' la nuova partenza... il circuito passera' da adesso in avanti sulla linea gialla... passeremo in mezzo al villaggio... la stradina in mezzo sara' l'alternativa per tagliare il circuito... una corsia per senso di marcia"):
  - `scripts/lakes.gd`. La partenza e' nel paese di sud-ovest, che ha una fila di case anche sul lato del lago, con lo spazio per il pontile.
  - A nord la pista lascia la riva e passa su una strada nuova (gialla, 579 m) in mezzo al paese, raddoppiato, con case ai due lati, tre stradine verso il lago e qualche giardino.
  - La vecchia strada del lungolago (503 m) diventa il taglio: stretta, una corsia per senso con la riga tratteggiata, e un muretto di pietra sul lago.
  - `Mountain._ritocca_tracciato` (nuovo) lascia cambiare il tracciato della mappa prima che si costruisca il resto; `Mountain._paese` accetta un filtro dei posti.
  - Strada ricotta (`assets/strade/lakes.scn`).
- `scripts/stradina.gd` (nuovo): le strade secondarie su una linea qualunque, cioe' asfalto con la stessa grana della pista, banchine, righe facoltative, collisione e guardrail con le aperture svasate. Righe e banchine hanno i triangoli nei due versi: lo stile B2 rifa' ogni materiale a una faccia, e prima meta' delle righe non si vedeva.
- Minimappe rifatte per i tre circuiti.

**Verifica ed esito:**
- **Alpine:**
  - Terreno sopra la strada in 0 punti e sopra il taglio in 0 punti.
  - Un'auto percorre il taglio da un capo all'altro in 19 s.
  - Gara di 3 giri finita da tutti senza errori, 43 FPS di media a 720p (minimo 35).
  - Con il salto di un tratto di giro (`--provataglio`) nessun avviso e la gara continua (prova di 45 s, non fino all'arrivo).
- **Autobahn:**
  - Foto prima/dopo della fine del percorso: prima c'era erba sull'asfalto e c'erano alberi in carreggiata, dopo no.
  - FPS medi a 720p nei primi 150 s: 32 prima, 36 dopo con 24 auto (minimo 28).
  - Gara completa finita in 3:36 senza errori, 36 FPS di media.
- **Italian Lakes:**
  - Terreno sopra la strada in 0 punti.
  - Taglio e stradine: 0 raggi dall'alto che colpiscono altro che l'asfalto; un'auto fa il lungolago in 26 s e rientra sulla pista.
  - Due gare complete senza errori: con la pioggia 42 FPS di media, col sole 43 (minimo 34). La seconda con il salto di un tratto di giro: il giro vale.
- Non provato a mano.

## 10 dicembre sera: New Delhi diventa una città fitta, con le vie, due tagli e il triplo del traffico

**Richiesta (Stefano, sulla minimappa segnata):** "le due aree circondate dai segni verdi vanno totalmente ricoperte di case... circondate da 1000 stradine che si intrecciano tra loro, tutte che rientrano sulla strada principale"; niente terreno fra le prime case e la pista; "eliminiamo i guardrail in città e all'interno della parte cittadina triplichiamo il traffico. Almeno 30 auto a giro devono incrociare i nostri giocatori"; due tagli dove c'erano i segni rossi.

**Cosa è cambiato (`scripts/delhi.gd`):**
- La città copre le due zone verdi: fuori dalla metà nord del giro e dentro fino alla riga verde (circa 1283 x 727 m). Il terreno lì è piano e pavimentato di terra battuta color polvere.
- Circa 150 vie (24 km d'asfalto largo 5 m): una griglia un po' storta, con qualche tratto che manca (vicoli ciechi, isolati più grandi). Le vie attraversano la pista e fanno da incroci.
- Circa 3700 case:
  - sulla pista a filo del marciapiede (facciata a 9 m dal centro, prima c'era una striscia di terreno);
  - lungo le vie e i tagli, con i modelli indiani della libreria;
  - dentro gli isolati, blocchi di intonaco colorato (12 triangoli invece di 5000: dalla strada non si vedono, da lontano si vedono i tetti).
- Tutte le case hanno il serbatoio nero dell'acqua sul tetto. I pali della luce passano sul marciapiede (a 7,6 m).
- Per gli FPS:
  - le case sono disegnate a gruppi di 100 m e spariscono oltre 300 m (sulla pista), 150 m (sulle vie) o 260 m (dentro gli isolati);
  - in ogni gruppo le case delle vie sono di 4 modelli;
  - le case delle vie sono senza il contorno nero.
- Niente guardrail in città; varchi svasati dove i tagli escono dalla pista.
- Due tagli, una corsia per senso con la riga tratteggiata:
  - ovest, 376 m dal rettilineo nord al lato ovest;
  - est, 486 m dalla curva a est giù fino a sud-est, sulle colline: profilo addolcito al 7% e terreno sagomato attorno.
- Traffico: 36 auto sulla pista nella parte cittadina (un tratto aperto da 1536 m) e 8 sul resto del giro. Prima erano 22 in tutto.
- `scripts/roadside.gd`: i pali di New Delhi spostati sul marciapiede.
- `scripts/main.gd`: nelle prove automatiche conta le auto del traffico incrociate per giro.
- Minimappa rifatta.

**Verifica ed esito (PC a batteria: Italian Lakes, 43 FPS a corrente ieri, oggi ne fa circa 20):**
- Terreno sopra la strada in 0 punti.
- Tagli:
  - raggi dall'alto sul taglio ovest: 0 fuori dall'asfalto; sul taglio est: 2 su 702, sul terreno dove si attacca alla pista;
  - un'auto percorre il taglio ovest in 23 s e quello est in 29 s e rientra sulla pista.
- Vie: 0,8% dei raggi dall'alto cade sul terreno, ai capi delle vie.
- Gara completa:
  - finita senza errori (1° in 5:20);
  - FPS medi a 720p 17,4 (minimo 10), contro i 21,7 di prima (minimo 13);
  - auto incrociate per giro: 22, 18, 29.
- Con 40 auto in città: incrociate 26-29 per giro, ma 12 FPS. Si tengono 30.
- Non provato a mano.
- Dopo (Stefano: "prova 34-36 auto"), col PC attaccato alla corrente, tre gare complete senza errori:

  | Auto in città | FPS medi a 720p | FPS minimi | Auto incrociate per giro |
  |---|---|---|---|
  | 30 | 35,0 | 24 | 23, 21, 26 |
  | 34 | 38,5 | 29 | 23, 27, 29 |
  | 36 | 35,5 | 21 | 27, 23, 30 |

  Gli FPS cambiano da una gara all'altra più che fra 30 e 36 auto. Nessuno arriva a 30 incrociate in tutti i giri; si tengono 36, che ne danno di più.


## 10 dicembre notte: Scandinavian Road, 10 auto, distacchi, danni, nome del giocatore

Stefano: Rally Finland "esageratamente lunga" (dopo 5 minuti non ne poteva più), poi una serie di cose da sistemare in tutto il gioco.

**Scandinavian Road (ex Rally Finland, `tracks/finlandia.txt`, `scripts/finland.gd`):**
- Percorso da 12,7 a 4,8 km: tenuti 8 tratti di fila del percorso vecchio, quelli con le serie di curve più fitte. Il vecchio è in `tracks/_backup_1012/finlandia.txt`.
- La strada arriva da 600 m prima della partenza e dopo l'arrivo continua per 1,3 km, come Road 66 e Autobahn.
- Asfalto da 7,2 a 10,8 m (una corsia per senso, più larga), niente guardrail.
- 14 m di terreno piano oltre la banchina, senza alberi (`Mountain.spalla`, prima fisso a 4 m), poi il terreno riprende come prima.
- Strada ricotta, minimappa rifatta, nome in menu SCANDINAVIAN ROAD.

**In tutte le gare (`scripts/main.gd`, `mountain.gd`, `car.gd`, `hud.gd`, `hud_guida.gd`, `title.gd`, `menu.gd`, `save_game.gd`, `traffic.gd`):**
- Griglia: il primo col muso sulla linea di partenza/arrivo, gli altri dietro, sfalsati, uno ogni 6 m. Prima partivano davanti alla linea.
- 10 auto: il giocatore e 9 avversari (prima 5). Premi 8000/5000/3000/1000 $, dal 5° niente.
- Avversari con nomi comuni inventati: Mike Johnson, Tom Miller, Steve Wilson, Hiroshi Tanaka, Takeshi Suzuki, Carlos Garcia, Javier Martinez, Marco Rossi, Luca Bianchi. In classifica abbreviati, nome intero nella schermata di fine gara (nuovo riquadro RESULTS).
- Nome del giocatore: la prima volta che si preme START (partita nuova o salvataggio senza nome) un riquadro ENTER YOUR NAME. Nome salvato nel salvataggio (campo nuovo `name`), usato in classifica, a fine gara e nel garage (DRIVER: ...).
- Tasto B: non spostava davvero l'auto. Con Jolt un'auto ferma tornava dov'era al passo di fisica dopo. Ora `Car.place` rimette l'auto anche dentro `_integrate_forces`.
- Distacchi senza checkpoint: tempo di passaggio di ogni auto al 33/66/100% di ogni giro (circuiti) o al 30/60/90% e all'arrivo (percorsi). Accanto al nome il distacco dal primo e la freccia verde (guadagnato) o rossa (perso) rispetto al punto prima. Il primo non ha distacco (Stefano).
- Danni per ogni auto (anche il traffico):
  - oggetto distruttibile (guardrail): 5%;
  - oggetto fisso: 0 sotto 20 km/h, da 0 a 15% fra 20 e 60 km/h, poi 15% + 3% ogni 20 km/h, sulla velocità contro l'ostacolo (non lo strisciamento);
  - tra due auto: stessa formula sulla velocità relativa, metà a testa (proposta, da confermare);
  - dal 90% non più di 40 km/h; al 100% ritiro: per il giocatore WRECKED senza premio, per gli avversari DNF in classifica;
  - nel cruscotto DAMAGE in %; il tasto B non ripara.
- Campanelle del conto alla rovescia: La, Do#, Mi e il La sopra al via, sintetizzate da `tools/suoni/campanelle_partenza.py` (`assets/audio/conto_*.wav`).
- Le prove automatiche non scrivono più il salvataggio vero: usano `user://partita-prove.cfg`, oppure `--partita=`.

**Verifica (PC a corrente):**
- Scandinavian Road:
  - terreno sopra la strada in 3 punti su 3391, al massimo 2 cm (vuoti sotto 0);
  - gara con 6 auto finita senza errori in 3:17.9, 35,1 FPS medi a 720p (minimo 17);
  - con 10 auto 3:21.9, 42,3 FPS (minimo 21).
- 10 auto contro 6, gare complete senza errori:

  | Gara | 6 auto: FPS medi (min) | 10 auto: FPS medi (min) |
  |---|---|---|
  | USA City | 34,3 (18) | 26,1 (11) |
  | New Delhi (con 36 auto di traffico) | 34,9 (24) | 24,8 (9) |

- Urti contro un muro di prova, danno misurato contro quello atteso:

  | Velocità di lancio | Danno misurato (velocità all'urto) | Atteso |
  |---|---|---|
  | 30 km/h | 2,4% (26 km/h) | 3,8% |
  | 40 km/h | 6,2% (37 km/h) | 7,5% |
  | 60 km/h | 13,2% (55 km/h) | 15% |
  | 80 km/h | 17,3% (76 km/h) | 18% |
  | 100 km/h | 20,6% (97 km/h) | 21% |
  | 120 km/h | 23,8% (119 km/h) | 24% |
  | 160 km/h | 29,9% (159 km/h) | 30% |
  | 200 km/h | 35,9% (199 km/h) | 36% |

  La differenza viene dall'attrito tra il lancio e il muro.
- Al 90% e gas a fondo per 8 s: massimo 41 km/h. Al 100%: WRECKED, premio 0.
- Tasto B con l'auto ribaltata 13 m fuori strada: rimessa a 1,6 m dal centro, dritta, nel senso di gara.
- Nome: vuoto rifiutato (Please type a name), "Sam Taylor" salvato e mostrato come S. TAYLOR in classifica e intero a fine gara.
- Campanelle: a 3, 2, 1 secondi e al via.
- Non provato a mano.

## 11 dicembre: danni visibili, avversari che schivano, trombe da stadio, nuovi sfondi

**Richiesta:** Stefano ha chiesto danni visibili su tutte le auto ("ammaccature, graffi, fumo... che si staccano magari solamente il cofano"). Provando il gioco ha poi chiesto danni meno pesanti ("non sono riuscito a finire nemmeno una gara su 3"), niente danni dai coni, un urto che conti di nuovo a ogni giro, trombe da stadio al posto delle campanelle e un secondo esatto tra 3, 2, 1 e il via. Poi: "aumentiamo la IA che governa gli avversari per fargli evitare gli ostacoli e traffico", su tutte le gare. In giornata ha portato i nuovi sfondi: START, dealer, una pagina a parte per l'officina, la scelta del circuito e 14 pagine di caricamento, una per circuito.

**Come è stato costruito:**
- Danni visibili (`scripts/danni_visivi.gd`, `arte/shader/danni_auto.gdshaderinc`): le ammaccature spostano i vertici del modello nello shader (fino a 8 per auto, più profonde a ogni colpo vicino), con graffi, lamiera nuda e sporco. Fumo grigio dal 50%, nero dal 90%. Il cofano viene trovato da solo nel modello e dopo urti frontali forti vola via e lascia il vano motore scuro. I materiali dell'auto vengono copiati solo al primo urto.
- Danni (`scripts/car.gd`): niente sotto i 30 km/h, 7% a 60 km/h più 1,5% ogni 20 km/h, guardrail 2%, tra auto un quarto per ciascuna. Coni e oggetti che volano non contano. Un oggetto conta di nuovo appena ci si stacca. Ogni urto va nel registro `registro_danni.log`.
- Avversari: tre "baffi" (raggi) davanti e due dagli angoli del muso guardano pali, muri e auto ferme fino a 60 m. L'avversario si sposta verso il lato libero e frena se non passa. Gli ostacoli oltre 3 m dal bordo strada non contano.
- Trombe del via (`tools/suoni/campanelle_partenza.py`): suono di ottoni sintetizzato da noi, note si-sol#-mi e accordo finale. Il conto alla rovescia segue l'orologio vero.
- Sfondi (`assets/ui/`): nuova pagina START, nuovo dealer (`dealer_bg_1112.jpg`), nuova pagina WORKSHOP (`scenes/workshop.tscn`, lo stesso `dealer.gd` con TUNING e PAINT; il dealer tiene MY CARS e FOR SALE e i due si collegano con un pulsante). Il mappamondo copre il garage mentre si sceglie il circuito.
- Caricamento (`scripts/hud.gd`): una foto per circuito. La serranda, ricavata dall'immagine dell'officina, sale con la percentuale e passa dietro la trave e il baule (ritagli `loading/<id>_front.png`). La barra disegnata nell'immagine si riempie di tacche giallo acceso, con la percentuale nel cerchio. Tradotti in inglese gli ultimi passi di caricamento rimasti in italiano.

**Verifica ed esito:**
- Muro di prova, danno all'urto:

  | Velocità all'urto | Danno |
  |---|---|
  | 37 km/h | 1,5% |
  | 55 km/h | 5,8% |
  | 97 km/h | 9,8% |
  | 159 km/h | 14,5% |
  | 199 km/h | 17,4% |

- Avversari, urti contro oggetti fissi in una gara, prima → dopo:

  | Gara | Urti contro oggetti fissi | Ritirati |
  |---|---|---|
  | New Delhi | da 78 a 32 | da 3 auto al 100% a nessuna (massimo 61%) |
  | USA City | da 5 a 2 | — |
  | Alpine | da 2 a 1 | — |
  | Scandinavian Road | — | — |

  - Scandinavian Road: i tempi restano uguali, 189-198 s.
  - New Delhi: gli avversari arrivano più avanti, 7 punti invece di 5-8.
  - USA City: tre avversari sono un po' più lenti (270 s invece di 240-250).
- USA City, 10 auto, alimentatore, 720p:
  - con danni visibili 37,3 FPS medi (minimo 26);
  - senza 38,9 (minimo 28).
- Le 14 pagine di caricamento fotografate a 0, 37 e 100%.
- Gare vere (Caribbean, Tokyo, New Delhi): serranda e tacche fino al 100%, senza errori.
- Pagine START, dealer, officina e scelta del circuito fotografate.
- Non ancora provato da Stefano.

**Nome e pulizia (11/12, Stefano):** "va bene il più corretto Nitro-Racers": il gioco ora si chiama Nitro-Racers, come nelle nuove immagini (titolo del progetto e della finestra, README). Le insegne in altre lingue nelle pagine di caricamento restano: "sono illustrazioni di ambiente non indicazioni reali di percorso". Tolte le immagini dell'interfaccia non più usate (vecchio titolo, vecchio dealer, vecchio caricamento con la sua serranda, vecchio menù Route 66 e le quattro foto dei circuiti del vecchio menù).

**Scelta delle gare sul mappamondo (11/12, Stefano: "WORLD MAP RACE SELECTION"):**

- La fila delle carte è sostituita dal planisfero al neon (`scripts/mappa_circuiti.gd`).
- Ogni gara ha un punto luminoso dove si trova nel mondo, una linea sottile spezzata e un'etichetta col nome. Punto ed etichetta sono tutti e due pulsanti.
- Dove sono i punti:
  - Caribbean: Porto Rico;
  - USA City: Chicago;
  - Road 66: Arizona;
  - Alpine: Svizzera;
  - Autobahn: Foresta Nera;
  - Italian Lakes: Nord Italia;
  - Scandinavian Road: Finlandia;
  - French Riviera: Costa Azzurra;
  - Isle of Man: Mare d'Irlanda;
  - Greece: Atene;
  - New Delhi, Dubai e Tokyo: le loro città;
  - la gara australiana: Melbourne.
- Le etichette sono state messe a mano negli spazi liberi, quelle europee attorno al continente, e controllate sulle foto perché nulla si sovrapponga.
- Stati:

  | Stato | Aspetto |
  |---|---|
  | bloccata | grigia, con il lucchetto; cliccandola dice come aprirla |
  | aperta | azzurro elettrico |
  | vinta | verde |
  | scelta | arancione che pulsa |
  | col mouse sopra | tutto si accende |

- Le posizioni sono in pixel dell'immagine e seguono lo stesso adattamento dello sfondo. Sugli schermi più stretti di 16:9 le etichette ai bordi rientrano.
- Sblocchi, salvataggi, scelta dell'ora e partenza sono rimasti quelli di prima.
- La gara australiana si chiama ora KANGAROO CANYON.
- Tolte le vecchie foto delle carte (`assets/carte_circuiti`) e lo strumento che le faceva.

**Prova di una nuova direzione artistica, "fumetto americano moderno" (11/12 pomeriggio, solo sul circuito Alpine, spenta di base):**

- Stefano vuole lasciare i colori tenui e pastello dello stile B2 per un fumetto moderno: colori pieni, ombre nette, contorni neri, punti luce. Riferimento: le nuove pagine di caricamento.
- Si cambia solo la resa (shader, luce, cielo, regolazioni dell'immagine), mai geometrie, fisica o gameplay. Tutto in `scripts/stile_fumetto.gd`, acceso solo con `-- --fumetto`.
- Cosa fa:
  - colori più saturi e contrasto sulla luminosità (i bianchi restano bianchi), ombre più profonde con una tinta blu fredda, bordo luce/ombra più netto;
  - punti luce netti e riflessi del cielo sulle superfici lucide (carrozzerie, metalli);
  - contorni un filo più marcati e un passaggio d'inchiostro a tutto schermo (`shaders/inchiostro.gdshader`) che disegna le sagome di montagne, colline, alberi e case, che prima non avevano contorno;
  - cielo blu cobalto, luce bianca piena, meno foschia, verdi più vivi;
  - una palette per ogni ambientazione (per ora solo Alpine).
- FPS a 720p, Alpine, 10 auto, alla corrente: due gare per tipo, prima 41,1 e 34,1 di media, dopo 37,9 e 35,2. La differenza sta dentro la variazione fra una gara e l'altra.
- Si estende agli altri circuiti solo dopo l'approvazione di Stefano.

**Contagiri a 20 tacche (11/12):** di nuovo 20 tacche (8 verdi, 6 gialle, 6 rosse) invece di 10, con un leggero bagliore dietro quelle accese.

**Fumetto americano moderno su tutti i 14 circuiti (11/12, Stefano: "perfetto cosi come l'hai lavorato... puoi realizzare le stesse modifiche anche su tutto il resto dei circuiti"):**

- Lo stile provato sull'Alpine ora è **acceso di base** su tutte le gare, ognuna con la sua tavolozza (ombre, cielo, chiome, terreno, sole) in `scripts/stile_fumetto.gd`. Per tornare al vecchio stile B2 basta `ATTIVO = false` nello stesso file, oppure `-- --stileb2` all'avvio.
- Ritocchi dopo le foto: New Delhi con facciate più pulite, Grecia con l'erba secca più chiara (con le ombre nuove diventava marrone scuro), Tokyo con ombre meno viola (le case bianche diventavano lilla) e chiome neutre (i ciliegi restano rosa), Dubai con ombre meno viola.
- FPS misurati a 720p in finestra, 10 auto, 75 s per gara, prima e dopo: tutte le differenze stanno nel rumore della misura (due gare uguali differiscono di ±4 FPS), tranne l'Autobahn alla prima misura (34 → 25); rifatta tre volte: 32,2 con lo stile, 34,1 senza, 34,9 senza il ripasso a inchiostro.
- Provati anche pioggia, neve, notte, alba e tramonto: lo stile cambia il cielo solo col sereno di giorno, di notte tocca solo i materiali.

**Anteprima del circuito sotto il mappamondo (11/12, Stefano: "NITRO RACERS — Dynamic Circuit Preview System"):**

- Sotto il mappamondo, largo l'88% dello schermo, un pannello mostra il banner 3:1 del circuito sotto il mouse o di quello scelto con tastiera e pad. Cornice da display futuristico: angoli tagliati, luce blu e ciano, due tocchi arancio, bagliore leggero. Niente filtri né scritte sui banner.
- Apertura in circa 0,55 s: un punto, una linea che si allarga, l'immagine che si apre in verticale senza deformarsi, un lampo sulla cornice. Al cambio di circuito si richiude in una linea, cambia immagine e si riapre (0,28 s). Con tanti cambi veloci finisce sempre sull'ultimo. Lo stesso circuito non riparte. Senza circuito, o su uno bloccato, il pannello resta chiuso.
- I 14 banner di Stefano sono in `assets/ui/banners/<id>.jpg`, uno per identificativo interno (Australia = `sydney`), letti in anticipo. Il pannello è `scripts/anteprima_circuito.gd`, riusabile; il mappamondo (`scripts/mappa_circuiti.gd`) gli dice solo quale circuito mostrare. Il pulsante BACK è passato in alto a destra, perché in basso avrebbe coperto il pannello o la scritta KANGAROO CANYON.
- Prova automatica: `tools/foto_anteprima.tscn` (14 abbinamenti giusti su 14, cambi veloci, animazione fotogramma per fotogramma, formati 16:9, 16:10, 21:9 e 4:3). Sugli schermi 21:9 il pannello è basso e il banner viene tagliato molto, al centro.

**Cruscotto digitale V3 (11/12, Stefano: "NR-HUD-001 V3"):**

- Nuovo cruscotto `scripts/cruscotto_v3.gd`, tutto disegnato a vettori (nessuna immagine): contagiri a 36 segmenti con scala 0-8, velocità, marcia (R/N/1-6), SHIFT!, danni in percentuale con barra, esagoni ABS e TCS, nitro a 24 segmenti. Si mette da solo fra minimappa e classifica.
- Dopo le prime foto, su richiesta di Stefano, tutte le scritte sono dritte (niente corsivo) e "RPM x1000" è rientrata nella cornice.
- Il vecchio cruscotto resta nel codice: `-- --cruscotto-vecchio` per riaverlo. `-- --cruscotto-demo=...` mostra valori fissi per le foto.
- FPS, Costa, 75 s, due gare per tipo: vecchio 29,7 e 31,5 di media, nuovo 28,4 e 29,1. La differenza sta dentro la variazione fra una gara e l'altra.

**Suoni del via di Stefano (11/12):** `countdown_tick.wav` su 3, 2 e 1, `countdown_go.wav` al GO (dal suo NR_Countdown_V2.zip, copiati senza modifiche). Ogni suono parte quando cambia il numero sullo schermo (in gara: 2,95 / 1,99 / 0,98 / 0,00 s prima del via). Le vecchie trombe sono state spostate fuori dal progetto.

**Restyling NR-UI-002 (11/12, Stefano: "procedi con l'implementazione del restyling grafico approvato"):**

- I pulsanti disegnati da Stefano al posto delle scritte neon, sugli stessi comandi: EXIT, YOUR CAR, GARAGE, DEALER, START RACE, FOR SALE, WORKSHOP, PAINT, frecce, upgrade, moneta, MY CARS, BUY A NEW ONE, TUNING, badge del pilota. Ritagliati dalle sue tavole in `assets/ui/navigation/` (512×512, fondo trasparente).
- Garage: nuovo sfondo con la serranda chiusa; il nome del giocatore ora sta nella targhetta del badge pilota, senza "DRIVER:", e si rimpicciolisce se è lungo.
- Al passaggio del mouse il pulsante si schiarisce e cresce un poco, alla pressione si abbassa, la sezione attiva ha il bordo ciano, quelli non disponibili sono spenti.
- Tuning: icone nuove per motore, centralina, scarico, nitro e sospensioni. L'icona dei freni (NR-TUN-005) mancava nelle tavole: Stefano l'ha mandata la sera stessa ed è entrata anche lei.
- Restano neon i pulsanti che non hanno un disegno: SELECT/CONFIRM? prima della scelta dell'auto, BUY … $, DRIVE THIS ONE, SELL, ORIGINAL e OK dei colori.
- Prova automatica `tools/prova_negozi.tscn` su un salvataggio di prova: 30 controlli su 30 (pulsanti collegati, acquisto valido e rifiutato, stage massimo, vernice, salvataggio scritto). `tools/foto_negozi_formati.tscn` apre la finestra a 960×540, 1024×768, 1280×800 e 1680×720.

**Scelta dell'ora con i disegni di Stefano (11/12 sera, NR-TOD):**

- Dalla sua tavola NR-TOD_Source.png ho ritagliato (`tools/taglia_tod.py`, finestre controllate sulla trasparenza) cinque pulsanti DAY, DAWN, SUNSET, NIGHT, RANDOM su tele uguali 640×360 e l'intestazione TIME OF DAY, in `assets/ui/time_of_day/`.
- Sotto il mappamondo: l'intestazione disegnata al posto della scritta, i cinque pulsanti in fila, tutti della stessa misura; via le scritte sotto le foto (sono già nei disegni). Restano la frase di aiuto e BACK.
- Gli stessi comandi di prima: clic su una foto = quell'ora, RANDOM = la stessa ruota, frecce/Invio/Esc come prima. Mouse sopra: un po' più luminoso e più grande; premuto: più piccolo; acceso: un sottile contorno dorato che pulsa e segue la cornice smussata.
- Prove: clic vero su ognuna delle 4 ore e gara partita con quella luce, RANDOM 5 volte, tastiera fino alla gara, BACK ed Esc, finestra a 960×540, 1024×768 e 1680×720 (`tools/prova_ore.tscn`, 15 controlli su 15).
