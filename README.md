# ricebuddy

The NixOS buddy rig for the sunflake agent system.

`nixos-rig` is the NixOS-domain base: this tree's conventions, the install
runbook, the architecture and Hyprland notes, the NixOS operations skill, and
the harness/MCP riglets. sunflake's host agent extends it, so that knowledge is
owned here.

`ricebuddy-rig` is the sandboxed buddy: `nixos-rig` plus buddybox's generic
`sandbox` containment notice and the `ricebuddy` workflow riglet (the two
checkouts, the sandbox-safe check loop, and the privileged hand-off).

Consumed by sunflake as a flake input; it exports `rigs.<system>.<name>`.
The launcher itself is built by the host (`buddybox.lib.mkSandbox`), because it
needs host context — state dir, port, and the bind map.

## Verifying a change here

The rig is a flake, so it builds on its own — no host rebuild, no root:

```sh
nix build .#rigs.x86_64-linux.nixos-rig.home        # the base rig
nix build .#rigs.x86_64-linux.ricebuddy-rig.home    # the sandbox rig

# the rendered manifest is the thing the agent actually reads
grep -A8 'name="<riglet>"' result/RIG.md
```

From the sunflake side, `nix flake check` now builds the host agent's rig
(`checks.sunflake-rig`), and the three launcher argv checks are part of it too.
Named on their own, for a single piece:

```sh
nix build .#rigs.x86_64-linux.sunflake-rig.home     # the host agent's rig
nix build .#checks.x86_64-linux.ricebuddy           # the launcher argv check
nix build .#checks.x86_64-linux.codebuddy .#checks.x86_64-linux.notebuddy
```

These are the checks that catch what reading cannot: a riglet whose option does
not exist, a docs directory that has gone missing, a launcher argv that drifted.
They do **not** catch a dead link inside a doc — the manifest is built, not
parsed.

## Reaching the agent

sunflake pins this repository by **commit**, so an edit here is not live until
it is pushed and the lock moves:

1. bump the riglet's `version` in `riglets/<name>.nix` and commit here;
2. the human pushes (`git push` is denied inside the sandbox);
3. `nix flake update ricebuddy` in sunflake, then rebuild whatever consumes it.

The `sandbox` and `opencode` riglets come from buddybox, not from here — a change
to those belongs to buddybox, and reaches both rigs at once.

## Known rigup behaviour

- **`disclosure = "eager"` drops a riglet's metadata.** With eager disclosure
  rigup 0.1.0 inlines the whole doc into `RIG.md` and omits the riglet's
  `description`, `keywords` and `whenToUse`, so the entry reads as a bare name
  and the agent gets no trigger for it. `lazy` keeps the metadata and the doc is
  read on demand; prefer it unless the content genuinely must always be in
  context. buddybox's `sandbox` notice is lazy for the same reason; its
  description still names the one rule that must never be missed (no `sudo`).
- **A doc's relative links resolve against the store copy.** The rig docs are
  copied to a store path with no other repository beside them, so a link to
  `../../docs/install.md` in sunflake is broken by construction. Name the path in
  prose instead and let the agent open it in the checkout.
