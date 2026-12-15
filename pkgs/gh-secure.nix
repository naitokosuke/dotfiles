# gh extension from GitHub Security Lab that turns on repository security
# features, registered by home/gh.nix. programs.gh.extensions links this
# package's bin/ under ~/.local/share/gh/extensions/<pname>, so pname and the
# executable name must both be "gh-secure".
#
# Upstream ships the 1.x extension as the root Bash script on main and
# publishes no releases (its only tag, v0.1.0, predates the script), so it is
# pinned to a commit here rather than tracked by nvfetcher, whose cooldown
# (.github/nvfetcher-cooldown.nix) reads GitHub releases. The Go rewrite in
# the same repository is not the shipping extension yet.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  bash,
  coreutils,
  gnugrep,
}:

stdenvNoCC.mkDerivation {
  pname = "gh-secure";
  version = "1.0.0-unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "GitHubSecurityLab";
    repo = "gh-secure";
    rev = "f411a87dfdb73f271eb14beb1a851800dae77135";
    hash = "sha256-N+l1C6dePROV9dZ119qdmIR87M6WO2jfbT2l4rlXYYI=";
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ bash ];

  installPhase = ''
    runHook preInstall
    install -Dm755 gh-secure $out/bin/gh-secure
    wrapProgram $out/bin/gh-secure \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          gnugrep
        ]
      }
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/gh-secure --version | grep -F 'gh-secure 1.'
    runHook postInstallCheck
  '';

  meta = {
    description = "gh extension to enable security features on repositories";
    homepage = "https://github.com/GitHubSecurityLab/gh-secure";
    license = lib.licenses.mit;
    mainProgram = "gh-secure";
    platforms = lib.platforms.darwin;
  };
}
