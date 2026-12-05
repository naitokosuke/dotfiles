# settings.json and keybindings.json come from naitokosuke/vscode-settings,
# pinned as a flake input, so a change there arrives with
# `nix flake update vscode-settings`. The editor itself is a cask
# (hosts/common/homebrew.nix).
{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  ## JSONC to JSON
  # keybinding.jsonc upstream has comments and trailing commas, which VS Code
  # reads but nothing else does. JSONC is valid Jsonnet input, so this is a
  # real parse at build time: invalid input fails the build instead of being
  # silently corrupted (#364).
  keybindings-json = pkgs.runCommand "keybindings.json" { } ''
    ${lib.getExe' pkgs.jsonnet "jsonnet"} ${inputs.vscode-settings}/keybinding.jsonc -o $out
  '';
in
{
  home.file = {
    "Library/Application Support/Code/User/settings.json".source =
      "${inputs.vscode-settings}/.vscode/settings.json";

    "Library/Application Support/Code/User/keybindings.json".source = keybindings-json;
  };

  ## Background image
  # VS Code has no setting for a background image, so ./vscode-background.ts
  # patches the workbench CSS inside the app bundle. It is host setup rather
  # than editor config, so it lives here and not in vscode-settings (#631).
  # A VS Code update reverts it, and the next switch applies it again. The
  # script ad-hoc re-signs the bundle, so VS Code's own updater no longer
  # accepts updates: run `brew upgrade --cask visual-studio-code` instead. macOS
  # App Management blocks writes to the bundle unless the terminal running the
  # switch is allowed under System Settings > Privacy & Security > App
  # Management, so a failure only warns instead of failing activation.
  home.activation.vscodeBackground = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${lib.getExe pkgs.bun} ${./vscode-background.ts} apply \
      || warnEcho "VS Code background was not applied. Allow your terminal under App Management and switch again."
  '';
}
