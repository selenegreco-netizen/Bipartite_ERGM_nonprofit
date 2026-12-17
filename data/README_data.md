# File di input (non inclusi nel repository)

Questa cartella deve contenere i tre file elencati sotto. I file derivano dai microdati ISTAT del Censimento permanente delle istituzioni nonprofit 2021 e **non possono essere distribuiti**. Qui ne è descritta la struttura, per permettere a chi ottiene i microdati dall'ISTAT di ricostruirli. Le numerosità indicate sono quelle del campione analitico (non ponderate) e corrispondono alle Tabelle A1.2-A1.7 della tesi.

## 1\. `edge\_overall\_filtered.xlsx` — lista dei legami

|Colonna|Contenuto|
|-|-|
|`Source`|identificativo dell'organizzazione (da `COD\_QUESTIONARIO`)|
|`Target`|codice del tipo di entità: uno dei 14 valori `rel\_\*` elencati al punto 3|

Una riga corrisponde a un legame dichiarato, cioè a una «relazione significativa» con quel tipo di entità. Il file finale ha 108.098 righe e 37.982 organizzazioni distinte.

Passaggi di filtraggio (Tabella A1.2):

* dai 54.434 record del file censuario sono escluse le 4.410 organizzazioni senza relazioni indicate;
* sono escluse le 12.042 organizzazioni con soli legami verso entità individuali;
* sono rimosse le variabili dei legami verso entità individuali (`Rel\_Dest\_benef\_ut`, `Rel\_Donatori`, `Rel\_Soci`, `Rel\_Lav\_retr`, `Rel\_Volontari`).

Il file è prodotto da `python/02\_build\_edges.py` a partire da `matr\_rel\_2021.xlsx` (una riga per organizzazione, colonna `id` e 19 colonne `rel\_\*` con valori 0/1, una per tipo di destinatario). Lo script scrive prima `edge\_overall.xlsx` (19 tipi) e poi `edge\_overall\_filtered.xlsx`, che conserva solo i 14 tipi di entità collettive. Le organizzazioni senza legami verso entità collettive non compaiono nella lista e quindi restano fuori dalla rete.

## 2\. `matrix\_attr\_5\_with\_dummy.xlsx` — attributi delle organizzazioni

Una riga per organizzazione, con la colonna `Source` e le colonne seguenti. Tutti i valori sono testuali.

|Colonna|Valori|Variabile ISTAT di origine|Tabella della tesi|
|-|-|-|-|
|`org\_pw\_size`|`small` (fino a 10), `medium` (11-50), `large` (51 e oltre)|`DIPENDENTI` (conteggio)|A1.4|
|`vol\_activation\_size`|`low\_vol\_activation`, `significant\_vol\_activation`, `high\_vol\_activation` (stesse soglie)|`VOL` (conteggio)|A1.4|
|`mission\_cg`, `mission\_hr`, `mission\_sv`, `mission\_hr\_cg`, `mission\_sv\_cg`, `mission\_hr\_sv`, `mission\_hr\_sv\_cg`, `mission\_none`|`"0"` / `"1"`, mutuamente esclusive|`MISSION\_1`, `MISSION\_2`, `MISSION\_3`|A1.5|
|`activity\_target\_orientation\_ric`|`both`, `general\_collectivity\_orientation`, `social\_service\_orientation`|`Orientamento\_INP`|A1.6|
|`activity\_area\_ric\_\*` (9 colonne)|`"0"` / `"1"`, mutuamente esclusive|`ICNPO\_14`|A1.3|
|`legal\_form\_association`, `legal\_form\_cooperative`, `legal\_form\_fundation`, `legal\_form\_other`|`"0"` / `"1"`|`FORMA\_GIURIDICA`|A1.7|
|`geogr\_area\_nord\_ovest`, `geogr\_area\_nord\_est`, `geogr\_area\_centro`, `geogr\_area\_sud`, `geogr\_area\_isole`|`"0"` / `"1"`|`CODREG` (aggregazione NUTS-1)|A1.7|

Le variabili 0/1 dell'orientamento dell'utenza usate nel Modello C sono ricavate dal codice (`R/02\_assign\_attributes.R`) a partire da `activity\_target\_orientation\_ric`.

Il file è prodotto da `python/03\_recode\_attributes.py` a partire da `matrix\_attributes\_alfa.xlsx`. Codici ISTAT usati (vedi `docs/codebook\_variabili\_ISTAT\_2021.xlsx`):

