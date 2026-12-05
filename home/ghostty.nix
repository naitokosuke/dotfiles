{
  programs.ghostty = {
    enable = true;
    # The app is a cask.
    package = null;
    settings = {
      theme = "Catppuccin Mocha";
      font-feature = [
        "-calt"
        "-dlig"
      ];

      # Claude Code expects a newline, not fixterms' escape sequence
      # (ghostty-org/ghostty#7780).
      keybind = "shift+enter=text:\\n";
    };
  };
}
