# La posizione strutturale del settore nonprofit italiano: modelli ERGM bipartiti

Codice per la replica delle analisi del Capitolo 2 e delle Appendici 1-5 della tesi di dottorato

> Greco, S. (2026), \*Il principio relazionale nella costruzione dell'oggetto: implicazioni metodologiche e funzioni euristiche in un'indagine strutturale del settore nonprofit italiano\*, Tesi di dottorato, Sapienza Università di Roma.

Le stesse stime sono riportate nell'articolo riprodotto nell'Annesso 1 della tesi (Greco e Zinilli, in sottomissione).

**Il repository contiene solo codice e documentazione. Non contiene dati.** I microdati ISTAT non possono essere ridistribuiti (vedi *Dati*). Per verificare che il codice funzioni è incluso un generatore di dati sintetici con la stessa struttura dei file originali.

\---

## Contenuto

```
README.md
.gitignore                         impedisce di pubblicare per errore dati e modelli stimati
data/README\_data.md                struttura dei file di input (i file non sono inclusi)
docs/codebook\_variabili\_ISTAT\_2021.xlsx  codebook ISTAT 2021 (solo etichette e modalità, nessun dato)
python/                            preparazione dei file di input dai microdati
  01\_add\_region\_names.py           nome della regione e codice NUTS-2 dal codice regione ISTAT
  02\_build\_edges.py                lista dei legami (19 tipi di destinatario, poi i 14 collettivi)
  03\_recode\_attributes.py          ricodifica degli attributi e variabili 0/1
  04\_target\_nodelist.py            attributi dei 14 tipi di entità (non contiene microdati)
  common.py                        funzioni di controllo comuni
R/
  00\_setup.R                       pacchetti, percorsi, seme, impostazioni di stima
  01\_build\_network.R               costruzione della rete bipartita dalla lista dei legami
  02\_assign\_attributes.R           attributi delle organizzazioni e dei tipi di entità
  functions.R                      stima e salvataggio degli output
  10\_A1\_ENDO\_FIELD.R               Modello A.1
  11\_B1\_EXO\_FIELD.R                Modello B
  12\_C1\_CONTROL\_FIELD.R            Modello C.1
  20\_A2\_ENDO\_TARGET.R              Modello A.2
  22\_C2\_CONTROL\_TARGET.R           Modello C.2
  run\_all.R                        esegue tutta la procedura nell'ordine
  extra/21\_EXO\_TARGET\_decay03.R    modello esplorativo non riportato nella tesi
synthetic/make\_synthetic\_data.R    genera dati sintetici per provare il codice R
synthetic/make\_synthetic\_raw.py    genera matrici sintetiche per provare gli script Python
output/                            cartella degli output (esclusa dal repository)
```

## Software

||Versione usata per le stime della tesi|
|-|-|
|R|4.4.3|
|ergm|4.10.1|
|network, statnet.common, readxl, dplyr|versioni correnti al momento della stima (non registrate)|
|writexl|solo per i dati sintetici|
|Python, pandas, openpyxl|preparazione dei file di input (provata con Python 3.13, pandas 3.0) \[DA COMPLETARE: versioni usate per la tesi]|

Le versioni di R ed ergm sono registrate nei file dei modelli stimati. Con versioni diverse di ergm le stime possono differire leggermente.

## Dati

**Fonte.** ISTAT, Censimento permanente delle istituzioni nonprofit, rilevazione 2021, microdati definitivi (54.434 record). Il legame tra un'organizzazione e un tipo di entità corrisponde alla dichiarazione di una «relazione significativa» con quel tipo di entità nel questionario.

**Accesso.** I microdati sono di titolarità dell'ISTAT e sono concessi con il vincolo di non comunicarli a terzi. Non possono quindi essere inclusi in questo repository. I ricercatori interessati possono richiederli all'ISTAT secondo le procedure per l'accesso ai microdati a fini di ricerca, descritte su https://www.istat.it/dati/microdati/ (file per la ricerca MFR o Laboratorio ADELE). Per richiederli occorre appartenere a un ente di ricerca riconosciuto dall'ISTAT. Per questa ricerca i dati sono stati richiesti tramite il SISTAN l'8 novembre 2024 e ricevuti il 30 gennaio 2025.

**Preparazione.** Il codice parte da tre file derivati dai microdati: lista dei legami, attributi delle organizzazioni, attributi dei tipi di entità. La loro struttura è descritta in `data/README\_data.md`, insieme ai passaggi con cui sono stati ottenuti dai microdati. Le ricodifiche corrispondono alle Tabelle A1.1-A1.7 della tesi.

## Esecuzione

