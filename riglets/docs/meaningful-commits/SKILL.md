---
name: meaningful-commits
description: Write meaningful commit messages from the actual diff: match repo conventions, explain why (not just what), and avoid vague summaries, invented claims, and AI slop. Use when asked to commit, to draft or review a commit message, or to describe a change before committing.
compatibility: opencode
---

# Meaningful Commits

A commit message is the only explanation that survives with the code: it
follows it through `git blame`, `bisect`, reverts, and release notes. Write
for the person who finds this commit later with no context.

**Core principle:** the diff shows what changed; the message explains why it
changed and what it affects.

## Trigger

Load this skill when:

- the user asks to commit, "save this", or "write the commit message";
- you are about to commit changes you just made;
- the user asks to review, reword, or improve an existing commit message.

## Hard boundaries

- **Inspect before writing.** Read the actual diff; never draft from the task
  description alone. No diff, no message.
- **Every claim must be true.** No invented issue numbers, ticket links, or
  test results. If a fact came from the conversation rather than the code, the
  message may state it only if the user provided it; otherwise ask.
- **No AI attribution.** No "Generated with ..." signatures, no
  `Co-Authored-By: <tool>`. Only add `Co-Authored-By` for human collaborators
  the user names.
- **No secrets.** Never put tokens, credentials, or private URLs in a message.
- **No filler.** Banned: "various", "misc", "minor changes", "improvements",
  "update code", "some refactoring", "this commit", "as requested". Every word
  must carry information.
- **The repo wins.** `CONTRIBUTING.md`, `AGENTS.md`, commitlint configs, and
  the last ~20 commit subjects override this skill's defaults (format,
  language, casing, prefixes, DCO sign-off).
- **This skill writes the message; it does not decide to commit.** Run
  `git commit` only when the user asked for or approved a commit. Never
  `--no-verify`, never amend or reset to force a message through.
- **One commit, one concern.** If the diff mixes unrelated changes, propose a
  split and one message per commit instead of one vague message.

## Workflow

### 1. Gather evidence

Run in parallel:

- `git status --short` - staged vs unstaged vs untracked.
- `git diff --staged` and `git diff` - the actual changes.
- `git log --oneline -20` - the repo's real style.
- Read `CONTRIBUTING.md` / `AGENTS.md` / commitlint config if present.

For an existing commit, read `git show <sha>` instead of the working tree.

Decide what the message covers: the staged set if anything is staged, else
the files the user asked about. If those files mix unrelated concerns, stop
and propose a split.

### 2. Extract intent

From the diff, answer:

- **Outcome:** what behaves differently now, and for whom (users, callers,
  operators, maintainers)?
- **Why:** why the change was needed, and why this approach, if not evident.
- **Scope:** the subsystem or surface - the natural scope/prefix if the repo
  uses them.

If intent is genuinely ambiguous (e.g. a config or data change with no code
context), ask one focused question instead of guessing.

### 3. Draft

**Subject**

- Imperative, present tense: "Add", "Fix", "Remove" - read as "this change
  <subject>", not "Added" / "Adds" / "Adding".
- State the outcome, not the mechanics. `Reject uploads over 100 MB before
  reading them` beats `Add size check in middleware`.
- 72 characters max, 50 is better. No trailing period.
- Conventional Commits (`fix(auth): ...`) only if the repo's history already
  uses them. No emojis unless the repo already does (gitmoji).

**Body** - blank line after the subject, only when needed:

- Explain why, and the consequences the diff cannot show. Never restate the
  diff.
- A subject with no body is the correct outcome for a self-explanatory change.
- Wrap at 72 columns. Use `-` bullets for multiple distinct effects.
- Call out behavior changes, migration notes, measurements, and known limits.
- Do not enumerate trivial edits ("updated import", "fixed typo") - the diff
  has them.

**Trailers** - blank line after the body:

- `Closes #42` / `Refs #42` only for a real, user-provided issue reference.
- `BREAKING CHANGE:` (or `!` in a Conventional Commits subject) whenever
  existing behavior or interfaces change.
- `Signed-off-by` only when the repo requires DCO.

Commit with the message via heredoc:

```bash
git commit -F - <<'EOF'
<subject>

<body>
EOF
```

### 4. Self-check

Fix any failure before presenting the message:

1. **Meaningfulness** - would this message apply to a different change? Is it
   a restatement of the task title? Then it is too generic.
2. **Truth** - every claim is verifiable in the diff or was supplied by the
   user.
3. **Slop scan** - no marketing words (comprehensive, robust, seamless,
   leverage, enhance), no "this commit ...", no first body line that repeats
   the subject, no AI tells such as em-dash-heavy prose or emoji decoration.
4. **Style** - matches repo format, language, and casing.
5. **Format** - subject <= 72, body wrapped at 72 (URLs excepted), trailers
   correct.

## Output

- The message in a fenced block, ready to reuse.
- If the diff was split: one message per commit, in order.
- When the user asked to commit: run the commit with the approved message and
  report the new hash. Otherwise stop at the message.

## Examples

Good - outcome in the subject, body adds only what the diff cannot show:

```
fix(uploads): give up after the client re-sends a stalled request

A retry raced the original request and stored two objects. The worker now
checks for an in-flight upload before opening a new one.

Closes #4821
```

The same change as slop:

```
fix: fixed upload bug and made handling more robust
```

Good - self-explanatory change, subject only:

```
Cache model lookups for the duration of a request
```

Good - breaking change is explicit, not buried:

```
feat(api)!: require pagination on /documents

BREAKING CHANGE: GET /documents without `limit` now returns 400 instead
of the full collection. Clients must send `limit` and follow `next`.
```

## Common failure modes

| Failure | Fix |
|---|---|
| "Address review feedback" | Name the behavior that changed and the feedback it answers. |
| "Update config" | Say what the config now does and why. |
| Body repeats the subject | Delete the first line; keep only the reason. |
| Several concerns in one commit | Split; write one message per commit. |
| A claim you cannot verify ("tests pass", "fixes #12") | Verify it or drop it. |
