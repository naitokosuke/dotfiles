{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

{
  ## System zsh files
  # /etc/zsh* puts packaged completions on fpath (#544). compinit and the
  # prompt are left to home-manager.
  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    promptInit = "";
  };

  ## Lix
  # nixd and devenv still link CppNix: lixPackageSets has no build of either
  # (#561).
  nix.package = pkgs.lix;

  ## GC: daily nix.gc, weekly nh
  # Weekly `nh clean all` also drops stale GC roots, which nix.gc does not.
  # home-manager's programs.nh.clean only cleans user profiles on Darwin.
  nix.gc = {
    automatic = true;
    interval = {
      Hour = 3;
      Minute = 15;
    };
    options = "--delete-older-than 14d";
  };
  launchd.daemons.nh-clean = {
    command = "${lib.getExe pkgs.nh} clean all --keep-since 14d";
    path = [ config.nix.package ];
    serviceConfig.RunAtLoad = false;
    serviceConfig.StartCalendarInterval = {
      Weekday = 0;
      Hour = 2;
      Minute = 15;
    };
  };
  nix.optimise = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 4;
      Minute = 15;
    };
  };

  ## Flakes, and no trusted user
  # The user is deliberately not in trusted-users, which amounts to root
  # (#560); devenv's cache is declared here instead. naitokosuke-dotfiles holds
  # what CI builds for this flake (#757).
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.channel.enable = false;
  nix.settings.substituters = [
    "https://devenv.cachix.org"
    "https://naitokosuke-dotfiles.cachix.org"
    "https://ryoppippi.cachix.org"
  ];
  nix.settings.trusted-public-keys = [
    "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
    "naitokosuke-dotfiles.cachix.org-1:qV7sclcKKVM/Lwuhk2i5AccGBTOOxuRJeAMdhoAbccY="
    "ryoppippi.cachix.org-1:b2LbtWNvJeL/qb1B6TYOMK+apaCps4SCbzlPRfSQIms="
  ];

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 5;
}
