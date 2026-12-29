---
name: docs-for-newcomers
description: "Usa quando scrivi o rivedi README, docs tecniche, manuali, guide operative o runbook: testi concisi e completi, rivolti a chi non conosce il progetto."
---

# Docs e manuali per chi arriva da zero

## Il lettore

Scrivi per una persona che **non ha mai visto il progetto**: non conosce la storia, i nomi interni, le scelte fatte, l'ambiente in cui lavora il team. Deve riuscire a fare la cosa per cui ha aperto la pagina senza chiedere a nessuno.

La doc non è un diario di sviluppo né un appunto per te.

## Prima di scrivere

1. **Chiedi sempre la lingua** della doc. Se il repo ne usa già una, proponila come default, ma chiedi comunque.
2. Chiarisci **chi legge** (sviluppatore, operatore, cliente) e **cosa deve fare** dopo averla letta. Se non è chiaro, chiedi.
3. Scegli il tipo di pagina e non mescolarlo:
   - **Tutorial**: impara facendo, percorso guidato.
   - **Guida / manuale (how-to)**: ottenere un risultato preciso.
   - **Reference**: elenco completo e asciutto (API, opzioni, comandi).
   - **Spiegazione**: il perché di un design o di un concetto.

## Cosa deve esserci

- In apertura, **1–2 frasi**: cos'è e cosa ci fa il lettore.
- **Prerequisiti espliciti**: versioni, permessi, accessi, strumenti.
- **Passi numerati** all'imperativo, un'azione per passo, con il comando esatto da copiare.
- **Come verificare** che un passo è andato bene (output atteso).
- **Cosa fare se fallisce**: errori comuni con causa e soluzione.
- **Rollback** per le procedure che modificano sistemi.
- **Termini definiti** al primo uso, o un link a dove sono definiti.
- Percorsi, nomi di file, variabili e valori **reali e completi**, non "il solito file".

## Spiegare e istruire

Ogni sezione fa una di queste due cose, e la forma dipende da quale:

- **Spiega** (cos'è, come funziona, perché è fatto così, quando serve) → **paragrafi che raccontano**, legati da "perché", "quindi", "in cambio". Vale anche per ciò che il sistema fa in sequenza: "Quando applichi un `Bucket`, l'operator confronta la spec con l'ultima applicata. Se è cambiata, chiama lo storage e poi aggiorna lo stato." Più motivi di design si raccontano uno dopo l'altro in frasi complete, senza etichette in grassetto a inizio paragrafo. Il racconto collega i fatti che hai: cause, numeri ed effetti che non ti risultano non si aggiungono per rendere fluido il testo.
- **Istruisce o si consulta** (passi del lettore, prerequisiti, opzioni, errori comuni) → passi numerati, elenchi e tabelle, da scorrere mentre si lavora.

## Cosa togliere

- **Appunti e storia**: "come abbiamo fatto per staging", "prima usavamo X", "l'ho sistemato perché…". Vanno nel changelog o in un ADR.
- **Contesto dato per scontato**: "il solito script", "come sai", nomi in codice senza spiegazione.
- **Riempitivi**: "In questa sezione vedremo…", riassunti finali che ripetono la pagina, "semplicemente", "basta".
- **Ripetizioni**: una cosa si dice una volta, nel posto giusto, e altrove si linka.
- **Struttura gonfiata**: niente titoli per sezioni di due righe, niente tabelle per due elementi.

## Esempio

**Prima**:

```markdown
## Setup
Per far partire tutto basta lanciare il solito script, poi sistemare il .env
come abbiamo fatto per staging. Se dà errore sul certificato è il problema di
Traefik, riavviarlo.
```

**Dopo**:

````markdown
## Avvio in locale

Prerequisiti: Docker 24 o superiore, accesso in lettura al registry
`registry.example.com`.

1. Crea il file delle variabili d'ambiente partendo dall'esempio:

   ```bash
   cp .env.example .env
   ```

2. In `.env` imposta almeno `DATABASE_URL` e `KEYCLOAK_ISSUER`
   (descritte in [Configurazione](config.md)).

3. Avvia i servizi:

   ```bash
   docker compose up -d
   ```

4. Verifica che l'API risponda:

   ```bash
   curl -s localhost:8000/health
   ```

   Output atteso: `{"status":"ok"}`.

Se il passo 4 fallisce con un errore TLS, il proxy Traefik non ha ancora
caricato il certificato locale. Riavvialo con `docker compose restart traefik`
e ripeti la verifica.
````

## Manuali e runbook: schema di una procedura

```markdown
## <Risultato da ottenere, es. "Ruotare il certificato TLS">

Quando serve: <situazione in una frase>.
Prerequisiti: <accessi, strumenti, finestra di manutenzione>.
Impatto: <downtime, utenti coinvolti, durata stimata>.

1. <azione> — comando — output atteso
2. ...

Verifica finale: <come capire che è tutto a posto>.
Rollback: <passi per tornare indietro>.
Problemi comuni: <sintomo → causa → soluzione>.
```

Gli avvisi ("questo passo riavvia il servizio") vanno **prima** del passo, non dopo.

## Controllo finale

Rileggi la pagina come se fossi nuovo nel team:

1. Posso completare il compito senza chiedere a nessuno?
2. C'è un termine, un percorso o un nome che conosce solo chi l'ha scritto?
3. Ogni comando è copiabile e ha un modo per verificarne l'esito?
4. C'è storia o ragionamento personale? → spostalo o toglilo.
5. Le parti che spiegano sono raccontate in paragrafi, non spezzate in punti?
6. Posso tagliare una frase senza perdere informazione? → tagliala.
