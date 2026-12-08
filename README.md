![dotenv-fp banner](docs/images/dotenv-fp-banner.svg)

# 🌿 dotenv-fp

> **Load environment variables from `.env` files in Free Pascal — the easy way!**

[![License: MIT](https://img.shields.io/badge/License-MIT-1E3A8A.svg)](https://opensource.org/licenses/MIT)
[![Free Pascal](https://img.shields.io/badge/Free%20Pascal-3.2.2+-3B82F6.svg)](https://www.freepascal.org/)
[![Lazarus](https://img.shields.io/badge/Lazarus-4.0+-60A5FA.svg)](https://www.lazarus-ide.org/)
![Supports Windows](https://img.shields.io/badge/support-Windows-F59E0B?logo=Windows)
![Supports Linux](https://img.shields.io/badge/support-Linux-F59E0B?logo=Linux)
[![Version](https://img.shields.io/badge/version-1.3.0-8B5CF6.svg)](CHANGELOG.md)
![No Dependencies](https://img.shields.io/badge/dependencies-none-10B981.svg)
[![Part of FP Toolkit](https://img.shields.io/badge/part%20of-FP%20Toolkit-1D3EC2.svg)](https://ikelaiah.github.io/fp-toolkit/)

One unit, no dependencies, nothing to free.

```bash
# .env
APP_NAME=Hello dotenv
APP_PORT=3000
DATABASE_URL=postgres://app:s3cret@localhost/hello
API_TOKEN=sk_live_abc123
```

```pascal
uses
  DotEnv;

var
  Env: TDotEnv;
begin
  Env := TDotEnv.Create;
  Env.LoadRequired('.env');

  WriteLn('Port: ', Env.GetInt('APP_PORT', 8080));
  WriteLn(Env.ToReport);
end.
```

```text
Port: 3000
KEY           VALUE                                  SOURCE
------------  -------------------------------------  ------
APP_NAME      Hello dotenv                           .env
APP_PORT      3000                                   .env
DATABASE_URL  postgres://[REDACTED]@localhost/hello  .env
API_TOKEN     [REDACTED]                             .env

4 variables, 1 file loaded
```

## 🚀 Install

Copy [`src/DotEnv.pas`](src/DotEnv.pas) beside your program, or add `src` to
the unit search path:

```bash
fpc "-Fu/path/to/dotenv-fp/src" myprogram.pas
```

Lazarus users can open `packages/lazarus/dotenv_fp.lpk`. The
[getting started guide](docs/getting-started.md) walks through a first program.

## 🧭 How it works

```mermaid
flowchart LR
    A[".env files<br/>strings, streams"] -->|Load| B["TDotEnv"]
    B -->|ValidateSchemaRequired| C{"All keys<br/>valid?"}
    C -->|yes| D["GetInt, GetBool, ..."]
    C -->|no| E["One error listing<br/>every problem"]
```

When a key is defined in more than one place, `Get` answers in this order:

```mermaid
flowchart LR
    A["Get('PORT', '3000')"] --> B{"Set in the OS<br/>environment?"}
    B -->|"yes, and<br/>Override = False"| C["OS value"]
    B -->|"no, or<br/>Override = True"| D{"In a loaded<br/>file?"}
    D -->|yes| E["Value from the<br/>last file loaded"]
    D -->|no| F["OS value if any,<br/>else the default"]
```

`SetToEnv`, `LoadFromString` and `LoadFromStream` always store their values,
whatever the OS environment says. `ToReport` shows which source won.

## ✨ Cookbook

**Fail fast, with every problem at once**

```pascal
try
  Env.LoadRequired('.env');
  Env.ValidateSchemaRequired([
    TDotEnvSchemaItem.Create('DATABASE_URL'),
    TDotEnvSchemaItem.Create('APP_PORT', dvkInteger),
    TDotEnvSchemaItem.Create('APP_DEBUG', dvkBoolean)
  ]);
except
  on E: EDotEnvException do
  begin
    WriteLn(StdErr, E.Message);
    Halt(1);
  end;
end;
```

```text
Invalid environment configuration:
  - DATABASE_URL: required value is missing or empty
  - APP_PORT: expected an integer, got "abc"
  - APP_DEBUG: expected true/false, yes/no, on/off or 1/0, got "maybe"
```

**Read typed values**

```pascal
Host  := Env.Get('APP_HOST', 'localhost');
Port  := Env.GetInt('APP_PORT', 3000);
Debug := Env.GetBool('APP_DEBUG', False);
Rate  := Env.GetFloat('TAX_RATE', 0.07);
Hosts := Env.GetArray('ALLOWED_HOSTS');      // a,b,c
Token := Env.GetRequired('API_TOKEN');       // raises if missing or empty
```

**Layer files; later ones win**

```pascal
Env.LoadMultiple(['.env', '.env.local']);
Env.LoadForEnvironment('production');        // .env, then .env.production
Env.LoadForEnvironment;                      // reads APP_ENV, then NODE_ENV
```

**Change how loading works**

```pascal
Options := TDotEnvOptions.Default;
Options.Override := True;                    // files win over the OS
Options.Prefix := 'APP_';                    // PORT becomes APP_PORT
Env := TDotEnv.CreateWithOptions(Options);
```

**Set up a new machine, then share a safe template**

```pascal
Env.GetOrPrompt('APP_PORT', 'Port', '3000'); // asks only if missing
Env.Save('.env');                            // atomic, round-trip safe
Env.GenerateExample('.env', '.env.example'); // keys and comments, no values
```

**Skip the variable in small scripts**

```pascal
WriteLn(DotEnvGet('APP_PORT', '3000'));      // loads .env on first use
```

## 📖 `.env` syntax

```bash
# Comments and blank lines are ignored
PLAIN=value                       # inline comment
QUOTED="spaces, # and \n escapes"
LITERAL='no ${EXPANSION} here'
BASE_URL=https://api.example.com
USERS_URL=${BASE_URL}/users       # or $BASE_URL
REGION=${AWS_REGION:-eu-west-1}   # default when unset or empty
PASSWORD=abc#123                  # '#' needs a space before it
export SHELL_STYLE=works
MULTI_LINE="first
second"
```

Details are in the [syntax guide](docs/syntax.md).

## 📚 Learn more

| | |
|---|---|
| [Getting started](docs/getting-started.md) | Installation and a first program |
| [Examples](examples/README.md) | Five runnable programs, easiest first |
| [Configuration](docs/configuration.md) | Every option explained |
| [Syntax guide](docs/syntax.md) | Quotes, escapes, interpolation |
| [API reference](docs/api-reference.md) | Every type and method |
| [Changelog](CHANGELOG.md) | What changed |

## 🆚 Compared with python-dotenv

Inspired by [python-dotenv](https://github.com/theskumar/python-dotenv). Both
load files with quotes, comments, multi-line values, `export`, interpolation
with defaults, and override. dotenv-fp adds typed getters, schema validation,
arrays, key prefixes and the redacted report. It never modifies the OS
environment.

## 🧪 Tests

```bash
cd tests
fpc -B "-Fu../src" "-FU." TestRunner.pas
./TestRunner -a --format=plain
```

Build every example into `examples-bin/` with `./build-examples.ps1` (Windows)
or `bash ./build-examples.sh` (Linux). CI runs the tests and examples on both.

## 🤝 Contributing

Bug reports, ideas and pull requests are welcome. Please add a test with each
behaviour change.

## 📄 License

[MIT](LICENSE)
