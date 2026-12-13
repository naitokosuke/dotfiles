# TODO: Once official nixpkgs support (NixOS/nixpkgs#533925) is merged, switch
# to pkgs.vite-plus and delete this file, pkgs/vite-plus-runtime and the
# nvfetcher entry.
#
# `vp` is only the Rust launcher; it runs a JavaScript toolchain from
# <prefix>/node_modules/vite-plus, so that tree is built here and installed
# next to it (#413). Follows https://github.com/ryoppippi/nix-vite-plus.
{
  lib,
  stdenvNoCC,
  importNpmLock,
  makeWrapper,
  nodejs_26,
  sources,
}:

let
  inherit (sources.vite-plus) version;

  # Runs only the toolchain itself; projects get the Node they declare through
  # the shims below (#704).
  nodejs = nodejs_26;

  runtime = ./vite-plus-runtime;

  lockedVersion =
    (lib.importJSON (runtime + "/package-lock.json")).packages."node_modules/vite-plus".version;

  nodeModules = importNpmLock.buildNodeModules {
    npmRoot = runtime;
    inherit nodejs;

    derivationArgs = {
      pname = "vite-plus-runtime";
      inherit version;

      postInstall = ''
        # `vp create` copies templates straight out of the store, so without
        # this the scaffolded project inherits store permissions and lands
        # unwritable.
        chmod -R u+w $out/node_modules/vite-plus/dist/create
        substituteInPlace $out/node_modules/vite-plus/dist/create/bin.js \
          --replace-fail \
            'else fs.copyFileSync(src, dest);' \
            'else { fs.copyFileSync(src, dest); fs.chmodSync(dest, 0o644); }'

        # vp reaches the toolchain by path and never through node_modules/.bin,
        # which would only put a second oxlint/oxfmt on PATH.
        rm -rf $out/node_modules/.bin

        # npm's bookkeeping copy of the lockfile points at the store tarballs,
        # which would keep ~300 MB of sources in the closure.
        rm -f $out/node_modules/.package-lock.json
      '';
    };
  };
in
stdenvNoCC.mkDerivation {
  pname = "vite-plus";
  inherit version;
  src = sources.vite-plus.src;

  ## Refusing to drift
  # nvfetcher bumps the launcher but not the lockfile, so a mismatch fails
  # this build rather than evaluation (#559).
  preUnpack = lib.optionalString (lockedVersion != version) ''
    cat >&2 <<'MESSAGE'
    vite-plus: the launcher is at ${version}, but pkgs/vite-plus-runtime pins vite-plus ${lockedVersion}.
    Regenerate the lockfile to match:
      cd pkgs/vite-plus-runtime
      npm pkg set dependencies.vite-plus=${version}
      rm -f package-lock.json
      npm install --package-lock-only --ignore-scripts

    The old lockfile has to go first: vite-plus lists oxlint, oxfmt and vitest
    as peers of itself, and npm gives up with ERESOLVE rather than migrate that
    tree across a bump.
    MESSAGE
    exit 1
  '';

  sourceRoot = "package";

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall

    install -Dm755 vp $out/bin/vp

    ln -s ${nodeModules}/node_modules $out/node_modules

    # vp dispatches on argv[0], which makeWrapper preserves with
    # `exec -a "$0"`, so the aliases below still work through the wrapper.
    wrapProgram $out/bin/vp --prefix PATH : ${lib.makeBinPath [ nodejs ]}

    # vpr -> `vp run`, vpx -> `vp dlx`. The rest are the shims `vp env setup`
    # would create, so Vite+ picks the Node and package manager a project
    # declares (#704).
    for name in vpr vpx node npm npx pnpm pnpx; do
      ln -s vp $out/bin/$name
    done

    # vp installs itself on first start unless this marker sits next to the
    # resolved executable (#434). wrapProgram moved the binary to .vp-wrapped
    # in the same directory, so the marker is found through the wrapper.
    touch $out/bin/.vp-setup-complete

    runHook postInstall
  '';

  doInstallCheck = true;

  ## An install check that runs the toolchain
  # `vp --version` never reaches the toolchain, so a JavaScript subcommand
  # runs instead, and vp must not write into HOME.
  installCheckPhase = ''
    runHook preInstallCheck
    checkdir=$(mktemp -d)
    checkhome=$(mktemp -d)
    # So vp uses the Node on PATH instead of downloading one.
    mkdir -p "$checkhome/.config/vite-plus"
    echo '{"shimMode":"system_first"}' > "$checkhome/.config/vite-plus/config.json"
    before=$(cd "$checkhome" && find . | sort)
    # No .node-version: it makes vp download its own Node, which fails in the
    # sandbox.
    ( cd "$checkdir" && HOME="$checkhome" $out/bin/vp fmt --help ) > /dev/null
    after=$(cd "$checkhome" && find . | sort)
    if [ "$before" != "$after" ]; then
      echo "vp wrote into HOME:" >&2
      echo "$after" >&2
      exit 1
    fi
    runHook postInstallCheck
  '';

  meta = {
    description = "Unified toolchain for JavaScript";
    homepage = "https://viteplus.dev";
    changelog = "https://github.com/voidzero-dev/vite-plus/releases/tag/v${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "vp";
    platforms = [ "aarch64-darwin" ];
  };
}
