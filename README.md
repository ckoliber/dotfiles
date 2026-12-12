# Dotfiles

Personal development environment for Windows, Linux, macOS and Termux.

`install.sh` installs the packages (mise, git, OpenSSH, plus Alacritty, VSCodium, Docker and Brave on desktops), links the configs from `home/` into `$HOME`, and installs the mise tools. Containers and display-less machines get the CLI setup only.

## Install

Run the command for your platform, then open a new terminal. Rerun it to update.

### Windows

In PowerShell as Administrator:

```powershell
winget install -e --disable-interactivity Git.Git --custom "/o:SSHOption=ExternalOpenSSH"; & "$env:ProgramFiles\Git\bin\bash.exe" -lc 'git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull; bash ~/dotfiles/install.sh'
```

### Linux

Needs `git`.

```bash
git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull; bash ~/dotfiles/install.sh
```

### macOS

The first `git` run prompts to install the Command Line Tools.

```bash
git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull; bash ~/dotfiles/install.sh
```

To swap Command and Control, go to **System Settings → Keyboard → Modifier Keys**.

### Termux

Sets up Debian in proot-distro and runs the Linux install inside it, then sets the Termux font. Inside it, logins like `gh auth login` open the Android browser. Run `debian` in Termux to enter it and `exit` to return. Safe to rerun; it only redoes what's missing.

```bash
pkg install -y proot-distro
pd install debian
pd login debian -- bash -c 'apt-get update && apt-get install -y git curl ca-certificates; git clone https://github.com/ckoliber/dotfiles.git ~/dotfiles || git -C ~/dotfiles pull; bash ~/dotfiles/install.sh'
curl -fsSLo ~/.termux/font.ttf --create-dirs https://github.com/ckoliber/dotfiles/raw/main/fonts/MesloLGMNerdFont-Regular.ttf && termux-reload-settings
sed -i '/^alias debian=/d' ~/.bashrc 2>/dev/null; echo "alias debian='pd login debian --env BROWSER=$PREFIX/bin/termux-open-url'" >> ~/.bashrc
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
