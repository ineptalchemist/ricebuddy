---
name: write-memory
description: Record or update a durable finding (decision, trade-off, why/how, or loose end) in a bonsai Trunk as a fact, belief, or decision. Use for any non-research durable knowledge; for research runs use the research-memory skill instead.
---

# Write Memory - Record a Durable Finding in a Trunk

The bonsai MCP server is the store. Trunks are independent: a fact written to
the wrong Trunk is invisible from the right one.

## Trigger

Use when recording a durable decision, fix, or finding, or when the user asks
you to remember something. For research output, use the `research-memory`
skill instead.

## Rules

- **Pick the form before writing.** Three questions, in order:
  1. **Document or assertion?** A document is bytes someone wrote (a note, a
     spec, a decision record): `arrive` it. An assertion is a claim or a
     key=value about the world: go to 2.
  2. **Key=value or sentence?** Key=value: `fact`. A sentence: `believe` if it is
     falsifiable; otherwise `arrive --kind note` (commentary).
  3. **Observed or chosen?** (facts only) Observed, the evidence dictates it (a
     version, a path, a flag): `fact ... value`, and cite it. Chosen, we decided
     it (a tool, a model, an approach): `fact ... choice`, and give the reason.
- **Reuse an existing fact key.** `search` / `view` for `domain.aspect` first; a
  second key for the same thing is a defect.
- **Cite the current head, not a snapshot.** Re-`arrive` a living document
  before citing it: `stale_evidence` cannot see a version that was already old.
- One item per finding. Update the existing fact (same key, latest wins)
  instead of adding a second one.
- No secrets. The store is plain text on disk.

## Workflow

### Step 1: Route to a Trunk
Read each candidate Trunk's `_root` schema (`schema`, or `view _root`) and pick
the one whose purpose and boundary own the subject. Ask the user when it is not
obvious. Never guess.

### Step 2: Read the schema (required)
`schema` for that Trunk. Agent writes are refused `schema-unread` until this
records the current `_root` head, and `schema-stale` after it changes. This is
not optional bookkeeping.

### Step 3: Check for an existing item
`view <claim-key>` for a fact; `search` for a belief or artifact. If it exists,
write the new value against the same key rather than a new one.

### Step 4: Write
Use the MCP operations (`fact`, `believe`, `arrive`, `topic`, `cite`, `file`).
Optional: `preflight` first, to see the verdict and representation hints
without appending anything.

Under the `suggestions` policy a refusal is the expected result: it carries
`accepted: false` plus a `proposal` hash. That is a queued write, not an error -
report the hash. Under `first-party` agent writes land directly, except
`fact choice`, which stays proposal-only. A `forbidden` refusal is final: never
re-run it as another author.

### Step 5: Cite and file
- A `value` fact needs a cite naming a live artifact digest.
- A `choice` fact needs a reason; add a cite where a note argues the choice.
- Filing is separate: `file` the item under a topic, or it sits in `misc`.

### Step 6: Report, do not re-run
Report the digest (or proposal hash) and whether it landed or queued. The
human approves with `bonsai --author human approve <proposal>`. Never re-run an
approved write - that appends a duplicate.

## Output

- One item (fact, belief, or artifact) in one Trunk, filed under a topic.
- A one-line report: what was written, which Trunk, landed or proposal hash.
