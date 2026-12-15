# Riglet: grilling -- stress-test a plan one frontier of questions at a time.
#
# The design-tree interview: keep the frontier of decidable questions, ask the
# whole frontier in one round with a recommendation per question, wait, recompute.
# Facts are looked up (the `explore` subagent), decisions are the user's.
#
# No tools: pure prose.
self:
{ lib, ... }:
{
  config.riglets.grilling = {
    meta = {
      description = "Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases";
      intent = "playbook";
      disclosure = lib.mkDefault "lazy";
      status = "stable";
      version = "0.1.0";
      keywords = [
        "grilling"
        "interview"
        "design-tree"
        "decisions"
        "stress-test"
      ];
      whenToUse = [
        "the user wants their plan, decision, or idea stress-tested"
        "the user asks to be grilled or uses a grill trigger phrase"
      ];
    };

    docs = ./docs/grilling;
  };
}
