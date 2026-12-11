# TDD examples and rationalizations

Read when unsure what a good test looks like, or when tempted to skip a step.

## Good vs bad test

Good — clear name, real behavior, one thing:

```typescript
test('retries failed operations 3 times', async () => {
  let attempts = 0;
  const operation = () => {
    attempts++;
    if (attempts < 3) throw new Error('fail');
    return 'success';
  };
  const result = await retryOperation(operation);
  expect(result).toBe('success');
  expect(attempts).toBe(3);
});
```

Bad — vague name, tests the mock:

```typescript
test('retry works', async () => {
  const mock = jest.fn()
    .mockRejectedValueOnce(new Error())
    .mockRejectedValueOnce(new Error())
    .mockResolvedValueOnce('success');
  await retryOperation(mock);
  expect(mock).toHaveBeenCalledTimes(3);
});
```

## Minimal vs over-built green

Good — just enough to pass:

```typescript
async function retryOperation<T>(fn: () => Promise<T>): Promise<T> {
  for (let i = 0; i < 3; i++) {
    try {
      return await fn();
    } catch (e) {
      if (i === 2) throw e;
    }
  }
  throw new Error('unreachable');
}
```

Bad — options nobody asked for (`maxRetries`, `backoff`, `onRetry`). YAGNI.

## Bug fix walkthrough

Bug: empty email accepted.

1. RED: `test('rejects empty email', ...)` expects `'Email required'`.
2. Verify RED: `FAIL: expected 'Email required', got undefined`.
3. GREEN: `if (!data.email?.trim()) return { error: 'Email required' };`
4. Verify GREEN: `PASS`.
5. REFACTOR only if several fields need the same validation.

## Good test qualities

| Quality | Good | Bad |
|---|---|---|
| Minimal | One thing. "and" in the name? Split it. | `test('validates email and domain and whitespace')` |
| Clear | Name describes behavior | `test('test1')` |
| Shows intent | Demonstrates the desired API | Obscures what the code should do |

## Why test first

- A test written after the code passes immediately, which proves nothing: it may test the wrong thing or only the implementation.
- Manual testing leaves no record and can't be re-run.
- Deleting untested code is not waste; keeping code you can't trust is.
- Tests-after answer "what does this do?"; tests-first answer "what should this do?"

## Rationalizations

| Excuse | Reality |
|---|---|
| "Too simple to test" | Simple code breaks. The test takes 30 seconds. (Under the harness, the Testing contract decides.) |
| "I'll test after" | A test that passes immediately proves nothing. |
| "Already manually tested" | Ad-hoc, no record, can't re-run. |
| "Deleting X hours is wasteful" | Sunk cost. Unverified code is debt. |
| "Keep as reference" | You'll adapt it. That's testing after. |
| "Need to explore first" | Fine. Throw the exploration away, then start with a test. |
| "Test is hard to write" | Hard to test means hard to use. Simplify the design. |
| "Existing code has no tests" | Add one for what you change. |

Red flags that mean delete and restart: code before test, a test that passes immediately, a failure you can't explain, "just this once."

## When stuck

| Problem | Fix |
|---|---|
| Don't know how to test it | Write the wished-for API and the assertion first. Ask the user. |
| Test too complicated | The interface is too complicated. Simplify it. |
| Must mock everything | Code is too coupled. Inject dependencies. |
| Setup is huge | Extract helpers; if still huge, simplify the design. |
