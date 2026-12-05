# A module that runs a binary from a cask names the cask here, so dropping the
# cask fails evaluation instead of the binary going missing (#553).
{
  config,
  lib,
  osConfig,
  ...
}:

{
  options.naitokosuke.requiredCasks = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    example = {
      visual-studio-code = "home/claude.nix runs `code` in its plan hook";
    };
    description = "Homebrew casks that home-manager modules depend on, each with the reason.";
  };

  # nix-darwin normalises homebrew.casks into submodules.
  config.assertions = lib.mapAttrsToList (cask: reason: {
    assertion = lib.any (declared: declared.name == cask) osConfig.homebrew.casks;
    message = "${reason}, which the ${cask} cask provides, but that cask is not in hosts/common/homebrew.nix.";
  }) config.naitokosuke.requiredCasks;
}
