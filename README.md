# ricebuddy

The NixOS buddy rig for the sunflake agent system.

`nixos-rig` is the NixOS-domain base: this tree's conventions, the install
runbook, the architecture and Hyprland notes, the NixOS operations skill, and
the harness/MCP riglets. sunflake's host agent extends it, so that knowledge is
owned here.

`ricebuddy-rig` is the sandboxed buddy: `nixos-rig` plus buddybox's generic
`sandbox` containment notice and the `ricebuddy` workflow riglet (the
privileged hand-off and the check loop).

Consumed by sunflake as a flake input; it exports `rigs.<system>.<name>`.
The launcher itself is built by the host (`buddybox.lib.mkSandbox`), because it
needs host context — state dir, port, binds, the host agent's entrypoint.
