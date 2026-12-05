# herdr-issue starts work on an issue in one command (#643): a worktree as a
# top-level Herdr space of its own (#648), with Claude started in it
# on the issue URL. The logic is ./issue/herdr.ts run by Bun; herdr itself is
# a system package (hosts/common/packages.nix), and the `claude` the pane
# starts is the sandboxed one from ./claude-sandbox.nix.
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