|Variabile ISTAT|Codici|Categoria nel codice|
|-|-|-|
|Forma giuridica|1 Associazione; 2 Cooperativa sociale; 3 Fondazione; 4 Altra forma giuridica|`association`, `cooperative`, `fundation`, `other`|
|Settore di attività prevalente|1 Cultura e arte; 2 Sport; 3 Attività ricreative e di socializzazione|`art\_culture\_sport\_recreation`|
||4 Istruzione e ricerca|`education\_and\_research`|
||5 Sanità; 6 Assistenza sociale e protezione civile; 8 Sviluppo economico e coesione sociale|`socio\_economic\_activity`|
||7 Ambiente|`environment`|
||9 Tutela dei diritti e attività politica; 13 Relazioni sindacali e rappresentanza di interessi|`politics\_advocacy`|
||10 Filantropia e promozione del volontariato; 11 Cooperazione e solidarietà internazionale; 12 Religione; 14 Altre attività|`philanthropy\_and\_volunteering\_promotion`, `cooperation\_and\_international\_solidarity`, `religion`, `other`|
|Orientamento dell'utenza|1 Soltanto persone con specifici disagi; 2 Prevalentemente persone con specifici disagi|`social\_service\_orientation`|
||3 Sia persone con disagi sia altre persone|`both`|
||4 Collettività in generale|`general\_collectivity\_orientation`|
|Missione (tre item, 1 = sì, 2 = no)|promozione e tutela dei diritti; sostegno a persone in condizione di vulnerabilità; cura dei beni comuni|`hr`, `sv`, `cg` e loro combinazioni|
|Codice regione|01-22 (21 Bolzano, 22 Trento)|ripartizione geografica (`nord\_ovest`, `nord\_est`, `centro`, `sud`, `isole`)|



## 3\. `nodelist\_targets\_filtered.xlsx` — attributi dei tipi di entità

|`Source`|`field\_target`|`kind\_target`|Tipo di relazione nel questionario ISTAT|
|-|-|-|-|
|`rel\_publicentities`|`pubadminservices`|`collective\_entities`|Ministeri, enti, agenzie dello Stato|
|`rel\_reglocadm`|`pubadminservices`|`collective\_entities`|Regioni e enti pubblici locali|
|`rel\_localhealthauth`|`pubadminservices`|`collective\_entities`|Aziende sanitarie locali, ospedaliere o di servizi pubblici alla persona|
|`rel\_eduresinst`|`eduresearch`|`collective\_entities`|Scuole, università, enti di ricerca|
|`rel\_civilfund`|`ecofinancialcomm`|`collective\_entities`|Fondazioni di diritto civile|
|`rel\_bankingfund`|`ecofinancialcomm`|`collective\_entities`|Fondazioni ex bancarie|
|`rel\_creditinst`|`ecofinancialcomm`|`collective\_entities`|Istituti di credito|
|`rel\_privatesec`|`ecofinancialcomm`|`collective\_entities`|Altre imprese private|
|`rel\_IIlevorg`|`thirdsector`|`collective\_entities`|Organizzazioni di secondo livello|
|`rel\_npos`|`thirdsector`|`collective\_entities`|Altre istituzioni non profit|
|`rel\_politicalpartiesunions`|`organizedcivilsociety`|`collective\_entities`|Partiti politici, sindacati, associazioni di categoria|
|`rel\_socialnetmovements`|`organizedcivilsociety`|`collective\_entities`|Reti, movimenti sociali, gruppi di interesse generale|
|`rel\_religiousentities`|`religion`|`collective\_entities`|Enti religiosi|
|`rel\_media`|`media`|`collective\_entities`|Organi di stampa, emittenti radiotelevisive|

Esclusi dalla rete (entità individuali): `rel\_beneficiaries` (destinatari/beneficiari), `rel\_donors` (donatori), `rel\_associates` (soci), `rel\_paidworkers` (lavoratori retribuiti), `rel\_volunteers` (volontari).

Il file è prodotto da `python/04\_target\_nodelist.py`. 



4\. Dai file ISTAT alle due matrici di partenza

Gli script Python partono da due matrici già estratte dai microdati: `matr\_rel\_2021.xlsx` (relazioni) e `matrix\_attributes\_alfa.xlsx` (attributi, con le colonne `id`, `region`, `legal\_form`, `activity\_area`, `activity\_target\_orientation`, `mission\_right\_promo\_prot`, `mission\_support\_vulnerabilities`, `mission\_common\_goods`, `paid\_workers`, `volunteers`). Il passaggio dai file ISTAT a queste due matrici consiste nella selezione e ridenominazione delle variabili; `python/01\_add\_region\_names.py` aggiunge il nome della regione a partire dal codice.

