---
name: standalone-docs
description: "Usa quando scrivi, riscrivi o accorci un documento descrittivo che leggeranno altre persone: analisi, proposta, idea, design doc, report, pagina o tab di Google Docs, soprattutto se nasce da una conversazione in chat. Per README, manuali e runbook usa docs-for-newcomers."
---

# Documenti che si reggono da soli

## Principio

Il lettore è un tecnico competente che **non ha letto la chat**. Sa cos'è un job di GitHub Actions o un operator Kubernetes; non sa cosa fa *quel* job, perché esiste, né come lo avete chiamato parlando. Il documento gli dà tutto il contesto specifico, in **meno di 5 minuti per tab**.

## Processo

1. **Domanda.** In un file temporaneo separato scrivi in una riga a quale domanda risponde ogni tab. Due domande = due tab. Un documento senza tab vale come una tab sola.
2. **Censimento dei nomi**, nello stesso file temporaneo. Una riga per il sistema e per ogni risorsa, campo, job, servizio, macchina, team, alias e opzione (A/B/C) comparsi in chat: `nome reale | alias da eliminare | il nome non dice che…`. Nell'ultima colonna va solo un fatto noto che il lettore non indovina dal nome; se non c'è, scrivi `-`. Domande e censimento non vanno nel documento, nemmeno come glossario.
3. **Buchi.** Se il nome non basta a capire un elemento e nella chat o nel codice manca la spiegazione, cercala o chiedila ad Alex. Non dedurlo dal nome. Se resta ignoto e senza quel dato il lettore non capisce, scrivi `[da confermare: ...]` nel punto esatto, una volta sola. Mai per un elemento con `-` nel censimento. Gli altri dubbi (costi, responsabili, date) vanno nel messaggio di consegna, non nel documento.
4. **Bozza** con la forma qui sotto, scritta in un file.
5. **Taglio.** Riapri la bozza con il censimento accanto. Per ogni riga con `-`, cerca il nome nel testo: se una frase dice cosa fa o cosa indica, riscrivila citando solo il nome.
6. **Conta** le parole di ogni tab con `wc -w`: massimo **800**, tabelle e codice inclusi (circa 5 minuti di testo tecnico).
7. **Controllo finale**, poi consegna.

## Forma di una tab

Nell'ordine:

1. **Apertura, 2–4 frasi**: cos'è il sistema e a cosa serve ("X è il servizio che…"), qual è il problema, qual è la conclusione o la richiesta al lettore.
2. **Contesto**: come funziona oggi, raccontato seguendo il flusso. Ogni elemento entra in scena quando serve, con il nome reale e ciò che il nome non dice.
3. **Contenuto**: analisi o proposta. Accanto a ogni numero, se è misurato o stimato. Per ogni scelta, il motivo.
4. **Prossimi passi o decisione richiesta**, se ce ne sono.

Ogni tab si capisce anche aperta da sola: nomina il sistema e riprende in breve gli elementi che il lettore non può capire dal nome.

## Racconta, non elencare

Ogni sezione è scritta in **paragrafi che raccontano**: da dove si parte, cosa succede, perché è un problema, quale idea lo risolve e cosa comporta. Ogni frase si aggancia alla precedente con il suo legame logico ("perché", "quindi", "per questo", "in cambio"). Vale per contesto, analisi, idee, alternative, rischi e conclusioni: tre alternative sono un paragrafo che le confronta e arriva alla scelta, non tre punti.

Paragrafi brevi, 2–5 frasi, un concetto ciascuno. I titoli aiutano a orientarsi; il grassetto a inizio paragrafo non sostituisce il racconto. Il racconto collega i fatti che hai: cause, numeri ed effetti che non ti risultano non si aggiungono per rendere fluido il testo.

Due contenuti hanno una forma propria:

- **Passi da eseguire in ordine** → elenco numerato.
- **Gli stessi dati per più elementi** (tempi, costi, prima/dopo) → tabella, con il testo che dice cosa se ne ricava.

## Spiega ciò che il nome non dice

