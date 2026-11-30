(*
  DotEnv.pas - load, validate and save .env files in Free Pascal 3.2.2+

    var
      Env: TDotEnv;
    begin
      Env := TDotEnv.Create;             // always start here; nothing to free
      Env.LoadRequired('.env');          // or Load: missing file is not an error
      WriteLn(Env.Get('APP_NAME'));
      WriteLn(Env.GetInt('APP_PORT', 3000));
      WriteLn(Env.ToReport);             // what was loaded, and from where
    end.

  HOW IT WORKS

    file, stream or string
        |
        v
    ReadEntry     one KEY=value entry, joining multi-line quoted values
        |
        v
    DecodeValue   escapes and variable references
        |
        v
    Store         the OS environment wins unless Options.Override is set
        |
        v
    Get, GetInt, ValidateSchema, Save, ToReport ...

  The public API is documented in the interface section. The implementation
  comments only explain why, not what.

  LICENSE: MIT
  AUTHOR:  ikelaiah
  VERSION: 1.3.0
*)
unit DotEnv;

{$mode objfpc}{$H+}{$J-}
{$modeswitch advancedrecords}

interface

uses
  Classes,   // TStream, TStringList
  SysUtils,  // Exception, files, conversions
  Types;     // TStringDynArray

type
  // One loaded variable and where it came from.
  TDotEnvPair = record
    Key: string;
    Value: string;
    Source: string;  // File path, '(memory)' or '(runtime)'
  end;

  TDotEnvPairArray = array of TDotEnvPair;

  // Value types understood by ValidateSchema.
  TDotEnvValueKind = (dvkString, dvkInteger, dvkBoolean, dvkFloat);

  (* One required key and its expected type.
     Example: TDotEnvSchemaItem.Create('PORT', dvkInteger) *)
  TDotEnvSchemaItem = record
    Key: string;
    ValueKind: TDotEnvValueKind;
    class function Create(const AKey: string;
      AValueKind: TDotEnvValueKind = dvkString): TDotEnvSchemaItem; static;
  end;

  (* Loading options. Start from TDotEnvOptions.Default and change what you
     need, then pass the record to TDotEnv.CreateWithOptions. *)
  TDotEnvOptions = record
    // True: file values win over OS variables of the same name. Default: False.
    Override: Boolean;
    // True: expand $VAR, ${VAR} and ${VAR:-default}. Default: True.
    Interpolate: Boolean;
    // Reserved and ignored; files are read as UTF-8.
    Encoding: string;
    // True: print what is being loaded, with likely secrets redacted.
    Verbose: Boolean;
    // Prepended to every loaded key: with 'APP_', PORT becomes APP_PORT.
    Prefix: string;

    class function Default: TDotEnvOptions; static;
  end;

  (* Ordered key/value storage used by TDotEnv. Lookup is linear, which is
     ample for the size of a .env file. Call Init before first use. *)
  TDotEnvValues = record
  private
    FItems: TDotEnvPairArray;
    FCount: Integer;
  public
    procedure Init;
    // Adds a pair, or replaces the value and source of an existing key.
    procedure Add(const AKey, AValue: string; const ASource: string = '');
    // Index of a key, or -1.
    function Find(const AKey: string): Integer;
    function Get(const AKey: string; const ADefault: string = ''): string;
    procedure Clear;
    function Count: Integer;
    // Pair at an index; an empty pair when out of bounds.
    function GetPair(AIndex: Integer): TDotEnvPair;
  end;

  (* The main type. It is an advanced record: create it with Create or
     CreateWithOptions, copy it freely, never free it. *)
  TDotEnv = record
  private
    FValues: TDotEnvValues;
    FOptions: TDotEnvOptions;
    FLoaded: Boolean;
    FLoadedFiles: TStringDynArray;
    FShadowedKeys: TStringDynArray;  // In a file, but the OS variable won

    procedure Log(const AMessage: string);
    procedure LoadFile(const APath: string; AStrict: Boolean);
    procedure ParseLines(ALines: TStrings; const ASource: string;
      AFromFile: Boolean);
    function DecodeValue(const ARaw: string; AQuote: Char): string;
    function ExpandVariable(const AName: string): string;
  public
    // ---- Creating -------------------------------------------------------

    class function Create: TDotEnv; static;
    class function CreateWithOptions(
      const AOptions: TDotEnvOptions): TDotEnv; static;

    // ---- Loading --------------------------------------------------------

    // Permissive: returns False if the file is missing, skips bad lines.
    function Load(const APath: string = '.env'): Boolean;

    (* Strict: raises EDotEnvFileNotFound if the file is missing, or
       EDotEnvParseError naming the file, line and reason. Nothing is stored
       unless the whole file is valid. *)
    function LoadRequired(const APath: string = '.env'): Boolean;

    // In-memory sources are permissive and always store their values.
    function LoadFromStream(AStream: TStream): Boolean;
    function LoadFromString(const AContent: string): Boolean;

    // Loads in order; later files win. True if at least one file loaded.
    function LoadMultiple(const APaths: array of string): Boolean;

    (* Loads .env, then .env.{environment}. When AEnvironment is empty it is
       read from the OS variables APP_ENV, then NODE_ENV. *)
    function LoadForEnvironment(const AEnvironment: string = ''): Boolean;

    // ---- Reading --------------------------------------------------------
    // Loaded values come first, then the OS environment, then the default.
    // Required variants raise EDotEnvMissingKey when missing or empty, and
    // EDotEnvParseError when the value has the wrong type.

    function Get(const AKey: string; const ADefault: string = ''): string;
    function GetRequired(const AKey: string): string;

    // Invalid integers return ADefault.
    function GetInt(const AKey: string; const ADefault: Integer = 0): Integer;
    function GetIntRequired(const AKey: string): Integer;

    (* True for true/1/yes/on in any case. Any other value is False; ADefault
       applies only when the key is missing or empty. *)
    function GetBool(const AKey: string;
      const ADefault: Boolean = False): Boolean;
    function GetBoolRequired(const AKey: string): Boolean;

    // '.' is a decimal separator on every locale. Invalid returns ADefault.
    function GetFloat(const AKey: string; const ADefault: Double = 0.0): Double;
    function GetFloatRequired(const AKey: string): Double;

    // Splits on the first character of ASeparator and trims each element.
    function GetArray(const AKey: string;
      const ASeparator: string = ','): TStringDynArray;

    (* Returns the value, or asks for it on the console and keeps the answer
       in memory. Call Save to persist it. *)
    function GetOrPrompt(const AKey, APrompt: string;
      const ADefault: string = ''): string;

    // Reads the OS environment only, bypassing loaded values.
    function GetFromEnv(const AKey: string;
      const ADefault: string = ''): string;

    // Sets a value in this instance only; the OS environment is untouched.
    procedure SetToEnv(const AKey, AValue: string);

    // ---- Inspecting -----------------------------------------------------
    // Keys, Values, AsArray and Count cover loaded values, not the OS.

    // True when loaded (even if empty) or set in the OS environment.
    function Has(const AKey: string): Boolean;
    function Keys: TStringDynArray;
    function Values: TStringDynArray;
    function AsArray: TDotEnvPairArray;
    function Count: Integer;
    function LoadedFiles: TStringDynArray;

    // ---- Validating -----------------------------------------------------

    // Presence only: an empty value counts as present.
    function Validate(const ARequiredKeys: array of string): Boolean;
    function GetMissing(const ARequiredKeys: array of string): TStringDynArray;

    // Presence and type. Reports every problem, not just the first.
    function ValidateSchema(const ASchema: array of TDotEnvSchemaItem;
      out AErrors: TStringDynArray): Boolean;
    // Same, but raises EDotEnvValidationError listing every problem.
    procedure ValidateSchemaRequired(const ASchema: array of TDotEnvSchemaItem);

    // ---- Writing --------------------------------------------------------
    // Both replace the destination atomically; False if it cannot be written.

    // Writes quoted, escaped values that Load reads back unchanged.
    function Save(const APath: string = '.env'): Boolean;

    // Keeps keys, comments and blank lines; drops every value.
    function GenerateExample(const ASourcePath: string = '.env';
      const ADestPath: string = '.env.example'): Boolean;

    // ---- Displaying -----------------------------------------------------

    // KEY=value lines INCLUDING SECRETS. Do not log.
    function ToString: string;

    // KEY=value lines with likely secrets and URL credentials redacted.
    function ToRedactedString: string;

    (* Aligned table of every variable, its redacted value and its source,
       including keys where an OS variable won over a file. *)
    function ToReport: string;

    // ---- Properties -----------------------------------------------------

    property Options: TDotEnvOptions read FOptions write FOptions;
    // True once any file, stream or string was loaded.
    property Loaded: Boolean read FLoaded;
  end;

  // Base class: catch this to handle any dotenv error.
  EDotEnvException = class(Exception);
  // A required key is missing or empty.
  EDotEnvMissingKey = class(EDotEnvException);
  // Malformed file, or a value of the wrong type.
  EDotEnvParseError = class(EDotEnvException);
  // Raised by ValidateSchemaRequired.
  EDotEnvValidationError = class(EDotEnvException);
  // LoadRequired could not find the file.
  EDotEnvFileNotFound = class(EDotEnvException);

