# frog records the friction coding agents run into, for review later (see
# AGENTS.md).
{
  lib,
  stdenvNoCC,
  versionCheckHook,
  sources,
}:

stdenvNoCC.mkDerivation {
  pname = "frog";
  version = sources.frog.version;
  src = sources.frog.src;

  dontUnpack = true;

  # The asset is a gzipped binary, not an archive.
  installPhase = ''
    runHook preInstall
    install -d $out/bin
    gunzip -c $src > $out/bin/frog
    chmod 755 $out/bin/frog
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Automated friction logging for agents";
    homepage = "https://frog.fm";
    changelog = "https://github.com/wevm/frog/releases/tag/frog@${sources.frog.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "frog";
    platforms = [ "aarch64-darwin" ];
  };
}
