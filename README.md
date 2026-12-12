# Dotfiles

Personal development environment for Windows, Linux, OSX and Termux.

`install.sh` installs the packages (mise, git, OpenSSH, plus Alacritty, VSCodium, Docker and Brave on desktops), links the configs from `home/` into `$HOME`, and installs the mise tools. Containers and display-less machines get the CLI setup only.

## Install

Run the command for your platform, then open a new terminal. Rerun it to update.

### Windows

In PowerShell as Administrator:

```powershell
winget install --id Git.Git -e --source winget --accept-source-agreements --accept-package-agreements --custom "/o:SSHOption=ExternalOpenSSH"
& "$env:ProgramFiles\Git\bin\bash.exe" -lc 'git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull; bash ~/dotfiles/install.sh'
```

### Linux

```bash
command -v git >/dev/null || (sudo apt-get update && sudo apt-get install -y git) || sudo dnf install -y git || sudo pacman -S --noconfirm git
git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull
bash ~/dotfiles/install.sh
```

### OSX

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull
bash ~/dotfiles/install.sh
```

To swap Command and Control, go to **System Settings → Keyboard → Modifier Keys**.

### Termux

Run `debian` afterwards to enter Debian.

```bash
pkg install -y proot-distro
pd install debian
pd login debian -- bash -c 'apt-get update && apt-get install -y git curl ca-certificates; git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull; bash ~/dotfiles/install.sh'
curl -fsSLo ~/.termux/font.ttf --create-dirs https://github.com/ckoliber/dotfiles/raw/main/fonts/MesloLGMNerdFont-Regular.ttf && termux-reload-settings
sed -i '/^alias debian=/d' ~/.bashrc 2>/dev/null; echo "alias debian='pd login debian --env LANG=C.UTF-8 --env BROWSER=$PREFIX/bin/termux-open-url'" >> ~/.bashrc
```

### Codespaces and Dev Containers

Set this repo as your dotfiles repo; `install.sh` runs automatically.

## Orgs

Each org is a folder with its own `mise.toml`; nothing is logged in machine-wide. This repo sets up `~/github`, `~/gitea` (on the VPN) and `~/gitlab`, one folder per Git provider account. Clone repos into their provider's folder, then run once per folder:

```bash
mise run setup
```

It logs the provider CLI in, creates this machine's SSH key, adds it to the account (auth and signing) and writes the git identity from the account. Repos in the folder then commit, sign and push with it, from terminals and GUIs alike; repos outside any org folder have no identity. All state stays in the folder's `.config`, plus one `includeIf` line in `~/.gitconfig` (machine-local, untracked).

To retire an org, delete its folder and its key on the provider.
