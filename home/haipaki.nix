# haipaki turns Caps Lock into the Hyper key that home/dupin.nix binds:
# holding it adds ⌃⌥⇧⌘ to the keys pressed, the same as pressing those four
# modifiers, and tapping it alone sends ⎋. It replaces the Hyperkey cask
# (#693) and is built from source here.
#
# Like Dupin, its home-manager module only declares the package and a launchd
# agent that starts the app from the Nix store at login; nothing runs at
# activation. The build is ad hoc signed, so macOS asks for Accessibility again
# after a switch that rebuilds haipaki (README.md); .tack/pins.toml keeps it off our
# nixpkgs so that happens only when haipaki changes. The module itself is
# imported in hosts/common/home-manager.nix.
{
  programs.haipaki = {
    enable = true;
    # haipaki's default leaves ⇧ out, because macOS uses some ⌃⌥⇧⌘ chords
    # itself: Caps Lock+. starts a sysdiagnose, as ⌃⌥⇧⌘. does. The tap keeps
    # its default: ⎋ on a tap of up to 200 ms.
    settings.hyper_modifiers = [
      "control"
      "option"
      "shift"
      "command"
    ];
  };
  launchd.agents.haipaki.waitForNixStore = false;
}
