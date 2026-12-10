# Simon Says: moduli stampabili per il sistema costruttivo

Progetto di Lorenzo per l'atelier di Physical Computing del Master MAInD (SUPSI), gennaio 2027.
Brief: gli studenti, in coppia (26 studenti, 13 progetti), reinterpretano il gioco Simon
lavorando sulla qualità dell'interazione tangibile.

Tutti i progetti usano lo stesso sistema costruttivo:
- **Basetta:** MDF nero da 4 mm, tagliato al laser, con fori Ø5 su griglia esagonale sfalsata a passo 10 mm (righe ogni 8,66 mm, righe dispari spostate di 5 mm).
- **Moduli:** in PLA opaco Polymaker PolyTerra, corpo **Fossil Grey** (al posto del bianco, deciso il 9/12/2026); in pianta con raggio 8 mm e spigolo superiore raccordato di 2 mm.
- **Fissaggio (deciso il 9/12/2026):** niente viti.
  - Rivetti a scatto svitabili Essentra USR-1131 (foro Ø5, testa Ø12, serraggio 1,5–6), inseriti dall'alto negli angoli di uno zoccolo intorno alla cover (69 × 33, alto 5,4 mm, deve stare entro 70 × 34,64 perché due moduli stiano affiancati sulla griglia; 4 rivetti con la testa a filo in sedi incassate, fondo della sede 1,6 mm); le gambe scattano sotto la basetta.
  - La cover tiene ferma la scheda: nervature sulle orecchie da sopra, telaietto stampato con perni di centraggio da sotto.
  - Si smonta dal davanti svitando il perno.
  - Da provare su rivetti veri.
- **Display:** sempre a filo.
- **Piani:** si sovrappongono con distanziali bianchi.
- **Colore d'accento:** un colore PolyTerra solo sull'elemento da toccare (manopola, cappuccio del tasto); default Charcoal Black (corpo grigio + manopola nera, scelto da Lorenzo il 9/12/2026); gli altri colori si provano dal popup del sito. I codici colore nel sito sono approssimati dalle foto. Riferimento di stile: `riferimenti/moonshake*.png`.

Questa cartella è il primo modulo: la cover per il **Seeed Grove Encoder (111020001)**.

## File

- `scad/grove_encoder_module.scad`: modello parametrico OpenSCAD, con tutte le misure come variabili in testa al file. Sopra il foro della boccola il tetto ha i ponti a gradini (un primo strato con una fessura lungo y da parete a parete, un secondo con un quadrato, poi il foro tondo; `layer_h` 0,2), altrimenti il bordo del foro resta appeso a 7,6 mm dalle pareti. Il 10/12/2026 tolta anche una lastra da 1,2 mm che lo smusso al piede lasciava dentro la cover, a 5,4 mm. La variabile `part` sceglie cosa produrre:
  - `assembly`: vista d'insieme;
  - `cover`, `knob` e `frame`: parti da stampare, già orientate (cover dritta, manopola a faccia in giù);
  - `board`, `pcb`, `encoder`, `connector`, `plate`: riferimenti.