L'ultima colonna del censimento decide cosa scrivere:

- **Colonna con `-`** (`host`, `port`, `tlsSecretName`): il nome basta. Citali insieme, in una sola frase che non li descrive, anche se ti è stato chiesto di descriverli tutti.
- **Colonna compilata** (`drainTimeout`): una o due frasi che riportano quel fatto, cioè perché esiste, quando entra in gioco, da cosa dipende o cosa succede se manca.

**Ripete i nomi**: "`host` indica l'host, `port` è la porta, `tlsSecretName` è il riferimento al Secret TLS e `drainTimeout` è il timeout di drain."

**Informa**: "Una `Route` si definisce con `host`, `port` e `tlsSecretName`. L'unico campo delicato è `drainTimeout`: durante un rilascio lascia finire le richieste in corso, e se è troppo basso i client ricevono errori 502."

Anche i concetti che il lettore conosce già (operator, finalizer, cron) si usano senza definirli.

## Nomi e alias

- Usa il **nome reale**, quello che il lettore ritrova nel codice o nell'interfaccia.
- Se è troppo lungo da ripetere, presentalo una volta per tab e poi usa una **descrizione** che si capisce da sola: "il job `build-and-push-multiarch-operator-image` (da qui: *build dell'immagine*)". La forma breve è fatta di parole comuni, mai l'alias usato in chat.
- Un alias nato in chat non è un nome: sostituiscilo ovunque, anche in titoli, tabelle e diagrammi. Vale anche per "opzione B", "fase 2", "il fix di ieri": scrivi cosa sono ("cross-compilazione Go").
- Al posto del nome di una persona scrivi il motivo tecnico: "serve a evitare conflitti di porte", non "l'ha messo Marco".

## Se una tab supera le 800 parole

Nell'ordine: togli ciò che non serve a rispondere alla domanda della tab (cronologia, tentativi scartati senza conseguenze, ripetizioni); poi dividi in due tab con domande diverse. "Mettici tutto" significa tutto ciò che serve al lettore, non tutto ciò che è stato detto.

**Tab di soli dati** (profiling, benchmark, log di misure): nessun limite. Contengono i numeri e una riga su come sono stati ottenuti. L'interpretazione va in una tab descrittiva, che rispetta il limite.

Se lo strumento che scrive su Google Docs non sa creare tab, dillo e consegna un testo separato per ogni tab, con il suo titolo.

## Esempio

**Prima**:

```markdown
- Mega-build: 21 min, lento per QEMU
- Opzione B: 5 min
- Vantaggi: sblocca anche il gate
```

**Dopo**:

```markdown
Il job `build-and-push-multiarch-operator-image` (da qui: *build
dell'immagine*) crea l'immagine container dell'operator per amd64 e arm64.
Dura 21 minuti perché compila la versione arm64 emulando il processore con
QEMU. Compilando invece da amd64 con `GOARCH=arm64` scende a 5 minuti
(misurato su un branch di prova).

Ne beneficia anche `gate`, il job che autorizza la pubblicazione solo se i
test sono passati: usa la stessa macchina e oggi aspetta che si liberi.
```

## Controllo finale

Rileggi il file dall'inizio come un collega di un altro team:

1. Cerca nel testo ogni alias del censimento: zero risultati?
2. Il sistema stesso e ogni elemento che non si capisce dal nome sono spiegati al primo uso in quella tab?
3. Nessun elemento con `-` nel censimento ha una spiegazione nel testo?
4. Ogni affermazione è nella chat, nel codice o in una misura? Ciò che è solo proposto è scritto come proposto, non come già fatto?
5. Il testo non nomina la conversazione né sé stesso ("come discusso", "questo documento è pensato per chi…")?
6. Ogni elenco puntato rimasto: si può raccontare in un paragrafo? Se sì, riscrivilo.
7. Ogni tab descrittiva è sotto le 800 parole **contate**?

Nel messaggio di consegna riporta le parole di ogni tab e i `[da confermare]` rimasti.
