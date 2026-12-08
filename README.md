# My Dotfiles

My dotfiles and setup script managed with [chezmoi](https://chezmoi.io/).

## Prerequisites

Have your **1Password** sign-in details ready (email, Secret Key and password).

A chezmoi pre-hook (`.install-1password.sh`) installs the 1Password CLI if it is missing and, on first run, prompts you to add each account this machine needs (`my.1password.com` for personal machines and servers, `axelerant.1password.com` when `work` is enabled). chezmoi then prompts for the account password when a template first reads a secret. On macOS, the desktop app's CLI integration makes the accounts available without the extra prompt.

## Installation

You can install these dotfiles by running the included `install.sh` script.

The installation script will automatically:
1. Install Homebrew (if on macOS and not already installed).
2. Install `chezmoi` via Homebrew.
3. Initialize and apply the dotfiles repository.

Run the following command:

```bash
./install.sh
```

### Configuration Prompts

The first time you run the installation (or if you run `chezmoi init` manually), you will be prompted for several configuration attributes:

* **stack**: Choice of software volume:
    * `base`: Minimal shell + modern CLI utilities (`bat`, `eza`, etc.).
    * `container`: Base + Docker, DDEV, OpenTofu, and infra tools.
    * `development`: Base + Full dev stack (Node, Go, PHP, Python).
    * `full`: Development + Container + Media tools (`ffmpeg`, `yt-dlp`). (Default for personal machines).
* **personal**: Set to `true` to enable personal identity (1Password integration, git signing, private secrets).
* **work**: Set to `true` to enable work accounts and tools (Atlassian CLI, etc.).
* **email**: Your primary email address.
* **proxmox_endpoint**: (If `personal` is true) The API URL for your Proxmox instance.

Other attributes like **container**, **development**, **media**, **macos**, **workstation**, and **ssh_host** are automatically detected or derived based on the selected stack, OS, and hostname. For example, personal machines default to the `full` stack and disable `ssh_host`, while Linux servers default to `base` and enable `ssh_host`.

These values are saved in `~/.config/chezmoi/chezmoi.toml` and will be used automatically for future `chezmoi apply` or `chezmoi update` commands.

Alternatively, if you are setting up a new machine and want to run it directly via curl using chezmoi's one-liner (assuming you push this to a repository):

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply hussainweb
```
*(Replace `hussainweb` with your GitHub username if applicable)*

## Package Management

This repository uses a structured approach to manage packages via `.chezmoidata/packages.yaml`. Packages are categorized to provide flexibility:

* **Homebrew Brews**: Categorized into `minimal` (essential tools), `development` (languages and dev workflows), `standard` (modern CLI suite), and `macos` (OS-specific tools).
* **Homebrew Casks**: Organized into `cli` (as casks), `fonts`, and various GUI categories (`minimal`, `standard`, `development`, `personal`, `large_apps`).
* **Machine-Specific**: Supports targeted cask installations for specific machines (e.g., `mini-tirith`).
* **Cross-Platform Support**: Includes `npm` and `apt` package lists for fallback or Linux environments.

## Configured Tools

These dotfiles include custom configurations and scripts for the following tools:

* **[Fish Shell](https://fishshell.com/)**: Primary shell with custom functions, abbreviations, and fisher plugins.
* **[Starship](https://starship.rs/)**: Cross-shell customizable prompt.
* **[Ghostty](https://ghostty.org/)**: Terminal emulator.
* **[Atuin](https://atuin.sh/)**: Magical shell history synchronization.
* **Git**: Custom gitconfig and abbreviations.
* **GnuPG**: GPG agent configuration.
* **Linode CLI**: Configuration template.
* **Python**: `.pypirc` for package publishing.

## GPG Key Setup

The git configuration expects a GPG secret key with ID `E1CE98447E2C7887` to be present for commit signing. This key is not automatically managed by chezmoi and must be imported manually.

### Importing an existing key

If you already have this key on another machine, you can export it and import it here:

1. **On the machine with the key:**
   ```bash
   gpg --export-secret-keys E1CE98447E2C7887 > private.key
   ```
2. **Transfer `private.key` to the new machine.**
3. **On the new machine:**
   ```bash
   gpg --import private.key
   # You may also need to trust the key
   gpg --edit-key E1CE98447E2C7887 trust
   ```

Once imported, you can verify it with:
```bash
gpg --list-secret-keys E1CE98447E2C7887
```

## Repository Structure

* `install.sh`: Bootstrap script to install Homebrew, chezmoi, and apply the dotfiles.
* `.chezmoidata/packages.yaml`: Defines categorized Homebrew taps, brews, casks, npm, and apt packages.
* `dot_config/`: Configurations for applications typically found in `~/.config/` (Fish, Starship, Ghostty, Atuin, etc.).
* `run_once_*` / `run_onchange_*`: chezmoi scripts executed during the apply phase to install packages and configure the system.
* `.github/workflows/check.yml`: CI that renders every template for each realistic machine profile (five Linux, one macOS simulated on Linux), with a stand-in `op` (`.github/ci/op`) answering 1Password reads with placeholders. Run one profile locally with `.github/ci/render.sh STACK PERSONAL WORK [OS]`, for example `.github/ci/render.sh full true true darwin`.