// ---- Global helpers: one shared instance for small scripts ----------------

// Loads into the shared instance and returns a copy of it.
function DotEnvLoad(const APath: string = '.env'): TDotEnv;
// Loads '.env' first if the shared instance has not been used yet.
function DotEnvGet(const AKey: string; const ADefault: string = ''): string;
procedure DotEnvSet(const AKey, AValue: string);

implementation

uses
  {$IFDEF MSWINDOWS}Windows,{$ENDIF}
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  Math, StrUtils;

const
  REDACTED = '[REDACTED]';
  SOURCE_MEMORY = '(memory)';
  SOURCE_RUNTIME = '(runtime)';
  SOURCE_OS = 'OS environment';

  IDENT_START = ['A'..'Z', 'a'..'z', '_'];
  IDENT_CHARS = IDENT_START + ['0'..'9'];

  // Widest value shown by ToReport before it is cut with '...'.
  MAX_REPORT_VALUE = 48;
  // Enough of a malformed line to find it, too little to leak a secret.
  MAX_ERROR_PREVIEW = 12;

type
  (* One entry as written in the file: value not yet decoded. Problem is the
     first syntax error; strict loading raises it, permissive ignores it. *)
  TRawEntry = record
    Key: string;        // Empty when the line cannot be used at all
    Raw: string;
    Quote: Char;        // '"', '''' or #0 for unquoted
    Problem: string;
    ProblemLine: Integer;
  end;

var
  GlobalDotEnv: TDotEnv;
  GlobalDotEnvReady: Boolean = False;

(* ---------------------------------------------------------------------------
   Small helpers
   --------------------------------------------------------------------------- *)

procedure AddTo(var AArray: TStringDynArray; const AText: string);
begin
  SetLength(AArray, Length(AArray) + 1);
  AArray[High(AArray)] := AText;
end;

// Qualified once here: the Windows unit declares a function of the same name.
function OSValue(const AKey: string): string;
begin
  Result := SysUtils.GetEnvironmentVariable(AKey);
end;

function IsValidEnvKey(const AKey: string): Boolean;
var
  Ch: Char;
begin
  Result := (AKey <> '') and (AKey[1] in IDENT_START);
  for Ch in AKey do
    Result := Result and (Ch in IDENT_CHARS);
end;

function TryParseEnvBool(const AText: string; out AValue: Boolean): Boolean;
begin
  Result := True;
  case LowerCase(Trim(AText)) of
    'true', '1', 'yes', 'on':  AValue := True;
    'false', '0', 'no', 'off': AValue := False;
  else
    AValue := False;
    Result := False;
  end;
end;

// Tries '.' first so a file reads the same everywhere, then the locale.
function TryParseEnvFloat(const AText: string; out AValue: Double): Boolean;
var
  Invariant: TFormatSettings;
