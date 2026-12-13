# Hyperkey turns Caps Lock into the Hyper key that home/dupin.nix binds. It
# keeps its settings in com.knollsoft.Hyperkey.plist, so pin them here instead
# of setting them by hand on each Mac (#693). Accessibility is still granted
# by hand: it is a TCC permission, not a preference.
#
# Hyperkey reads these when it starts, so quit and reopen it after a rebuild
# that changes them.
{
  naitokosuke.requiredCasks.hyperkey = "home/hyperkey.nix writes the settings of Hyperkey, whose Hyper key home/dupin.nix binds";

  targets.darwin.defaults."com.knollsoft.Hyperkey" = {
    # Remap Caps Lock to the Hyper key.
    keyRemap = 1;
    capsLockRemapped = 2;

    # The modifiers the Hyper key sends, as NSEvent modifier flags:
    # ⌃ 0x40000 + ⌥ 0x80000 + ⌘ 0x100000, without ⇧ 0x20000. The Hyper chords
    # in home/dupin.nix are these three.
    hyperFlags = 1835008;

    launchOnLogin = true;
  };
}
