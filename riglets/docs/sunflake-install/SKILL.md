---
name: sunflake-install
description: Install sunflake onto a machine for the first time: the installer ISO, disko, nixos-install from the stick, and the steps that fail silently.
---

# Installing sunflake on a machine

A first install is **not** a rebuild. `nixos-rebuild` assumes NixOS is already
running; a new machine boots the installer ISO built from this repository, is
partitioned by `disko`, and then installed with `nixos-install --flake` **from
the sources on the stick**.

The repository's own `docs/install.md` is the full runbook, and
`docs/partitioning.md` is the storage reference — both are in the sunflake
checkout, not in this rig. This riglet is the order, the decisions and the traps;
follow the runbook for the exact commands. Read both before touching a disk:
they are the authority when this riglet and they disagree.

## 1. Pre-flight, on the old system

Several of these are unrecoverable after the wipe.

1. **Back up what Git does not hold** — `~/.ssh`, GPG and the login keyring,
   browser profiles, `gh` auth, the GitHub token, anything else in `$HOME`.
2. **Confirm the disk.** `disko` destroys the whole target: `_disko.nix` hardcodes
   `/dev/nvme0n1` at ~953.9 GiB, and the USB must be a *different* device.
3. **Decide two LUKS passphrases.** The root device (`cryptroot`) and the vault
   (`/data`) are independent, and the vault asks again on every boot. There is no
   recovery key.
4. **Firmware:** Secure Boot **off** (neither the ISO nor the installed
   systemd-boot is signed; Lanzaboote was removed 2026-10-26), no Intel RST/VMD,
   UEFI, ESP 1 GiB. If the installer cannot see the disk *at all*, RST is the
   usual cause.
5. **Check the tree** — see "what to verify" below.

## 2. Build the ISO and write the stick

```sh
git add -A          # the ISO embeds the *tracked* tree
nix build .#installerIso
sudo dd if=result/iso/*.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

The ISO is a minimal live system. It carries the repository at `/iso/sunflake`,
the five private inputs at `/iso/repos/{buddybox,ricebuddy,codebuddy,notebuddy,rootbuddy}`
and `disko`. It carries **no pre-built system**: the install needs a network for
cache.nixos.org, but no GitHub token, because the private inputs are path
overrides.

## 3. Install

1. Boot the stick (UEFI, Secure Boot off), bring it online with `nmtui`, confirm
   the target with `lsblk`.
2. Partition and mount with disko — it prompts for each LUKS passphrase:
   ```sh
   sudo disko --mode destroy,format,mount \
     /iso/sunflake/modules/hosts/portable/_disko.nix
   ```
3. **Do not run `nixos-generate-config --root /mnt`.** disko owns `fileSystems`,
   the LUKS entries and swap; regenerating re-adds the old UUIDs. A hardware
   change is caught in pre-flight instead.
4. Install, with the private inputs overridden from the stick:
   ```sh
   sudo nixos-install --flake /iso/sunflake#portable --no-write-lock-file \
     --override-input buddybox path:/iso/repos/buddybox \
     --override-input ricebuddy path:/iso/repos/ricebuddy \
     --override-input codebuddy path:/iso/repos/codebuddy \
     --override-input notebuddy path:/iso/repos/notebuddy \
     --override-input rootbuddy path:/iso/repos/rootbuddy
   ```
   `--no-write-lock-file` is required — the ISO is read-only. It prompts for the
   **root** password. `user` is still locked at this point.
5. **While `/mnt` is still mounted, copy the repository in.** The installer's
   `/iso` mount is gone after the reboot:
   ```sh
   sudo mkdir -p /mnt/home/user/Projects
   sudo cp -r /iso/sunflake /mnt/home/user/Projects/sunflake
   sudo chmod -R u+w /mnt/home/user/Projects/sunflake
   sudo chown -R 1001:100 /mnt/home/user/Projects
   ```
   The copy is not a git checkout until `git init` or a clone; history does not
   survive the copy.

## 4. First boot

1. Console login as `root` (Ctrl-Alt-F2; SDDM takes VT1), then `passwd user`.
   Nothing can log in before this: an empty shadow entry locks the account.
2. Put the GitHub token where only `user` can read it — `~/.config/nix/nix.conf`,
   mode 0600, `access-tokens = github.com=<PAT>`. **Never** `/etc/nix/nix.conf`:
   it is world-readable, the `buddy` uid can read it, and the token grants
   GitHub write. Root's own `nix.conf` is the equivalent for `sudo` rebuilds;
   sops-nix is the intended end state.
3. `gh auth login`, the git identity in `~/.gitconfig`, `gh auth setup-git`. This
   works because `/etc/gitconfig` carries only the pager — if `~/.config/git/config`
   is a store symlink, `programs.git` has come back into a home config and the
   helper write fails with "Read-only file system".
4. `rebuild home` — the source build, and the longest step.
5. Check the vault and the snapshots: `stat -c '%a %U:%G' /data` should be
   `700 user users` (the group is `users`, gid 100), and `snapper -c home list` /
   `snapper -c agents list` should answer.
6. Log out and back in at SDDM choosing **Hyprland (uwsm-managed)**, not plain
   "Hyprland" — the latter never brings up `graphical-session.target`, so there
   is no shell.

## 5. Afterwards

- Back up both LUKS headers to a different medium: `cryptsetup luksHeaderBackup`
  for `cryptroot` and `vault`. The passphrase is still the key.
- Remove `/etc/nixos` if the installer wrote one, so a plain `nixos-rebuild
  switch` never becomes the source of truth.
- Secure Boot stays off. `modules/features/secureboot/` exists and is untested on
  this layout.
- A headless host needs its SSH key in place **before** first boot: key-only
  auth, no password fallback, and no console means booting the installer again.

## What to verify in the tree before building the ISO

```sh
nix fmt -- --ci
nix flake check
nix build .#nixosConfigurations.<host>.config.system.build.toplevel
nix build .#homeConfigurations."user@<host>".activationPackage
```

The last one is separate from the install and is the only one that evaluates the
home configuration. The quoting is load-bearing: the attribute name has an `@`.

## Traps

- **The ISO embeds the tracked tree.** An untracked file is silently absent from
  `/iso/sunflake`; staging first is not tidiness.
- **Copy the repository before the first reboot.** After it, `/iso` is gone; the
  stick has to be mounted again.
- **Regenerating the hardware config on the installer breaks the disk layout.**
  disko owns the storage facts; the committed file keeps only the initrd modules,
  the microcode and the platform, and `portable`'s is the real one.
- **`tower` and `server` still have placeholder hardware configs.** They evaluate
  and build; they will not boot. Their first install is also their first
  `nixos-generate-config`.
- **Four different secrets:** two LUKS passphrases, the root password, the user
  password. The runbook uses each at a different step; none is in Git.
- **The stick holds private repositories.** Wipe or store it accordingly — it
  carries no credentials, but it carries this tree.