begin
  Invariant := DefaultFormatSettings;
  Invariant.DecimalSeparator := '.';
  Invariant.ThousandSeparator := #0;
  Result := TryStrToFloat(AText, AValue, Invariant) or
            TryStrToFloat(AText, AValue);
end;

(* ---------------------------------------------------------------------------
   Redaction - every value that reaches a log or an error passes through here
   --------------------------------------------------------------------------- *)

function IsSensitiveEnvKey(const AKey: string): Boolean;
const
  SENSITIVE_WORDS: array[0..9] of string = (
    'PASSWORD', 'PASSWD', 'PASSPHRASE', 'SECRET', 'TOKEN', 'CREDENTIAL',
    'PRIVATE_KEY', 'ACCESS_KEY', 'API_KEY', 'APIKEY');
var
  UpperKey, Word: string;
begin
  UpperKey := UpperCase(AKey);
  for Word in SENSITIVE_WORDS do
    if Pos(Word, UpperKey) > 0 then
      Exit(True);
  // Too short to match anywhere: COMPASS and BYPASS_CACHE are not secrets.
  Result := (UpperKey = 'PASS') or AnsiEndsStr('_PASS', UpperKey) or
            AnsiEndsStr('_PWD', UpperKey);
end;

(* postgres://user:pass@host/db becomes postgres://[REDACTED]@host/db.
   Passwords may contain unencoded '/' or '?', so everything up to the last
   '@' is hidden. Hiding too much is better than hiding too little. *)
function RedactURLCredentials(const AValue: string): string;
var
  Start, Stop, I, AtPos: Integer;