- `scad/kit_common.scad`: parti comuni a tutti i moduli (parametri del sistema, zoccolo con rivetti, contorno Grove 1U, telaio, nervature, basetta e rivetti di riferimento). Per la stampa senza supporti (10/12/2026): `cap_body` (corpo di cappucci e manopole: raccordo in cima che finisce con uno smusso a 45° sul piatto, perché si stampano a faccia in giù) e `roof_funnel` (sotto il tetto, intorno all'apertura di un cappuccio, un raccordo a 45° che sale dalle pareti al bordo: senza, l'apertura interrompe il ponte del tetto e il bordo resta appeso fino a 6 mm). I nuovi moduli lo usano con `include`; l'encoder per ora ha ancora il suo codice, da portare sulla libreria.
- `scad/button_led_module.scad`: pulsante di Simon sulla scheda nostra (`pcb/led-button` v0.3, 28 × 22). Cover 36 × 28 × 12,7 con un collare Ø25,2 alto 5 (zoccolo 69 × 33, `plinth_m` 2,5); alto 19,7 con il cappuccio. Il tetto è alzato di 2,5 (`funnel_lift`) per far stare il raccordo a 45° sotto il tetto (vedi sotto) a 1,3 sopra la scheda.
  - Il cappuccio Ø20 (traslucido, cielo da 1,2) si infila nella cover **da sotto** prima della scheda: una flangia Ø23 alla base si appoggia sotto il tetto su una sede a 45°, e un perno centrale preme il tasto. La molla del tasto lo tiene contro la sede. Scorre in un binario lungo 6,5 mm (tetto + collare) e sporge 2 mm, come nel pulsante semplice, per non mettersi di traverso premuto sul bordo (10/12/2026).
  - La scheda sta su un telaio con 4 perni nei suoi fori; due nervature della cover (x 12,4–14,4, fuori dai piedini Grove) premono i bordi dall'alto.
  - Foro nella basetta a T sotto i tre Grove (il generatore lo taglia con `tHole`).
  - La scheda nell'assemblato è quella vera di KiCad (`pcb/led-button/out/3d/pcb.stl` e `parts.stl`, rifatte da `tools/export_button.sh`; `use_kicad_3d = false` torna ai blocchetti); i Grove non hanno modello 3D e li disegna il `.scad` (alloggiamento 10 × 5; LED OUT girato come LED IN, centro x 10,7). Aggiornata al layout del 10/12/2026: nessuna compenetrazione con i componenti.
  - Parti: `cover`, `cap`, `frame`. Da misurare: altezza del tasto (1,9 dal modello KMR2), dei Grove (6,4) e dei piedini che sporgono sopra (2). Gli export del pulsante (STL e modelli per il sito) si rifanno con `tools/export_button.sh`.
  - La versione precedente (Grove Button + NeoPixel) è in `scad/archivio/`.
- `scad/grove_button_module.scad`: pulsante semplice sulla Grove Button standard (connettore sopra; scelto da Lorenzo il 10/12/2026). Cover 36 × 28 × 22,7 con un collare Ø25,2 alto 5, zoccolo 69 × 33 (`plinth_m` 2,5) con 4 rivetti, alto 29,7 con il cappuccio.
  - Misurati da Lorenzo il 10/12/2026: testa del tasto a 11 mm dal sotto della scheda (`sw_h`), connettore con la spina alto 10 sopra la scheda (`plug_h`, inteso dal sopra), curva del cavo collegato a 13 dal sotto della scheda (`cable_h`, solo riferimento).
  - Il cavo non passa sopra il tasto (deciso da Lorenzo il 10/12/2026): esce dalla spina, fa due curve da 90° di raggio 3 verso −x e scende a x −14,55 in un canale di 2,9 mm tra l'orecchia sinistra e la parete. Per aprire il canale la scheda è spostata a −x di 1 mm (`board_off`): il tasto resta a 2,6 mm dall'asse. La nervatura sinistra ha una tacca per il cavo, il telaio è aperto a sinistra, la basetta ha un'asola 6 × 11,4 a x −14,55 (ci passa anche la spina).
  - Cappuccio come quello del pulsante con LED: si infila da sotto prima della scheda, flangia Ø23 sotto il tetto su una sede a 45°, piede 0,8 sopra il cavo. Scorre in un binario lungo 6,5 mm (tetto + collare) e sporge 2 mm: con la guida corta, premuto sul bordo si metteva di traverso (deciso il 10/12/2026). Lo stelo è sopra il tasto, fuori asse; una costola sul cappuccio (2 × 0,8) scorre in una scanalatura del foro, chiusa 1 mm sotto la cima del collare, e il cappuccio non gira.
  - Montaggio: cappuccio nella cover da sotto; telaio, scheda e cavo collegato sulla basetta; poi la cover dall'alto. Per questo la scheda è premuta da quattro mensole sulle pareti lunghe, vicino ai suoi angoli e fuori dal cerchio della flangia, e nessuna nervatura attraversa la cavità (deciso il 10/12/2026). Le mensole hanno il sotto a 45° dalla parete e solo 1,4 di piano sulla scheda: la cover si stampa dritta senza supporti (al posto delle nervature tagliate e della linguetta appesa al tetto, che non si stampavano). Il controllo delle compenetrazioni guarda solo l'assemblato: l'inserimento si verifica a parte, facendo salire il cappuccio e scendere la cover a passi di 0,5 mm (intersezione vuota).
  - Parti: `cover`, `cap` (a faccia in giù), `frame`. Posizioni di tasto e connettore ancora stimate dal PDF.
  - Export: `sh tools/export_gbutton.sh` (STL in `stl/grove_button_*`, modelli per il sito in `modelli/pulsante/`); compenetrazioni: `python3 tools/interference.py gbutton` (attesa solo scheda–cover ≈ 0,7 mm³, il precarico delle mensole). Nel generatore è `btnS`.
