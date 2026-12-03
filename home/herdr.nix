# herdr-issue starts work on an issue in one command (#643): a worktree as a
# Herdr space grouped under the repository's space, with Claude started in it
# on the issue URL. The logic is ./herdr-issue.ts run by Bun; herdr itself is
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
        exec ${lib.getExe pkgs.bun} ${./herdr-issue.ts} "$@"
      '';
    })
  ];
}
