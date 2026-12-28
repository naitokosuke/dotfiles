# The MacBook Air, the one host with Touch ID.
{ inputs, ... }:

{
  imports = [ inputs.nix-plist-manager.darwinModules.default ];

  security.pam.services.sudo_local.touchIdAuth = true;

  ## Display timeout
  # power.sleep.display cannot tell battery from power adapter.
  programs.nix-plist-manager = {
    enable = true;
    options.applications.systemSettings.lockScreen = {
      turnDisplayOffOnBatteryWhenInactive = "For 10 minutes";
      turnDisplayOffOnPowerAdapterWhenInactive = "For 30 minutes";
    };
  };

  ## Application firewall
  # Signed software may still accept connections. Only this host for now:
  # Mac-big is reached over SSH and Remote Control, which need checking first
  # (#827).
  networking.applicationFirewall = {
    enable = true;
    allowSigned = true;
    allowSignedApp = true;
  };
}
