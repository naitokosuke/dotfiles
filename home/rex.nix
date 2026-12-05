# Rex does not watch its config: run `rex config reload` after a rebuild.
# `rex` comes from the cask, so rex-issue takes it from PATH (#659).
{
  config,
  lib,
  pkgs,
  ...
}:

{
  xdg.configFile."rex/init.lua".source = ./rex/init.lua;

  ## Font size
  # Rex keeps Settings > Terminal > Typography > Font size (12 pt by default)
  # in its preferences file, com.superlogical.rex.plist.
  # cmd+= and cmd+- write the same key, and the next switch resets it (#670).
  targets.darwin.defaults."com.superlogical.rex"."Workspace.terminalFontPointSize" = 16;

  home.packages = [
    (pkgs.writeShellApplication {
      name = "rex-issue";
      runtimeInputs = [
        config.programs.gh.package
        pkgs.git
      ];
      text = ''
        exec ${lib.getExe pkgs.bun} ${./issue}/rex.ts "$@"
      '';
    })
  ];
}
