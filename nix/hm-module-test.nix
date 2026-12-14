# Valuta il modulo home-manager senza home-manager: dichiara solo le opzioni
# che il modulo usa (xdg.configFile, assertions) e controlla i file risultanti.
{ pkgs, self }:

let
  lib = pkgs.lib;

  stubs = {
    options.xdg.configFile = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule { options.source = lib.mkOption { type = lib.types.str; }; });
      default = { };
    };
    options.assertions = lib.mkOption { type = lib.types.listOf lib.types.attrs; default = [ ]; };
  };

  evalWith = settings: (lib.evalModules {
    modules = [ stubs (import ./hm-module.nix self) { programs.myskills.opencode = settings; } ];
  }).config;

  files = settings: builtins.attrNames (evalWith settings).xdg.configFile;
  failed = settings: builtins.filter (a: !a.assertion) (evalWith settings).assertions;

  default = files { enable = true; };
  withSeeweb = files { enable = true; profiles = [ "seeweb" ]; agentsMd = false; };
  bad = failed { enable = true; extraSkills = [ "does-not-exist" ]; };

  expect = cond: msg: if cond then "ok: ${msg}" else throw "hm-module test fallito: ${msg}";

  results = [
    (expect (files { } == [ ]) "disabilitato non installa nulla")
    (expect (builtins.elem "opencode/skills/tdd-prove-it" default) "core include tdd-prove-it")
    (expect (builtins.elem "opencode/AGENTS.md" default) "AGENTS.md installato di default")
    (expect (builtins.elem "opencode/agents/tdd-bug-fixer.md" default) "agent installati")
    (expect (!builtins.elem "opencode/skills/hexagonal-python-django" default) "seeweb è opt-in")
    (expect (builtins.elem "opencode/skills/hexagonal-python-django" withSeeweb) "profilo seeweb")
    (expect (builtins.elem "opencode/skills/root-cause-debugging" default) "nessun ID in conflitto con Superpowers")
    (expect (!builtins.elem "opencode/AGENTS.md" withSeeweb) "agentsMd = false")
    (expect (builtins.length bad == 1) "skill inesistente fa fallire l'assertion")
  ];
in
pkgs.writeText "myskills-hm-module-test" (lib.concatStringsSep "\n" results)
