# PR: Prepare dotenv-fp v1.3.0

## Suggested title

`chore(release):prepare dotenv-fp v1.3.0`

## Summary

- Add `ToReport()`, `TDotEnvPair.Source` and `${VAR:-default}`
- Require whitespace before `#` in unquoted values (behaviour change)
- Stop secrets leaking through `GenerateExample()`, errors and diagnostics
- Make copies of `TDotEnv` independent; fix `$100`, `"\\$VAR"`, multi-line
  spaces, `export` + tab, and byte order marks
- Read entries in one place; a third less code, shorter README with diagrams

## Local validation

- [x] FPC 3.2.2 (Windows): 143 tests, 0 errors, 0 failures, no leaks
- [x] Bug-fix tests fail against v1.2.2
- [x] Lazarus package build
- [x] `build-examples.ps1` builds all five examples; all run

## PR validation

- [ ] GitHub Actions passes on Windows
- [ ] GitHub Actions passes on Linux
- [ ] README diagrams render on GitHub

## Release follow-up

- [ ] Merge this PR
- [ ] Tag the merge commit as `v1.3.0`
- [ ] Create the GitHub release using
  [`RELEASE_NOTES_v1.3.0.md`](RELEASE_NOTES_v1.3.0.md)
