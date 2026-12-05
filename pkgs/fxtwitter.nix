{
  lib,
  buildNpmPackage,
  importNpmLock,
  sources,
}:

buildNpmPackage {
  pname = "fxtwitter";
  version = lib.removePrefix "v" sources.fxtwitter.version;
  src = sources.fxtwitter.src;

  # As in ./playwright-cli.nix.
  npmDeps = importNpmLock {
    package = lib.importJSON sources.fxtwitter.extract."package.json";
    packageLock = lib.importJSON sources.fxtwitter.extract."package-lock.json";
  };
  npmConfigHook = importNpmLock.npmConfigHook;

  # The CLI has no --version flag, so there is no versionCheckHook.

  meta = {
    description = "Typed wrapper and CLI for the FxTwitter API";
    homepage = "https://github.com/otnc/fxtwitter-wrapper";
    changelog = "https://github.com/otnc/fxtwitter-wrapper/releases/tag/${sources.fxtwitter.version}";
    license = lib.licenses.mit;
    mainProgram = "fxtwitter";
  };
}
