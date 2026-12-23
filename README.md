# zsdotcom dotfiles

Personal Linux setup for Linux Mint and Ubuntu, with best-effort support for Debian, Fedora, and Arch Linux.

The repository keeps configuration and a small set of useful tools together. It does not contain passwords, private keys, access tokens, or personal machine data. Review the files before running the installer.

## Install

Open a terminal and run:

```sh
git clone https://github.com/zsdotcom/dotfiles.git "$HOME/.dotfiles"
cd "$HOME/.dotfiles"
./bootstrap.sh
```

The installer shows what it plans to do and asks before changing anything. By default it installs the listed packages from your Linux distribution's normal software sources, then links the included Bash, Git, Vim, and AI-agent guidance files into your home folder. Existing files are moved aside with a dated `.dotfiles-backup-...` name; they are not silently overwritten.

Useful options:

```sh
./bootstrap.sh --dry-run       # Show actions without changing the computer
./bootstrap.sh --config-only   # Set up included configuration, without installing packages
./bootstrap.sh --help
```

Run it as your normal user, not as `root`. Keep the clone at `~/.dotfiles` so the links to its configuration files continue to work. Package installation asks Linux to use `sudo`; configuration stays in your home folder. A working internet connection is needed to install packages. `--config-only` is available for offline use after cloning.

## What is installed

The default package list is intentionally curated rather than an attempt to install every package, editor, plugin, AI service, or package manager in existence. It includes core command-line tools, Python and Node.js runtimes, Vim, the lightweight Geany editor, ShellCheck, and rootless-capable Podman. Package names vary by Linux distribution; the installer uses a separate list for apt, dnf, and pacman.

Podman is installed but no containers or background services are started. Container isolation is for project development, not a guarantee that an untrusted program or image is safe. See [`docs/sandbox.md`](docs/sandbox.md).

AI agent instruction files and one reusable setup skill are included as text, not as an automatic installation of third-party AI products, plugins, or extensions. Those products have different setup steps, account requirements, and sometimes usage limits. See [`agents/AGENTS.md`](agents/AGENTS.md) and [`skills/README.md`](skills/README.md).

## GitHub account and organization

This repository does not change GitHub account or organization settings. Use [`docs/github-account-and-organizations.md`](docs/github-account-and-organizations.md) as a checklist. GitHub organization profile/community files belong in a separate organization `.github` repository; do not put those files or credentials here.

GitHub Actions, cloud registries, hosted IDEs, and other online services may have quotas or become billable. This setup does not create accounts, enable paid services, or launch cloud resources.

## Supported systems

- **Primary:** Linux Mint and Ubuntu (apt)
- **Also supported where package names are available:** Debian (apt), Fedora (dnf), Arch Linux (pacman)
- Other distributions are not modified; the installer stops with an explanation.

This is not a full operating-system image or a universal installer for every Linux distribution. Package versions and availability are controlled by each distribution. On Arch Linux, package installation uses pacman's normal full system synchronization and upgrade; review that action before approving it.

## Undo and backups

Before linking a configuration file, the installer preserves an existing file or link beside it using a `.dotfiles-backup-...` suffix. To restore it, remove the new link and move the backup to its original name. Review the backup name before doing so. Package removal is not automated; use your distribution's package manager if you later decide to uninstall packages.

## Contributing to your own setup

Edit package lists in `packages/` and configuration files in `home/`. Keep secrets and private machine-specific settings out of Git. Test script changes with:

```sh
sh -n bootstrap.sh
./tests/bootstrap.sh
```
