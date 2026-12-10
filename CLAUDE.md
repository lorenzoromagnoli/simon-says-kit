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

- `scad/grove_encoder_module.scad`: modello parametrico OpenSCAD, con tutte le misure come variabili in testa al file. La variabile `part` sceglie cosa produrre:
  - `assembly`: vista d'insieme;
  - `cover`, `knob` e `frame`: parti da stampare, già orientate (cover dritta, manopola a faccia in giù);
  - `board`, `pcb`, `encoder`, `connector`, `plate`: riferimenti.
- `scad/kit_common.scad`: parti comuni a tutti i moduli (parametri del sistema, zoccolo con rivetti, contorno Grove 1U, telaio, nervature, basetta e rivetti di riferimento). I nuovi moduli lo usano con `include`; l'encoder per ora ha ancora il suo codice, da portare sulla libreria.
- `scad/button_led_module.scad`: pulsante di Simon sulla scheda nostra (`pcb/led-button` v0.3, 28 × 22). Cover 36 × 28 × 9,8 (zoccolo 69 × 33, `plinth_m` 2,5).
  - Il cappuccio Ø20 (traslucido, cielo da 1,2) si infila nella cover **da sotto** prima della scheda: una flangia Ø23 alla base si appoggia sotto il tetto su una sede a 45°, e un perno centrale preme il tasto. La molla del tasto lo tiene contro la sede.
  - La scheda sta su un telaio con 4 perni nei suoi fori; due nervature della cover (x 12,4–14,4, fuori dai piedini Grove) premono i bordi dall'alto.
  - Foro nella basetta a T sotto i tre Grove (il generatore lo taglia con `tHole`).
  - Parti: `cover`, `cap`, `frame`. Da misurare: altezza del tasto (1,9 dal modello KMR2), dei Grove (6,4) e dei piedini che sporgono sopra (2). Gli export del pulsante (STL e modelli per il sito) si rifanno con `tools/export_button.sh`.
  - La versione precedente (Grove Button + NeoPixel) è in `scad/archivio/`.
- `pcb/led-button/`: scheda nostra per il pulsante (decisa il 9/12/2026 al posto di Grove Button + NeoPixel), pensata per il montaggio a mano. Dalla v0.3 è **28 × 22** (raggio 1, niente orecchie Grove: in 20×20 con 3 Grove a foro passante non ci stava, scelto da Lorenzo il 9/12/2026), con 4 fori Ø2,2 a (±11,8, ±8,8) per i perni del telaio. La cover del pulsante va rifatta su queste misure.
  - Sopra: tasto SMD C&K KMR2 4,2 × 2,8 × 1,9 al centro (scelto il 10/12/2026 perché impronta e modello 3D sono nella libreria standard di KiCad; variante di forza KMR211G o KMR221G da decidere), con VCC_BTN portato sotto per non spezzare il piano +5V, 4 WS2812B 5050 a (±6,5, ±5), traslatore 74AHCT1G125 con C6 accanto, condensatori in 0603 (C5 in 0805).
  - Sotto: 3 Grove verticali a foro passante Seeed 110990030 (impronta `4P-2.0` presa dal Rotary Angle Seeed), con il gancio verso il bordo: LED IN a sinistra (x −11), LED OUT a destra (x +11), BTN in alto (y −8,1). I piedini sbucano sopra: il cappuccio deve lasciarli liberi.
  - Il tasto usa la tensione del suo cavo (VCC_BTN), separata dai 5 V dei LED.
  - `netlist.json` è la fonte: `generate.py` (da lanciare con il Python di KiCad, `~/Applications/KiCad/KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3`) rigenera schema, impronta Grove (`kit.pretty`) e circuito stampato con le piste (funzione `routes`).
  - Controlli: `kicad-cli sch erc` e `kicad-cli pcb drc --schematic-parity --refill-zones --save-board` (tutti a zero). KiCad 10 è in `~/Applications/KiCad`.
  - `out/`: schema in PDF, render, STEP e `jlcpcb/` (Gerber zip, BOM e CPL; codici LCSC da verificare o cercare).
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
- `sito/generatore.html`: generatore parametrico delle basette, a tutto schermo. Parte in 3D (posa inclinata). Anche l'assonometria usa il 3D, con una camera ortografica e il piano orizzontale (si gira trascinando); il vecchio disegno SVG resta solo se manca WebGL con una basetta quadrata vuota e nessuna colonna aperta. In alto: "+ Aggiungi componenti" apre a sinistra i moduli veri del kit (encoder e pulsante LED, con miniature renderizzate dalle STL; sotto, l'elenco di quelli in progettazione preso da `inventario.json`), "+ Aggiungi livello" aggiunge un piano sopra. In 3D e in assonometria un clic su una basetta apre a destra il suo editor (forma, griglia, asola, case, distanza dal piano sotto, SVG per il taglio), un clic su un componente apre il suo (anteprima 3D esplosa, colori PolyTerra di corpo e accento per singolo modulo, etichetta, duplica, elimina); trascinandoli i componenti si spostano anche da un piano all'altro. Il profilo si modifica in "Profilo 2D". I moduli si agganciano col centro su un foro della griglia: così i 4 rivetti (±25, ±8,66, cioè ±2,5 passi e ±1 riga) cadono nei fori; un rivetto senza foro (bordo, asola, case, altro modulo) è disegnato in rosso con un avviso. Materiali PBR e colori come il sito (chiavi `kit-body`/`kit-acc` in localStorage); i moduli con `modello` nell'inventario (campo `inv` in `MODS`) usano le STL vere in 3D e i loro `parti` in assonometria; "Esplodi" solleva le parti. Stato salvato in localStorage (`basette7`); `window.__gen` serve solo ai test.
  - `grove-button/`, `grove-rotary-angle/`, `grove-oled-066/`: file Eagle Seeed e `board.json` con contorno, fori e posizione dei componenti. Il pulsante è in Eagle 5 binario, quindi le sue quote sono stimate dal PDF.
  - `servo-sg90/`: TowerPro SG90 al posto del servo Grove; disegno quotato nel PDF, il resto da misurare.
  - Tutte le schede Grove 1U condividono lo stesso contorno 20×20 (`1U-DIM-W/-DRILL`), con fori Ø2,2 a ±10.

Esportare una parte (aggiungere `--export-format=binstl` per STL binarie):

```
openscad -o stl/grove_encoder_cover.stl -D 'part="cover"' scad/grove_encoder_module.scad
openscad -o stl/grove_encoder_knob.stl  -D 'part="knob"'  scad/grove_encoder_module.scad
openscad -o stl/grove_encoder_frame.stl -D 'part="frame"' scad/grove_encoder_module.scad
```

Controllo compenetrazioni dell'assemblato (da rifare dopo ogni modifica al modello): `python3 tools/interference.py` (encoder) e `python3 tools/interference.py button`. L'unica compenetrazione attesa è scheda–cover, circa 6 mm³ in tutti e due: è il precarico di 0,1 mm delle nervature.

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
