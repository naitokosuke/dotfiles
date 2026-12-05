{ pkgs, ... }:

{
  programs.direnv = {
    enable = true;
    nix-direnv = {
      enable = true;
      # The default runs CppNix (#561).
      package = pkgs.lixPackageSets.latest.nix-direnv;
    };
  };
}
