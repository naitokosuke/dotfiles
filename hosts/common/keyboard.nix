# Ctrl+Space and Ctrl+Option+Space switch the input source by default and
# collide with editor and shell keybinds, so both hotkeys are disabled.
# Spotlight's Cmd+Space is disabled as well: Dupin is the launcher (home/dupin.nix).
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
}
