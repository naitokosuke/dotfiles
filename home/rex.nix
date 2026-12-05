# Rex is a terminal and multiplexer on libghostty (#635). The app is a cask
# (hosts/common/homebrew.nix); only its Lua config is managed here. The file
# is a read-only link into the store, so it changes only through this
# repository. The server does not watch it: run `rex config reload` after a
# rebuild.
#
# rex-issue is the Rex counterpart of herdr-issue (./herdr.nix, #659): a
# worktree for an issue as a Rex session of its own, with Claude started in it
# on the issue URL. The logic is ./issue/rex.ts run by Bun; `rex` itself comes
# from the cask, so it is taken from PATH rather than from runtimeInputs.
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
