# Ctrl+Space and Ctrl+Option+Space switch the input source by default, so both
# hotkeys are disabled. Spotlight's Cmd+Space is disabled too: it opens Dupin
# (home/dupin.nix), the launcher.
{ config, lib, ... }:

let
  user = lib.escapeShellArg config.system.primaryUser;
  activateSettings = "/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings";
in
{
  system.defaults.CustomUserPreferences = {
    "com.apple.symbolichotkeys" = {
      AppleSymbolicHotKeys = {
        # "Select the previous input source" (Ctrl+Space)
        "60" = {
          enabled = false;
        };
        # "Select the next source in the Input Menu" (Ctrl+Option+Space)
        "61" = {
          enabled = false;
        };
        # "Show Spotlight search" (Cmd+Space)
        "64" = {
          enabled = false;
        };
      };
    };
  };

  system.activationScripts.postActivation.text = ''
    echo "applying the keyboard shortcut settings..." >&2
    launchctl asuser "$(id -u -- ${user})" sudo --user=${user} -- ${activateSettings} -u ||
      echo "warning: could not apply the keyboard shortcut settings" >&2
  '';
}
