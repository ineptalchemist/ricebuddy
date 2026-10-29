---
name: ricebuddy
description: Work on sunflake from inside the buddybox sandbox — the two checkouts, the check loop that works here, the hand-off, and what the base riglets assume that this sandbox cannot do.
---

# ricebuddy: working on sunflake from the sandbox

The containment is in `sandbox`; this is the work it contains. The base riglets
(`sunflake-conventions`, `sunflake-architecture`, `sunflake-hyprland`,
`sunflake-install`, `nixos-operations`) are written for both this rig and the
host agent's. Where one tells you to inspect the running machine, this riglet
says what to do instead.

## The two checkouts

| path | what it is |
| --- | --- |
| `/srv/buddy/ricebuddy/repositories/sunflake` | the host configuration — the default repo, and `$PWD` |
| `/srv/buddy/ricebuddy/repositories/ricebuddy` | this rig: `rigup.toml`, the riglets and their docs |

Both are read-write and both are this session's write domain. `codebuddy`,
`notebuddy` and `rootbuddy` are **not** mounted, and neither is `buddybox`: a
change that belongs there goes in `/srv/buddy/shared/outbox/` as a note for the
human, not into a copy here.

The base docs describe the host's checkout, `~/Projects/sunflake`. That path does
not exist in here — the sandbox mounts the same repository under `/srv/buddy`,
and `$PWD` is already inside it. Address repositories by `$PWD` or
`git -C <path>`, and set `SUNFLAKE_DIR` if a command needs one.

## What the sandbox changes

| the base riglet says | here |
| --- | --- |
| check the live machine with `hyprctl`, `journalctl`, `systemctl --user` | **none of them work**: no display passthrough, the session bus and the user systemd socket are masked. Read the repository; say what could not be checked rather than guessing. |
| `rebuild sys` / `rebuild home` | not available: `sudo`, `su` and `doas` do not exist. You get a change buildable and commit it; the human activates it. |
| `nixos-install`, `disko`, `nixos-generate-config` | the binaries are on `PATH` (from `nixos-operations`) but need root and a target disk. Write the runbook and the commands; the human runs them. |
| `git push` | denied — commits are local and the human pushes. `git pull`, `git reset` and `git commit --amend` are denied too. |
| the keyring, `gh auth`, `~/.ssh` | unreachable. No credential is needed for the check loop; `nix eval` and `nix build` go through the host daemon, which holds the token. |
| `sandbox` says the host's OpenCode credentials were imported | there are none to import: buddybox's copy runs as `buddy`, never as the human. Log in inside with `opencode auth login`; it persists in `$HOME`. |

The network is the host's, unfiltered, and `/nix/store` is read-only.

## The check loop

The same loop the conventions describe, minus everything that needs root:

```sh
nix fmt -- --ci                                        # ~1 s
nix flake check                                        # checks (the rig too) + package eval
nix build .#nixosConfigurations.portable.config.system.build.toplevel
nix build .#homeConfigurations."user@portable".activationPackage
```

- The two builds are the real test: `nix flake check` does **not** evaluate home
  configurations, so a broken `home/*.nix` passes it clean.
- `nix flake check` builds the host agent's rig (`checks.sunflake-rig`), but
  from sunflake's **pinned** revision: a local edit in `repositories/ricebuddy`
  is only covered after it is pushed and the lock moves. It catches what breaks
  evaluation or the build, not a dead link inside a doc. In the rig repo itself,
  `nix build .#rigs.x86_64-linux.ricebuddy-rig.home` builds the working tree.
- `portable` is the host this machine runs; prefer building it. `tower` and
  `server` still carry placeholder hardware configs and have never booted.
- The home build compiles Caelestia/Quickshell from source the first time after
  a `nix flake update`; that is minutes, not seconds. Anything already built
  lands from the local store.
- `git add` a new file before any of this: the flake reads the *tracked* tree and
  an unstaged file is silently invisible.

## Changing the rig itself

The rig is consumed by sunflake as a flake input pinned to a **commit**, not to
this working tree, so there are two different builds:

```sh
# validate this working tree, from repositories/ricebuddy
nix build .#rigs.x86_64-linux.nixos-rig.home
nix build .#rigs.x86_64-linux.ricebuddy-rig.home

# validate what the host consumes (the pin), from sunflake
nix build .#checks.x86_64-linux.sunflake-rig
nix build .#checks.x86_64-linux.ricebuddy              # launcher argv check
```

The first pair is the one that catches a broken doc before it is pushed.

- Bump the riglet's `version` in `riglets/<name>.nix` when its doc changes, and
  say in the commit message that sunflake's lock needs moving.
- The hand-off for a rig change is two human steps: `git push` in the rig, then
  `nix flake update ricebuddy` in sunflake. Until both happen the agent keeps
  reading the old doc.

## The privileged hand-off

End a change at the point where one privileged command finishes it:

```sh
# system config, as root, from the host's checkout
sudo nixos-rebuild switch --flake /srv/buddy/ricebuddy/repositories/sunflake#portable

# user config — no sudo, and no remote mode; run it on the host
nix run .#home-manager -- switch --flake .#user@portable
```

Say which one is needed and what it changes. `rebuild all` does both, system
first; it is the human's convenience, not a step you can run.

## Committing

Commit in the repository you changed, with the agent identity from `rigup.toml`
(`sunflake agent <agent@sunflake.invalid>`). Write the message for the human —
what changed, what was verified, what still needs a switch — then stop. Never
stage `flake.lock` changes made only to point sunflake at an unpushed rig rev.

## Host tooling

- `mcp-nixos` is pinned to a store path, so it answers without a network fetch:
  package versions, option names, channel contents. Prefer it to recalling
  nixpkgs, and to `nix search`.
- `nix-index` / `nix-locate` are on `PATH` but the sandbox has **no index
  database** (`~/.cache/nix-index/files` is missing), so `nix-locate` errors
  until someone runs `nix-index`. Use `mcp-nixos` for package questions instead.
- `statix`, `deadnix`, `rg`, `fd`, `bat`, `tree`, `jq` are available; there is
  no `patch`, `make` or `rsync`.
