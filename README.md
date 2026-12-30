# Nix Configuration for macOS

Personal Nix configuration for macOS using [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager).

An interactive, VS Code-flavoured walkthrough of this repository is published at
**[dotfiles.naito.dev](https://dotfiles.naito.dev/)** (source in [`docs/`](docs/)).

## Prerequisites

- macOS on Apple Silicon
- [Lix](https://lix.systems/) package manager
- Xcode Command Line Tools (required for Homebrew)

## Installation

1. Install Xcode Command Line Tools:
   ```bash
   xcode-select --install
   ```

2. Install Lix:
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf -L https://install.lix.systems/lix | sh -s -- install
   ```

3. Clone this repository:
   ```bash
   git clone https://github.com/naitokosuke/dotfiles.git
   cd dotfiles
   ```

4. Grant Full Disk Access to the app that runs the switch, in System Settings > Privacy &
   Security > Full Disk Access: the terminal you use, or, over SSH, Allow full disk access for
   remote users under Remote Login. [`hosts/common/universalaccess.nix`](hosts/common/universalaccess.nix)
   writes `com.apple.universalaccess`, which macOS protects, so without it activation aborts at
   user defaults. Only a person or an MDM server can grant it. Restart the terminal after granting.

5. Apply the configuration:
   ```bash
   sudo nix run nix-darwin --extra-experimental-features "nix-command flakes" -- switch --flake .#Mac-big
   ```

## First-Time Setup on a New Machine

Activation builds everything this repository declares, and nothing below. Until these steps are
done the machine looks healthy: the very first `git commit` is what fails, because
[`home/git.nix`](home/git.nix) signs every commit and tag with `~/.ssh/id_ed25519.pub` and nothing
here creates that key.

Run them after the Installation switch above — `gh` and `playwright-cli` come from the
configuration — and in this order.

* Generate the key pair that [`home/ssh.nix`](home/ssh.nix) uses as the GitHub identity and
  `home/git.nix` signs with. Keep the default path (`~/.ssh/id_ed25519`); `UseKeychain` stores the
  passphrase in the macOS Keychain on first use.
  ```bash
  ssh-keygen -t ed25519 -C "kosuke.naito.engineer@gmail.com"
  ```

* Log in to GitHub and register the public key twice — as an authentication key to push, and as a
  signing key so GitHub reports the signatures as verified rather than the commits as unsigned.
  Adding keys needs scopes beyond the default login.
  ```bash
  gh auth login
  gh auth refresh -h github.com -s admin:public_key -s admin:ssh_signing_key
  gh ssh-key add ~/.ssh/id_ed25519.pub --type authentication --title "$(hostname -s)"
  gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title "$(hostname -s)"
  ```

* Install the Playwright browsers. They are runtime-managed on purpose, so no closure contains
  them and a fresh machine has none — see [`home/playwright.nix`](home/playwright.nix) for where
  they land.
  ```bash
  playwright-cli install-browser chromium
  ```

* Set up the launcher. macOS asks for these permissions in person. After the first switch, allow
  haipaki, the Caps Lock Hyper key from [`home/haipaki.nix`](home/haipaki.nix), Accessibility; it
  starts as soon as it is allowed. Allow gyaku, which reverses mouse wheel scrolling from
  [`home/gyaku.nix`](home/gyaku.nix), the same way. haipaki and gyaku are Nix builds and ad hoc
  signed, so macOS asks for Accessibility again after a switch that rebuilds one, and the old entry
  still looks allowed but no longer matches: remove it from the list and allow the new one. They
  build from their own pinned nixpkgs, so only their own updates rebuild them. Dupin is a cask
  signed with a Developer ID, so it keeps its permissions when it updates itself. It starts at login
  from the launchd agent in [`home/dupin.nix`](home/dupin.nix), so leave Launch at login off in its
  Settings; allow it Accessibility the first time a window shortcut asks, and Always Allow for
  pasting from other apps when clipboard history (⌥⌘V) asks. The window extension and its grants
  come from the `dupin` pin. If a Dupin update changes its extension sandbox, the grants stop
  applying: update the pin and switch, or turn the extension on in Dupin's Settings.

* Require a password as soon as the display turns off, on the MacBook. macOS asks for the user's
  password to change this, so it cannot be declared.
  ```bash
  sysadminctl -screenLock immediate -password -
  ```

### The Mac mini as an always-on machine

[`hosts/Mac-big`](hosts/Mac-big/default.nix) keeps the Mac mini awake, turns on Remote Login for
naitokosuke and runs `claude remote-control` from a launchd agent in
`~/src/github.com/naitokosuke` (#736). Remote Control asks some things only in a terminal at the Mac,
so the agent keeps exiting until these are done once, after the first switch on the Mac mini.

* Sign in to Claude Code through claude.ai: run `claude` and use `/login`.

* Trust the repositories directory and accept Remote Control. Answer `y` to `Trust …? [y/N]` and
  to `Enable Remote Control? (y/n)`, then stop the server with Ctrl-C; the launchd agent starts its
  own within seconds and writes to `~/Library/Logs/claude-remote-control.log`.
  ```bash
  cd ~/src/github.com/naitokosuke
  claude remote-control
  ```

FileVault stays on, so macOS does not log in by itself after a restart (a power cut, a freeze, or
an update installed by hand). From another Mac on the same network, unlock it over SSH with
naitokosuke's password, which lets the boot finish (macOS 26 or later):

```bash
ssh naitokosuke@Mac-big.local
```

Then log in as naitokosuke at the login window if the Mac stops there: the launchd agent, and with
it Remote Control, runs only while naitokosuke is logged in.

### Reaching the Mac mini from another network

[`hosts/common/tailscale.nix`](hosts/common/tailscale.nix) runs `tailscaled` on both Macs (#858). It
is only the route to macOS's own Remote Login, so leave Tailscale SSH, Serve, Funnel and subnet
routes off.

* Sign in once on each Mac, with the same account, and open the URL it prints.
  ```bash
  sudo tailscale up
  ```

* Disable key expiry for Mac-big in the Tailscale admin console, or it drops off the network until
  someone signs in again.

* Connect to the Mac mini. On the MacBook,
  [`hosts/Macbook-heavy/default.nix`](hosts/Macbook-heavy/default.nix) picks the Touch ID key for this
  address, the one `tailscale ip -4` prints on the Mac mini.
  ```bash
  ssh 100.77.216.8
  ```

After a restart, `tailscaled` starts only once FileVault is unlocked, so the unlock above still needs
the same network or someone at the Mac.

### Secrets

Nothing in this repository is encrypted and no secrets framework (`sops-nix`, `agenix`) is in the
flake. That is a decision rather than an omission: the SSH key above and the Keychain cover
everything this setup needs, and apart from the Mac mini above, machine-local or private SSH host
definitions are deliberately kept out of the repository — `home/ssh.nix` includes them from
`~/.ssh/config.d/` instead.

A framework would not remove the manual step either. An age key derived from the SSH key inherits
the ordering problem above: the key that decrypts the secrets is the same key the bootstrap has to
create by hand first. Worth revisiting when there is a secret that actually wants to live in here.

## Configuration Structure

```
.
├── flake.nix          # Entry point: darwinConfigurations, packages and checks
├── .tack/             # Inputs, pinned with tack: pins.toml is edited by hand,
│                      #   pins.lock.json and default.nix are generated
├── nvfetcher.toml     # Version tracker for CLI tools not in nixpkgs (nvfetcher)
├── pkgs/              # Custom package derivations (cclens, frog, gh-secure, gh-sub-issue, playwright-cli, vite-plus)
│   └── _sources/      # nvfetcher-generated pins (version + URL + hash) — never edit by hand
├── modules/
│   └── naitokosuke/   # Shared module: personal constants (username, email, …)
│                      #   exposed as `config.naitokosuke.*` to both nix-darwin and home-manager
├── hosts/             # System-level macOS settings (nix-darwin)
│   ├── common/        # Shared settings — Dock, Finder, keyboard, Homebrew,
│   │                  #   packages, Nix daemon, and home-manager wiring
│   ├── Mac-big/       # Mac mini host (always on, Remote Control server)
│   └── Macbook-heavy/ # MacBook host (Touch ID for sudo)
├── home/              # User-level settings (home-manager), one module per program
│   ├── zsh.nix        # Shell: PATH, environment variables, aliases
│   ├── git.nix        # Git
│   ├── claude.nix     # Claude Code settings, rules, skills
│   ├── ghostty.nix    # Terminal
│   ├── starship.nix   # Prompt
│   ├── claude-*       # Claude Code context, skills and deletion guard hook
│   └── …              # adrafinil, atuin, direnv, dupin, gh, gomi, gwq, gyaku, haipaki, mcp, nh, pnpm, privacy, rex, ssh, vscode, zoxide
└── docs/              # Interactive walkthrough web app (Vite+ / void)
                       #   deployed to https://dotfiles.naito.dev/
```

Each `default.nix` aggregates the modules in its directory — see them for the full list.

### CLI Packages

Managed via nixpkgs. See [`hosts/common/packages.nix`](hosts/common/packages.nix).

Tools not available in nixpkgs ([`frog`](https://github.com/wevm/frog),
[`gh-secure`](https://github.com/GitHubSecurityLab/gh-secure),
[`gh-sub-issue`](https://github.com/yahsan2/gh-sub-issue),
[`vite-plus`](https://github.com/voidzero-dev/vite-plus) (`vp`),
[`playwright-cli`](https://github.com/microsoft/playwright-cli))
are packaged in [`pkgs/`](pkgs/) and reached as `pkgs.naitokosuke.<name>`, so they never shadow a nixpkgs attribute,
with versions and hashes tracked by [nvfetcher](https://github.com/berberman/nvfetcher) via
[`nvfetcher.toml`](nvfetcher.toml). A daily GitHub Actions workflow (08:00 JST) regenerates the pins and opens an update PR.
It skips releases younger than three days; run it by hand with `skip-cooldown` for an urgent fix.

vite-plus is the one package with a second half: `vp` is only a launcher, and the JavaScript toolchain
it delegates to is built from [`pkgs/vite-plus-runtime/`](pkgs/vite-plus-runtime/) and installed
alongside it. The two must stay on the same version, so the derivation refuses to build if the
lockfile and the nvfetcher pin disagree, and the nvfetcher workflow regenerates the lockfile as part
of the same PR. The approach follows [nix-vite-plus](https://github.com/ryoppippi/nix-vite-plus).

Once the official nixpkgs packaging of vite-plus ([NixOS/nixpkgs#533925](https://github.com/NixOS/nixpkgs/pull/533925))
lands, `pkgs/vite-plus.nix` will be replaced by `pkgs.vite-plus` (see the TODO in that file).

### GUI Apps

Managed via Homebrew Casks: GUI apps are casks, and CLIs come from Nix. See
[`hosts/common/homebrew.nix`](hosts/common/homebrew.nix).

### Hosts

The flake builds one `darwinConfiguration` per host listed in [`flake.nix`](flake.nix):

| Host            | Machine     |
| --------------- | ----------- |
| `Mac-big`       | Mac mini    |
| `Macbook-heavy` | MacBook     |

## Customization

1. Update `hosts/common/packages.nix`: Add or remove CLI packages
2. Update `hosts/common/`: Add or modify system settings
3. Update `home/`: Add or modify user (home-manager) configurations
4. Update `modules/naitokosuke/`: Change personal constants (username, email, …)

## Usage

Apply configuration changes:
```bash
nh darwin switch
```

`nh` picks the host from the hostname, shows nix-output-monitor progress and a closure diff before
activating. `sudo darwin-rebuild switch --flake .#Mac-big` is the plain equivalent.

Inputs are pinned with [tack](https://github.com/manic-systems/tack) in [`.tack/pins.toml`](.tack/pins.toml), and
`flake.nix` declares none itself. After editing the pins, run `tack update <name>`; `tack look` shows what is behind
upstream, and `tack undo` reverts the last change to the pins.

They are updated by a daily GitHub Actions workflow (07:00 JST), which holds back input commits
younger than one day and opens an update PR. CI builds it and pushes the result to the
`naitokosuke-dotfiles` Cachix cache, so after merging, pull and switch:
```bash
git pull
nh darwin switch
```

To update right away instead, `nhup` updates the inputs to their newest commits (no cooldown), switches,
and pushes the lock to main; `nhu` builds instead of switching. What they build is pushed to the Cachix
cache too, which needs a write token for the cache on each Mac, set once:
```bash
nix run nixpkgs#cachix -- authtoken --stdin
```

Update nvfetcher-tracked tool versions (regenerates `pkgs/_sources/`):
```bash
nix run .#nvfetcher -- -o pkgs/_sources
```

## VSCode Settings Sync

VSCode settings are automatically synchronized from the [vscode-settings](https://github.com/naitokosuke/vscode-settings) repository

- Settings and keybindings are managed through Home Manager
- Existing settings are automatically backed up with `.backup` extension
- JSONC keybindings are converted to JSON format automatically
- Changes to the settings repository are applied with `tack update vscode-settings` and a rebuild

## Walkthrough Site (`docs/`)

[`docs/`](docs/) is a [Vite+](https://viteplus.dev/) / [void](https://void.app/) single-page app that renders this
repository as an interactive, VS Code-flavoured walkthrough. It reads the actual `*.nix` files, `nvfetcher.toml`, the
GitHub workflows, and this README at build time, so the published site always mirrors the real configuration.
Each file's walkthrough is its own comments: the leading comment is the intro, and a `## <title>` comment opens a
section about the code right below it. Facts such as installed casks, package versions and locked inputs are not
written down anywhere; they come from `nix eval --json .#docsData` ([`docs/facts.nix`](docs/facts.nix)).

```bash
cd docs
vp install   # install dependencies
vp run facts # evaluate the facts the pages show (build and deploy do this first)
vp dev       # local dev server
vp build     # production build
vp check     # format, lint, and type-check
```

It is deployed to <https://dotfiles.naito.dev/> on every push to `main` by
[`.github/workflows/deploy-docs.yml`](.github/workflows/deploy-docs.yml), which authenticates through GitHub OIDC
and needs no stored secret. `vp run deploy` deploys by hand.
