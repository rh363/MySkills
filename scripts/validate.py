#!/usr/bin/env python3
"""Valida skill, agent e file OpenCode del repo.

Uso: python3 scripts/validate.py   (dalla root del repo o da qualunque cartella)
Esce con codice 1 se trova errori; gli avvisi non fanno fallire.
Richiede PyYAML.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
PLUGINS = ROOT / "plugins"
DEV_PLUGIN = PLUGINS / "alex-dev-skills"
OPENCODE = ROOT / "opencode"

NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
MAX_DESCRIPTION = 1024
MAX_SKILL_TOKENS = 5000
CHARS_PER_TOKEN = 3.5  # stima prudente per testo italiano + codice
MAX_AGENTS_MD_LINES = 60
EFFECTS = {"allow", "ask", "deny"}
OPENCODE_LEGACY_FIELDS = {"tools", "permission", "maxSteps", "temperature", "top_p", "prompt", "disable"}

errors: list[str] = []
warnings: list[str] = []


def rel(p: Path) -> str:
    return str(p.relative_to(ROOT))


def split_frontmatter(path: Path) -> tuple[dict, str]:
    text = path.read_text(encoding="utf-8")
    if not text.startswith("---\n"):
        errors.append(f"{rel(path)}: manca il frontmatter YAML")
        return {}, text
    end = text.find("\n---\n", 4)
    if end == -1:
        errors.append(f"{rel(path)}: frontmatter non chiuso")
        return {}, text
    try:
        data = yaml.safe_load(text[4:end]) or {}
    except yaml.YAMLError as exc:
        errors.append(f"{rel(path)}: frontmatter YAML non valido: {exc}")
        return {}, text
    return data, text[end + 5 :]


def check_description(path: Path, data: dict) -> None:
    desc = data.get("description")
    if not isinstance(desc, str) or not desc.strip():
        errors.append(f"{rel(path)}: description mancante")
    elif len(desc) > MAX_DESCRIPTION:
        errors.append(f"{rel(path)}: description di {len(desc)} caratteri (max {MAX_DESCRIPTION})")


def check_skills() -> set[str]:
    ids: set[str] = set()
    for skill_md in sorted(PLUGINS.glob("*/skills/*/SKILL.md")):
        folder = skill_md.parent.name
        data, _ = split_frontmatter(skill_md)
        if not NAME_RE.match(folder) or len(folder) > 64:
            errors.append(f"{rel(skill_md)}: il nome cartella deve essere kebab-case, max 64 caratteri")
        if data.get("name") != folder:
            errors.append(f"{rel(skill_md)}: name '{data.get('name')}' diverso dalla cartella '{folder}'")
        check_description(skill_md, data)
        tokens = int(len(skill_md.read_text(encoding="utf-8")) / CHARS_PER_TOKEN)
        if tokens > MAX_SKILL_TOKENS:
            warnings.append(f"{rel(skill_md)}: circa {tokens} token (limite consigliato {MAX_SKILL_TOKENS})")
        if skill_md.parent.parent.parent == DEV_PLUGIN:
            ids.add(folder)
    return ids


def check_claude_agents() -> None:
    for agent in sorted(PLUGINS.glob("*/agents/*.md")):
        data, _ = split_frontmatter(agent)
        if data.get("name") != agent.stem:
            errors.append(f"{rel(agent)}: name diverso dal nome file")
        check_description(agent, data)


def read_profile(path: Path) -> list[str]:
    entries = []
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.split("#", 1)[0].strip()
        if line:
            entries.append(line)
    return entries


def check_profiles(skill_ids: set[str]) -> None:
    profiles = sorted((OPENCODE / "profiles").glob("*.txt"))
    if not any(p.name == "core.txt" for p in profiles):
        errors.append("opencode/profiles/core.txt mancante")
    for profile in profiles:
        entries = read_profile(profile)
        if len(entries) != len(set(entries)):
            errors.append(f"{rel(profile)}: voci duplicate")
        for entry in entries:
            if entry not in skill_ids:
                errors.append(f"{rel(profile)}: skill '{entry}' non esiste in {rel(DEV_PLUGIN / 'skills')}")


def check_opencode_agents() -> None:
    for agent in sorted((OPENCODE / "agents").glob("*.md")):
        data, body = split_frontmatter(agent)
        check_description(agent, data)
        legacy = OPENCODE_LEGACY_FIELDS & set(data)
        if legacy:
            errors.append(f"{rel(agent)}: campi legacy non supportati da OpenCode V2: {sorted(legacy)}")
        if data.get("mode") not in {"primary", "subagent", "all"}:
            errors.append(f"{rel(agent)}: mode deve essere primary, subagent o all")
        steps = data.get("steps")
        if steps is not None and (not isinstance(steps, int) or steps <= 0):
            errors.append(f"{rel(agent)}: steps deve essere un intero positivo")
        rules = data.get("permissions", [])
        if not isinstance(rules, list):
            errors.append(f"{rel(agent)}: permissions deve essere una lista di regole")
            rules = []
        for i, rule in enumerate(rules):
            if not isinstance(rule, dict) or set(rule) != {"action", "resource", "effect"}:
                errors.append(f"{rel(agent)}: regola {i} deve avere solo action, resource, effect")
            elif rule["effect"] not in EFFECTS:
                errors.append(f"{rel(agent)}: regola {i} ha effect '{rule['effect']}'")
            elif rule["effect"] == "allow" and rule["action"] in ("*", "shell", "edit") and rule["resource"] == "*":
                # Vince l'ultima regola e quelle dell'agent seguono le globali:
                # un allow su "*" scavalcherebbe le conferme (ask) globali.
                errors.append(f"{rel(agent)}: regola {i} concede {rule['action']} su \"*\"; gli agent devono solo restringere")

        # Il corpo deve restare allineato alla versione Claude Code dello stesso agent.
        twin = DEV_PLUGIN / "agents" / agent.name
        if twin.exists():
            _, twin_body = split_frontmatter(twin)
            if twin_body.strip() not in body:
                errors.append(f"{rel(agent)}: il corpo non contiene più quello di {rel(twin)}; riallinea i due file")


def check_agents_md() -> None:
    agents_md = OPENCODE / "AGENTS.md"
    if not agents_md.exists():
        errors.append("opencode/AGENTS.md mancante")
        return
    lines = len(agents_md.read_text(encoding="utf-8").splitlines())
    if lines > MAX_AGENTS_MD_LINES:
        errors.append(f"opencode/AGENTS.md ha {lines} righe (max {MAX_AGENTS_MD_LINES})")


def check_versions() -> None:
    marketplace = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text(encoding="utf-8"))
    for entry in marketplace["plugins"]:
        manifest = ROOT / entry["source"] / ".claude-plugin" / "plugin.json"
        if not manifest.exists():
            errors.append(f"marketplace.json: {entry['name']} punta a {entry['source']} senza plugin.json")
            continue
        plugin = json.loads(manifest.read_text(encoding="utf-8"))
        if plugin.get("name") != entry["name"]:
            errors.append(f"{rel(manifest)}: name diverso da quello in marketplace.json")


def main() -> int:
    skill_ids = check_skills()
    check_claude_agents()
    check_profiles(skill_ids)
    check_opencode_agents()
    check_agents_md()
    check_versions()
    for w in warnings:
        print(f"AVVISO  {w}")
    for e in errors:
        print(f"ERRORE  {e}")
    print(f"{len(errors)} errori, {len(warnings)} avvisi")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
