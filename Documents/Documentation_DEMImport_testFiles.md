# Real files for the tests, and the shared folder

*Which large files the tests of DEMImport use, where the code looks for them, and how to check that a copy is whole. The demos need none of them.*

**Status:** built 2027-01-01 (Sean Brennan, Q018 A, Q019 A).

## Review now
- Nothing waiting.

## 1. You do not need the full data set
All the PASDA data together is about 20 TB. Nobody needs it to use or test this repo:
- **The demos** use small files in `Data/`.
- **A query** needs only the tiles that hold its points, about 20 MB each. If one is not on your computer, MATLAB shows its name and asks before it downloads it.
- **The tests** use 20 files, 2.1 GB, listed in `Data/testFiles.csv`. Most need only the first one, the tile of the Penn State test track. A test whose file is not here says SKIPPED, and passes.

## 2. Use the shared folder of the team
The folder holds the 20 files, in the same folders as on the PASDA website, from `download` down. Tell MATLAB once per session where it is on your computer:
```
setenv('MATLABFLAG_DEMIMPORT_SHARED_FOLDER','<path of the shared folder>');
```
To set it for every session, put this line in your `startup.m`. The code looks for a file in this order:
1. the repo's own `LargeData` folder,
2. the shared folder, if the line above names one,
3. the PASDA website, after a yes.

## 3. Check a copy
```
fcn_DEMImport_checkTestFiles;                                    % where a query looks
fcn_DEMImport_checkTestFiles('<path of the shared folder>');     % one folder only
```
It compares the size and the SHA-256 hash of each file with the list, and says `ok`, `MISSING`, `WRONG SIZE` or `DAMAGED`. The hash is a fingerprint of a file's contents: it changes if a single byte changes. It reads all 2.1 GB, so run it after copying, not before every use.

**Where the hashes come from:** from files downloaded from PASDA, whose sizes match PASDA's list. They show that a copy equals that download. PASDA's own hashes, if it has any, were not found, so they do not prove that the download itself was perfect.

## 4. If a cloud service holds the shared folder
It may show a file that is not really on your computer yet; the first use of each file then waits for its download. Copying all 2.1 GB can take an hour or more (Sean's first upload: a quarter in 15 minutes), and nobody needs all of it at once:
- **Most tests** need one file of 20 MB, the tile of the test track.
- **All tests** need 16 files, 330 MB: the folders `download/pamap` and `download/alleghenycountyimagery2015`. Mark these "always keep on this device".
- **The four laser scans**, 1.8 GB in `download/psu_opp`, are only for making the README picture and the data of demo 4 again. Leave them in the cloud.

`fcn_DEMImport_checkTestFiles` reads every file, so it makes the cloud service fetch all of them.

## Plan
- None.

## Tests for the user
- None.

## Open questions
- None.

## Change log
- 2027-01-01, Claude: first version. Sean Brennan: a shared folder of files for regular use (Q018 A); ask before a download (Q019 A); hashes ("to make sure that each downloaded copy matches the expected values").
