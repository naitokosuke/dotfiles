{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  dupin = "/Applications/Dupin.app/Contents/MacOS/dupin";
  pinnedDupin = inputs.dupin.packages.${pkgs.stdenv.hostPlatform.system}.dupin;
  windowManagement = "${inputs.dupin}/examples/extensions/window-management";

  ## Hyper
  # Hyper is ⌃⌥⇧⌘: Caps Lock held (haipaki, home/haipaki.nix) or all four
  # modifiers pressed together. Dupin has no Hyper key of its own and matches
  # a chord's modifiers exactly, in any order, so each binding names all four.
  hyper = key: "ctrl+alt+shift+cmd+${key}";

  window = id: {
    target = "dupin";
    command = "window-management/${id}";
  };
in
{
  # haipaki, which sends the Hyper chords below, is set up in home/haipaki.nix.
  naitokosuke.requiredCasks."dupinapp/tap/dupin@nightly" =
    "home/dupin.nix configures and starts Dupin";

  ## config.jsonc
  # A store symlink, so the keys below show as Managed by Nix in Dupin's
  # Settings. Anything changed there instead is kept in Dupin's encrypted
  # storage on that Mac only.
  xdg.configFile."dupin/config.jsonc".source = (pkgs.formats.json { }).generate "dupin-config.jsonc" {
    "$schema" = "https://dupin.app/config.schema.json";

    telemetry = false;

    # A double-tapped Control is what is wanted, but Dupin's hotkey only takes
    # a chord (#691), so both Cmd+Space and Hyper+Space (Caps Lock, then
    # Space) open the panel. Cmd+Space is the hotkey: it shows and hides the
    # panel at once. Hyper+Space is a binding below.
    hotkey = "cmd+space";

    # Runs the folders in extensions/, which holds window-management below.
    extensions = true;

    # ↩ on a snippet pastes it into the front app, as Raycast does, rather
    # than only copying it. Uses the same Accessibility grant as the windows.
    snippet_paste = true;

    # Clipboard history, off by default. Its other keys keep their defaults:
    # a week of text, images and files, with password managers excluded.
    clipboard.enabled = true;

    bindings = {
      # Dupin takes one hotkey, so this chord runs `dupin open`, the command
      # line client inside Dupin.app. It only shows the panel; ⎋ hides it.
      ${hyper "space"} = {
        target = "command";
        command = "${dupin} open";
      };
      # ⌥⌘V opens clipboard history, so Finder's ⌥⌘V (Move Item Here) and
      # Paste Style in TextEdit and Pages no longer reach those apps.
      "alt+cmd+v" = {
        target = "dupin";
        command = "clipboard";
      };
      ${hyper "h"} = window "left-half";
      ${hyper "l"} = window "right-half";
      ${hyper "k"} = window "top-half";
      ${hyper "j"} = window "bottom-half";
      ${hyper "f"} = window "maximise";
      ${hyper "c"} = window "centre";
      ${hyper "n"} = window "next-display";
      # The arrow keys and M as well (#705). The extension has no command that
      # moves a window without resizing it, so ← and → are its halves.
      ${hyper "left"} = window "left-half";
      ${hyper "right"} = window "right-half";
      ${hyper "m"} = window "maximise";
      # ⌃E opens Emoji & Symbols, as Raycast's Search Emoji & Symbols did: the
      # extension bundled with Dupin, named by its package `emoji`. As a global
      # chord it takes ⌃E (move to the end of the line) from text fields and
      # shells.
      "ctrl+e" = {
        target = "dupin";
        command = "emoji";
      };
    };
  };

  ## Window management
  xdg.configFile."dupin/extensions/window-management".source = windowManagement;
  xdg.configFile."dupin/extension-grants.toml".source =
    pkgs.runCommand "dupin-extension-grants.toml" { }
      ''
        revision=$(${lib.getExe' pinnedDupin "dupin"} ext revision ${windowManagement})
        cat > $out <<EOF
        version = 1

        [packages.window-management]
        revision = "$revision"
        enabled = true
        grant = ["windows:read", "windows:arrange"]
        EOF
      '';

  launchd.agents.dupin = {
    enable = true;
    waitForNixStore = false;
    config = {
      ProgramArguments = [ dupin ];
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      ProcessType = "Interactive";
      EnvironmentVariables.XDG_CONFIG_HOME = config.xdg.configHome;
    };
  };

  ## A second instance
  # Dupin's own Launch at login starts another one next to the agent, and only
  # one can open the clipboard history (#915). Reading the login items needs
  # a permission prompt, so this counts processes. The extension host has an
  # argument, so -x leaves it out.
  home.activation.dupinSingleInstance = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ "$(/usr/bin/pgrep -fx ${dupin} | wc -l)" -gt 1 ]; then
      warnEcho "Dupin is running twice, which breaks its clipboard history. Remove Dupin from System Settings > General > Login Items, then run: pkill -x dupin; launchctl kickstart gui/$UID/org.nix-community.home.dupin"
    fi
  '';
}
