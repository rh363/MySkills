---
name: standalone-docs
description: "Usa quando scrivi, riscrivi o accorci un documento descrittivo che leggeranno altre persone: analisi, proposta, idea, design doc, report, pagina o tab di Google Docs, soprattutto se nasce da una conversazione in chat. Per README, manuali e runbook usa docs-for-newcomers."
---

# Documenti che si reggono da soli

## Principio

Il lettore è un tecnico competente che **non ha letto la chat**. Sa cos'è un job di GitHub Actions o un operator Kubernetes; non sa cosa fa *quel* job, perché esiste, né come lo avete chiamato parlando. Il documento gli dà tutto il contesto specifico, in **meno di 5 minuti per tab**.

## Processo

1. **Domanda.** Scrivi in una riga a quale domanda risponde ogni tab. Due domande = due tab. Un documento senza tab vale come una tab sola.
2. **Censimento dei nomi.** Prima di scrivere, elenca il sistema di cui si parla, poi job, servizi, macchine, team e alias comparsi in chat. Per ognuno: nome reale, cosa fa, perché conta qui. È un appunto di lavoro: non va nel documento e non diventa un glossario.
3. **Buchi.** Se nella chat o nel codice manca cosa fa un elemento, cercalo o chiedilo ad Alex. Non dedurlo dal nome. Se resta ignoto e senza quel dato il lettore non capisce, scrivi `[da confermare: ...]` nel punto esatto, una volta sola. Gli altri dubbi (costi, responsabili, date) vanno nel messaggio di consegna, non nel documento.
4. **Bozza** con la forma qui sotto, scritta in un file.
5. **Conta** le parole di ogni tab con `wc -w`: massimo **800**, tabelle e codice inclusi (circa 5 minuti di testo tecnico).
6. **Controllo finale**, poi consegna.

## Forma di una tab

Nell'ordine:

1. **Apertura, 2–4 frasi**: cos'è il sistema e a cosa serve ("X è il servizio che…"), qual è il problema, qual è la conclusione o la richiesta al lettore.
2. **Contesto**: come funziona oggi, raccontato seguendo il flusso. Ogni elemento entra in scena quando serve, con il nome reale e cosa fa.
3. **Contenuto**: analisi o proposta. Accanto a ogni numero, se è misurato o stimato. Per ogni scelta, il motivo.
4. **Prossimi passi o decisione richiesta**, se ce ne sono.

Ogni tab si capisce anche aperta da sola: nomina il sistema e rispiega in una frase gli elementi che usa.

## Racconta, non elencare

Ogni sezione è scritta in **paragrafi che raccontano**: da dove si parte, cosa succede, perché è un problema, quale idea lo risolve e cosa comporta. Ogni frase si aggancia alla precedente con il suo legame logico ("perché", "quindi", "per questo", "in cambio"). Vale per contesto, analisi, idee, alternative, rischi e conclusioni: tre alternative sono un paragrafo che le confronta e arriva alla scelta, non tre punti.

Paragrafi brevi, 2–5 frasi, un concetto ciascuno. I titoli aiutano a orientarsi; il grassetto a inizio paragrafo non sostituisce il racconto. Il racconto collega i fatti che hai: cause, numeri ed effetti che non ti risultano non si aggiungono per rendere fluido il testo.

Due contenuti hanno una forma propria:

- **Passi da eseguire in ordine** → elenco numerato.
- **Gli stessi dati per più elementi** (tempi, costi, prima/dopo) → tabella, con il testo che dice cosa se ne ricava.

## Nomi e alias

- Usa il **nome reale**, quello che il lettore ritrova nel codice o nell'interfaccia.
- Se è troppo lungo da ripetere, presentalo una volta per tab e poi usa una **descrizione** che si capisce da sola: "il job `build-and-push-multiarch-operator-image` (da qui: *build dell'immagine*)".
- Un alias nato in chat non è un nome: sostituiscilo ovunque, anche in titoli, tabelle e diagrammi. Vale anche per "opzione B", "fase 2", "il fix di ieri": scrivi cosa sono ("cross-compilazione Go").
- Al posto del nome di una persona scrivi il motivo tecnico: "serve a evitare conflitti di porte", non "l'ha messo Marco".
- Spiega ciò che è specifico del progetto. Non spiegare i concetti che il lettore conosce già.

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
2. Il sistema stesso e ogni job, servizio o macchina hanno una frase che dice cosa fa, al primo uso in quella tab?
3. Ogni affermazione è nella chat, nel codice o in una misura? Ciò che è solo proposto è scritto come proposto, non come già fatto?
4. Il testo non nomina la conversazione né sé stesso ("come discusso", "questo documento è pensato per chi…")?
5. Ogni elenco puntato rimasto: si può raccontare in un paragrafo? Se sì, riscrivilo.
6. Ogni tab descrittiva è sotto le 800 parole **contate**?

Nel messaggio di consegna riporta le parole di ogni tab e i `[da confermare]` rimasti.
