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
