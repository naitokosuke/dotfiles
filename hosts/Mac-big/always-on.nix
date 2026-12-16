# Keeps the Mac mini running unattended (#736): it never sleeps, starts again
# after a power cut or a freeze, and never restarts itself for a macOS update.
{
  ## Sleep
  # Remote Control sessions pause while the Mac sleeps. The display may still
  # sleep.
  power.sleep.computer = "never";

  ## Restarting by itself
  # FileVault stays on, so the Mac then waits for a password before it
  # finishes booting; ./remote-login.nix lets that be typed from another Mac.
  power.restartAfterPowerFailure = true;
  power.restartAfterFreeze = true;

  ## macOS updates
  # An update that installs itself restarts into that same FileVault screen,
  # so macOS updates are installed by hand.
  system.defaults.SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;
}
