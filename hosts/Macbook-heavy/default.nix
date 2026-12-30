# The MacBook Air, the one host with Touch ID.
{ config, ... }:

{
  security.pam.services.sudo_local.touchIdAuth = true;

  system.defaults.NSGlobalDomain."com.apple.keyboard.fnState" = true;

  home-manager.users.${config.naitokosuke.username} =
    { config, ... }:
    {
      programs.ssh.settings."100.77.216.8" = {
        User = config.naitokosuke.username;
        SecurityKeyProvider = "/usr/lib/ssh-keychain.dylib";
        IdentityFile = "${config.home.homeDirectory}/.ssh/id_ecdsa_sk_rk_ssh";
        IdentitiesOnly = true;
      };

      programs.nix-plist-manager.options.applications.systemSettings.trackpad.moreGestures = {
        notificationCenter = false;
        swipeBetweenFullScreenApplications = "Swipe Left or Right with Four Fingers";
      };
    };

  programs.nix-plist-manager.options.applications.systemSettings.general.softwareUpdate.automaticallyInstallApplicationUpdatesFromTheAppStore =
    false;

  ## Display timeout
  # power.sleep.display cannot tell battery from power adapter.
  programs.nix-plist-manager.options.applications.systemSettings.lockScreen = {
    turnDisplayOffOnBatteryWhenInactive = "For 10 minutes";
    turnDisplayOffOnPowerAdapterWhenInactive = "For 30 minutes";
  };
}
