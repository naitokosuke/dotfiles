# Weekly, after the Nix store jobs in hosts/common/nix.nix (#828). The version is
# pinned because the shim's own default predates 12.19, the first to clear the
# clone cache that fills the store on macOS.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  log = "${config.home.homeDirectory}/Library/Logs/pnpm-store-prune.log";
in
{
  launchd.agents.pnpm-store-prune = {
    enable = true;
    waitForNixStore = false;
    config = {
      ProgramArguments = [
        (lib.getExe' pkgs.naitokosuke.vite-plus "vp")
        "env"
        "exec"
        "--package-manager"
        "pnpm@12.31.0"
        "pnpm"
        "store"
        "prune"
      ];
      StartCalendarInterval = [
        {
          Weekday = 0;
          Hour = 5;
          Minute = 0;
        }
      ];
      StandardOutPath = log;
      StandardErrorPath = log;
    };
  };
}
