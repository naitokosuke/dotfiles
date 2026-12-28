# GUI apps are Homebrew casks and CLIs come from Nix (#609), also for apps
# nixpkgs could build.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  ## Homebrew's version label
  # An input carries no tag, so the one brew-src is pinned to is read from its
  # url to label the nix-homebrew package (#432).
  brewUrl = (lib.importTOML ../../.tack/pins.toml).inputs.brew-src.url;
  brewTag = builtins.match "github:[^/]+/[^/]+/(.+)" brewUrl;
  brewVersion =
    if brewTag != null then
      lib.head brewTag
    else
      throw ''
        hosts/common/homebrew.nix expects the brew-src input to be pinned to a tag,
        so the nix-homebrew package can be labelled with that version (#432).
        .tack/pins.toml has it as: ${brewUrl}
      '';

  ## Sudo prompts go to a dialog
  # nom repaints over the terminal sudo prompt during cask upgrades (#416).
  # `sudo -A` never offers Touch ID, so Touch ID hosts keep the terminal
  # prompt (#504).
  sudoAskpass = pkgs.writeShellScript "homebrew-sudo-askpass" ''
    exec /usr/bin/osascript \
      -e 'set reply to display dialog "Homebrew needs administrator rights to update casks during nix-darwin activation." with title "darwin-rebuild" default answer "" with icon caution with hidden answer' \
      -e 'text returned of reply'
  '';
in

{
  nix-homebrew = {
    enable = true;
    package = {
      outPath = inputs.brew-src;
      name = "brew-${brewVersion}";
      version = brewVersion;
    };
    enableRosetta = false;
    user = config.naitokosuke.username;
    autoMigrate = true;
    taps = {
      "homebrew/homebrew-core" = inputs.homebrew-core;
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
      "productdevbook/homebrew-tap" = inputs.homebrew-productdevbook;
    };
    mutableTaps = false;
    # `brew shellenv` would put Homebrew ahead of the Nix profiles on every
    # interactive zsh start; environment.systemPath below adds the one
    # directory needed, after them.
    enableZshIntegration = false;
  };

  ## Homebrew on PATH, after Nix
  # For cask binaries such as `code`: after the Nix profiles, before the
  # system directories.
  environment.systemPath = lib.mkOrder 1100 [ "${config.homebrew.prefix}/bin" ];

  homebrew = {
    enable = true;

    ## Taps
    # Mirror the nix-homebrew-pinned taps into the Brewfile so `brew bundle`
    # cleanup does not try to untap them.
    taps = builtins.attrNames config.nix-homebrew.taps;

    ## Activation policy
    # HOMEBREW_NO_INSTALL_FROM_API reads casks from the pinned taps, so
    # activation converges on pins.lock.json (#363).
    onActivation = {
      autoUpdate = false;
      upgrade = true;
      cleanup = "uninstall";
      extraEnv = {
        HOMEBREW_NO_INSTALL_FROM_API = "1";
        # Casks with auto_updates update themselves. Upgrading one runs its
        # uninstall stanza, and rex-app's boots out the Rex server and every
        # session in it, including a switch run from Rex (#792).
        HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS = "1";
      }
      // lib.optionalAttrs (!config.security.pam.services.sudo_local.touchIdAuth) {
        SUDO_ASKPASS = "${sudoAskpass}";
      };
    };

    casks = [
      "adrafinil"
      "blender"
      "claude"
      "claude-duet"
      "dockdoor"
      "ghostty"
      "google-chrome"
      "monitorcontrol"
      "obs"
      "obsidian"
      "productdevbook/tap/portkiller"
      "rex-app"
      "thebrowsercompany-dia"
      "visual-studio-code"
    ];
  };
}
