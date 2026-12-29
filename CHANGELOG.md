# Changelog

Tutte le modifiche rilevanti a questo progetto sono documentate in questo file.

Il formato segue [Keep a Changelog](https://keepachangelog.com/it-IT/1.1.0/)
e il progetto adotta [Semantic Versioning](https://semver.org/lang/it/).
Le versioni si riferiscono al plugin `alex-dev-skills` e al marketplace.

## [Unreleased]

### Added

- Skill `standalone-docs` (profilo `core`): documenti descrittivi leggibili da
  chi non ha seguito la chat: narrazione invece di elenchi puntati, niente alias,
  ogni tab sotto le 800 parole, nessuna spiegazione che ripete il nome.
  `opencode/AGENTS.md` la richiama.

### Changed

- `docs-for-newcomers`: le parti che spiegano sono raccontate in paragrafi;
  procedure, prerequisiti e reference restano elenchi e tabelle.
- `semver-keepachangelog`: `Context`, `Decision` e `Consequences` degli ADR sono
  in prosa. Le voci del CHANGELOG restano elenchi.

### Removed

- Plugin `secondbrain` (skill e comando `/schedule` per Obsidian): progetto
  abbandonato.

### Security

- Agent OpenCode: tolta da `tdd-bug-fixer` la regola `"*": allow`, che
  scavalcava le conferme globali (git push, sudo, rm -rf, kubectl...) e i deny
  sui `.env`. Gli agent ora aggiungono solo restrizioni; `security-reviewer`
  può eseguire anche `git status` e `go vet`. `scripts/validate.py` rifiuta
  gli allow su `"*"`.

## [0.2.0] - 2026-12-14

### Added

- Supporto OpenCode: `install-opencode.sh` installa skill, agent e `AGENTS.md`
  globale in `~/.config/opencode/`, con profili (`core`, `seeweb`), modalità
  symlink o copia, `--dry-run` e `--uninstall`.
- Modulo home-manager (`homeManagerModules.opencode`) nel nuovo `flake.nix`.
- `opencode/AGENTS.md`: regole globali per Go, operator Kubernetes, TDD e
  hexagonal, sotto le 60 righe.
- Agent `tdd-bug-fixer` e `security-reviewer` in formato OpenCode V2, con
  permessi espliciti.
- Skill `docs-for-newcomers` e `config-file-comments`.
- `scripts/validate.py` e workflow CI con `nix flake check`.

### Changed

- **Breaking**: la skill `systematic-debugging` si chiama ora
  `root-cause-debugging`, per non andare in conflitto con l'omonima skill di
  Superpowers in OpenCode, dove le skill non hanno namespace.
- README riorganizzato con le istruzioni per entrambi i tool.
- Descrizioni di marketplace e plugin aggiornate.

## 0.1.0

### Added

- Prima versione: 14 skill e 3 agent per Claude Code, plugin `secondbrain`.

[Unreleased]: https://github.com/rh363/MySkills/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/rh363/MySkills/releases/tag/v0.2.0
