{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "herdr-issue";
      runtimeInputs = [
        config.programs.gh.package
        pkgs.git
        pkgs.herdr
      ];
      text = ''
        exec ${lib.getExe pkgs.bun} ${./issue}/herdr.ts "$@"
      '';
    })
  ];
}
