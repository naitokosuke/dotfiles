{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # JSONC is valid Jsonnet, so this is a real parse that fails on bad input
  # (#364).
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

  # The patch re-signs the bundle, so VS Code's updater stops working: use
  # `brew upgrade --cask visual-studio-code`. Writing to the bundle needs the
  # terminal allowed under Privacy & Security > App Management.
  home.activation.vscodeBackground = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${lib.getExe pkgs.bun} ${./vscode-background.ts} apply \
      || warnEcho "VS Code background was not applied. Allow your terminal under App Management and switch again."
  '';
}