### Preparazione dei file di input (Python)

Dalla cartella che contiene le due matrici estratte dai microdati (`matr\_rel\_2021.xlsx`, `matrix\_attributes\_alfa.xlsx`):

```bash
python <repo>/python/02\_build\_edges.py matr\_rel\_2021.xlsx
python <repo>/python/03\_recode\_attributes.py
python <repo>/python/04\_target\_nodelist.py
```

Gli script producono `edge\_overall\_filtered.xlsx`, `matrix\_attr\_5\_with\_dummy.xlsx` e `nodelist\_targets\_filtered.xlsx`, da copiare in `data/`.

### Stima dei modelli (R)

1. Collocare i tre file di input nella cartella `data/`.
2. Aprire il progetto in RStudio, oppure impostare come directory di lavoro la cartella del repository.
3. Eseguire `source("R/run\_all.R")`, oppure gli script nell'ordine numerico.

Gli output (modelli stimati in `.rds`, sintesi, diagnostiche MCMC, goodness-of-fit) vengono scritti in `output/`. **I file `.rds` dei modelli stimati contengono la rete completa con gli attributi delle organizzazioni, cioè i microdati: non vanno pubblicati né condivisi.** Il file `.gitignore` li esclude dal repository.

Sulla rete completa ogni modello richiede da decine di minuti ad alcune ore. Il numero di processi paralleli si imposta con la variabile d'ambiente `NPO\_CORES` (predefinito: 6, come nella tesi).

### Prova con dati sintetici

Solo Python (dalla cartella del repository):

```bash
python synthetic/make\_synthetic\_raw.py synthetic/raw
cd synthetic/raw
python ../../python/02\_build\_edges.py matr\_rel\_2021.xlsx
python ../../python/03\_recode\_attributes.py
python ../../python/04\_target\_nodelist.py
```

Solo R:

```r
source("synthetic/make\_synthetic\_data.R")
Sys.setenv(NPO\_DATA\_DIR = "synthetic/data", NPO\_OUT\_DIR = "synthetic/output", NPO\_TEST = "1")
source("R/run\_all.R")
```

I dati sintetici sono generati casualmente: servono a verificare che il codice giri, e i risultati non hanno alcun significato. Con `NPO\_TEST = "1"` le impostazioni MCMC sono ridotte, per cui le stime ottenute non sono confrontabili con quelle della tesi.

## Corrispondenza tra script e modelli della tesi

|Script|Modello nella tesi|Tabelle|Secondo insieme di nodi nel `b2factor`|
|-|-|-|-|
|`10\_A1\_ENDO\_FIELD.R`|Modello A (A.1)|5, A2.1|7 sfere istituzionali|
|`11\_B1\_EXO\_FIELD.R`|Modello B|5|7 sfere istituzionali|
|`12\_C1\_CONTROL\_FIELD.R`|Modello C.1|A2.1, A2.3|7 sfere istituzionali|
|`20\_A2\_ENDO\_TARGET.R`|Modello A.2|A2.2|14 tipi di entità|
|`22\_C2\_CONTROL\_TARGET.R`|Modello C.2|A2.2, A2.3|14 tipi di entità|
|`extra/21\_EXO\_TARGET\_decay03.R`|non riportato|—|14 tipi di entità; decadimento di `gwb1degree` = 0,3|

In tutti i modelli: `gwb1degree` con decadimento fisso 0,5 (salvo il modello esplorativo) e `gwb2dsp` con decadimento fisso 5. La scelta dei valori di decadimento è documentata nell'Appendice 3.

## Corrispondenza tra variabili del codice e categorie della tesi

### Organizzazioni (primo insieme di nodi)

