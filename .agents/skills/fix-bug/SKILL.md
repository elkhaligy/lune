---
name: fix-bug
description: Fix a bug at its root cause, with a test that proves it. Use when the user reports a bug, an error, a crash or wrong behavior.
---

# Fix a bug

1. **Reproduce it.** If you can't, say so and ask; don't guess a fix.
2. **Find the root cause** and say it in one sentence. Search for the same mistake elsewhere.
3. **Write a failing test** at the lowest layer that shows it.
4. **Fix it once**, in the shared code, with the smallest change that follows the rules. No refactor on the side.
5. **Check**: the test passes, then the verification block, then the running app.
6. **Report** cause, fix, proof and what was not checked.
