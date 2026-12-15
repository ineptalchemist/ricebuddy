---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
compatibility: opencode
---

# Systematic Debugging

**Iron Law: NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST.**

Complete each phase before moving to the next.

## The Four Phases

### Phase 1: Root Cause Investigation

BEFORE attempting ANY fix:

1. **Read Error Messages Carefully**
   - Don't skip past errors or warnings; they often contain the exact solution
   - Read stack traces completely; note line numbers, file paths, error codes

2. **Reproduce Consistently**
   - Can you trigger it reliably? What are the exact steps?
   - If not reproducible, gather more data, don't guess

3. **Check Recent Changes**
   - What changed that could cause this? Git diff, recent commits
   - New dependencies, config changes, environmental differences

4. **Gather Evidence in Multi-Component Systems**

   WHEN the system has multiple components (CI → build → signing, API → service → database):

   BEFORE proposing fixes, add diagnostic instrumentation:
   ```
   For EACH component boundary:
     - Log what data enters component
     - Log what data exits component
     - Verify environment/config propagation
     - Check state at each layer

   Run once to gather evidence showing WHERE it breaks
   THEN analyze evidence to identify failing component
   THEN investigate that specific component
   ```

   Example (multi-layer system):
   ```bash
   # Layer 1: Workflow
   echo "=== Secrets available in workflow: ==="
   echo "IDENTITY: ${IDENTITY:+SET}${IDENTITY:-UNSET}"

   # Layer 2: Build script
   echo "=== Env vars in build script: ==="
   env | grep IDENTITY || echo "IDENTITY not in environment"

   # Layer 3: Signing script
   echo "=== Keychain state: ==="
   security list-keychains
   security find-identity -v

   # Layer 4: Actual signing
   codesign --sign "$IDENTITY" --verbose=4 "$APP"
   ```

   This reveals which layer fails (e.g. secrets → workflow OK, workflow → build FAIL).

5. **Trace Data Flow**

   WHEN the error is deep in a call stack, see `root-cause-tracing.md` in this directory for the full backward-tracing technique.

   Quick version:
   - Where does the bad value originate?
   - What called this with a bad value?
   - Keep tracing up until you find the source
   - Fix at the source, not the symptom

### Phase 2: Pattern Analysis

1. **Find Working Examples** - locate similar working code in the same codebase
2. **Compare Against References** - read reference implementations COMPLETELY, every line
3. **Identify Differences** - list every difference between working and broken, however small
4. **Understand Dependencies** - what components, config, environment, and assumptions does it need?

### Phase 3: Hypothesis and Testing

1. **Form Single Hypothesis** - state clearly: "I think X is the root cause because Y". Be specific.
2. **Test Minimally** - smallest possible change to test the hypothesis. One variable at a time.
3. **Verify Before Continuing** - worked → Phase 4. Didn't work → new hypothesis. Don't stack fixes.
4. **When You Don't Know** - say so, ask for help, research more. Don't pretend.

### Phase 4: Implementation

1. **Create Failing Test Case** - simplest reproduction, automated if possible, one-off script if no framework. Must exist before fixing.
2. **Implement Single Fix** - address the identified root cause. ONE change at a time. No "while I'm here" improvements.
3. **Verify Fix** - does the failing test pass? Do other tests break? Is the issue actually resolved?
4. **If Fix Doesn't Work** - STOP and count. If < 3, return to Phase 1 with new information. If >= 3, STOP and question the architecture (step 5), not the fix.
5. **If 3+ Fixes Failed: Question Architecture**
   - Pattern indicating architectural problem: each fix reveals new shared state/coupling elsewhere; fixes require "massive refactoring"; each fix creates new symptoms.
   - STOP and question fundamentals with your human partner before attempting more fixes. This is not a failed hypothesis - this is a wrong architecture.

## When Process Reveals "No Root Cause"

If investigation shows the issue is truly environmental, timing-dependent, or external:
1. You've completed the process
2. Document what you investigated
3. Implement appropriate handling (retry, timeout, error message)
4. Add monitoring/logging for future investigation

But: 95% of "no root cause" cases are incomplete investigation.

## Quick Reference

| Phase | Key Activities | Success Criteria |
|-------|---------------|------------------|
| **1. Root Cause** | Read errors, reproduce, check changes, gather evidence | Understand WHAT and WHY |
| **2. Pattern** | Find working examples, compare | Identify differences |
| **3. Hypothesis** | Form theory, test minimally | Confirmed or new hypothesis |
| **4. Implementation** | Create test, fix, verify | Bug resolved, tests pass |

## Supporting Techniques (this directory)

- `root-cause-tracing.md` - Trace bugs backward through the call stack to find the original trigger
- `defense-in-depth.md` - Add validation at multiple layers after finding the root cause
- `condition-based-waiting.md` - Replace arbitrary timeouts with condition polling
- `find-polluter.sh` - Helper for isolating the failing component in a pipeline

## Motivation

Read `references/rationale.md` when you're tempted to skip the process: it covers when the process applies, red flags, common rationalizations, and the evidence that systematic beats guess-and-check.