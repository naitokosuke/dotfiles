# Dupin, the launcher that replaces Raycast (#688). The app is the
# dupin@nightly cask rather than the flake's package: the cask is signed with a
# Developer ID, so macOS keeps its Accessibility grant across updates, while a
# Nix build is ad hoc signed and would lose it on every rebuild (#556). Only
# config.jsonc and the window-management extension come from here.
{
  inputs,
  pkgs,
  ...
}:

let
  jsonFormat = pkgs.formats.json { };

  ## Hyper
  # Hyperkey turns Caps Lock into ⌃⌥⌘ without ⇧, so a Hyper chord is these
  # three modifiers. Dupin has no Hyper key of its own.
  hyper = key: "ctrl+alt+cmd+${key}";

  window = id: {
    target = "dupin";
    command = "window-management/${id}";
  };
in
{
  naitokosuke.requiredCasks = {
    "dupinapp/tap/dupin@nightly" = "home/dupin.nix writes the configuration of Dupin";
    hyperkey = "home/dupin.nix binds Hyper chords that Caps Lock sends through Hyperkey";
  };

  ## config.jsonc
  # A store symlink, so the keys below show as Managed by Nix in Dupin's
  # Settings. Anything changed there instead is kept in Dupin's encrypted
  # storage on that Mac only.
  xdg.configFile."dupin/config.jsonc".source = jsonFormat.generate "dupin-config.jsonc" {
    "$schema" = "https://dupin.app/config.schema.json";

    # A double-tapped Control is what is wanted, but Dupin's hotkey only takes
    # a chord (#691), so both Ctrl+Space and Hyper+Space (Caps Lock, then
    # Space) open the panel. Ctrl+Space is the hotkey: it shows and hides the
    # panel at once. Hyper+Space is a binding below.
    hotkey = "ctrl+space";

    # Runs the folders in extensions/, which holds window-management below.
    extensions = true;

    # ↩ on a snippet pastes it into the front app, as Raycast does, rather
    # than only copying it. Uses the same Accessibility grant as the windows.
    snippet_paste = true;

    bindings = {
      # Dupin takes one hotkey, so this chord runs `dupin open`, the command
      # line client inside Dupin.app. It only shows the panel; ⎋ hides it.
      ${hyper "space"} = {
        target = "command";
        command = "/Applications/Dupin.app/Contents/MacOS/dupin open";
      };
      ${hyper "h"} = window "left-half";
      ${hyper "l"} = window "right-half";
      ${hyper "k"} = window "top-half";
      ${hyper "j"} = window "bottom-half";
      ${hyper "f"} = window "maximise";
      ${hyper "c"} = window "centre";
      ${hyper "n"} = window "next-display";
    };
  };

  ## Window management
  # Upstream's example extension, pinned by the `dupin` input. It does not
  # ship with the app. The windows:read and windows:arrange grants are given
  # once in Dupin, and kept while the extension asks for nothing more.
  xdg.configFile."dupin/extensions/window-management".source =
    "${inputs.dupin}/examples/extensions/window-management";
}