- `pcb/led-button/`: scheda nostra per il pulsante (decisa il 9/12/2026 al posto di Grove Button + NeoPixel), pensata per il montaggio a mano. Dalla v0.3 è **28 × 22** (raggio 1, niente orecchie Grove: in 20×20 con 3 Grove a foro passante non ci stava, scelto da Lorenzo il 9/12/2026), con 4 fori Ø2,2 a (±11,8, ±8,8) per i perni del telaio. La cover del pulsante va rifatta su queste misure.
  - Sopra: tasto SMD C&K KMR2 4,2 × 2,8 × 1,9 al centro (scelto il 10/12/2026 perché impronta e modello 3D sono nella libreria standard di KiCad; variante di forza KMR211G o KMR221G da decidere), un 100 nF attaccato al VDD di ogni LED (C1–C4 per LED1–LED4, ciascuno con il suo via di massa), C5 da 10 µF vicino a U1. Massa su tutti e due i lati (sotto un piano pieno, sopra il riempimento con via di cucitura); i +5V sopra: una linea lungo il lato sinistro da J1, un collegamento lungo il bordo inferiore che unisce i due lati, a destra LED3/C3 e LED4/C4 raggiunti da sotto con un via ciascuno (rifatto il 10/12/2026, il vecchio anello sotto non c'è più); 4 WS2812B 5050 a (±7, ±5), impronta `kit:LED_WS2812B_5050_Arrow` (quella di KiCad senza contorno serigrafico, solo una freccina sul piedino 3, l'angolo smussato del LED; scelto da Lorenzo il 10/12/2026), traslatore 74AHCT1G125 con C6 accanto, condensatori in 0603 (C5 in 0805).
  - Sotto: 3 Grove verticali a foro passante Seeed 110990030 (impronta `4P-2.0` presa dal Rotary Angle Seeed), LED IN a sinistra (x −11), LED OUT a destra (x +11), BTN in alto (y −8,1). Gancio verso il bordo, tranne LED OUT: J3 è girato come J1 (piedino 1 in basso in tutti e due), così il cavo tra un pulsante e il successivo va dritto senza torcerlo, e il suo gancio guarda verso il centro (scelto da Lorenzo il 10/12/2026). I piedini sbucano sopra: il cappuccio deve lasciarli liberi.
  - Il tasto usa la tensione del suo cavo (VCC_BTN), separata dai 5 V dei LED.
  - `netlist.json` è la fonte: `generate.py` (da lanciare con il Python di KiCad, `~/Applications/KiCad/KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3`) rigenera schema, impronta Grove (`kit.pretty`) e circuito stampato con le piste (funzione `routes`).
  - Placement (`PLACE`), piste (`routes`) e testi serigrafici (`SILK`: font Michroma/MichromaPF, etichette GND a riquadro bianco in negativo come su Arduino, sopra e sotto) stanno in `layout.py`, senza pcbnew, usato da `generate.py` e da `live.py`.
  - Lavoro dal vivo (deciso il 10/12/2026): con la scheda aperta in KiCad e l'API attiva (Preferenze → Plugin), `~/MCP/KiCAD-MCP-Server/venv/bin/python pcb/led-button/live.py` legge placement e testi serigrafici dalla finestra e li scrive in `PLACE` e `SILK` (`pull`), poi sostituisce piste, via e testi nella scheda aperta, riempie le zone, salva e lancia il DRC (`push`), senza bisogno di ricaricare. Piste e via spostate a mano in KiCad non le legge: `diff` le mostra, vanno ricopiate in `routes()`; `push` si rifiuta di partire se la finestra è cambiata dall'ultimo push (`.live_state.json`, `--force` per forzare). Una sola modifica: Ctrl+Z in KiCad la annulla. Con la scheda aperta non lanciare `generate.py`, che riscrive il file. Per i pezzi sul lato sotto KiCad riporta l'angolo dopo il ribaltamento: in `PLACE` è (180 − angolo letto).
  - Controlli: `kicad-cli sch erc` e `kicad-cli pcb drc --schematic-parity --refill-zones --save-board` (tutti a zero). KiCad 10 è in `~/Applications/KiCad`.
  - `out/`: schema in PDF, render, STEP e `jlcpcb/` (Gerber zip, BOM e CPL; codici LCSC da verificare o cercare).
  - Pannello per il montaggio a mano (deciso il 10/12/2026): 2 × 3 schede, 88 × 60 mm, con mouse bites (linguette messe a mano in `panel/tabs.py`, lontane dai Grove), binari da 5 mm sopra e sotto con 3 fiducial e 3 fori Ø2,2 per allineare lo stencil. Si rifà con `sh pcb/led-button/panel/panel.sh` (KiKit in `.venv-kikit/`, fuori da git, creato con il Python di KiCad e `--system-site-packages`); esce in `out/jlcpcb-panel/` (Gerber zip, `.kicad_pcb`, anteprima). Stesse regole di progetto della scheda singola.