begin
  Result := AValue;
  Start := Pos('://', Result);
  while Start > 0 do
  begin
    Inc(Start, Length('://'));
    Stop := Pos('://', Result, Start);
    if Stop = 0 then
      Stop := Length(Result) + 1;

    AtPos := 0;
    for I := Start to Stop - 1 do
      if Result[I] in [' ', #9, #10, #13] then
        Break
      else if Result[I] = '@' then
        AtPos := I;

    if AtPos > 0 then
    begin
      Result := Copy(Result, 1, Start - 1) + REDACTED +
                Copy(Result, AtPos, MaxInt);
      Inc(Start, Length(REDACTED));
    end;
    Start := Pos('://', Result, Start);
  end;
end;

function RedactValue(const AKey, AValue: string): string;
begin
  if IsSensitiveEnvKey(AKey) then
    Result := REDACTED
  else
    Result := RedactURLCredentials(AValue);
end;

function ConversionError(const AKey, AKind, AValue: string): EDotEnvParseError;
begin
  Result := EDotEnvParseError.CreateFmt('Cannot convert %s to %s: %s',
    [AKey, AKind, RedactValue(AKey, AValue)]);
end;

(* ---------------------------------------------------------------------------
   Reading entries - shared by loading, strict checking and GenerateExample
   --------------------------------------------------------------------------- *)

// Compared byte by byte: string comparison could convert code pages.
function WithoutBOM(const AContent: string): string;
begin
  if (Length(AContent) >= 3) and (AContent[1] = #$EF) and
     (AContent[2] = #$BB) and (AContent[3] = #$BF) then
    Result := Copy(AContent, 4, MaxInt)
  else
    Result := AContent;
end;

function IsBlankOrComment(const ALine: string): Boolean;
var
  Text: string;
begin
  Text := Trim(ALine);
  Result := (Text = '') or (Text[1] = '#');
end;

function WithoutExport(const ALine: string): string;
begin
  if AnsiStartsStr('export ', ALine) or AnsiStartsStr('export'#9, ALine) then
    Result := TrimLeft(Copy(ALine, Length('export ') + 1, MaxInt))
  else
    Result := ALine;
end;

// A '#' starts a comment only after whitespace: abc#123 is a whole value.
function WithoutComment(const AValue: string): string;
var
  I: Integer;
begin
  Result := AValue;
  for I := 2 to Length(AValue) do
    if (AValue[I] = '#') and (AValue[I - 1] in [' ', #9]) then
    begin
      Result := Copy(AValue, 1, I - 1);
      Break;
    end;
  Result := Trim(Result);
end;

// Position of the closing quote, or 0. Only double quotes support escapes.
function FindClosingQuote(const AText: string; AQuote: Char): Integer;
var
  I: Integer;
begin
  I := 1;
  while I <= Length(AText) do
  begin
    if AText[I] = AQuote then
      Exit(I);
    if (AQuote = '"') and (AText[I] = '\') then
      Inc(I);  // Skip the escaped character
    Inc(I);
  end;
  Result := 0;
end;

function Preview(const AText: string): string;
begin
  Result := Trim(AText);
  if Length(Result) > MAX_ERROR_PREVIEW then
    Result := Copy(Result, 1, MAX_ERROR_PREVIEW) + '...';
end;

procedure SetProblem(var AEntry: TRawEntry; ALine: Integer;
  const AProblem: string);
begin
  if AEntry.Problem <> '' then
    Exit;  // Keep the first one
  AEntry.Problem := AProblem;
  AEntry.ProblemLine := ALine;
end;

// Reads the entry starting at AIndex and moves AIndex to the line after it.
procedure ReadEntry(ALines: TStrings; var AIndex: Integer;
  out AEntry: TRawEntry);
var
  Line, Text, Trailing: string;
  FirstLine, EqPos, ClosePos: Integer;
begin
  AEntry := Default(TRawEntry);
  Line := WithoutExport(TrimLeft(ALines[AIndex]));
  Inc(AIndex);
  FirstLine := AIndex;  // Line numbers shown to people start at 1

  EqPos := Pos('=', Line);
  if EqPos = 0 then
  begin
    SetProblem(AEntry, FirstLine, Format(
      'invalid entry "%s": expected KEY=value', [Preview(Line)]));
    Exit;
  end;

  AEntry.Key := Trim(Copy(Line, 1, EqPos - 1));
  if not IsValidEnvKey(AEntry.Key) then
    SetProblem(AEntry, FirstLine, Format(
      'invalid key "%s": use letters, digits and underscores; ' +
      'the first character cannot be a digit', [Preview(AEntry.Key)]));
  if AEntry.Key = '' then
    Exit;  // Unusable, so do not let a quote swallow the lines below

  Line := Copy(Line, EqPos + 1, MaxInt);
  Text := TrimLeft(Line);
  if (Text = '') or not (Text[1] in ['"', '''']) then
  begin
    AEntry.Raw := WithoutComment(Line);  // Untrimmed: whitespace matters here
    Exit;
  end;

  AEntry.Quote := Text[1];
  Text := Copy(Text, 2, MaxInt);
  ClosePos := FindClosingQuote(Text, AEntry.Quote);
  while (ClosePos = 0) and (AIndex < ALines.Count) do
  begin
    AEntry.Raw := AEntry.Raw + Text + #10;
    Text := ALines[AIndex];
    Inc(AIndex);
    ClosePos := FindClosingQuote(Text, AEntry.Quote);
  end;

  if ClosePos = 0 then
  begin
    AEntry.Raw := AEntry.Raw + Text;  // Permissive: everything up to the end
    SetProblem(AEntry, FirstLine, Format(
      'invalid value for key "%s": unterminated %s-quoted value',
      [AEntry.Key, IfThen(AEntry.Quote = '"', 'double', 'single')]));
    Exit;
  end;

  AEntry.Raw := AEntry.Raw + Copy(Text, 1, ClosePos - 1);
  Trailing := Trim(Copy(Text, ClosePos + 1, MaxInt));
  if (Trailing <> '') and (Trailing[1] <> '#') then
    SetProblem(AEntry, AIndex, Format(
      'invalid value for key "%s": unexpected text after the closing quote',
      [AEntry.Key]));
end;

procedure CheckSyntax(ALines: TStrings; const APath: string);
var
  Entry: TRawEntry;
  I: Integer;
begin
  I := 0;
  while I < ALines.Count do
    if IsBlankOrComment(ALines[I]) then
      Inc(I)
    else
    begin
      ReadEntry(ALines, I, Entry);
      if Entry.Problem <> '' then
        raise EDotEnvParseError.CreateFmt('%s:%d: %s',
          [APath, Entry.ProblemLine, Entry.Problem]);
    end;
end;

(* ---------------------------------------------------------------------------
   Decoding values
   --------------------------------------------------------------------------- *)

// Position of the '}' that closes a '${' ending just before AStart, or 0.
function FindClosingBrace(const AText: string; AStart: Integer): Integer;
var
  I, Depth: Integer;
begin
  Depth := 1;
  for I := AStart to Length(AText) do
    if (AText[I] = '{') and (AText[I - 1] = '$') then
      Inc(Depth)
    else if AText[I] = '}' then
    begin
      Dec(Depth);
      if Depth = 0 then
        Exit(I);
    end;
  Result := 0;
end;

(* Reads $NAME, ${NAME} or ${NAME:-fallback} at AIndex and moves past it.
   Returns False, leaving AIndex alone, for a plain dollar sign such as the
   one in $100. *)
function ReadReference(const AText: string; var AIndex: Integer;
  out AName, AFallback: string): Boolean;
var
  First, Last, Separator: Integer;
begin
  AName := '';
  AFallback := '';
  First := AIndex + 1;
  if First > Length(AText) then
    Exit(False);

  if AText[First] = '{' then
  begin
    Last := FindClosingBrace(AText, First + 1);
    if Last = 0 then
      Exit(False);
    AName := Copy(AText, First + 1, Last - First - 1);
    AIndex := Last + 1;

    Separator := Pos(':-', AName);
    if Separator > 0 then
    begin
      AFallback := Copy(AName, Separator + Length(':-'), MaxInt);
      SetLength(AName, Separator - 1);
    end;
    Exit(True);
  end;

  if not (AText[First] in IDENT_START) then
    Exit(False);
  Last := First;
  while (Last <= Length(AText)) and (AText[Last] in IDENT_CHARS) do
    Inc(Last);
  AName := Copy(AText, First, Last - First);
  AIndex := Last;
  Result := True;
end;

function Unescape(AChar: Char): string;
begin
  case AChar of
    'n': Result := #10;
    'r': Result := #13;
    't': Result := #9;
    '\', '"', '''', '$': Result := AChar;
  else
    Result := '\' + AChar;  // Unknown escape: keep it as written
  end;
end;

// Inverse of decoding a double-quoted value; used by Save.
function QuoteValue(const AValue: string): string;
var
  Ch: Char;
begin
  Result := '"';
  for Ch in AValue do
    case Ch of
      #10: Result := Result + '\n';
      #13: Result := Result + '\r';
      #9:  Result := Result + '\t';
      '\', '"', '$': Result := Result + '\' + Ch;
    else
      Result := Result + Ch;
    end;
  Result := Result + '"';
end;

(* ---------------------------------------------------------------------------
   Writing files
   --------------------------------------------------------------------------- *)

{$IF defined(MSWINDOWS)}
function ReplaceFileFromTemp(const ATempPath, ADestPath: string): Boolean;
begin
  Result := MoveFileEx(PChar(ATempPath), PChar(ADestPath),
    MOVEFILE_REPLACE_EXISTING);
end;
{$ELSEIF defined(UNIX)}
function ReplaceFileFromTemp(const ATempPath, ADestPath: string): Boolean;
var
  Info: Stat;
begin
  // Keep the destination's permissions (e.g. 0600 on a secrets file).
  if fpStat(PChar(ADestPath), Info) = 0 then
    fpChmod(PChar(ATempPath), Info.st_mode and &7777);
  Result := fpRename(PChar(ATempPath), PChar(ADestPath)) = 0;
end;
{$ELSE}
function ReplaceFileFromTemp(const ATempPath, ADestPath: string): Boolean;
begin
  if FileExists(ADestPath) and not SysUtils.DeleteFile(ADestPath) then
    Exit(False);
  Result := RenameFile(ATempPath, ADestPath);
end;
{$ENDIF}

(* Writes a temporary file beside the destination, then renames it over the
   destination, so readers never see a half-written file. *)
procedure SaveAtomically(ALines: TStrings; const APath: string);
var
  FullPath, TempPath: string;
begin
  FullPath := ExpandFileName(APath);
  TempPath := FullPath + '.tmp';
  try
    // Start fresh: an existing file would pass on its permissions.
    if FileExists(TempPath) and not SysUtils.DeleteFile(TempPath) then
      raise EDotEnvException.CreateFmt(
        'Unable to remove stale temporary file "%s"', [TempPath]);
    ALines.SaveToFile(TempPath);
    if not ReplaceFileFromTemp(TempPath, FullPath) then
      raise EDotEnvException.CreateFmt('Unable to replace "%s"', [FullPath]);
  except
    SysUtils.DeleteFile(TempPath);
    raise;
  end;
end;

(* ---------------------------------------------------------------------------
   Report layout
   --------------------------------------------------------------------------- *)

// UTF-8 continuation bytes belong to the previous character.
function StartsCharacter(AByte: Char): Boolean;
begin
  Result := (Ord(AByte) and $C0) <> $80;
end;

// Characters, not bytes.
function DisplayWidth(const AText: string): Integer;
var
  Ch: Char;
begin
  Result := 0;
  for Ch in AText do
    if StartsCharacter(Ch) then
      Inc(Result);
end;

// The first AWidth characters, never cutting one in half.
function FirstCharacters(const AText: string; AWidth: Integer): string;
var
  I, Width: Integer;
begin
  Width := 0;
  for I := 1 to Length(AText) do
    if StartsCharacter(AText[I]) then
    begin
      if Width = AWidth then
        Exit(Copy(AText, 1, I - 1));
      Inc(Width);
    end;
  Result := AText;
end;

function PadRight(const AText: string; AWidth: Integer): string;
begin
  Result := AText + StringOfChar(' ', AWidth - DisplayWidth(AText));
end;

// One line of at most MAX_REPORT_VALUE columns.
function ReportValue(const AKey, AValue: string): string;
begin
  if AValue = '' then
    Exit('(empty)');
  Result := StringsReplace(RedactValue(AKey, AValue),
    [#13#10, #10, #13, #9], ['\n', '\n', '\r', '\t'], [rfReplaceAll]);
  if DisplayWidth(Result) > MAX_REPORT_VALUE then
    Result := FirstCharacters(Result, MAX_REPORT_VALUE - 3) + '...';
end;

function Plural(ACount: Integer; const ANoun: string): string;
begin
  Result := IntToStr(ACount) + ' ' + ANoun + IfThen(ACount = 1, '', 's');
end;

(* ---------------------------------------------------------------------------
   TDotEnvSchemaItem, TDotEnvOptions
   --------------------------------------------------------------------------- *)

class function TDotEnvSchemaItem.Create(const AKey: string;
  AValueKind: TDotEnvValueKind): TDotEnvSchemaItem;
begin
  Result.Key := AKey;
  Result.ValueKind := AValueKind;
end;

class function TDotEnvOptions.Default: TDotEnvOptions;
begin
  Result.Override := False;
  Result.Interpolate := True;
  Result.Encoding := 'UTF-8';
  Result.Verbose := False;
  Result.Prefix := '';
end;

(* ---------------------------------------------------------------------------
   TDotEnvValues
   --------------------------------------------------------------------------- *)

procedure TDotEnvValues.Init;
begin
  FItems := nil;
  FCount := 0;
end;

procedure TDotEnvValues.Add(const AKey, AValue: string; const ASource: string);
var
  Idx: Integer;
begin
  Idx := Find(AKey);
  if Idx < 0 then
  begin
    Idx := FCount;
    Inc(FCount);
  end;

  (* Dynamic arrays are shared when a record is copied. SetLength gives this
     copy its own array, so changing it cannot change the original. *)
  if FCount > Length(FItems) then
    SetLength(FItems, FCount * 2)
  else
    SetLength(FItems, Length(FItems));

  FItems[Idx].Key := AKey;
  FItems[Idx].Value := AValue;
  FItems[Idx].Source := ASource;
end;

function TDotEnvValues.Find(const AKey: string): Integer;
var
  I: Integer;
begin
  for I := 0 to FCount - 1 do
    if FItems[I].Key = AKey then
      Exit(I);
  Result := -1;
end;

function TDotEnvValues.Get(const AKey: string; const ADefault: string): string;
var
  Idx: Integer;
begin
  Idx := Find(AKey);
  if Idx >= 0 then
    Result := FItems[Idx].Value
  else
    Result := ADefault;
end;

procedure TDotEnvValues.Clear;
begin
  Init;
end;

function TDotEnvValues.Count: Integer;
begin
  Result := FCount;
end;

function TDotEnvValues.GetPair(AIndex: Integer): TDotEnvPair;
begin
  if (AIndex >= 0) and (AIndex < FCount) then
    Result := FItems[AIndex]
  else
    Result := Default(TDotEnvPair);
end;

(* ---------------------------------------------------------------------------
   TDotEnv - creating
   --------------------------------------------------------------------------- *)

class function TDotEnv.Create: TDotEnv;
begin
  Result := CreateWithOptions(TDotEnvOptions.Default);
end;

class function TDotEnv.CreateWithOptions(
  const AOptions: TDotEnvOptions): TDotEnv;
begin
  // Records are not initialised automatically, so set every field.
  Result.FValues.Init;
  Result.FOptions := AOptions;
  Result.FLoaded := False;
  Result.FLoadedFiles := nil;
  Result.FShadowedKeys := nil;
end;

procedure TDotEnv.Log(const AMessage: string);
begin
  if FOptions.Verbose then
    WriteLn('DotEnv: ', AMessage);
end;

(* ---------------------------------------------------------------------------
   TDotEnv - loading
   --------------------------------------------------------------------------- *)

procedure TDotEnv.ParseLines(ALines: TStrings; const ASource: string;
  AFromFile: Boolean);
var
  Entry: TRawEntry;
  Key, Value: string;
  I: Integer;
begin
  I := 0;
  while I < ALines.Count do
  begin
    if IsBlankOrComment(ALines[I]) then
    begin
      Inc(I);
      Continue;
    end;

    ReadEntry(ALines, I, Entry);
    if Entry.Key = '' then
      Continue;
    Key := FOptions.Prefix + Entry.Key;

    if AFromFile and not FOptions.Override and (OSValue(Key) <> '') then
    begin
      AddTo(FShadowedKeys, Key);
      Log('Skipped ' + Key + ' (already set in the OS environment)');
      Continue;
    end;

    Value := DecodeValue(Entry.Raw, Entry.Quote);
    FValues.Add(Key, Value, ASource);
    if AFromFile then
      Log('Loaded ' + Key + '=' + RedactValue(Key, Value));
  end;
  FLoaded := True;
end;

(* Escapes and references are handled in one pass: decoding "\\$VAR" in two
   passes would mistake the decoded backslash for the start of a \$ escape. *)
function TDotEnv.DecodeValue(const ARaw: string; AQuote: Char): string;
var
  I: Integer;
  Name, Fallback, Value: string;
begin
  if AQuote = '''' then
    Exit(ARaw);  // Single quotes are literal

  Result := '';
  I := 1;
  while I <= Length(ARaw) do
    if (ARaw[I] = '\') and (I < Length(ARaw)) and
       ((AQuote = '"') or (ARaw[I + 1] = '$')) then
    begin
      Result := Result + Unescape(ARaw[I + 1]);
      Inc(I, 2);
    end
    else if FOptions.Interpolate and (ARaw[I] = '$') and
            ReadReference(ARaw, I, Name, Fallback) then
    begin
      Value := ExpandVariable(Name);
      if Value = '' then
        Value := DecodeValue(Fallback, AQuote);  // May hold references too
      Result := Result + Value;
    end
    else
    begin
      Result := Result + ARaw[I];
      Inc(I);
    end;
end;

function TDotEnv.ExpandVariable(const AName: string): string;
var
  Idx: Integer;
begin
  // Windows can return a hidden "::=::\" entry for an empty name.
  if AName = '' then
    Exit('');

  // Keys from this source are stored prefixed, so try that name first.
  Idx := FValues.Find(FOptions.Prefix + AName);
  if Idx < 0 then
    Idx := FValues.Find(AName);
  if Idx >= 0 then
    Result := FValues.GetPair(Idx).Value
  else
    Result := OSValue(AName);
end;

procedure TDotEnv.LoadFile(const APath: string; AStrict: Boolean);
var
  Lines: TStringList;
  Source: string;
begin
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(APath);
    except
      on E: Exception do
        raise EDotEnvException.CreateFmt('Unable to read dotenv file "%s": %s',
          [APath, E.Message]);
    end;

    if AStrict then
      CheckSyntax(Lines, APath);
    Source := ExtractRelativePath(
      IncludeTrailingPathDelimiter(GetCurrentDir), ExpandFileName(APath));
    ParseLines(Lines, Source, True);
    AddTo(FLoadedFiles, APath);
  finally
    Lines.Free;
  end;
end;

function TDotEnv.Load(const APath: string): Boolean;
var
  Path: string;
begin
  Path := IfThen(APath = '', '.env', APath);
  Result := FileExists(Path);
  if Result then
    LoadFile(Path, False)
  else
    Log('File not found: ' + Path);
end;

function TDotEnv.LoadRequired(const APath: string): Boolean;
var
  FullPath: string;
begin
  FullPath := ExpandFileName(IfThen(APath = '', '.env', APath));
  if not FileExists(FullPath) then
    raise EDotEnvFileNotFound.CreateFmt(
      'Required dotenv file not found: "%s"', [FullPath]);
  LoadFile(FullPath, True);
  Result := True;
end;

function TDotEnv.LoadFromStream(AStream: TStream): Boolean;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.LoadFromStream(AStream);
    ParseLines(Lines, SOURCE_MEMORY, False);
    Result := True;
  finally
    Lines.Free;
  end;
end;

function TDotEnv.LoadFromString(const AContent: string): Boolean;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := WithoutBOM(AContent);
    ParseLines(Lines, SOURCE_MEMORY, False);
    Result := True;
  finally
    Lines.Free;
  end;
end;

function TDotEnv.LoadMultiple(const APaths: array of string): Boolean;
var
  Path: string;
begin
  Result := False;
  for Path in APaths do
    if Load(Path) then
      Result := True;
end;

function TDotEnv.LoadForEnvironment(const AEnvironment: string): Boolean;
var
  Environment: string;
begin
  Environment := AEnvironment;
  if Environment = '' then
    Environment := OSValue('APP_ENV');
  if Environment = '' then
    Environment := OSValue('NODE_ENV');

  if Environment = '' then
    Exit(Load('.env'));

  Log('Environment: ' + Environment);
  Result := LoadMultiple(['.env', '.env.' + Environment]);
end;

(* ---------------------------------------------------------------------------
   TDotEnv - reading
   --------------------------------------------------------------------------- *)

function TDotEnv.Get(const AKey: string; const ADefault: string): string;
begin
  if FValues.Find(AKey) >= 0 then
    Result := FValues.Get(AKey)
  else
    Result := GetFromEnv(AKey, ADefault);
end;

function TDotEnv.GetRequired(const AKey: string): string;
begin
  Result := Get(AKey);
  if Result = '' then
    raise EDotEnvMissingKey.CreateFmt(
      'Required environment variable is missing or empty: %s', [AKey]);
end;

function TDotEnv.GetInt(const AKey: string; const ADefault: Integer): Integer;
begin
  if not TryStrToInt(Get(AKey), Result) then
    Result := ADefault;
end;

function TDotEnv.GetIntRequired(const AKey: string): Integer;
var
  Text: string;
begin
  Text := GetRequired(AKey);
  if not TryStrToInt(Text, Result) then
    raise ConversionError(AKey, 'integer', Text);
end;

function TDotEnv.GetBool(const AKey: string; const ADefault: Boolean): Boolean;
var
  Text: string;
begin
  Text := Trim(Get(AKey));
  if Text = '' then
    Result := ADefault
  else
    TryParseEnvBool(Text, Result);  // Sets False for unrecognised values
end;

function TDotEnv.GetBoolRequired(const AKey: string): Boolean;
var
  Text: string;
begin
  Text := GetRequired(AKey);
  if not TryParseEnvBool(Text, Result) then
    raise ConversionError(AKey, 'boolean', Text);
end;

function TDotEnv.GetFloat(const AKey: string; const ADefault: Double): Double;
begin
  if not TryParseEnvFloat(Get(AKey), Result) then
    Result := ADefault;
end;

function TDotEnv.GetFloatRequired(const AKey: string): Double;
var
  Text: string;
begin
  Text := GetRequired(AKey);
  if not TryParseEnvFloat(Text, Result) then
    raise ConversionError(AKey, 'float', Text);
end;

function TDotEnv.GetArray(const AKey: string;
  const ASeparator: string): TStringDynArray;
var
  Text: string;
  Parts: TStringList;
  I: Integer;
begin
  Result := nil;
  Text := Get(AKey);
  if Text = '' then
    Exit;

  if ASeparator = '' then
  begin
    AddTo(Result, Trim(Text));
    Exit;
  end;

  Parts := TStringList.Create;
  try
    Parts.Delimiter := ASeparator[1];
    Parts.StrictDelimiter := True;  // Spaces do not split
    Parts.DelimitedText := Text;
    for I := 0 to Parts.Count - 1 do
      AddTo(Result, Trim(Parts[I]));
  finally
    Parts.Free;
  end;
end;

function TDotEnv.GetOrPrompt(const AKey, APrompt: string;
  const ADefault: string): string;
begin
  Result := Get(AKey);
  if Result <> '' then
    Exit;

  Write(APrompt);
  if ADefault <> '' then
    Write(' [', ADefault, ']');
  Write(': ');
  ReadLn(Result);

  Result := Trim(Result);
  if Result = '' then
    Result := ADefault;
  SetToEnv(AKey, Result);
end;

function TDotEnv.GetFromEnv(const AKey: string;
  const ADefault: string): string;
begin
  Result := OSValue(AKey);
  if Result = '' then
    Result := ADefault;
end;

procedure TDotEnv.SetToEnv(const AKey, AValue: string);
begin
  FValues.Add(AKey, AValue, SOURCE_RUNTIME);
end;

(* ---------------------------------------------------------------------------
   TDotEnv - inspecting
   --------------------------------------------------------------------------- *)

function TDotEnv.Has(const AKey: string): Boolean;
begin
  Result := (FValues.Find(AKey) >= 0) or (OSValue(AKey) <> '');
end;

function TDotEnv.Keys: TStringDynArray;
var
  I: Integer;
begin
  Result := nil;
  SetLength(Result, Count);
  for I := 0 to High(Result) do
    Result[I] := FValues.GetPair(I).Key;
end;

function TDotEnv.Values: TStringDynArray;
var
  I: Integer;
begin
  Result := nil;
  SetLength(Result, Count);
  for I := 0 to High(Result) do
    Result[I] := FValues.GetPair(I).Value;
end;

function TDotEnv.AsArray: TDotEnvPairArray;
var
  I: Integer;
begin
  Result := nil;
  SetLength(Result, Count);
  for I := 0 to High(Result) do
    Result[I] := FValues.GetPair(I);
end;

function TDotEnv.Count: Integer;
begin
  Result := FValues.Count;
end;

function TDotEnv.LoadedFiles: TStringDynArray;
begin
  Result := FLoadedFiles;
end;

(* ---------------------------------------------------------------------------
   TDotEnv - validating
   --------------------------------------------------------------------------- *)

function TDotEnv.Validate(const ARequiredKeys: array of string): Boolean;
begin
  Result := Length(GetMissing(ARequiredKeys)) = 0;
end;

function TDotEnv.GetMissing(
  const ARequiredKeys: array of string): TStringDynArray;
var
  Key: string;
begin
  Result := nil;
  for Key in ARequiredKeys do
    if not Has(Key) then
      AddTo(Result, Key);
end;

function TDotEnv.ValidateSchema(const ASchema: array of TDotEnvSchemaItem;
  out AErrors: TStringDynArray): Boolean;
const
  EXPECTED: array[TDotEnvValueKind] of string = (
    'a string', 'an integer', 'true/false, yes/no, on/off or 1/0', 'a number');

  function HasKind(const AText: string; AKind: TDotEnvValueKind): Boolean;
  var
    AsInt: Integer;
    AsBool: Boolean;
    AsFloat: Double;
  begin
    case AKind of
      dvkInteger: Result := TryStrToInt(AText, AsInt);
      dvkBoolean: Result := TryParseEnvBool(AText, AsBool);
      dvkFloat:   Result := TryParseEnvFloat(AText, AsFloat);
    else
      Result := True;
    end;
  end;

var
  Item: TDotEnvSchemaItem;
  Text: string;
begin
  AErrors := nil;
  for Item in ASchema do
  begin
    Text := Get(Item.Key);
    if Text = '' then
      AddTo(AErrors, Item.Key + ': required value is missing or empty')
    else if not HasKind(Text, Item.ValueKind) then
      AddTo(AErrors, Format('%s: expected %s, got "%s"',
        [Item.Key, EXPECTED[Item.ValueKind], RedactValue(Item.Key, Text)]));
  end;
  Result := Length(AErrors) = 0;
end;

procedure TDotEnv.ValidateSchemaRequired(
  const ASchema: array of TDotEnvSchemaItem);
var
  Problems: TStringDynArray;
  Problem, Text: string;
begin
  if ValidateSchema(ASchema, Problems) then
    Exit;
  Text := 'Invalid environment configuration:';
  for Problem in Problems do
    Text := Text + LineEnding + '  - ' + Problem;
  raise EDotEnvValidationError.Create(Text);
end;

(* ---------------------------------------------------------------------------
   TDotEnv - writing
   --------------------------------------------------------------------------- *)

function TDotEnv.Save(const APath: string): Boolean;
var
  Lines: TStringList;
  Pair: TDotEnvPair;
begin
  Result := False;
  Lines := TStringList.Create;
  try
    for Pair in AsArray do
      Lines.Add(Pair.Key + '=' + QuoteValue(Pair.Value));
    try
      SaveAtomically(Lines, APath);
      Result := True;
      Log(Format('Saved %s to %s', [Plural(Count, 'variable'), APath]));
    except
      on E: Exception do
        Log(Format('Error saving to %s: %s', [APath, E.Message]));
    end;
  finally
    Lines.Free;
  end;
end;

function TDotEnv.GenerateExample(const ASourcePath: string;
  const ADestPath: string): Boolean;
var
  Source, Dest: TStringList;
  Entry: TRawEntry;
  I: Integer;
begin
  Result := False;
  if not FileExists(ASourcePath) then
  begin
    Log('Source file not found: ' + ASourcePath);
    Exit;
  end;

  Source := TStringList.Create;
  Dest := TStringList.Create;
  try
    Source.LoadFromFile(ASourcePath);
    I := 0;
    while I < Source.Count do
      if IsBlankOrComment(Source[I]) then
      begin
        Dest.Add(Source[I]);
        Inc(I);
      end
      else
      begin
        // ReadEntry consumes multi-line values. Lines that are not valid
        // entries are dropped: they may be stray fragments of a secret.
        ReadEntry(Source, I, Entry);
        if IsValidEnvKey(Entry.Key) then
          Dest.Add(Entry.Key + '=');
      end;

    try
      SaveAtomically(Dest, ADestPath);
      Result := True;
      Log('Generated example file: ' + ADestPath);
    except
      on E: Exception do
        Log(Format('Error saving to %s: %s', [ADestPath, E.Message]));
    end;
  finally
    Dest.Free;
    Source.Free;
  end;
end;

(* ---------------------------------------------------------------------------
   TDotEnv - displaying
   --------------------------------------------------------------------------- *)

function TDotEnv.ToString: string;
var
  Pair: TDotEnvPair;
begin
  Result := '';
  for Pair in AsArray do
    Result := Result + IfThen(Result = '', '', LineEnding) +
      Pair.Key + '=' + Pair.Value;
end;

function TDotEnv.ToRedactedString: string;
var
  Pair: TDotEnvPair;
begin
  Result := '';
  for Pair in AsArray do
    Result := Result + IfThen(Result = '', '', LineEnding) +
      Pair.Key + '=' + RedactValue(Pair.Key, Pair.Value);
end;

function TDotEnv.ToReport: string;
var
  Rows: TDotEnvPairArray;
  KeyWidth, ValueWidth, SourceWidth: Integer;

  procedure AddRow(const AKey, AValue, ASource: string);
  begin
    SetLength(Rows, Length(Rows) + 1);
    Rows[High(Rows)].Key := AKey;
    Rows[High(Rows)].Value := AValue;
    Rows[High(Rows)].Source := ASource;
    KeyWidth := Max(KeyWidth, DisplayWidth(AKey));
    ValueWidth := Max(ValueWidth, DisplayWidth(AValue));
    SourceWidth := Max(SourceWidth, DisplayWidth(ASource));
  end;

  function Line(const AKey, AValue, ASource: string): string;
  begin
    Result := PadRight(AKey, KeyWidth) + '  ' +
              PadRight(AValue, ValueWidth) + '  ' + ASource + LineEnding;
  end;

var
  Shown: TDotEnvValues;
  Pair: TDotEnvPair;
  Key: string;
begin
  Rows := nil;
  KeyWidth := Length('KEY');
  ValueWidth := Length('VALUE');
  SourceWidth := Length('SOURCE');

  for Pair in AsArray do
    AddRow(Pair.Key, ReportValue(Pair.Key, Pair.Value), Pair.Source);

  // Shown avoids listing a key twice: several files may define it, or it may
  // have been set at runtime since.
  Shown := FValues;
  for Key in FShadowedKeys do
    if Shown.Find(Key) < 0 then
    begin
      Shown.Add(Key, '');
      AddRow(Key, ReportValue(Key, OSValue(Key)), SOURCE_OS);
    end;

  Result := Line('KEY', 'VALUE', 'SOURCE') +
    Line(StringOfChar('-', KeyWidth), StringOfChar('-', ValueWidth),
      StringOfChar('-', SourceWidth));
  for Pair in Rows do
    Result := Result + Line(Pair.Key, Pair.Value, Pair.Source);
  Result := Result + LineEnding + Plural(Length(Rows), 'variable') + ', ' +
    Plural(Length(FLoadedFiles), 'file') + ' loaded';
end;

(* ---------------------------------------------------------------------------
   Global helpers
   --------------------------------------------------------------------------- *)

procedure EnsureGlobalDotEnv;
begin
  if GlobalDotEnvReady then
    Exit;
  GlobalDotEnv := TDotEnv.Create;
  GlobalDotEnvReady := True;
end;

function DotEnvLoad(const APath: string): TDotEnv;
begin
  EnsureGlobalDotEnv;
  GlobalDotEnv.Load(APath);
  Result := GlobalDotEnv;
end;

function DotEnvGet(const AKey: string; const ADefault: string): string;
begin
  if not GlobalDotEnvReady then
    DotEnvLoad;
  Result := GlobalDotEnv.Get(AKey, ADefault);
end;

procedure DotEnvSet(const AKey, AValue: string);
begin
  EnsureGlobalDotEnv;
  GlobalDotEnv.SetToEnv(AKey, AValue);
end;

end.
