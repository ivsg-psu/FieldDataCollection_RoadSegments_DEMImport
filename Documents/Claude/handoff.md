# Handoff — 2026-12-27 05:20 ET
Was doing: W014, the move to template v1.10: built, tested hidden, committed on `claude/2026-12-27-kit-add` (see git log)
Files touched (uncommitted): none after that commit
Running now: nothing
Next step: everything open waits for Sean. After T002, fix what Sean finds in the demos; after Q008, run the test sections that need real files (W004 first).
Open questions: Q008, Q009, Q011, Q012 (all through the Kit)
Waiting on the user: those, T001 (README), T002 (demos on screen), and the OK to update CLAUDE.md
Gotchas found this session: MATLAB's TestSuite.fromFile makes the test's own folder current; run tests with testsuite('<name>') from the repo root or a sandbox. CLAUDE.md is behind the code: see work_queue.md, Item notes. No merge or release request while known issues are open.
How the tests were run: `C:\Users\snb10\Desktop\Claude\Project_DEMImport\scratch\sandboxTests.m`, with a folder that blocks websave first on the path; the demos: `claudeRun_demos.m` beside it
Commit message ready: none (used by the commit)
Context not carried over: none