- `stl/`: le parti stampabili esportate (encoder: cover, manopola, telaio; pulsante: `button_led_*`).
- `modelli/<id>/`: modelli in base64 per il sito, nella posizione di montaggio (rigenerarli dopo ogni modifica).
- `viewer/index.html`: pagina three.js per vedere l'assemblato (esplodi, sezione, manopola in accento). Carica le STL come base64 da `viewer/stl/*.stl.txt`; va servita via http (`python3 -m http.server`).
- `sito/`: sito del kit, pubblicato come artifact "Kit Simon Says" (https://claude.ai/artifact/4sy3CD8pWGFtZHj5zKyRZZ).
  - `index.html`: galleria dei moduli (figurine 3D che girano al passaggio del mouse; al clic un popup con 3D orbitabile, esploso e download delle STL), più il generatore di basette in un iframe. Camera prospettica a distanza costante; materiali PBR con RoomEnvironment.
  - Un componente con il campo `modello` nell'inventario usa le STL vere (`encoder/stl/*.stl.txt`, con `flip`, `z` ed `ex` = sollevamento nell'esploso); gli altri sono costruiti dai dati `parti`.
  - `inventario.json`: i dati dell'inventario; per aggiornare la pagina si modifica questo file.
  - `generatore.html` è il generatore di basette (vedi sotto). In pubblicazione viene aggiunto anche `encoder/` (da `viewer/`, con le STL in base64). Il sito pubblicato ha la capability `downloads`: gli artifact non accettano `.stl`, quindi i bottoni scaricano uno zip creato nel browser dai `.stl.txt` (campo `txt` di ogni voce `stl` nell'inventario). In locale scaricano la STL diretta da `sito/stl`.
- `riferimenti/`:
  - `eagle/`: file Eagle ufficiali Seeed;
  - `encoder-datasheet/`: datasheet dell'encoder EC11, in immagini;
  - `pcb_outline.json`: contorno della scheda estratto dal `.brd`;
  - `seeed-solidworks/`: modello SolidWorks da GrabCAD e la sua anteprima;
  - (il generatore delle basette è in `sito/generatore.html`, spostato qui da `riferimenti/` il 10/12/2026)
- `sito/generatore.html`: generatore parametrico delle basette, a tutto schermo. Parte in 3D (posa inclinata). Anche l'assonometria usa il 3D, con una camera ortografica e il piano orizzontale (si gira trascinando); il vecchio disegno SVG resta solo se manca WebGL con una basetta quadrata vuota e nessuna colonna aperta. A sinistra c'è sempre la colonna dei componenti (deciso il 10/12/2026, una scheda grande per riga): i moduli veri del kit (encoder e pulsante LED, con miniature renderizzate dalle STL; sotto, l'elenco di quelli in progettazione preso da `inventario.json`), "+ Aggiungi livello" aggiunge un piano sopra. In 3D e in assonometria un clic su una basetta apre a destra il suo editor (forma, margine dei fori, case, distanza dal piano sotto, SVG per il taglio), un clic su un componente apre il suo (anteprima 3D esplosa, colori PolyTerra di corpo e accento per singolo modulo, duplica, elimina); trascinandoli i componenti si spostano anche da un piano all'altro. Il profilo si modifica in "Profilo 2D" (rifatto il 10/12/2026: niente strumenti né file di comandi sotto la barra). Si trascinano angoli, lati, componenti e fori; la sidebar a destra resta aperta e mostra quello che è selezionato: un angolo (5 forme con icona: vivo, smusso piccolo/medio/grande da 1/2/3 passi, tondo), un lato (lunghezza, "Dividi qui" e "Dividi a metà", che inseriscono un tratto corto da trascinare per sporgenze e tacche, subito selezionato), un foro aggiunto (misure e orientamento), un componente o il piano (istruzioni, vista Fronte/Retro e Materiale/Linee di taglio, distanza dal piano sotto, forma). Il tasto destro dà gli stessi comandi su quello che sta sotto il puntatore: forma dell'angolo e "Togli questo angolo", dividi il lato, ruota o togli un foro, "Aggiungi un'asola qui" e "Aggiungi un foro tondo qui" sulla basetta, "Togli questo piano" (anche nel 3D). Le tendine della distanza mostrano anche valori fuori dai passi (es. 32 mm dei disegni vecchi). Le asole e i fori aggiunti sono fori liberi del piano (campo `fori` di ogni piano, deciso il 10/12/2026 al posto della vecchia asola unica): si trascinano, un clic apre le misure, Elimina li toglie; la vecchia asola dei disegni salvati viene convertita in un foro dell'elenco. I moduli si agganciano col centro su un foro della griglia: così i 4 rivetti (±25, ±8,66, cioè ±2,5 passi e ±1 riga) cadono nei fori; un rivetto senza foro (bordo, asola, case, altro modulo) è disegnato in rosso con un avviso. Materiali PBR e colori come il sito (chiavi `kit-body`/`kit-acc` in localStorage); i moduli con `modello` nell'inventario (campo `inv` in `MODS`) usano le STL vere in 3D e i loro `parti` in assonometria; "Esplodi" solleva le parti. La MAInD board (V1.0, github.com/maind-supsi/maind-board: 62 × 75, 4 fori Ø3 a x ±27, distanti 67,1 in y; posizioni di Grove, zoccoli, USB e Nano prese dal suo file pick-and-place) è un componente della lista come gli altri (deciso il 10/12/2026, al posto della case sul retro): avvitata sopra un piano interno con 4 distanziali M3 da 6 mm, la basetta ha 4 fori Ø3,2 fuori griglia (sulla griglia non ci sta: 54 mm sulla stessa riga contro 50 o 60); alta circa 25 mm con il Nano, "Ruota di 90°" nel suo editor; i distanziali tra i piani non vanno sotto la scheda. I disegni salvati con la vecchia case la ritrovano come componente sul piano sotto. In alto a sinistra lo switch 3D / Profilo 2D. A sinistra del disegno uno slider verticale sceglie il piano attivo (1 in basso), con un "+" sopra per aggiungere un piano in cima e un occhio "sopra" che nasconde nel 3D i piani sopra quello selezionato (deciso il 10/12/2026, al posto di "+ Aggiungi livello" e dei bottoni dei piani). Nel 3D la camera orbita intorno alla basetta (rifatto il 10/12/2026): trascinando nel vuoto o sulla basetta gira liberamente in orizzontale, in verticale va da sotto fino alla vista dall'alto; Piatta, Inclinata e Verticale sono solo angoli di partenza (Verticale = di fronte), scelti con tre icone in basso a sinistra (gli avvisi si spostano a destra del selettore). Trascinando un componente lo si sposta. Canc / Backspace toglie il componente o il foro aggiunto selezionato (non mentre si scrive in un campo; Ctrl+Z lo riporta). Clic destro su un componente (2D e 3D): "Ruota di 90°", "Duplica", "Elimina"; encoder e pulsante non si ruotano (i rivetti ±25 × ±8,66 cadono nei fori solo così), i componenti tondi nemmeno. In basso a destra, flottante, "Scarica file di taglio": un solo SVG con tutti i piani affiancati da sinistra (piano 1 in basso), in rosso (taglio). Niente barra sotto il disegno (aiuto e statistiche tolti il 10/12/2026): gli avvisi galleggiano in basso a sinistra. Niente etichette incise sotto i componenti (tolte il 10/12/2026; un `lab` nei disegni salvati viene ignorato). Nel sito l'intestazione è una riga bassa uguale nelle due viste (margini laterali 20 px, niente "Schermo intero"); la scheda Generatore fa da applicazione, a tutta finestra, senza scorrimento. Niente "Esplodi" nella vista 3D principale (resta nell'anteprima dell'editor). L'anteprima 3D dell'editor usa un solo renderer, la cui tela viene spostata in ogni nuovo editor: un contesto WebGL nuovo per editor faceva perdere a Chrome, dopo una quindicina, quello del 3D principale. Spessore (4 mm), fori (Ø5) e griglia (esagonale, passo 10) sono fissi, senza controlli (deciso il 10/12/2026): solo lì i rivetti dei moduli cadono nei fori; uno stato salvato con valori diversi viene riportato a questi al caricamento, con i moduli spostati sulla posizione valida più vicina. Stato salvato in localStorage (`basette7`); `window.__gen` serve solo ai test.
  - `grove-button/`, `grove-rotary-angle/`, `grove-oled-066/`: file Eagle Seeed e `board.json` con contorno, fori e posizione dei componenti. Il pulsante è in Eagle 5 binario, quindi le sue quote sono stimate dal PDF.
  - `servo-sg90/`: TowerPro SG90 al posto del servo Grove; disegno quotato nel PDF, il resto da misurare.
  - Tutte le schede Grove 1U condividono lo stesso contorno 20×20 (`1U-DIM-W/-DRILL`), con fori Ø2,2 a ±10.

Esportare una parte (aggiungere `--export-format=binstl` per STL binarie):

```
openscad -o stl/grove_encoder_cover.stl -D 'part="cover"' scad/grove_encoder_module.scad
openscad -o stl/grove_encoder_knob.stl  -D 'part="knob"'  scad/grove_encoder_module.scad
openscad -o stl/grove_encoder_frame.stl -D 'part="frame"' scad/grove_encoder_module.scad
```

Controllo compenetrazioni dell'assemblato (da rifare dopo ogni modifica al modello): `python3 tools/interference.py` (encoder), `python3 tools/interference.py button` e `python3 tools/interference.py gbutton`. L'unica compenetrazione attesa è scheda–cover, il precarico di 0,1 mm di nervature e mensole: circa 6 mm³ nell'encoder, 0,6 nel pulsante con LED, 0,7 nel pulsante semplice.

Controllo montaggio e stampa (da rifare dopo ogni modifica): `python3 tools/mount_check.py` (o `encoder`, `button`, `gbutton`). Fa salire il cappuccio da sotto, scendere la cover sulla scheda (e sul cavo) e la manopola sull'albero, a passi di 0,5 mm: deve dire `free`. Poi, per le parti da stampare già orientate, taglia ogni altezza con facce rivolte in giù più piatte di 45° appena sopra e appena sotto, e su una griglia da 0,2 mm distingue i ponti (appoggio dai due lati in x o in y senza attraversare vuoti) dagli sbalzi (misura la distanza dall'appoggio): sopra 2 mm di sbalzo scrive `OVERHANG`. Presuppone che lo slicer faccia i ponti dei tetti lungo y, il lato corto. Oggi: tutto `ok`, sbalzi al massimo 1,6 mm (mensole del pulsante semplice).

Sito in locale, con ricarica automatica a ogni salvataggio: `python3 tools/serve.py`, poi http://localhost:5500.
Si pubblica solo quando Lorenzo lo chiede.

Repository GitHub (deciso il 10/12/2026): pubblico, licenza CC BY-SA 4.0 per tutto, README in inglese. I file di terzi (foto Moonshake, SolidWorks GrabCAD, STEP Essentra in `parts/`, datasheet, file Eagle) restano solo in locale (`.gitignore`) e il README dice da dove scaricarli. Il sito va su GitHub Pages con `.github/workflows/pages.yml`, che copia `sito/` seguendo i link simbolici.

## Da dove vengono le misure

- **Dal file Eagle** (`Grove-Encoder v0.9b.brd`):
  - contorno 20×20 con due orecchie e due tacche;
  - fori Ø2,2 a ±10 mm;
  - encoder in (−0,635, 0), ruotato di 90°;
  - connettore J2 in (−1,016, 0), sul lato inferiore, ruotato di 270° e specchiato; impronta larga 12,2 mm.
- **Dal datasheet dell'encoder:** corpo 11,7 × 13,75 × 6,5 mm, boccola M7×0,75, albero Ø6 a D con piano a 4,5 mm.
- **Dal box d'ingombro del modello SolidWorks Seeed:** il retro sporge 7,99 mm dietro il fronte della scheda, da cui un connettore alto 6,4 mm; la punta dell'albero è a 22,6 mm, da cui circa 16 mm di albero sopra il corpo.

## Problemi aperti

1. **Il connettore Grove non è verificato.**
   - Non è certo se sia verticale o a 90°, né dove stia esattamente: nell'anteprima SolidWorks si intravede dalla tacca laterale.
   - Lo `.SLDPRT` è un formato chiuso, quindi serve una versione STEP del modello (da GrabCAD, o esportata da SolidWorks, Fusion o Onshape) oppure misure prese su un modulo reale.
   - Con lo STEP: convertirlo in STL, importarlo in OpenSCAD con `import()` al posto della scheda ricostruita, e correggere asola, altezza della scheda e cover.
2. **Coordinate.** Il contorno è stato ruotato di 90°, come il componente U2 nel file Eagle, per cui le orecchie stanno su x. Nel modello SolidWorks invece le orecchie risultano su y. Va verificata la coerenza tra encoder, connettore e contorno.
3. **Foro per il connettore Grove** (risolto): sotto ogni modulo la basetta ha un foro tondo Ø18 centrato sull'asse del modulo, dove il connettore della scheda affonda e passano spina e cavo. Il generatore lo taglia in automatico (tranne sotto i display a filo) e toglie i fori della griglia troppo vicini.
4. **Distanziali tra i piani** con fori Ø5: da scegliere (a scatto o con testa larga).
5. **Prossimi moduli** da fare con lo stesso linguaggio:
   - pulsanti;
   - anello LED (12 e 24);
   - barra LED;
   - sensore touch;
   - ToF;
   - servo con aletta;
   - motore a vibrazione;
   - accelerometro;
   - display OLED a filo.

## Convenzioni

- Misure in mm. Parametri in testa al file, commentati, raggruppati con i commenti `/* [Gruppo] */` del Customizer.
- Ogni modulo nel proprio file `.scad`, con gli stessi `module_r`, `edge_r`, `wall` e la stessa logica di fissaggio sulla griglia.
- **Moduli sempre simmetrici e centrati.** L'elemento d'interazione (albero, tasto, display) sta sull'asse del modulo, cioè in (0, 0) della cover. Se la scheda è asimmetrica, la si sposta dentro l'involucro (`board_off`), non si decentra il modulo.
- Le parti si stampano senza supporti. La cover si stampa **dritta, con lo zoccolo sul piatto** (il tetto fa ponte sulla cavità, le nervature sulle orecchie della scheda fanno ponte tra le pareti lunghe); manopola a faccia in giù; telaio piatto.
- Nelle anteprime la basetta ha gli angoli raccordati (r 8) e mostra solo fori interi, mai tagliati dal bordo.
- Lorenzo scrive in italiano; testi per gli studenti in inglese.
