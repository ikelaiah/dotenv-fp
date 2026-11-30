# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.3.0] - 2026-11-30

### Added

- `ToReport()`: aligned table of every variable, its redacted value and the
  file it came from, including keys where the OS environment won
- `TDotEnvPair.Source`
- `${VAR:-default}`: used when `VAR` is unset or empty; defaults may contain
  references
- Verbose mode reports keys skipped because the OS environment already sets
  them

### Security

- `GenerateExample()` no longer copies the lines of multi-line values, or
  lines that are not valid entries, into the example file
- Error messages no longer contain the values of likely secrets, and quote
  only the start of a malformed line
- Redaction also covers `PASSWD`, `PASSPHRASE`, `ACCESS_KEY`, `APIKEY`,
  `*_PASS`, `*_PWD` and credentials inside URLs

### Fixed

- Changing a copy of a `TDotEnv` no longer changes the original
- `$` followed by a digit, as in `PRICE=$100`, is literal instead of empty
- `"\\$VAR"` is a backslash followed by the value of `VAR`
- Trailing spaces on the first line of a multi-line value are kept
- `export` followed by a tab is recognised
- `LoadFromString()` ignores a UTF-8 byte order mark

### Changed

- **Behaviour:** in unquoted values `#` starts a comment only after
  whitespace, so `PASSWORD=abc#123` and `COLOR=#ff0000` load in full. To keep
  the old result of `value#comment`, write `value #comment`
- `GenerateExample()` replaces its destination atomically, as `Save()` does
- An unreadable file raises `EDotEnvException` from `Load()` too
- One entry reader now serves loading, strict checking and
  `GenerateExample()`; the unit is a third shorter
- Shorter README with diagrams; API details live in `docs/`

## [1.2.2] - 2026-11-08

### Fixed

- `${VAR}` and `$VAR` references to keys defined earlier in the same source
  now resolve when `Options.Prefix` is set
- Values written by `Save()` that contain `$` no longer load with a stray `\`
  when `Options.Interpolate` is `False`
- `GetFloat()`, `GetFloatRequired()` and `dvkFloat` schema checks accept `.`
  as the decimal separator on every locale; the locale separator still works
- `GetArray()` with an empty separator returns the whole value instead of
  raising a range error or access violation
- On Unix, `Save()` keeps the permissions of the file it replaces (for
  example `0600`) instead of resetting them through the temporary file

### Changed

- `Load()` and `LoadFromString()` share one parser; behaviour is unchanged
- Removed the unused private `ParseLine()` method

## [1.2.1] - 2026-07-21

### Added

- Cross-platform `build-examples.ps1` and `build-examples.sh` entrypoints that
  build every canonical Lazarus example into the ignored `examples-bin/`
  directory
- An authoritative `examples/README.md` beginner learning path and focused
  README files for every runnable example
- CI runtime smoke coverage for all five canonical examples on Windows and
  Linux, including default-input automation for the interactive setup

### Changed

- `examples/` is now the documented source of truth for runnable code, while
  `docs/examples.md` is a catalog linking to the projects compiled by CI
- All five example projects now follow the current strict-loading,
  namespacing, typed-validation, and redacted-diagnostics guidance where
  appropriate
- The environment-aware example now uses a unique temporary directory and
  cleans up its demonstration files
- Package metadata, documentation, and release material now identify v1.2.1

### Fixed

- Removed stale v1.1.0 labels and patterns from the environment-aware and
  interactive setup examples
- Examples no longer print configured secret keys or credential-bearing URLs
- Removed committed runtime `.env` files from example projects and replaced
  required fixtures with safe `.env.example` templates
- Example build output no longer lands beside source files when using the
  documented build scripts

## [1.2.0] - 2026-07-20

### Added

- `LoadRequired()` for strict loading with absolute file paths, line numbers,
  offending keys or entries, and actionable failure reasons
- Aggregate typed validation with `TDotEnvSchemaItem`, `ValidateSchema()`, and
  `ValidateSchemaRequired()`
- `ToRedactedString()` for safer diagnostic output
- Five-minute `hello-dotenv` example and root `.env.example`
- Windows and Linux CI for tests, examples, and the Lazarus package

### Changed

- `Save()` now quotes and escapes every value and atomically replaces its
  destination through a same-directory temporary file
- `GetBoolRequired()` now rejects values that are not recognized booleans
- Single-quoted values are treated as literals and do not interpolate
- Verbose loading redacts likely secret values
- Documentation now distinguishes in-memory values from OS environment values

### Fixed

- Values containing spaces, `#`, quotes, backslashes, control characters, or
  interpolation-like text now survive a save/load round trip
- Multiline double-quoted values no longer truncate at escaped quotes
- Newcomer example keys are namespaced to avoid common OS environment collisions
- Test commands, test counts, package version metadata, API reference coverage,
  and `.env` ignore guidance

## [1.1.0] - 2025-12-16

### Added

- **Environment-aware loading**: `LoadForEnvironment()` method that automatically loads `.env` then `.env.{environment}` files
  - Auto-detects environment from `APP_ENV` or `NODE_ENV` system variables
  - Example: `Env.LoadForEnvironment('production')` loads `.env` + `.env.production`
- **Save to file**: `Save()` method to write all loaded variables to a `.env` file
  - Useful for generating configuration files programmatically
  - Example: `Env.Save('.env')`
- **Generate example files**: `GenerateExample()` method to create `.env.example` files for version control
  - Preserves keys, comments, and structure but removes values
  - Example: `Env.GenerateExample('.env', '.env.example')`
- **Interactive prompts**: `GetOrPrompt()` method for first-run setup and interactive configuration
  - Prompts user if value is missing, returns existing value if present
  - Example: `DbUrl := Env.GetOrPrompt('DATABASE_URL', 'Enter database URL', 'postgres://localhost/mydb')`

## [1.0.0] - 2025-12-11

### Added

- Initial release of dotenv-fp
- Load environment variables from `.env` files
- Variable interpolation with `${VAR}` and `$VAR` syntax
- Multi-line value support
- Quoted values (single, double, and unquoted)
- Comment support with `#` (line and inline)
- Shell-compatible `export` prefix support
- Type-safe getters: `GetInt()`, `GetBool()`, `GetFloat()`, `GetArray()`
- Default value fallbacks when keys are missing
- Validation for required variables
- Multiple file loading (`.env`, `.env.local`, `.env.production`, etc.)
- Key prefixing support (e.g., `APP_` prefix)
- Zero memory leaks using advanced records
- Cross-platform support (Windows, Linux)
- Comprehensive test suite
- Documentation and examples

[Unreleased]: https://github.com/ikelaiah/dotenv-fp/compare/v1.3.0...HEAD
[1.3.0]: https://github.com/ikelaiah/dotenv-fp/compare/v1.2.2...v1.3.0
[1.2.2]: https://github.com/ikelaiah/dotenv-fp/compare/v1.2.1...v1.2.2
[1.2.1]: https://github.com/ikelaiah/dotenv-fp/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/ikelaiah/dotenv-fp/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/ikelaiah/dotenv-fp/releases/tag/v1.1.0
[1.0.0]: https://github.com/ikelaiah/dotenv-fp/releases/tag/v1.0.0
