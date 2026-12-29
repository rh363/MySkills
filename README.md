# MySkills

Skill e agent di sviluppo personali per stack polyglot (Go/Python/TypeScript), utilizzabili in **Claude Code** (marketplace di plugin) e in **OpenCode** (script di installazione o modulo home-manager).

Il repo contiene due plugin:

- `alex-dev-skills`: 17 skill + 3 agent di sviluppo (TDD, debugging, hexagonal architecture, sicurezza, release, docs).
- `secondbrain`: skill per gestire un second brain su Obsidian (standup, teardown, rollup, weekly review). Solo Claude Code.

- **Autore**: Alex Massaroni ([rh363](https://github.com/rh363))
- **Licenza**: MIT
- **Versione**: 0.2.0 (vedi [CHANGELOG.md](CHANGELOG.md))

## Perché esiste

I bundle di skill generici (1400+ skill) sono rumorosi e portano rischi di sicurezza. I repo full-stack TS-centric non coprono il mio stack (Python/Go backend + SvelteKit/Flutter frontend). `MySkills` è il compromesso: **17 skill + 3 agent**, ognuna pensata per essere usata almeno una volta a settimana, riscritte da zero ispirandosi a fonti battle-tested ([obra/superpowers](https://github.com/obra/superpowers), [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills), [anthropics/skills](https://github.com/anthropics/skills)).

Vedi [ATTRIBUTIONS.md](ATTRIBUTIONS.md) per le attribuzioni di ispirazione.

## Installazione in Claude Code

Da dentro Claude Code:

```
/plugin marketplace add rh363/MySkills
/plugin install alex-dev-skills@MySkills
```

Claude Code attiverà automaticamente le skill rilevanti in base a quello che stai facendo. Puoi anche invocarle esplicitamente: `usa tdd-prove-it per questo fix`.

## Installazione in OpenCode

OpenCode legge le skill da `~/.config/opencode/skills/`, gli agent da `~/.config/opencode/agents/` e le regole globali da `~/.config/opencode/AGENTS.md`. Questo repo installa lì:

- le **skill del profilo `core`** ([opencode/profiles/core.txt](opencode/profiles/core.txt)): 11 skill generiche. La lista è corta apposta, perché i modelli open source più piccoli scelgono male quando le skill sono tante;
- gli agent **`tdd-bug-fixer`** e **`security-reviewer`** in formato OpenCode, con permessi espliciti ([opencode/agents/](opencode/agents/));
- un **`AGENTS.md` globale** di meno di 60 righe con le regole di lavoro: Go, operator Kubernetes, TDD, hexagonal ([opencode/AGENTS.md](opencode/AGENTS.md)).

Le skill specifiche dello stack Python/Django/SvelteKit/Keycloak stanno nel profilo opzionale `seeweb` ([opencode/profiles/seeweb.txt](opencode/profiles/seeweb.txt)).

### Con lo script

Prerequisiti: bash 4 o superiore, git.

```bash
git clone https://github.com/rh363/MySkills ~/src/MySkills
cd ~/src/MySkills
./install-opencode.sh --dry-run     # mostra cosa farebbe
./install-opencode.sh               # installa con symlink: un git pull aggiorna tutto
```

Opzioni utili:

| Opzione | Effetto |
|---|---|
| `--profile seeweb` | Aggiunge le skill del profilo `seeweb`. |
| `--copy` | Copia i file invece di creare symlink. |
| `--no-agents-md` | Non installa `AGENTS.md`. |
| `--force` | Sostituisce un `AGENTS.md` esistente; il tuo finisce in `AGENTS.md.bak`. |
| `--uninstall` | Rimuove solo ciò che lo script ha installato e ripristina il backup di `AGENTS.md`. |

Lo script non sovrascrive mai file che non ha installato lui: tiene l'elenco in `~/.config/opencode/.myskills-manifest`. La cartella di destinazione si cambia con `OPENCODE_CONFIG_DIR`.

Verifica: avvia OpenCode e chiedi `quali skill hai a disposizione?`. Devono comparire le skill del profilo, e `@tdd-bug-fixer` deve essere tra gli agent.

### Con Nix e home-manager

Nel `flake.nix` della tua configurazione:

```nix
{
  inputs.myskills.url = "github:rh363/MySkills";
  inputs.myskills.inputs.nixpkgs.follows = "nixpkgs";

  # nel modulo home-manager:
  imports = [ inputs.myskills.homeManagerModules.opencode ];
  programs.myskills.opencode = {
    enable = true;
    profiles = [ ];                   # [ "seeweb" ] per lo stack Django/SvelteKit
    extraSkills = [ ];                # skill singole, es. [ "keycloak-oidc-patterns" ]
    agentsMd = true;                  # false se gestisci AGENTS.md a parte
  };
}
```

Le opzioni sono documentate in [nix/hm-module.nix](nix/hm-module.nix). Il modulo scrive solo in `xdg.configFile."opencode/..."`, quindi non tocca il tuo `opencode.jsonc`.

### Note su OpenCode

- OpenCode legge anche `~/.claude/skills/` e, in assenza di `~/.config/opencode/AGENTS.md`, `~/.claude/CLAUDE.md`. Se sulla stessa macchina usi Claude Code e vedi skill doppie, imposta `OPENCODE_DISABLE_CLAUDE_CODE=1`.
- Per chiedere conferma prima di caricare una skill, aggiungi a `opencode.jsonc` una regola `{ "action": "skill", "resource": "<id>", "effect": "ask" }`.
- I nomi delle skill non coincidono con quelli di [Superpowers](https://github.com/obra/superpowers), quindi puoi installare entrambi. `root-cause-debugging` si chiamava `systematic-debugging` fino alla 0.1.0 ed è stata rinominata perché OpenCode identifica le skill solo per nome.
- `context-engineering` e `release-bumper` restano solo per Claude Code: la prima parla di `CLAUDE.md`, il secondo non è ancora stato portato.

## Le 17 skill

### Core — universali

| Skill | Quando scatta |
|---|---|
| [`tdd-prove-it`](plugins/alex-dev-skills/skills/tdd-prove-it/SKILL.md) | Quando stai per fixare un bug o implementare una feature: scrivi prima il test che fallisce (RED → GREEN → REFACTOR). |
| [`root-cause-debugging`](plugins/alex-dev-skills/skills/root-cause-debugging/SKILL.md) | Bug non banali, flaky, distribuiti: processo in 5 step (reproduce → localize → reduce → fix → guard). |
| [`context-engineering`](plugins/alex-dev-skills/skills/context-engineering/SKILL.md) | Setup `CLAUDE.md`, packing strategy, evitare context overload nelle sessioni. |
| [`git-worktrees`](plugins/alex-dev-skills/skills/git-worktrees/SKILL.md) | Lavoro parallelo su più branch (feature + hotfix, review + dev). |

### Security

| Skill | Quando scatta |
|---|---|
| [`owasp-security-focused`](plugins/alex-dev-skills/skills/owasp-security-focused/SKILL.md) | Input utente, auth, DB, upload, deserializzazione: threat model + OWASP Top 10 2025 + quirk Python/Go. |
| [`secrets-hygiene`](plugins/alex-dev-skills/skills/secrets-hygiene/SKILL.md) | Gestione credenziali e token: no-leak in log/git/sessioni, rotazione ordinata. |

### Platform & delivery

| Skill | Quando scatta |
|---|---|
| [`api-contract-first`](plugins/alex-dev-skills/skills/api-contract-first/SKILL.md) | Progetti o modifichi API HTTP/gRPC con client e server in linguaggi diversi: OpenAPI/Protobuf come single source of truth, codegen, `oasdiff` in CI. |
| [`dependency-upgrade-discipline`](plugins/alex-dev-skills/skills/dependency-upgrade-discipline/SKILL.md) | Configuri Renovate/Dependabot o valuti upgrade: batched settimanali, changelog review, SCA (pip-audit / govulncheck / npm audit) in CI. |
| [`semver-keepachangelog`](plugins/alex-dev-skills/skills/semver-keepachangelog/SKILL.md) | Decidi un version bump, prepari release, aggiorni CHANGELOG o definisci policy breaking: SemVer 2.0 + Keep a Changelog + ADR + MIGRATION.md. |

### Documentazione

| Skill | Quando scatta |
|---|---|
| [`docs-for-newcomers`](plugins/alex-dev-skills/skills/docs-for-newcomers/SKILL.md) | README, docs tecniche, manuali, runbook: testi concisi e completi per chi non conosce il progetto. |
| [`standalone-docs`](plugins/alex-dev-skills/skills/standalone-docs/SKILL.md) | Analisi, proposte, design doc e Google Docs: chiari per chi non ha letto la chat, senza alias, ogni tab sotto i 5 minuti (800 parole). |
| [`config-file-comments`](plugins/alex-dev-skills/skills/config-file-comments/SKILL.md) | Commenti in YAML, TOML, `.env`, `values.yaml` Helm, INI: brevi, utili, senza storia né appunti. |

### Custom Seeweb — il differenziatore

| Skill | Quando scatta |
|---|---|
| [`hexagonal-architecture`](plugins/alex-dev-skills/skills/hexagonal-architecture/SKILL.md) | Base language-agnostic ports & adapters: dependency rule, error flow, anti-pattern. Usa questa per Go o altri stack. |
| [`hexagonal-python-django`](plugins/alex-dev-skills/skills/hexagonal-python-django/SKILL.md) | Backend Python con Django + Django Ninja: layout `core/`, Container singleton, `<Service>Deps`, NinjaAPI exception handlers, Pydantic Settings, Logger+Audit sempre presenti. |
| [`frontend-sveltekit-spa`](plugins/alex-dev-skills/skills/frontend-sveltekit-spa/SKILL.md) | Frontend SvelteKit SPA (Svelte 5/4, TS, node adapter): `$lib/svelte/page/<feature>/`, Zod + `$env/dynamic/public`, API client fetch+Zod, `oidc-spa`+Keycloak, Paraglide, micro-frontend iframe + postrobot. |
| [`celery-idempotency`](plugins/alex-dev-skills/skills/celery-idempotency/SKILL.md) | Task Celery con side effect: idempotency key, state guard SQL, distributed lock. |
| [`keycloak-oidc-patterns`](plugins/alex-dev-skills/skills/keycloak-oidc-patterns/SKILL.md) | Integrazione Keycloak/OIDC: Auth Code + PKCE, JWT RS256, state/nonce, JWKS caching. |

## I 3 agent

Gli agent orchestrano più skill in una pipeline obbligata. Sono invocati esplicitamente (es. `usa tdd-bug-fixer su questo bug`) o auto-attivati quando Claude Code riconosce il contesto dalla `description`.

| Agent | Quando usarlo | Compone |
|---|---|---|
| [`tdd-bug-fixer`](plugins/alex-dev-skills/agents/tdd-bug-fixer.md) | Bug report o fix richiesto: forza pipeline reproduce → failing test → fix minimale → regression guard. | `tdd-prove-it` + `root-cause-debugging` |
| [`security-reviewer`](plugins/alex-dev-skills/agents/security-reviewer.md) | Review read-only di diff/PR prima del merge: secrets, input boundary, OWASP, auth/authz, supply chain. | `owasp-security-focused` + `secrets-hygiene` |
| [`release-bumper`](plugins/alex-dev-skills/agents/release-bumper.md) | Preparazione release: legge `[Unreleased]`, decide bump SemVer, aggiorna tutti i manifest, sposta sezione con data ISO, aggiorna link compare, genera skeleton `MIGRATION.md` su MAJOR, crea commit + tag annotata. **Non pusha** — quello resta manuale. | `semver-keepachangelog` |

## Struttura del repo

```
MySkills/
├── .claude-plugin/marketplace.json      # marketplace Claude Code
├── plugins/
│   ├── alex-dev-skills/                 # sorgente unica di skill e agent
│   │   ├── .claude-plugin/plugin.json
│   │   ├── skills/<17 skill>/SKILL.md
│   │   └── agents/<3 agent>.md          # formato Claude Code
│   └── secondbrain/                     # solo Claude Code
├── opencode/
│   ├── AGENTS.md                        # regole globali per OpenCode
│   ├── agents/<2 agent>.md              # formato OpenCode V2 (permissions, steps)
│   └── profiles/*.txt                   # quali skill installare
├── install-opencode.sh
├── flake.nix + nix/                     # modulo home-manager e check
├── scripts/validate.py                  # validazione di skill, agent e profili
├── CHANGELOG.md
└── README.md, ATTRIBUTIONS.md, CONTRIBUTING.md, LICENSE
```

Le skill esistono in un solo posto (`plugins/alex-dev-skills/skills/`): OpenCode le usa così come sono. Gli agent OpenCode hanno un frontmatter diverso ma lo stesso corpo di quelli Claude Code; `scripts/validate.py` fallisce se i due corpi divergono.

## Contribuire / aggiungere nuove skill

Per progetti personali; contributi esterni non attivamente cercati ma ben accetti via PR se allineati con il principio "una skill vale se la uso almeno una volta a settimana".

Vedi [CONTRIBUTING.md](CONTRIBUTING.md) per il formato di una nuova skill.

## Validazione

```bash
nix flake check                 # validate.py + shellcheck + test del modulo home-manager
python3 scripts/validate.py     # senza Nix (richiede PyYAML)
claude plugin validate .        # manifest Claude Code
```

La CI esegue `nix flake check` su ogni pull request.

## Filosofia

- **Minimalismo**: nessuna skill "nice to have". Se non la uso, la rimuovo.
- **Zero script eseguibili** nelle skill per adesso (ridotta attack surface).
- **Riscrittura ispirata, non copia**: format proprio, esempi adattati allo stack, zero issue licenze.
- **Italiano body, inglese tecnico**: coerente con come penso.
