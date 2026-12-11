# Debugging examples and rationalizations

Read when tempted to skip a phase, or when you need a concrete instrumentation pattern.

## Multi-layer instrumentation example

CI → build → signing failure. Log at each boundary, run once, then look at where the data stops:

```bash
# Layer 1: workflow
echo "IDENTITY: ${IDENTITY:+SET}${IDENTITY:-UNSET}"

# Layer 2: build script
env | grep IDENTITY || echo "IDENTITY not in environment"

# Layer 3: signing script
security list-keychains
security find-identity -v

# Layer 4: the signing call
codesign --sign "$IDENTITY" --verbose=4 "$APP"
```

Output shows which hop loses the value (e.g. secrets reach the workflow, but not the build).

## Signals from the user that you are guessing

- "Is that not happening?" — you assumed without checking
- "Will it show us...?" — you should have added evidence gathering
- "Stop guessing" — you proposed fixes without understanding
- "Ultrathink this" — question fundamentals, not symptoms
- "We're stuck?" — the approach isn't working

Any of these: go back to Phase 1.

## Red flags

- "Quick fix for now, investigate later"
- "Just try changing X and see"
- Several changes in one run
- "Skip the test, I'll verify manually"
- "It's probably X"
- "I don't fully understand, but this might work"
- Listing fixes before tracing data flow
- "One more attempt" after two failures
- Each fix reveals a new problem somewhere else

## Rationalizations

| Excuse | Reality |
|---|---|
| "Issue is simple" | Simple issues have root causes too. The process is fast for them. |
| "Emergency, no time" | Systematic is faster than guess-and-check. |
| "Try this first, then investigate" | The first fix sets the pattern. |
| "Test after the fix works" | Untested fixes don't stick. |
| "Several fixes at once saves time" | You can't tell what worked, and you add bugs. |
| "Reference is too long, I'll adapt" | Partial understanding guarantees bugs. Read it all. |
| "I see the problem" | Seeing a symptom is not knowing the cause. |

## Typical outcome

Systematic: 15–30 minutes, ~95% first-time fixes. Random fixes: hours of thrashing, ~40%, new bugs common.
