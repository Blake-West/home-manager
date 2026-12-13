# home-manager config

Personal [Home Manager](https://github.com/nix-community/home-manager) flake.

## Configs

| Config        | Use for                                                        |
| ------------- | -------------------------------------------------------------- |
| `bwest`       | Ubuntu desktop with Nvidia GPU (Ghostty wrapped with nixGL)    |
| `bwest-rain`  | `bwest` plus desktop-specific audio/monitor modules            |
| `bwest-wsl`   | WSL2 Ubuntu: core modules only, no Ghostty / nixGL             |

`modules/core.nix` holds everything shared; `modules/default.nix` is core plus
Ghostty and is what other flakes consume as `homeModules.default`.

## Bootstrap on a fresh machine

### 0. WSL only: prerequisites

From an **admin** PowerShell on Windows:

```powershell
winget install --id Microsoft.WSL --source winget
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

Reboot, then `wsl --install Ubuntu`. Make sure systemd is enabled in
`/etc/wsl.conf` (needed by the Nix daemon), then run `wsl --shutdown`:

```ini
[boot]
systemd=true

[user]
default=<your-username>
```

### 1. Install Nix

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

This enables flakes by default. If that installer fails, the official one
works too, but enable flakes afterwards:

```bash
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --daemon
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

Open a new shell and check `nix --version`.

### 2. Clone this repo

```bash
git clone <this-repo-url> ~/.config/home-manager
```

Flakes only see files tracked by git, so `git add` any new file before
switching.

### 3. Move conflicting dotfiles aside

Home Manager refuses to overwrite existing files. Either let it back them up
(`-b backup` below), or move them yourself into `~/.config_pre_nix`, keeping
their relative paths. Typical conflicts: `~/.profile`, `~/.bashrc`,
`~/.config/{tmux,git,gh,nvim}`.

### 4. First activation

Pick the config for the machine (`bwest-wsl` shown):

```bash
nix run home-manager/master -- switch -b backup --flake ~/.config/home-manager#bwest-wsl
```

For `bwest` / `bwest-rain` (Nvidia nixGL) also pass `--impure`, and set
`NIXPKGS_ALLOW_UNFREE=1`. The Nvidia wrapper reads the running driver version
at build time.

On non-NixOS desktops, `switch` may print a one-time GPU setup command
(`sudo .../non-nixos-gpu-setup`). Run it if you use GPU apps. It is not needed
on WSL.

### 5. Afterwards

`home-manager` is now on your PATH:

```bash
home-manager switch --flake ~/.config/home-manager#bwest-wsl
```

Open a new shell so the Home Manager shell config takes effect.

## Troubleshooting

- **`Existing file ... would be clobbered`**: see step 3, or pass `-b backup`.
- **`attribute 'currentTime' missing`**: nixGL is in use and `--impure` is missing.
- **`cannot coerce null to a string`** from the Ghostty module on WSL: you used
  `bwest` instead of `bwest-wsl`.
- **`undefined variable` in a new host file**: check that strings are quoted.