# Riglet: the ricebuddy workflow on this NixOS tree.
#
# The buddybox `sandbox` riglet carries the containment; this carries what the
# NixOS work needs on top — the three checkouts, the check loop that works in the
# sandbox, and the privileged hand-off.
#
# Disclosure is `lazy` on purpose. rigup 0.1.0 drops a riglet's `description`,
# `keywords` and `whenToUse` from RIG.md when `disclosure = "eager"` — it inlines
# the whole doc instead — so an eager riglet shows up in the manifest as a bare
# name. buddybox's containment notice is lazy for the same reason; its
# description still names the one rule that must never be missed ("no sudo").
self:
{ lib, ... }:
{
  config.riglets.ricebuddy = {
    meta = {
      description = "Work on sunflake from inside the buddybox sandbox: the three checkouts, the check loop that works here, the privileged hand-off, and where the base riglets assume host access";
      intent = "playbook";
      disclosure = lib.mkDefault "lazy";
      status = "experimental";
      version = "0.3.0";
      keywords = [
        "ricebuddy"
        "sandbox"
        "nixos"
        "nixos-rebuild"
        "home-manager"
        "sunflake"
        "hand-off"
        "check-loop"
      ];
      whenToUse = [
        "changing this NixOS configuration from inside the sandbox"
        "needing the check loop that actually runs without root"
        "about to hand a change back to the human"
        "a base riglet says to check the live machine and that is not possible"
        "changing a riglet and needing to know how it reaches the agent"
      ];
    };

    docs = ./docs/ricebuddy;
  };
}