|Variabile nel codice|Categorie|Nella tesi|
|-|-|-|
|`org\_pw\_size`|`small` (rif.), `medium`, `large`|dipendenti: fino a 10 (rif.), da 11 a 50, 51 e oltre|
|`vol\_activation\_size`|`low\_vol\_activation` (rif.), `significant\_vol\_activation`, `high\_vol\_activation`|volontari: fino a 10 (rif.), da 11 a 50, 51 e oltre|
|`mission\_\*`|`cg`, `hr`, `sv`, `hr\_cg`, `sv\_cg`, `hr\_sv`, `hr\_sv\_cg`; `none` (rif.)|missione: beni comuni (bc), diritti umani (du), sostegno alle vulnerabilità (sv) e loro combinazioni; nessun orientamento dichiarato (rif.)|
|`activity\_target\_orientation\_ric`|`both` (rif.), `general\_collectivity\_orientation`, `social\_service\_orientation`|orientamento dell'utenza: entrambi (rif.), collettività generale, vulnerabilità sociali|
|`activity\_target\_orientation\_ric\_\*`|variabili 0/1 derivate dalla precedente|stessa variabile, codificata 0/1 nel Modello C|
|`activity\_area\_ric\_art\_culture\_sport\_recreation`|0/1|cultura, sport e ricreazione|
|`activity\_area\_ric\_cooperation\_and\_international\_solidarity`|0/1|cooperazione e solidarietà internazionale|
|`activity\_area\_ric\_education\_and\_research`|0/1|istruzione e ricerca|
|`activity\_area\_ric\_environment`|0/1|ambiente|
|`activity\_area\_ric\_philanthropy\_and\_volunteering\_promotion`|0/1|filantropia e promozione del volontariato|
|`activity\_area\_ric\_politics\_advocacy`|0/1|tutela dei diritti e rappresentanza di interessi (ICNPO 9 e 13)|
|`activity\_area\_ric\_religion`|0/1|religione|
|`activity\_area\_ric\_socio\_economic\_activity`|0/1|sanità, assistenza sociale e sviluppo (ICNPO 5, 6 e 8)|
|`activity\_area\_ric\_other`|0/1 (rif.)|altre attività (rif.)|
|`legal\_form\_\*`|`association`, `cooperative`, `fundation`; `other` (rif.)|forma giuridica: associazione, cooperativa sociale, fondazione; altra forma (rif.)|
|`geogr\_area\_\*`|`nord\_est`, `centro`, `sud`, `isole`; `nord\_ovest` (rif.)|ripartizione geografica (NUTS-1)|

### Tipi di entità (secondo insieme di nodi)

|`field\_target` (modelli .1)|Sfera nella tesi|`type\_target` (modelli .2)|Tipo di entità nella tesi|
|-|-|-|-|
|`pubadminservices`|pubblica amministrazione|`rel\_reglocadm`|amministrazioni locali|
|||`rel\_publicentities`|istituzioni pubbliche nazionali|
|||`rel\_localhealthauth`|aziende sanitarie locali|
|`ecofinancialcomm`|economia e finanza|`rel\_creditinst`|istituti di credito|
|||`rel\_bankingfund`|fondazioni bancarie|
|||`rel\_civilfund`|fondazioni di diritto civile|
|||`rel\_privatesec`|imprese private|
|`eduresearch`|istruzione e ricerca|`rel\_eduresinst`|istituzioni di istruzione e ricerca|
|`religion`|religione|`rel\_religiousentities`|enti religiosi|
|`organizedcivilsociety`|politica e attivismo|`rel\_politicalpartiesunions`|partiti politici e sindacati|
|||`rel\_socialnetmovements`|movimenti sociali|
|`media`|media|`rel\_media`|media|
|`thirdsector` (rif.)|nonprofit (rif.)|`rel\_npos` (rif.)|altre istituzioni nonprofit (rif.)|
|||`rel\_IIlevorg`|organizzazioni di secondo livello|

## Note sulla riproducibilità

* **Stima.** Massima verosimiglianza Monte Carlo (MCMLE), con valori iniziali da pseudo-verosimiglianza, eseguita in parallelo su 6 processi (cluster PSOCK).
* **Parametri MCMC.** I valori impostati (burnin = 50.000, samplesize = 50.000, interval = 1.000, massimo 50 iterazioni MCMLE) sono valori di partenza. ergm 4 li adatta durante la stima per raggiungere una dimensione campionaria effettiva obiettivo (`MCMLE.effectiveSize = 64`, impostazione predefinita). Le stime della tesi sono arrivate a convergenza in 21-39 iterazioni.
* **Seme casuale.** È fissato all'inizio della sessione con `set.seed(123)`. La simulazione MCMC avviene però in processi paralleli che non ereditano questo seme, e nelle stime della tesi non era impostato un seme in `control.ergm()`. Una nuova esecuzione produce quindi stime che differiscono da quelle della tesi per la sola variabilità Monte Carlo. Per esecuzioni esattamente riproducibili si può impostare `SEED\_ERGM` in `R/00\_setup.R`.
* **Arrotondamento.** Nella tesi i coefficienti sono arrotondati alla terza cifra decimale.

## Licenza

Codice: MIT

## Come citare

Greco, S. (2026), *Il principio relazionale nella costruzione dell'oggetto: implicazioni metodologiche e funzioni euristiche in un'indagine strutturale del settore nonprofit italiano*, Tesi di dottorato, Sapienza Università di Roma. Codice: \[URL o DOI del repository].

## Contatti

Selene Greco — selene.greco@uniroma1.it

