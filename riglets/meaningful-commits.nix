# Riglet: meaningful-commits -- commit messages from the actual diff.
#
# Inspect before writing, every claim true, no AI attribution, no filler, the
# repo's own conventions win. No tool is declared: every rig that commits
# already carries git through `git-setup`, and a second git in the tool root
# collides in buildEnv.
self:
{ lib, ... }:
{
  config.riglets.meaningful-commits = {
    meta = {
      description = "Write meaningful commit messages from the actual diff: match repo conventions, explain why (not just what), and avoid vague summaries, invented claims, and AI slop. Use when asked to commit, to draft or review a commit message, or to describe a change before committing";
      intent = "playbook";
      disclosure = lib.mkDefault "lazy";
      status = "stable";
      version = "0.1.0";
      keywords = [
        "commit"
        "git"
        "commit-message"
        "conventional-commits"
      ];
      whenToUse = [
        "asked to commit, save, or write the commit message"
        "about to commit changes"
        "reviewing, rewording, or improving an existing commit message"
      ];
    };

    docs = ./docs/meaningful-commits;
  };
}
