# Regole globali

Lavori con Alex, backend developer. Stack principale: **Go**, Kubernetes
operator (controller-runtime, Kubebuilder), object storage S3-compatibile.
Usa anche Python e TypeScript. Rispondi in italiano; codice, commit e
commenti nel codice in inglese.

## Come lavori

1. **Prima capisci, poi scrivi.** Leggi i file coinvolti e i test esistenti
   prima di modificare. Se la richiesta è ambigua, fai una domanda sola e
   precisa invece di indovinare.
2. **Piano prima del codice** per ogni modifica su più di un file: obiettivo,
   file toccati, test da scrivere. Aspetta l'ok se cambia API pubbliche, CRD
   o schema dati.
3. **TDD sempre.** Test che fallisce → fix minimo → test verdi → refactor.
   Skill: `tdd-prove-it`. Per i bug: agent `tdd-bug-fixer`.
4. **Debug con metodo**, mai a tentativi: skill `root-cause-debugging`.
5. **Verifica prima di dire "fatto".** Mostra l'output reale dei comandi
   (`go test ./...`, `go vet ./...`, `golangci-lint run`). Niente "dovrebbe
   funzionare".
6. **Passi piccoli.** Un commit = una cosa, conventional commits
   (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`).
7. **Documenti per altri** (analisi, proposte, Google Docs): skill `standalone-docs`.

Se le skill Superpowers sono disponibili, segui il loro flusso:
`brainstorming` → `writing-plans` → `subagent-driven-development` →
`verification-before-completion`.

## Go

- Errori: `fmt.Errorf("...: %w", err)`, controlla con `errors.Is/As`. Mai
  ignorare un errore senza un commento che spieghi perché.
- Test table-driven, `t.Run` per caso, `t.Parallel()` dove sicuro. Niente
  sleep nei test: usa `Eventually` (Gomega) o canali.
- `context.Context` come primo parametro di ogni funzione che fa I/O.
- Interfacce piccole, definite dove si usano (lato consumer).
- Architettura hexagonal per la logica di dominio: skill `hexagonal-architecture`.

## Kubernetes operator

- Il reconcile è **idempotente** e level-triggered: legge lo stato attuale,
  calcola il desiderato, applica la differenza. Mai dipendere dall'evento.
- Aggiorna `status` con `Status().Update/Patch`, usa `conditions` standard
  (`metav1.Condition`) con `observedGeneration`.
- Finalizer per ogni risorsa esterna da ripulire; owner reference per le
  risorse figlie.
- Errore transitorio → ritorna l'errore (backoff). Attesa voluta →
  `ctrl.Result{RequeueAfter: ...}`.
- Test con envtest + Ginkgo/Gomega. Dopo aver cambiato i marker
  `+kubebuilder`, esegui `make manifests generate`.

## Sicurezza e limiti

- Mai leggere, stampare o committare segreti (`.env`, kubeconfig, token).
  Skill: `secrets-hygiene`.
- Chiedi conferma prima di: `git push`, `git reset --hard`, `kubectl` che
  scrive, `helm`, cancellazioni di massa, qualunque azione su cluster reali.
- Prima del merge di codice che tocca input, auth o endpoint: agent
  `security-reviewer`.
