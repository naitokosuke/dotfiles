# Full Xcode for iOS development (#523). `mas` hangs silently on an app the
# Apple ID has never gotten, so on a fresh Apple ID get Xcode once by hand in
# the App Store first.
{ pkgs, ... }:

let
  adamId = 497799835;
  developerDir = "/Applications/Xcode.app/Contents/Developer";
  xcodebuild = "${developerDir}/usr/bin/xcodebuild";
in
{
  homebrew.masApps.Xcode = adamId;
  homebrew.onActivation.extraEnv.HOMEBREW_BUNDLE_MAS_SKIP = toString adamId;

  system.activationScripts.preActivation.text = ''
    if [ ! -d /Applications/Xcode.app ]; then
      echo "installing Xcode from the Mac App Store..." >&2
      ${pkgs.mas}/bin/mas install ${toString adamId} ||
        echo "warning: could not install Xcode" >&2
    fi
  '';

  ## First-launch setup
  # A failing step warns instead of aborting activation (#549). `xcode-select`
  # rather than DEVELOPER_DIR, as the /usr/bin shims and GUI apps ignore the
  # environment.
  system.activationScripts.postActivation.text = ''
    if [ -d ${developerDir} ]; then
      if [ "$(/usr/bin/xcode-select --print-path)" != ${developerDir} ]; then
        echo "selecting Xcode as the active developer directory..." >&2
        /usr/bin/xcode-select --switch ${developerDir} ||
          echo "warning: could not select Xcode" >&2
      fi
      if ! ${xcodebuild} -license check >/dev/null 2>&1; then
        echo "accepting the Xcode license..." >&2
        ${xcodebuild} -license accept ||
          echo "warning: could not accept the Xcode license" >&2
      fi
      if ! ${xcodebuild} -checkFirstLaunchStatus >/dev/null 2>&1; then
        echo "installing the system packages Xcode asks for on first launch..." >&2
        ${xcodebuild} -runFirstLaunch ||
          echo "warning: Xcode first-launch setup failed" >&2
      fi
    fi
  '';
}
