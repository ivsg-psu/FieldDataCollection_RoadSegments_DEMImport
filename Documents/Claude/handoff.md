# Handoff — 2026-12-27 04:45 ET
Was doing: the Kit's list after setup (W001 to W012): fixed, tested without downloads, committed on `claude/2026-12-27-kit-add` (see git log)
Files touched (uncommitted): none after that commit
Running now: nothing
Next step: when Q008 is answered, download the allowed files into Claude's sandbox only, and rerun the test sections that need them (W004 first)
After that: W014, the move to template v1.10, once Q010 is answered. Its change list is Documents/Documentation_DEMImport_templateUpdate.md. No merge or release request before it is done.
Open questions: Q008, Q009, Q010
Waiting on the user: Q008 and Q010 (this chat), Q009 (through the Kit), T001 (README review)
Gotchas found this session: MATLAB's TestSuite.fromFile makes the test's own folder current; run tests with testsuite('<name>') from the repo root or a sandbox. CLAUDE.md is behind the code: see work_queue.md, Item notes.
How the tests were run: `C:\Users\snb10\Desktop\Claude\Project_DEMImport\scratch\sandboxTests.m`, with a folder that blocks websave first on the path
Commit message ready: none (used by the commit)
Context not carried over: none
