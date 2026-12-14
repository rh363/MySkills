# Modulo home-manager per installare MySkills in OpenCode.
#
# Esempio (flake di home-manager):
#
#   imports = [ inputs.myskills.homeManagerModules.opencode ];
#   programs.myskills.opencode = {
#     enable = true;
#     superpowers = true;          # salta le skill già fornite da Superpowers
#     profiles = [ "core" ];       # aggiungi "seeweb" per lo stack Django/SvelteKit
#   };
self:
{ config, lib, ... }:

let
  cfg = config.programs.myskills.opencode;
  src = self.outPath;

  # Una skill per riga; ignora commenti (#) e righe vuote.
  readProfile = name:
    let
      file = "${src}/opencode/profiles/${name}.txt";
      lines = lib.splitString "\n" (builtins.readFile file);
      clean = map (l: lib.trim (builtins.head (lib.splitString "#" l))) lines;
    in
    if builtins.pathExists file then builtins.filter (l: l != "") clean
    else throw "myskills: profilo '${name}' inesistente in opencode/profiles/";

  overlap = readProfile "superpowers-overlap";

  skills = lib.subtractLists (lib.optionals cfg.superpowers overlap)
    (lib.unique (lib.concatMap readProfile ([ "core" ] ++ cfg.profiles) ++ cfg.extraSkills));

  agents = builtins.attrNames (lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".md" n)
    (builtins.readDir "${src}/opencode/agents"));
in
{
  options.programs.myskills.opencode = {
    enable = lib.mkEnableOption "le skill e gli agent di MySkills per OpenCode";

    profiles = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "seeweb" ];
      description = "Profili extra da opencode/profiles/ (core è sempre incluso).";
    };

    extraSkills = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "keycloak-oidc-patterns" ];
      description = "Skill singole di plugins/alex-dev-skills/skills/ da aggiungere ai profili.";
    };

    superpowers = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Salta le skill già fornite dal plugin Superpowers (opencode/profiles/superpowers-overlap.txt).";
    };

    agentsMd = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Installa opencode/AGENTS.md come ~/.config/opencode/AGENTS.md.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = map
      (s: {
        assertion = builtins.pathExists "${src}/plugins/alex-dev-skills/skills/${s}/SKILL.md";
        message = "myskills: la skill '${s}' non esiste.";
      })
      skills;

    xdg.configFile = lib.mkMerge [
      (lib.listToAttrs (map
        (s: lib.nameValuePair "opencode/skills/${s}" {
          source = "${src}/plugins/alex-dev-skills/skills/${s}";
        })
        skills))
      (lib.listToAttrs (map
        (a: lib.nameValuePair "opencode/agents/${a}" {
          source = "${src}/opencode/agents/${a}";
        })
        agents))
      (lib.mkIf cfg.agentsMd {
        "opencode/AGENTS.md".source = "${src}/opencode/AGENTS.md";
      })
    ];
  };
}
