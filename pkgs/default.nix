# Tools not in nixpkgs (#342). Most install the upstream release binary
# rather than building from source (#551):
#
# * cclens: the version is only written into Cargo.toml at release time.
# * frog: compiled to a single binary by its own release pipeline.
# * gh-secure: a Bash script with no releases, pinned to a commit in its own
#   file rather than through nvfetcher.
# * gh-sub-issue: nvfetcher cannot keep buildGoModule's vendorHash in step.
# * vite-plus: the launcher is one crate of a large workspace, and the
#   toolchain is prebuilt on npm either way.
# * playwright-cli, fxtwitter: built from source, as they are npm-only.
{ pkgs }:
let
  sources = pkgs.callPackage ./_sources/generated.nix { };
in
{
  cclens = pkgs.callPackage ./cclens.nix { inherit sources; };
  frog = pkgs.callPackage ./frog.nix { inherit sources; };
  fxtwitter = pkgs.callPackage ./fxtwitter.nix { inherit sources; };
  gh-secure = pkgs.callPackage ./gh-secure.nix { };
  gh-sub-issue = pkgs.callPackage ./gh-sub-issue.nix { inherit sources; };
  playwright-cli = pkgs.callPackage ./playwright-cli.nix { inherit sources; };
  vite-plus = pkgs.callPackage ./vite-plus.nix { inherit sources; };
}
