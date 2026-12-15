# Riglet: systematic-debugging -- root cause before any fix.
#
# The four phases (investigate, pattern, hypothesis, implement) with the support
# docs alongside: root-cause-tracing, defense-in-depth, condition-based-waiting.
# Vendored from Jesse Vincent's systematic-debugging skill (MIT, LICENSE.txt
# kept in the docs directory), adapted for OpenCode.
#
# find-polluter.sh is declared as a tool: as a rig tool it lands on the rig PATH
# and in the harness allowlist. It only needs find/sort.
self:
{ lib, ... }:
{
  config.riglets.systematic-debugging = {
    meta = {
      description = "Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes";
      intent = "playbook";
      disclosure = lib.mkDefault "lazy";
      status = "stable";
      version = "0.1.0";
      keywords = [
        "debugging"
        "root-cause"
        "bug"
        "test-failure"
        "hypothesis"
      ];
      whenToUse = [
        "a bug, test failure, or unexpected behavior appears"
        "about to propose a fix without having found the root cause"
      ];
    };

    docs = ./docs/systematic-debugging;

    tools.unwrapped = [
      ./docs/systematic-debugging/find-polluter.sh
    ];
  };
}
