# Decisions: DEMImport
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-27 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-27 04:22 to 04:26 ET · Sean Brennan (in the Kit's chat; relayed by the Kit's session, not seen here)
- Both goals stand (G1 correct elevations, G2 usable from the README).  ← Q001 A
- `LargeData/` is backed up on Penn State OneDrive and on the 6 TB drive at home.  ← Q002 A
- The 55 MB README picture is replaced by a small one; the 23 MB `Data/scrapeDirectoryResultPASDA.mat` stays, as an exception.  ← Q003 A
- Points are latitude and longitude in degrees; elevations are in meters above sea level.  ← Q005
Why: answers to the setup questions.
Affects: work_queue.md, style_exceptions.md, README.md, Images/.

## D003 · 2026-12-27 04:27 ET · the Kit's defaults, told to Sean (relayed by the Kit's session)
- The Laps parts of the README are rewritten in the same layout, for Sean to review.  ← Q004 A
- Elevation files are looked for in the repo's own `LargeData/`, with the folder as an input.  ← Q007 A
- Feet limits stay [south north west east], as the code returns them; the headers were corrected. This order was not put to Sean.  ← Q005
Why: the work could go on without waiting.
Affects: W006, W007, W008.

## D004 · 2026-12-27 04:39 ET · Claude, open to Sean's correction
Downloads are off by default: one function, `fcn_DEMImport_downloadFile`, does them all, and it stops unless `MATLABFLAG_DEMIMPORT_FLAG_ALLOW_DOWNLOADS` is '1'. This also changes normal use: a query that needs a missing tile now stops with a message, where it used to download the tile by itself.
Why: tests and queries downloaded files without asking (the Kit's request of 2026-12-27).
Affects: all functions and tests that download, script_demo_DEMImport.m, README.md.

## D005 · 2026-12-27 about 05:00 ET · Sean Brennan (in the Kit's chat, Kit Q392 A and Q393 A; relayed by the Kit's session, not seen here)
- The move to template v1.10 is approved without a yes for each list. Demos get the template's names and form; names, inputs and results of library functions stay.  ← Q010 A
- Code zips and stray system files may be removed with `git rm` after a check. Elevation data zips are never removed. Any other removal, and any renamed function, still waits for Sean. (DEMImport has no code zips.)
Why: one answer for five repos.
Affects: W014, Q009 (still open).

## D006 · 2026-12-31 22:14 ET · Sean Brennan (in the Kit's chat, Kit Q433, "Yes, both"; relayed by the Kit's session, not seen here)
- DEMImport moves from template v1.10 to v1.11 (release Templates_2026_12_28). Names, inputs and results of library functions stay.
- From the same message: no merge or release request yet; no elevation or library downloads and no installer run without a yes from Sean; every known bug becomes a B-item; questions are asked in this repo's own chat.
- Sean's rule of 2026-12-30, as the Kit gave it: no release of a repo with known bugs, and functions that do not fully work, or work poorly, count as bugs.
Why: the repo must be on the current template before any release.
Affects: W016, B001 to B010, Documents/Documentation_DEMImport_templateUpdate.md.

## D007 · 2026-12-31 22:28 to 2027-01-01 about 01:00 ET · Sean Brennan (in this repo's own chat)
- fcn_DEMImport_plotLatLonLimits gives back the handle of its plot.  ← Q011 A
- With merge method 'first', tiles that are not needed are skipped, although the table of raw elevations then has gaps; fcn_DEMImport_scrapePASDA gets two optional inputs, a start address and an output file.  ← Q012 A
- The leftover files of other work are removed; they stay in git history.  ← Q009 A
- CLAUDE.md is brought up to date.  ← Q013 A
- Point 10 of the test track is on a bridge or ramp.  ← Q014 A
- Four files, 91 MB, may be downloaded: "A, but please download into the local LargeData folder, putting the files into the appropriate subdirectory which should match that on the PASDA website."  ← Q015 (and Q008: "Please see the local folder: ...", the copy on drive D:)
- The bulk copy asks Y/N before a large copy; no change to its inputs.  ← Q016 A
- After a hardware error while reading from drive D:: "Please retry D: again. Sean just accessed it with no error."  ← Q017
Why: fix the known bugs, and test on real files.
Affects: W004, W009, W013, W015, W017, W018, B001 to B012, CLAUDE.md, README.md.

## D008 · 2027-01-01 01:42 to 01:54 ET · Sean Brennan (in this repo's own chat)
- The repo must not depend on the full drive: "the functionality of this repo should not depend on having the full drive on hand at all times." Drive D: is a temporary scratch drive; the full copy is at a test facility a day's drive away.
- 20 files for testing, 2.1 GB, are staged for the shared folder of the team; Sean copies them there.  ← Q018 A
- A query that needs a missing tile asks before it downloads.  ← Q019 A
- Downloaded copies are checked with hashes: "we might want to use hash checks to make sure that each downloaded copy matches the expected values."
- Demo 4 shows the real test track. The other demos "look good"; "The README (T001) looks good."
- The base station on the garage, calibrated 03/17/2023, is the right one: "No need to check it later because the base station has not moved."
Why: all PASDA data is about 20 TB.
Affects: W018, T001, T002, T003, Data/testFiles.csv, README.md, CLAUDE.md.

## D009 · 2027-01-01 02:04 ET · Sean Brennan (in this repo's own chat)
If a read from a drive fails, the code waits about 5 seconds and tries once more.  ← Q020 ("Yes, add the retry")
Why: "This is a spinning drive, so it takes about 2 to 3 seconds after a pause or first request for data to come through. Unfortunately, windows doesn't typically wait and will return an access error. A retry nearly always works."
Affects: W019, fcn_DEMImport_retryOnce and the functions that call it.

## D010 · 2027-01-01 02:55 ET · Sean Brennan (in this repo's own chat)
The height at bridges is stated as a limit of the elevation tiles, in the README and the help of the query functions; the first release does not wait for a fix.  ← Q022 A ("State it as a limit")
Why: the tiles hold no bridges, so a query of a tile cannot give the height on top.
Affects: B014 (closed), W022, README.md.

## D011 · 2027-01-01 02:56 to 03:06 ET · Sean Brennan (in this repo's own chat)
- "For a release, we should minimize open questions, known issues, to-do items, and open cards. Anything that remains should be intentional, and documented, not accidental."
- fcn_DEMImport_selectEntriesByBoundingBox gets clearer names and a margin, given by name: "We don't want to add input positions. As well, last value of positional arguments is always figure number in styling, so we don't want to break that convention either".  ← Q023 A
- A clean install may be tried: a copy in Claude's work folder, with the three libraries downloaded from GitHub.  ← Q024 A
- Ideas for later go into one list, "Future work" in the README, and their cards close.  ← Q025 A
- The other 14 older functions take optional inputs by name too: "A. As well, be sure to remove DebugTools input checking also, as noted in the Template."  ← Q026 A
- The download of one aerial photo (255019425.zip, 762 MB) is approved, as part of the future work: "Please add this to the README future work also. Sean approves."
Affects: W011, W020 to W024, T005, all functions, README.md.

## D012 · 2027-01-01 03:36 ET · Sean Brennan (in this repo's own chat)
- The release is named DEMImport_2027_01_01.  ← Q027 A
- CLAUDE.md may be corrected for it: the state of the repo, the install, the inputs by name.  ← Q028 A
- T006: "Yes, both are clear".
Note: D010 and D011 call it "the first release". It is the third: two of April 2026 were on GitHub, which Claude had not looked at.
Affects: README.md, CLAUDE.md, the release notes, script_demo_DEMImport.m.

## D013 · 2027-01-01 03:51 ET · Sean Brennan (in this repo's own chat), review before the release
- Deprecated functions warn when they are called.
- The README describes every function.
- Asked about the data in Functions/TempExtract, and for the explanation of each demo. (The folder is a leftover that git ignores, so it is in no release; the explanations are in Documents/Documentation_DEMImport_DemoExplanation_<topic>.md, on this branch, not yet on main.)
Found on the way: the two old importers downloaded without asking; they now stop unless downloads are allowed (by D008).
Affects: Functions/DEPRECATED, README.md, script_test_fcn_DEMImport_queryElevations.m.

Claude's own choices under D007, open to Sean's correction: fcn_DEMImport_extractLimitsFromZipFile has a third, optional output, the folder of the unzipped files (needed for B007); a tile file of 0 bytes counts as missing (B012); the look of the two plots (B003, B010).
