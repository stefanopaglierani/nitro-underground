# Storia dello sviluppo

Il diario di bordo di Nitro Underground, dalla prima idea alla v0.23, in 14 giorni e 30 versioni.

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
| v0.13.1 | 04/11/2026 | Il telefono si bloccava: auto e texture alleggerite, addio fumetto 2.5D (grafica realistica di base), via i guardrail, nuova polizia | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.14 | 05/11/2026 | OpenGL sul telefono, nuovo garage di 5 auto guidato anche dai rivali, traffico con 9 auto dettagliate, auto "pre-cotte" per un menù più veloce, via tutte le auto low poly | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.15 | 06/11/2026 | Solo auto "vendibili" (CC BY): 14 nel garage e per i rivali, 4 volanti, 13 mezzi nel traffico; nomi inventati e loghi tolti alle auto di marchi reali | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.16 | 06/11/2026 | Auto lontane in versione leggera contro gli scatti, asfalto a filo del terreno, avviso rosso di contromano, Petalo Roadster non più sospesa | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.17 | 07/11/2026 | Si entra direttamente nel garage (3 auto, scelta definitiva, denaro e reputazione), minimappa in gara, caricamento con la serranda del garage che si apre | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.18 | 07/11/2026 | Pagina d'attesa con START, denaro e reputazione che si guadagnano in gara, asfalto 10 cm sopra il terreno, traiettoria semitrasparente | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.19 | 08/11/2026 | Dealer con 14 auto, colore RGB ed elaborazioni a 5 livelli; nuova combo delle derapate; dopo la Costa la Città | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.20-v0.20.4 | 08/11/2026 | Dealer rifatto: auto grande sul piatto girevole, sezioni, vendita, 15 colori, tuning a schede, pulsanti a icone; showroom con pavimento 3D, ombre e riflesso | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.21 | 08/11/2026 | Ambienti più ricchi: 51 modelli nuovi (boschi, rocce, case americane, arredo urbano, pali della luce, cartelli americani), neon della città ridotti a un terzo | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.22 | 08/11/2026 | Profilo grafico leggero per il telefono; freno, freno a mano e nitro sistemati, auto più pesanti, rientro in pista nel verso giusto | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.22.1-v0.22.2 | 08/11/2026 | Garage e dealer con le icone del foglio di icone racing scelto da Stefano | [#20](https://github.com/stefanopaglierani/nitro-underground/pull/20) |
| v0.23 | 09/11/2026 | Prima gara su un mondo generato dagli strumenti: isola con strada, villaggi e collisioni in un solo file; APK di prova costruito nel cloud con i numeri delle prestazioni a schermo | [#22](https://github.com/stefanopaglierani/nitro-underground/pull/22), [#23](https://github.com/stefanopaglierani/nitro-underground/pull/23) |
| v0.24 | 10/11/2026 | Isola x5 caricata a tessere; auto della polizia preparate durante il caricamento | [#25](https://github.com/stefanopaglierani/nitro-underground/pull/25) |
| v0.25 | 11/11/2026 | Isola x5 con texture, mare, due villaggi, alberi e modelli leggeri da lontano | [#26](https://github.com/stefanopaglierani/nitro-underground/pull/26) |
| v0.26 | 11/11/2026 | Circuito Costa nel mondo unico, a giro chiuso, con villaggio e strada di collegamento | [#27](https://github.com/stefanopaglierani/nitro-underground/pull/27) |
| — | 22/11/2026 | Solo PC: tolta la versione Android (APK, preset di esportazione, script di build), aggiunta l'esportazione per Windows | [#29](https://github.com/stefanopaglierani/nitro-underground/pull/29) |
| v0.27 | 22/11/2026 | Comandi da PC: WASD, telecamera con le frecce in 4 viste, schermo intero, primo eseguibile Windows | [#30](https://github.com/stefanopaglierani/nitro-underground/pull/30) |
| v0.28 | 22/11/2026 | ABS e TCS (tasti R e T) con spia di intervento, pulsante EXIT, partita azzerata, tutte le 51 auto al Dealer | [#31](https://github.com/stefanopaglierani/nitro-underground/pull/31) |
| v0.29 | 22/11/2026 | Avversari più bravi: niente più spinta al giocatore in partenza, spazio a chi è affiancato, frenate dosate, traffico che si sposta, 25% di traffico in meno | [#32](https://github.com/stefanopaglierani/nitro-underground/pull/32) |
| v0.30 | 22/11/2026 | L'isola tropicale del periodo Unreal a tessere, prima gara della campagna; poi Isola X5 e tutti gli altri circuiti | [#33](https://github.com/stefanopaglierani/nitro-underground/pull/33) |
| v0.31 | 22/11/2026 | Telecamera col solo tasto V: via abitacolo e frecce, nuova vista a terra davanti al paraurti | [#34](https://github.com/stefanopaglierani/nitro-underground/pull/34) |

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
6. **Dal fumetto 2.5D di nuovo al realistico** (v0.13): sul telefono di prova il gioco si
   bloccava al caricamento; Stefano ha deciso di tornare alla grafica realistica, e poi a OpenGL (v0.14).
7. **Solo auto che si potrebbero vendere** (v0.15): tutte le auto in gioco sono CC BY, con nomi
   inventati; i modelli non commerciali sono usciti anche dal repository.
8. **Dal menu al garage** (v0.17-v0.18): il gioco si apre con una pagina START e un garage con
   denaro e reputazione che si guadagnano in gara, le prime fondamenta di una carriera.
9. **Dal garage al dealer** (v0.19-v0.20.4): si comprano e vendono auto, si verniciano e si
   elaborano; le gare diventano una campagna (Costa, Città, Deserto, Montagna).
10. **Un profilo apposta per il telefono** (v0.22): la v0.21, con ambienti molto più ricchi,
   sull'A51 scattava; il gioco ora riconosce il telefono e alleggerisce la grafica da solo.
11. **Dal mondo a circuiti a un'isola a tessere** (v0.23-v0.26, v0.30): prima un'isola generata
   dagli strumenti, poi un mondo cinque volte più grande caricato a pezzi attorno all'auto, infine
   l'isola tropicale come prima gara della campagna.
12. **Dal telefono al PC** (22 novembre): dopo una prova con Unreal Engine, Stefano è rimasto su
   Godot e ha scelto di fare il gioco solo per PC; comandi da tastiera, ABS e TCS (v0.27-v0.31).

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

Subito dopo (PR #23) è arrivato un **APK di prova costruito nel cloud**, gratis, senza installare
niente sul PC: `.github/workflows/apk-prova.yml` è un flusso di GitHub Actions che a ogni
aggiornamento di `prova-pc` scarica Godot 4.7.2 e i template Android, crea una chiave di firma usa
e getta e costruisce l'APK. In questa build l'app si chiama "Nitro Prova" e si installa accanto al
gioco vero, e l'isola diventa la prima gara della campagna (solo qui). Con il profilo telefono
`scripts/baked_world.gd` mostra a schermo FPS (anche il minimo), memoria, triangoli e chiamate di
disegno, per misurare l'isola direttamente sul Galaxy A51.

**Verifica ed esito:** gare complete con il pilota automatico, rivali, traffico e polizia, in
headless, in Vulkan e in OpenGL con il profilo del telefono. Stefano l'ha guidata sul PC e ne è
soddisfatto. Il telefono vero non è stato provato: con il profilo telefono il PC disegna circa un
milione di triangoli, quasi il doppio di Costa, e il file aggiunge 45 MB. I modelli sono elencati
in [`assets/LICENSES.md`](../assets/LICENSES.md).

Per l'APK di prova: build riuscita su GitHub in circa due minuti e mezzo (APK da 480 MB con l'app
"prova" e l'isola dentro) e gara completa sul PC con il profilo telefono e i numeri a schermo.
L'installazione e la gara su un telefono vero non sono ancora state provate; la chiave di firma
cambia a ogni build, quindi per aggiornare va prima disinstallata "Nitro Prova".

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
