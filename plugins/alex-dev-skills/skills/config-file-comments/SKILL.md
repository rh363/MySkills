---
name: config-file-comments
description: "Usa quando scrivi o rivedi commenti in file di configurazione (YAML, TOML, .env, values.yaml Helm, INI): commenti brevi, utili e rivolti a chi apre il file per la prima volta."
---

# Commenti nei file di configurazione

## Il lettore

Scrivi per una persona che **non ha mai visto questo file**. Non conosce il progetto, la storia delle scelte, i nomi interni né le conversazioni in cui è nata la config. Deve capire cosa cambiare e cosa succede se lo cambia, senza chiedere a nessuno.

Il commento non è un appunto per te: è documentazione per qualcun altro.

## Prima di scrivere: chiedi la lingua

Chiedi **sempre** in che lingua scrivere i commenti, anche se il file ne usa già una (in quel caso proponila come default). Dentro un file usa una sola lingua.

## Cosa scrivere (solo ciò che si applica)

Per ogni chiave, includi le informazioni che il nome e il valore **non** dicono già:

- **cosa controlla**, in una frase
- **unità di misura** (secondi, MB, richieste/s…)
- **default** se diverso dal valore mostrato, o se la chiave è opzionale
- **valori ammessi** o intervallo
- **effetto pratico** di alzarlo/abbassarlo, se non ovvio
- **dipendenze** con altre chiavi o sistemi ("deve essere ≤ max_connections di PostgreSQL")
- **quando entra in vigore**: serve riavvio? reload a caldo?
- **segreti**: segnala che è un segreto e da dove arriva il valore; mai valori reali

Se una chiave è autoesplicativa e non ha nessuna di queste informazioni da aggiungere, **non commentarla**.

## Cosa NON scrivere

- **Parafrasi del nome**: `# porta` sopra `port: 8080` non aggiunge nulla.
- **Appunti personali e storia**: "ho messo 30 perché…", "per ora", "come discusso", "fix per il bug di ieri", "prima usavamo X". La storia va nel changelog, nel commit o in un ADR.
- **TODO**: in una config consegnata non ci vanno. Apri una issue.
- **Contesto dato per scontato**: "il solito cluster", "come su staging", nomi in codice interni senza spiegazione.
- **Riempitivi**: "Questa opzione permette di…", "Nota bene:", "Importante!" su tutto.

## Intestazione del file

In cima, poche righe che rispondano a:

1. quale programma legge il file e cosa configura
2. se le variabili d'ambiente lo sovrascrivono (e con quale prefisso)
3. come validarlo, se esiste un comando
4. dove trovare la reference completa, se esiste

## Esempio

**Prima** (appunti personali, parafrasi, manca l'utile):

```yaml
# config
# porta del server
port: 8080
# ho messo 30 perché con 10 andava in timeout su staging
timeout: 30
# TODO vedere se serve
max_conns: 100
# chiave api
api_key: sk-123abc
```

**Dopo**:

```yaml
# Configurazione di report-api.
# Ogni chiave può essere sovrascritta da una variabile d'ambiente con
# prefisso REPORT_ (es. REPORT_TIMEOUT=60). Le modifiche richiedono riavvio.
# Validazione: report-api config check -f config.yaml

port: 8080

# Secondi di attesa massima per una risposta dal database prima di
# restituire 504 al client. Sotto i 20 s i report mensili non completano.
timeout: 30

# Connessioni simultanee massime verso PostgreSQL; le richieste in eccesso
# restano in coda. Deve essere minore di max_connections del server DB.
max_conns: 100

# Segreto. Impostalo con REPORT_API_KEY; non scrivere qui il valore reale.
api_key: ""
```

## Note per formato

- **YAML / TOML / INI**: commento sopra la chiave, riga vuota tra blocchi logici.
- **.env / .env.example**: commento sopra ogni variabile; in `.env.example` valori segnaposto, mai reali.
- **Helm `values.yaml`**: usa `# --` sopra la chiave, così `helm-docs` genera la tabella della reference.
- **JSON**: non ha commenti. Documenta nello JSON Schema (`description`) o in un file di reference separato.
- **Chiavi opzionali**: mostrale commentate con il loro default, così il lettore sa che esistono.

```yaml
# Livello di log: debug | info | warn | error. Default: info.
# log_level: info
```

## Controllo finale

Rileggi ogni commento come se non conoscessi il progetto:

1. Lo capisco senza chiedere a nessuno?
2. C'è una parola che conosce solo chi ha scritto il file?
3. Racconta come ci si è arrivati invece di cosa fa? → togli la storia.
4. Posso togliere una parola senza perdere informazione? → toglila.
5. Manca unità, default, valori ammessi o effetto di un cambio? → aggiungili.
