# 📖 API Reference

Complete reference for all types, methods, and functions in dotenv-fp.

## Table of Contents

- [Types](#types)
- [TDotEnv Record](#tdotenv-record)
- [TDotEnvOptions Record](#tdotenvoptions-record)
- [Global Helper Functions](#global-helper-functions)
- [Exceptions](#exceptions)

## Types

### TDotEnvPair

Key-value pair for environment variables.

```pascal
TDotEnvPair = record
  Key: string;
  Value: string;
  Source: string;  // File path, '(memory)' or '(runtime)'
end;
```

### TDotEnvPairArray

Array of key-value pairs.

```pascal
TDotEnvPairArray = array of TDotEnvPair;
```

### TStringDynArray

Array of strings (used for `GetArray`, `Keys`, `Values`, etc.). This type is provided by the standard `Types` unit.

```pascal
// From the Types unit:
TStringDynArray = array of AnsiString;
```

### TDotEnvValueKind and TDotEnvSchemaItem

`TDotEnvSchemaItem` describes one required value and its expected type for
aggregate validation. `dvkString` is the default.

```pascal
TDotEnvValueKind = (dvkString, dvkInteger, dvkBoolean, dvkFloat);

TDotEnvSchemaItem = record
  Key: string;
  ValueKind: TDotEnvValueKind;
  class function Create(const AKey: string;
    AValueKind: TDotEnvValueKind = dvkString): TDotEnvSchemaItem; static;
end;
```

All schema entries are required and must contain a non-empty value.

## TDotEnv Record

The main record for loading and accessing environment variables.

### Creation

#### `Create`

Creates a new TDotEnv instance with default options.

```pascal
class function Create: TDotEnv; static;
```

**Example:**
```pascal
var
  Env: TDotEnv;
begin
  Env := TDotEnv.Create;
  Env.Load;
end;
```

#### `CreateWithOptions`

Creates a new TDotEnv instance with custom options.

```pascal
class function CreateWithOptions(const AOptions: TDotEnvOptions): TDotEnv; static;
```

**Example:**
```pascal
var
  Env: TDotEnv;
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Override := True;
  Env := TDotEnv.CreateWithOptions(Options);
end;
```

### Loading Methods

#### `Load`

Loads environment variables from a file.

```pascal
function Load(const APath: string = '.env'): Boolean;
```

**Parameters:**
- `APath`: Path to the `.env` file (default: `.env`)

**Returns:** `True` if file was loaded successfully

**Example:**
```pascal
Env.Load;                    // Load .env
Env.Load('.env.local');      // Load specific file
Env.Load('config/.env');     // Load from subdirectory
```

#### `LoadRequired`

Strictly loads a file and reports an absolute path, line number, offending key
or entry, and reason when loading fails. Existing `Load` behavior remains
permissive and backward compatible.

```pascal
function LoadRequired(const APath: string = '.env'): Boolean;
```

**Raises:** `EDotEnvFileNotFound`, `EDotEnvParseError`, or `EDotEnvException`

**Example:**
```pascal
try
  Env.LoadRequired('.env');
except
  on E: EDotEnvException do
    WriteLn(StdErr, 'Configuration error: ', E.Message);
end;
```

#### `LoadFromStream`

Loads environment variables from a stream.

```pascal
function LoadFromStream(AStream: TStream): Boolean;
```

**Example:**
```pascal
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create('.env', fmOpenRead);
  try
    Env.LoadFromStream(Stream);
  finally
    Stream.Free;
  end;
end;
```

#### `LoadFromString`

Loads environment variables from a string.

```pascal
function LoadFromString(const AContent: string): Boolean;
```

**Example:**
```pascal
Env.LoadFromString('KEY=value' + LineEnding + 'OTHER=test');
```

`LoadFromString` and `LoadFromStream` always store parsed values; `Override`
only applies to file loading.

#### `LoadMultiple`

Loads multiple files in order (later files override earlier ones).

```pascal
function LoadMultiple(const APaths: array of string): Boolean;
```

**Example:**
```pascal
Env.LoadMultiple(['.env', '.env.local', '.env.development']);
```

#### `LoadForEnvironment`

Loads `.env`, followed by `.env.{environment}`. If the argument is empty, the
environment is read from `APP_ENV`, then `NODE_ENV`.

```pascal
function LoadForEnvironment(const AEnvironment: string = ''): Boolean;
```

### String Getters

#### `Get`

Gets a string value with optional default.

```pascal
function Get(const AKey: string; const ADefault: string = ''): string;
```

**Example:**
```pascal
Host := Env.Get('HOST');                 // Returns '' if missing
Host := Env.Get('HOST', 'localhost');    // Returns 'localhost' if missing
```

#### `GetRequired`

Gets a required string value. Raises exception if missing.

```pascal
function GetRequired(const AKey: string): string;
```

**Raises:** `EDotEnvMissingKey` if the key is missing or empty

#### `GetOrPrompt`

Returns an existing value or interactively prompts for it and stores the
answer in memory. Call `Save` to persist it.

```pascal
function GetOrPrompt(const AKey, APrompt: string;
  const ADefault: string = ''): string;
```

### Integer Getters

#### `GetInt`

Gets an integer value with optional default.

```pascal
function GetInt(const AKey: string; const ADefault: Integer = 0): Integer;
```

**Example:**
```pascal
Port := Env.GetInt('PORT');          // Returns 0 if missing/invalid
Port := Env.GetInt('PORT', 3000);    // Returns 3000 if missing/invalid
```

#### `GetIntRequired`

Gets a required integer value.

```pascal
function GetIntRequired(const AKey: string): Integer;
```

**Raises:** `EDotEnvMissingKey` or `EDotEnvParseError`

### Boolean Getters

#### `GetBool`

Gets a boolean value with optional default.

```pascal
function GetBool(const AKey: string; const ADefault: Boolean = False): Boolean;
```

**Recognized values:**
- Truthy: `true`, `yes`, `1`, `on` (case-insensitive)
- Falsy: `false`, `no`, `0`, `off` (case-insensitive)

Any other non-empty value returns `False`, whatever the default.

**Example:**
```pascal
Debug := Env.GetBool('DEBUG');           // Returns False if missing
Debug := Env.GetBool('DEBUG', True);     // Returns True if missing
```

#### `GetBoolRequired`

Gets a required boolean value.

```pascal
function GetBoolRequired(const AKey: string): Boolean;
```

**Raises:** `EDotEnvMissingKey` or `EDotEnvParseError`

### Float Getters

#### `GetFloat`

Gets a float value with optional default.

```pascal
function GetFloat(const AKey: string; const ADefault: Double = 0.0): Double;
```

**Example:**
```pascal
Rate := Env.GetFloat('RATE');            // Returns 0.0 if missing/invalid
Rate := Env.GetFloat('RATE', 0.5);       // Returns 0.5 if missing/invalid
```

`.` is accepted as the decimal separator on every locale; the current
locale's separator is also accepted.

#### `GetFloatRequired`

Gets a required float value.

```pascal
function GetFloatRequired(const AKey: string): Double;
```

**Raises:** `EDotEnvMissingKey` or `EDotEnvParseError`

### Array Getter

#### `GetArray`

Splits a value by separator into an array.

```pascal
function GetArray(const AKey: string; const ASeparator: string = ','): TStringDynArray;
```

**Example:**
```pascal
// HOSTS=localhost,127.0.0.1,example.com
Hosts := Env.GetArray('HOSTS');              // Split by comma

// TAGS=web;api;backend
Tags := Env.GetArray('TAGS', ';');           // Split by semicolon
```

Only the first character of `ASeparator` is used. An empty separator returns
the whole trimmed value as a single element.

### Utility Methods

#### `Has`

Checks if a key is loaded (even if empty) or set in the OS environment.

```pascal
function Has(const AKey: string): Boolean;
```

#### `Keys`

Returns all loaded keys.

```pascal
function Keys: TStringDynArray;
```

#### `Values`

Returns all loaded values.

```pascal
function Values: TStringDynArray;
```

#### `AsArray`

Returns all key-value pairs.

```pascal
function AsArray: TDotEnvPairArray;
```

#### `Count`

Returns the number of loaded variables.

```pascal
function Count: Integer;
```

#### `ToString`

Returns all loaded variables, including secrets. Do not write this value to
logs; prefer `ToRedactedString`.

```pascal
function ToString: string;
```

#### `ToRedactedString`

Returns `KEY=value` lines with likely secrets replaced by `[REDACTED]`:

- Keys containing `PASSWORD`, `PASSWD`, `PASSPHRASE`, `SECRET`, `TOKEN`,
  `CREDENTIAL`, `PRIVATE_KEY`, `ACCESS_KEY`, `API_KEY` or `APIKEY`
- Keys named `PASS`, or ending in `_PASS` or `_PWD`
- Credentials inside URLs: `postgres://[REDACTED]@host/db`

This is a best-effort name match; a secret under another name is shown.

```pascal
function ToRedactedString: string;
```

#### `ToReport`

Returns an aligned table of every variable, its redacted value and its source.
Keys skipped because the OS environment already sets them appear with the
value in use and the source `OS environment`. Values longer than 48 characters
are shortened.

```pascal
function ToReport: string;
```

**Example:**
```text
KEY           VALUE                                  SOURCE
------------  -------------------------------------  ---------------
APP_PORT      8080                                   .env.production
DATABASE_URL  postgres://[REDACTED]@localhost/hello  .env
APP_DEBUG     false                                  OS environment

3 variables, 2 files loaded
```

#### `LoadedFiles`

Returns list of files that were loaded.

```pascal
function LoadedFiles: TStringDynArray;
```

### Validation Methods

#### `Validate`

Checks if all required keys exist. An empty value counts as present; use
`ValidateSchema` to reject it.

```pascal
function Validate(const ARequiredKeys: array of string): Boolean;
```

**Example:**
```pascal
if not Env.Validate(['DATABASE_URL', 'SECRET_KEY']) then
  Halt(1);
```

#### `GetMissing`

Returns list of missing keys from required set.

```pascal
function GetMissing(const ARequiredKeys: array of string): TStringDynArray;
```

**Example:**
```pascal
Missing := Env.GetMissing(['DATABASE_URL', 'SECRET_KEY', 'PORT']);
for I := 0 to High(Missing) do
  WriteLn('Missing: ', Missing[I]);
```

#### `ValidateSchema`

Checks all required keys and types, returning every problem together.

```pascal
function ValidateSchema(const ASchema: array of TDotEnvSchemaItem;
  out AErrors: TStringDynArray): Boolean;
```

**Example:**
```pascal
if not Env.ValidateSchema([
  TDotEnvSchemaItem.Create('DATABASE_URL'),
  TDotEnvSchemaItem.Create('APP_PORT', dvkInteger),
  TDotEnvSchemaItem.Create('APP_DEBUG', dvkBoolean)
], Errors) then
  for I := 0 to High(Errors) do
    WriteLn('  - ', Errors[I]);
```

#### `ValidateSchemaRequired`

Raises one `EDotEnvValidationError` containing every missing or incorrectly
typed value.

```pascal
procedure ValidateSchemaRequired(const ASchema: array of TDotEnvSchemaItem);
```

**Example:**
```pascal
Env.ValidateSchemaRequired([
  TDotEnvSchemaItem.Create('DATABASE_URL'),
  TDotEnvSchemaItem.Create('APP_PORT', dvkInteger),
  TDotEnvSchemaItem.Create('APP_DEBUG', dvkBoolean)
]);
```

### Environment Methods

#### `SetToEnv`

Sets a value in this `TDotEnv` instance. It does not modify the OS environment.

```pascal
procedure SetToEnv(const AKey, AValue: string);
```

#### `GetFromEnv`

Gets a value directly from the operating-system environment, bypassing values
loaded into the `TDotEnv` instance.

```pascal
function GetFromEnv(const AKey: string; const ADefault: string = ''): string;
```

### File Methods

#### `Save`

Safely quotes and escapes all values, writes a same-directory temporary file,
then atomically replaces the destination.

```pascal
function Save(const APath: string = '.env'): Boolean;
```

#### `GenerateExample`

Creates an example file that keeps keys, comments and blank lines. Values,
including multi-line ones, and lines that are not valid entries are dropped.
Comments are copied unchanged, so keep secrets out of them.

```pascal
function GenerateExample(const ASourcePath: string = '.env';
  const ADestPath: string = '.env.example'): Boolean;
```

### Properties

| Property | Type | Description |
|----------|------|-------------|
| `Options` | `TDotEnvOptions` | Read/write configuration options |
| `Loaded` | `Boolean` | Read-only, `True` if any file was loaded |

## TDotEnvOptions Record

Configuration options for loading.

### Fields

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `Override` | `Boolean` | `False` | Let loaded values shadow matching OS environment keys inside this instance |
| `Interpolate` | `Boolean` | `True` | Enable `${VAR}` interpolation |
| `Encoding` | `string` | `'UTF-8'` | Reserved and currently ignored; use UTF-8 files |
| `Verbose` | `Boolean` | `False` | Print debug information with likely secrets redacted |
| `Prefix` | `string` | `''` | Prefix for all loaded keys |

`Override` does not modify the operating-system environment. It only controls
which value is visible through the current `TDotEnv` instance.

### Methods

#### `Default`

Returns options with default values.

```pascal
class function Default: TDotEnvOptions; static;
```

## Global Helper Functions

Simple API for quick scripts.

#### `DotEnvLoad`

Loads a `.env` file into global state and returns a copy of it. Loading into
the copy does not change the global state.

```pascal
function DotEnvLoad(const APath: string = '.env'): TDotEnv;
```

#### `DotEnvGet`

Gets a value from global state.

```pascal
function DotEnvGet(const AKey: string; const ADefault: string = ''): string;
```

#### `DotEnvSet`

Sets a value in global state.

```pascal
procedure DotEnvSet(const AKey, AValue: string);
```

**Example:**
```pascal
begin
  DotEnvLoad;
  WriteLn(DotEnvGet('APP_NAME', 'Application'));
  WriteLn(DotEnvGet('APP_PORT', '3000'));
end.
```

## Exceptions

### EDotEnvException

Base exception class.

### EDotEnvMissingKey

Raised when a required key is not found.

```pascal
try
  Env.GetRequired('MISSING');
except
  on E: EDotEnvMissingKey do
    WriteLn('Missing key: ', E.Message);
end;
```

### EDotEnvParseError

Raised when strict loading finds malformed syntax or a value cannot be parsed
to the requested type.

```pascal
try
  Env.GetIntRequired('NOT_A_NUMBER');
except
  on E: EDotEnvParseError do
    WriteLn('Parse error: ', E.Message);
end;
```

### EDotEnvFileNotFound

Raised when `LoadRequired` cannot find a file.

### EDotEnvValidationError

Raised by `ValidateSchemaRequired` with all missing and invalid values.
