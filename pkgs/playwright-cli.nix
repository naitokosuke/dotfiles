# TODO: Once official nixpkgs support (NixOS/nixpkgs#490230) is merged,
# switch to pkgs.playwright-cli and delete this file and the nvfetcher entry.
{
  lib,
  buildNpmPackage,
  importNpmLock,
  versionCheckHook,
  sources,
}:

buildNpmPackage {
  pname = "playwright-cli";
  version = lib.removePrefix "v" sources.playwright-cli.version;
  src = sources.playwright-cli.src;

  ## Dependencies from the upstream lockfile
  # No npmDepsHash to update after a bump (#411). The files are nvfetcher's
  # extracted copies, since reading them out of `src` would be IFD (#546).
  npmDeps = importNpmLock {
    package = lib.importJSON sources.playwright-cli.extract."package.json";
    packageLock = lib.importJSON sources.playwright-cli.extract."package-lock.json";
  };
  npmConfigHook = importNpmLock.npmConfigHook;

  dontNpmBuild = true;

  ## Browsers stay runtime-managed
  # nixpkgs' playwright-driver.browsers would not match the vendored alpha
  # Playwright (home/playwright.nix says where they go).

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Playwright CLI for browser automation";
    homepage = "https://github.com/microsoft/playwright-cli";
    changelog = "https://github.com/microsoft/playwright-cli/releases/tag/${sources.playwright-cli.version}";
    license = lib.licenses.asl20;
    mainProgram = "playwright-cli";
  };
}
