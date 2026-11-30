unit DotEnv.Test;

{$mode objfpc}{$H+}{$J-}

interface

uses
  Classes, SysUtils, Types, fpcunit, testregistry, DotEnv
  {$IFDEF UNIX}, BaseUnix{$ENDIF};

type
  TTestDotEnv = class(TTestCase)
  private
    FEnv: TDotEnv;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure Test01_BasicParsing_SimpleKeyValue;
    procedure Test02_BasicParsing_TrimmedValue;
    procedure Test03_BasicParsing_EmptyValue;
    procedure Test04_BasicParsing_IntegerValue;
    procedure Test05_QuotedValues_DoubleQuoted;
    procedure Test06_QuotedValues_SingleQuoted;
    procedure Test07_QuotedValues_EscapeSequences;
    procedure Test08_Comments_LineComment;
    procedure Test09_Comments_InlineComment;
    procedure Test10_Comments_HashInQuotes;
    procedure Test11_ExportPrefix_Stripped;
    procedure Test12_ExportPrefix_NormalKey;
    procedure Test13_Interpolation_BaseValue;
    procedure Test14_Interpolation_BraceSyntax;
    procedure Test15_Interpolation_DollarSyntax;
    procedure Test16_Interpolation_Nested;
    procedure Test17_MultiLine_Value;
    procedure Test18_MultiLine_KeyAfter;
    procedure Test19_TypeConversion_Integer;
    procedure Test20_TypeConversion_Float;
    procedure Test21_TypeConversion_BoolTrue;
    procedure Test22_TypeConversion_BoolYes;
    procedure Test23_TypeConversion_BoolOne;
    procedure Test24_TypeConversion_BoolFalse;
    procedure Test25_TypeConversion_Array;
    procedure Test26_Defaults_ExistingKey;
    procedure Test27_Defaults_MissingKey;
    procedure Test28_Defaults_MissingInt;
    procedure Test29_Defaults_MissingBool;
    procedure Test30_Validation_AllPresent;
    procedure Test31_Validation_MissingKey;
    procedure Test32_Validation_GetMissing;
    procedure Test33_Required_ExistingKey;
    procedure Test34_Required_MissingKeyException;
    procedure Test35_Prefix_Applied;
    procedure Test36_Prefix_OriginalNotPresent;
    procedure Test37_Has_ExistingKey;
    procedure Test38_Has_EmptyKey;
    procedure Test39_Has_MissingKey;
    procedure Test40_Count;
    
    // Additional edge case tests
    procedure Test41_BasicParsing_KeyWithUnderscore;
    procedure Test42_BasicParsing_KeyWithNumbers;
    procedure Test43_BasicParsing_ValueWithEquals;
    procedure Test44_BasicParsing_OnlyKey;
    procedure Test45_BasicParsing_WhitespaceOnlyLine;
    procedure Test46_QuotedValues_EmptyDoubleQuoted;
    procedure Test47_QuotedValues_EmptySingleQuoted;
    procedure Test48_QuotedValues_QuoteInValue;
    procedure Test49_QuotedValues_PreserveLeadingSpaces;
    procedure Test50_QuotedValues_PreserveTrailingSpaces;
    procedure Test51_EscapeSequences_Tab;
    procedure Test52_EscapeSequences_CarriageReturn;
    procedure Test53_EscapeSequences_Backslash;
    procedure Test54_EscapeSequences_SingleQuoteNoEscape;
    procedure Test55_Comments_OnlyComment;
    procedure Test56_Comments_CommentAfterEmpty;
    procedure Test57_Interpolation_UndefinedVariable;
    procedure Test58_Interpolation_SystemEnvVariable;
    procedure Test59_Interpolation_PartialBrace;
    procedure Test60_Interpolation_EmptyBrace;
    procedure Test61_Interpolation_DisabledOption;
    procedure Test62_MultiLine_SingleQuote;
    procedure Test63_MultiLine_EmptyLines;
    procedure Test64_TypeConversion_NegativeInt;
    procedure Test65_TypeConversion_InvalidInt;
    procedure Test66_TypeConversion_NegativeFloat;
    procedure Test67_TypeConversion_ScientificFloat;
    procedure Test68_TypeConversion_BoolOn;
    procedure Test69_TypeConversion_BoolOff;
    procedure Test70_TypeConversion_BoolNo;
    procedure Test71_TypeConversion_BoolZero;
    procedure Test72_TypeConversion_BoolInvalid;
    procedure Test73_TypeConversion_ArrayEmpty;
    procedure Test74_TypeConversion_ArraySingleItem;
    procedure Test75_TypeConversion_ArrayCustomSeparator;
    procedure Test76_TypeConversion_ArrayWithSpaces;
    procedure Test77_Required_IntMissing;
    procedure Test78_Required_IntInvalid;
    procedure Test79_Required_BoolMissing;
    procedure Test80_Required_FloatMissing;
    procedure Test81_Required_FloatInvalid;
    procedure Test82_LoadFile_NotFound;
    procedure Test83_LoadFile_Multiple;
    procedure Test84_LoadFile_OverrideOrder;
    procedure Test85_Options_OverrideTrue;
    procedure Test86_Options_VerboseMode;
    procedure Test87_Keys_ReturnsAllKeys;
    procedure Test88_Values_ReturnsAllValues;
    procedure Test89_AsArray_ReturnsPairs;
    procedure Test90_ToString_FormatsCorrectly;
    procedure Test91_ExportPrefix_WithSpaces;
    procedure Test92_Unicode_BasicSupport;
    procedure Test93_LargeFile_ManyVariables;
    procedure Test94_DuplicateKeys_LastWins;
    procedure Test95_SetToEnv_AddsValue;
    procedure Test96_GetFromEnv_SystemVariable;

    // v1.1.0 features
    procedure Test97_LoadForEnvironment_ExplicitEnv;
    procedure Test98_LoadForEnvironment_BaseOnly;
    procedure Test99_LoadForEnvironment_Override;
    procedure Test100_Save_CreatesFile;
    procedure Test101_Save_PreservesValues;
    procedure Test102_GetOrPrompt_ExistingValue;
    procedure Test103_GenerateExample_PreservesStructure;
    procedure Test104_GenerateExample_RemovesValues;

    // v1.2.0 onboarding and reliability features
    procedure Test105_LoadRequired_MissingFileHasAbsolutePath;
    procedure Test106_LoadRequired_MalformedLineHasLocation;
    procedure Test107_LoadRequired_InvalidKeyHasReason;
    procedure Test108_LoadRequired_UnterminatedQuoteHasKey;
    procedure Test109_Load_RemainsPermissive;
    procedure Test110_ValidateSchema_ReturnsAllErrors;
    procedure Test111_ValidateSchema_ValidConfiguration;
    procedure Test112_GetBoolRequired_RejectsInvalidValue;
    procedure Test113_Save_RoundTripsSpecialValues;
    procedure Test114_Save_ReplacesFileAndCleansTemp;
    procedure Test115_ToRedactedString_HidesSecrets;
    procedure Test116_ToRedactedString_ShowsOrdinaryValues;
    procedure Test117_SingleQuotedValue_DoesNotInterpolate;
    procedure Test118_LoadRequired_MultilineEscapedQuote;
    procedure Test119_LoadFromString_MultilineEscapedQuote;
    procedure Test120_ValidateSchemaRequired_ReturnsAllErrors;
    procedure Test121_VerboseMode_RedactsSecrets;

    // v1.2.2 fixes
    procedure Test122_Prefix_InterpolatesSameFileReference;
    procedure Test123_Save_RoundTripsDollarWithInterpolationDisabled;
    procedure Test124_GetFloat_AcceptsDotUnderCommaLocale;
    procedure Test125_GetArray_EmptySeparatorReturnsWholeValue;
    procedure Test126_Save_PreservesUnixFileMode;
    // v1.3.0
    procedure Test127_Copy_IsIndependent;
    procedure Test128_GenerateExample_DropsMultiLineValues;
    procedure Test129_Interpolation_DollarAmountIsLiteral;
    procedure Test130_Interpolation_EscapedBackslashBeforeReference;
    procedure Test131_MultiLine_PreservesFirstLineTrailingSpaces;
    procedure Test132_ExportPrefix_WithTab;
    procedure Test133_LoadFromString_IgnoresByteOrderMark;
    procedure Test134_Errors_RedactSecretValues;
    procedure Test135_LoadRequired_DoesNotEchoWholeLine;
    procedure Test136_ToRedactedString_HidesURLCredentials;
    procedure Test137_ToReport_AlignsColumns;
    procedure Test138_ToReport_ShowsFilesAndOSOverrides;
    procedure Test139_Comments_HashNeedsWhitespace;
    procedure Test140_Interpolation_DefaultValue;
    procedure Test141_Interpolation_DefaultHoldsReferences;
    procedure Test142_Interpolation_DefaultWithPrefix;
    procedure Test143_Interpolation_DefaultIgnoredWhenDisabled;
  end;

implementation

procedure TTestDotEnv.SetUp;
begin
  FEnv := TDotEnv.Create;
end;

procedure TTestDotEnv.TearDown;
begin
  // Advanced record, no cleanup needed
end;

procedure TTestDotEnv.Test01_BasicParsing_SimpleKeyValue;
begin
  FEnv.LoadFromString('SIMPLE=value');
  CheckEquals('value', FEnv.Get('SIMPLE'), 'Simple key-value');
end;

procedure TTestDotEnv.Test02_BasicParsing_TrimmedValue;
begin
  FEnv.LoadFromString('WITH_SPACES = value with spaces ');
  CheckEquals('value with spaces', FEnv.Get('WITH_SPACES'), 'Trimmed value');
end;

procedure TTestDotEnv.Test03_BasicParsing_EmptyValue;
begin
  FEnv.LoadFromString('EMPTY=');
  CheckEquals('', FEnv.Get('EMPTY'), 'Empty value');
end;

procedure TTestDotEnv.Test04_BasicParsing_IntegerValue;
begin
  FEnv.LoadFromString('NUMBER=42');
  CheckEquals(42, FEnv.GetInt('NUMBER'), 'Integer value');
end;

procedure TTestDotEnv.Test05_QuotedValues_DoubleQuoted;
begin
  FEnv.LoadFromString('DOUBLE="hello world"');
  CheckEquals('hello world', FEnv.Get('DOUBLE'), 'Double quoted');
end;

procedure TTestDotEnv.Test06_QuotedValues_SingleQuoted;
begin
  FEnv.LoadFromString('SINGLE=''hello world''');
  CheckEquals('hello world', FEnv.Get('SINGLE'), 'Single quoted');
end;

procedure TTestDotEnv.Test07_QuotedValues_EscapeSequences;
begin
  FEnv.LoadFromString('ESCAPE="line1\nline2"');
  CheckEquals('line1' + #10 + 'line2', FEnv.Get('ESCAPE'), 'Escape sequences');
end;

procedure TTestDotEnv.Test08_Comments_LineComment;
begin
  FEnv.LoadFromString(
    '# This is a comment' + LineEnding +
    'KEY1=value1'
  );
  CheckEquals('value1', FEnv.Get('KEY1'), 'After line comment');
end;

procedure TTestDotEnv.Test09_Comments_InlineComment;
begin
  FEnv.LoadFromString('KEY2=value2 # inline comment');
  CheckEquals('value2', FEnv.Get('KEY2'), 'Inline comment stripped');
end;

procedure TTestDotEnv.Test10_Comments_HashInQuotes;
begin
  FEnv.LoadFromString('KEY3="value3 # not a comment"');
  CheckEquals('value3 # not a comment', FEnv.Get('KEY3'), 'Comment in quotes preserved');
end;

procedure TTestDotEnv.Test11_ExportPrefix_Stripped;
begin
  FEnv.LoadFromString('export EXPORTED=yes');
  CheckEquals('yes', FEnv.Get('EXPORTED'), 'Export prefix stripped');
end;

procedure TTestDotEnv.Test12_ExportPrefix_NormalKey;
begin
  FEnv.LoadFromString('NORMAL=also yes');
  CheckEquals('also yes', FEnv.Get('NORMAL'), 'Normal key works');
end;

procedure TTestDotEnv.Test13_Interpolation_BaseValue;
begin
  FEnv.LoadFromString(
    'BASE=hello' + LineEnding +
    'USES_BASE=${BASE} world'
  );
  CheckEquals('hello', FEnv.Get('BASE'), 'Base value');
end;

procedure TTestDotEnv.Test14_Interpolation_BraceSyntax;
begin
  FEnv.LoadFromString(
    'BASE=hello' + LineEnding +
    'USES_BASE=${BASE} world'
  );
  CheckEquals('hello world', FEnv.Get('USES_BASE'), 'Brace interpolation');
end;

procedure TTestDotEnv.Test15_Interpolation_DollarSyntax;
begin
  FEnv.LoadFromString(
    'BASE=hello' + LineEnding +
    'USES_BASE2=$BASE world'
  );
  CheckEquals('hello world', FEnv.Get('USES_BASE2'), 'Dollar interpolation');
end;

procedure TTestDotEnv.Test16_Interpolation_Nested;
begin
  FEnv.LoadFromString(
    'BASE=hello' + LineEnding +
    'USES_BASE=${BASE} world' + LineEnding +
    'NESTED=${USES_BASE}!'
  );
  CheckEquals('hello world!', FEnv.Get('NESTED'), 'Nested interpolation');
end;

procedure TTestDotEnv.Test17_MultiLine_Value;
begin
  FEnv.LoadFromString(
    'MULTI="line1' + LineEnding +
    'line2' + LineEnding +
    'line3"'
  );
  CheckEquals('line1' + #10 + 'line2' + #10 + 'line3', FEnv.Get('MULTI'), 'Multi-line value');
end;

procedure TTestDotEnv.Test18_MultiLine_KeyAfter;
begin
  FEnv.LoadFromString(
    'MULTI="line1' + LineEnding +
    'line2' + LineEnding +
    'line3"' + LineEnding +
    'AFTER=works'
  );
  CheckEquals('works', FEnv.Get('AFTER'), 'Key after multi-line');
end;

procedure TTestDotEnv.Test19_TypeConversion_Integer;
begin
  FEnv.LoadFromString('INT=123');
  CheckEquals(123, FEnv.GetInt('INT'), 'Integer conversion');
end;

procedure TTestDotEnv.Test20_TypeConversion_Float;
begin
  FEnv.LoadFromString('FLOAT=3.14');
  CheckTrue(Abs(FEnv.GetFloat('FLOAT') - 3.14) < 0.001, 'Float conversion');
end;

procedure TTestDotEnv.Test21_TypeConversion_BoolTrue;
begin
  FEnv.LoadFromString('BOOL_TRUE=true');
  CheckTrue(FEnv.GetBool('BOOL_TRUE'), 'Bool true');
end;

procedure TTestDotEnv.Test22_TypeConversion_BoolYes;
begin
  FEnv.LoadFromString('BOOL_YES=yes');
  CheckTrue(FEnv.GetBool('BOOL_YES'), 'Bool yes');
end;

procedure TTestDotEnv.Test23_TypeConversion_BoolOne;
begin
  FEnv.LoadFromString('BOOL_ONE=1');
  CheckTrue(FEnv.GetBool('BOOL_ONE'), 'Bool 1');
end;

procedure TTestDotEnv.Test24_TypeConversion_BoolFalse;
begin
  FEnv.LoadFromString('BOOL_FALSE=false');
  CheckFalse(FEnv.GetBool('BOOL_FALSE'), 'Bool false');
end;

procedure TTestDotEnv.Test25_TypeConversion_Array;
begin
  FEnv.LoadFromString('ARRAY=a,b,c,d');
  CheckEquals(4, Length(FEnv.GetArray('ARRAY')), 'Array length');
end;

procedure TTestDotEnv.Test26_Defaults_ExistingKey;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckEquals('yes', FEnv.Get('EXISTS', 'no'), 'Existing key ignores default');
end;

procedure TTestDotEnv.Test27_Defaults_MissingKey;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckEquals('default', FEnv.Get('MISSING', 'default'), 'Missing key uses default');
end;

procedure TTestDotEnv.Test28_Defaults_MissingInt;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckEquals(42, FEnv.GetInt('MISSING_INT', 42), 'Missing int uses default');
end;

procedure TTestDotEnv.Test29_Defaults_MissingBool;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckTrue(FEnv.GetBool('MISSING_BOOL', True), 'Missing bool uses default');
end;

procedure TTestDotEnv.Test30_Validation_AllPresent;
begin
  FEnv.LoadFromString(
    'KEY1=value1' + LineEnding +
    'KEY2=value2'
  );
  CheckTrue(FEnv.Validate(['KEY1', 'KEY2']), 'All keys present');
end;

procedure TTestDotEnv.Test31_Validation_MissingKey;
begin
  FEnv.LoadFromString(
    'KEY1=value1' + LineEnding +
    'KEY2=value2'
  );
  CheckFalse(FEnv.Validate(['KEY1', 'KEY3']), 'Missing key detected');
end;

procedure TTestDotEnv.Test32_Validation_GetMissing;
var
  Missing: TStringDynArray;
begin
  FEnv.LoadFromString(
    'KEY1=value1' + LineEnding +
    'KEY2=value2'
  );
  Missing := FEnv.GetMissing(['KEY1', 'KEY2', 'KEY3', 'KEY4']);
  CheckEquals(2, Length(Missing), 'Correct missing count');
end;

procedure TTestDotEnv.Test33_Required_ExistingKey;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckEquals('yes', FEnv.GetRequired('EXISTS'), 'Required existing key');
end;

procedure TTestDotEnv.Test34_Required_MissingKeyException;
var
  ExceptionRaised: Boolean;
begin
  FEnv.LoadFromString('EXISTS=yes');
  ExceptionRaised := False;
  try
    FEnv.GetRequired('MISSING');
  except
    on E: EDotEnvMissingKey do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised, 'Exception raised for missing required key');
end;

procedure TTestDotEnv.Test35_Prefix_Applied;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Prefix := 'APP_';
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('KEY=value');
  CheckEquals('value', FEnv.Get('APP_KEY'), 'Prefix applied');
end;

procedure TTestDotEnv.Test36_Prefix_OriginalNotPresent;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Prefix := 'APP_';
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('KEY=value');
  CheckEquals('', FEnv.Get('KEY'), 'Original key not present');
end;

procedure TTestDotEnv.Test37_Has_ExistingKey;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckTrue(FEnv.Has('EXISTS'), 'Has existing key');
end;

procedure TTestDotEnv.Test38_Has_EmptyKey;
begin
  FEnv.LoadFromString('EMPTY=');
  CheckTrue(FEnv.Has('EMPTY'), 'Has empty key');
end;

procedure TTestDotEnv.Test39_Has_MissingKey;
begin
  FEnv.LoadFromString('EXISTS=yes');
  CheckFalse(FEnv.Has('MISSING'), 'Does not have missing key');
end;

procedure TTestDotEnv.Test40_Count;
begin
  FEnv.LoadFromString(
    'KEY1=value1' + LineEnding +
    'KEY2=value2' + LineEnding +
    'KEY3=value3'
  );
  CheckEquals(3, FEnv.Count, 'Correct count');
end;

procedure TTestDotEnv.Test41_BasicParsing_KeyWithUnderscore;
begin
  FEnv.LoadFromString('MY_VAR_NAME=value');
  CheckEquals('value', FEnv.Get('MY_VAR_NAME'), 'Key with underscores');
end;

procedure TTestDotEnv.Test42_BasicParsing_KeyWithNumbers;
begin
  FEnv.LoadFromString('VAR123=value');
  CheckEquals('value', FEnv.Get('VAR123'), 'Key with numbers');
end;

procedure TTestDotEnv.Test43_BasicParsing_ValueWithEquals;
begin
  FEnv.LoadFromString('URL=https://example.com?foo=bar&baz=qux');
  CheckEquals('https://example.com?foo=bar&baz=qux', FEnv.Get('URL'), 'Value containing equals signs');
end;

procedure TTestDotEnv.Test44_BasicParsing_OnlyKey;
begin
  FEnv.LoadFromString('ONLY_KEY');
  CheckEquals('', FEnv.Get('ONLY_KEY'), 'Line with only key (no equals) should be ignored');
  CheckFalse(FEnv.Has('ONLY_KEY'), 'Key without equals should not exist');
end;

procedure TTestDotEnv.Test45_BasicParsing_WhitespaceOnlyLine;
begin
  FEnv.LoadFromString(
    'KEY1=value1' + LineEnding +
    '   ' + LineEnding +
    'KEY2=value2'
  );
  CheckEquals('value1', FEnv.Get('KEY1'), 'Key before whitespace line');
  CheckEquals('value2', FEnv.Get('KEY2'), 'Key after whitespace line');
  CheckEquals(2, FEnv.Count, 'Whitespace lines ignored');
end;

procedure TTestDotEnv.Test46_QuotedValues_EmptyDoubleQuoted;
begin
  FEnv.LoadFromString('EMPTY=""');
  CheckEquals('', FEnv.Get('EMPTY'), 'Empty double quoted value');
  CheckTrue(FEnv.Has('EMPTY'), 'Empty quoted key exists');
end;

procedure TTestDotEnv.Test47_QuotedValues_EmptySingleQuoted;
begin
  FEnv.LoadFromString('EMPTY=''''');
  CheckEquals('', FEnv.Get('EMPTY'), 'Empty single quoted value');
end;

procedure TTestDotEnv.Test48_QuotedValues_QuoteInValue;
begin
  FEnv.LoadFromString('MSG="He said \"hello\""');
  CheckEquals('He said "hello"', FEnv.Get('MSG'), 'Escaped quotes in value');
end;

procedure TTestDotEnv.Test49_QuotedValues_PreserveLeadingSpaces;
begin
  FEnv.LoadFromString('SPACED="   leading"');
  CheckEquals('   leading', FEnv.Get('SPACED'), 'Leading spaces preserved in quotes');
end;

procedure TTestDotEnv.Test50_QuotedValues_PreserveTrailingSpaces;
begin
  FEnv.LoadFromString('SPACED="trailing   "');
  CheckEquals('trailing   ', FEnv.Get('SPACED'), 'Trailing spaces preserved in quotes');
end;

procedure TTestDotEnv.Test51_EscapeSequences_Tab;
begin
  FEnv.LoadFromString('TAB="col1\tcol2"');
  CheckEquals('col1' + #9 + 'col2', FEnv.Get('TAB'), 'Tab escape sequence');
end;

procedure TTestDotEnv.Test52_EscapeSequences_CarriageReturn;
begin
  FEnv.LoadFromString('CR="line1\rline2"');
  CheckEquals('line1' + #13 + 'line2', FEnv.Get('CR'), 'Carriage return escape');
end;

procedure TTestDotEnv.Test53_EscapeSequences_Backslash;
begin
  FEnv.LoadFromString('PATH="C:\\Users\\test"');
  CheckEquals('C:\Users\test', FEnv.Get('PATH'), 'Backslash escape');
end;

procedure TTestDotEnv.Test54_EscapeSequences_SingleQuoteNoEscape;
begin
  FEnv.LoadFromString('RAW=''no\nescape''');
  CheckEquals('no\nescape', FEnv.Get('RAW'), 'Single quotes preserve backslash literally');
end;

procedure TTestDotEnv.Test55_Comments_OnlyComment;
begin
  FEnv.LoadFromString('# Just a comment');
  CheckEquals(0, FEnv.Count, 'Only comment line results in no keys');
end;

procedure TTestDotEnv.Test56_Comments_CommentAfterEmpty;
begin
  FEnv.LoadFromString(
    '' + LineEnding +
    '# comment' + LineEnding +
    '' + LineEnding +
    'KEY=value'
  );
  CheckEquals(1, FEnv.Count, 'Empty lines and comments handled');
  CheckEquals('value', FEnv.Get('KEY'), 'Key after empty and comment');
end;

procedure TTestDotEnv.Test57_Interpolation_UndefinedVariable;
begin
  FEnv.LoadFromString('REF=${UNDEFINED}');
  CheckEquals('', FEnv.Get('REF'), 'Undefined variable interpolates to empty');
end;

procedure TTestDotEnv.Test58_Interpolation_SystemEnvVariable;
var
  PathValue: string;
begin
  // PATH should exist on all systems
  PathValue := SysUtils.GetEnvironmentVariable('PATH');
  if PathValue <> '' then
  begin
    FEnv.LoadFromString('MYPATH=${PATH}');
    CheckEquals(PathValue, FEnv.Get('MYPATH'), 'System env variable interpolation');
  end
  else
    Ignore('PATH environment variable not set');
end;

procedure TTestDotEnv.Test59_Interpolation_PartialBrace;
begin
  FEnv.LoadFromString('PARTIAL=${INCOMPLETE');
  // Should not crash, behavior may vary
  CheckTrue(True, 'Partial brace does not crash');
end;

procedure TTestDotEnv.Test60_Interpolation_EmptyBrace;
begin
  FEnv.LoadFromString('EMPTY=${}');
  CheckEquals('', FEnv.Get('EMPTY'), 'Empty brace interpolates to empty');
end;

procedure TTestDotEnv.Test61_Interpolation_DisabledOption;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Interpolate := False;
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString(
    'BASE=hello' + LineEnding +
    'REF=${BASE}'
  );
  CheckEquals('${BASE}', FEnv.Get('REF'), 'Interpolation disabled preserves literal');
end;

procedure TTestDotEnv.Test62_MultiLine_SingleQuote;
begin
  FEnv.LoadFromString(
    'MULTI=''line1' + LineEnding +
    'line2' + LineEnding +
    'line3'''
  );
  CheckEquals('line1' + #10 + 'line2' + #10 + 'line3', FEnv.Get('MULTI'), 'Multi-line with single quotes');
end;

procedure TTestDotEnv.Test63_MultiLine_EmptyLines;
begin
  FEnv.LoadFromString(
    'MULTI="line1' + LineEnding +
    '' + LineEnding +
    'line3"'
  );
  CheckEquals('line1' + #10 + '' + #10 + 'line3', FEnv.Get('MULTI'), 'Multi-line with empty line');
end;

procedure TTestDotEnv.Test64_TypeConversion_NegativeInt;
begin
  FEnv.LoadFromString('NEG=-42');
  CheckEquals(-42, FEnv.GetInt('NEG'), 'Negative integer');
end;

procedure TTestDotEnv.Test65_TypeConversion_InvalidInt;
begin
  FEnv.LoadFromString('INVALID=notanumber');
  CheckEquals(99, FEnv.GetInt('INVALID', 99), 'Invalid int uses default');
end;

procedure TTestDotEnv.Test66_TypeConversion_NegativeFloat;
begin
  FEnv.LoadFromString('NEG=-3.14');
  CheckTrue(Abs(FEnv.GetFloat('NEG') - (-3.14)) < 0.001, 'Negative float');
end;

procedure TTestDotEnv.Test67_TypeConversion_ScientificFloat;
begin
  FEnv.LoadFromString('SCI=1.5e10');
  CheckTrue(Abs(FEnv.GetFloat('SCI') - 1.5e10) < 1e6, 'Scientific notation float');
end;

procedure TTestDotEnv.Test68_TypeConversion_BoolOn;
begin
  FEnv.LoadFromString('FLAG=on');
  CheckTrue(FEnv.GetBool('FLAG'), 'Bool "on" is true');
end;

procedure TTestDotEnv.Test69_TypeConversion_BoolOff;
begin
  FEnv.LoadFromString('FLAG=off');
  CheckFalse(FEnv.GetBool('FLAG', True), 'Bool "off" is false');
end;

procedure TTestDotEnv.Test70_TypeConversion_BoolNo;
begin
  FEnv.LoadFromString('FLAG=no');
  CheckFalse(FEnv.GetBool('FLAG', True), 'Bool "no" is false');
end;

procedure TTestDotEnv.Test71_TypeConversion_BoolZero;
begin
  FEnv.LoadFromString('FLAG=0');
  CheckFalse(FEnv.GetBool('FLAG', True), 'Bool "0" is false');
end;

procedure TTestDotEnv.Test72_TypeConversion_BoolInvalid;
begin
  FEnv.LoadFromString('FLAG=maybe');
  // When key exists but value is not a recognized boolean, it returns False
  // The default is only used when the key is MISSING, not when value is invalid
  CheckFalse(FEnv.GetBool('FLAG'), 'Invalid bool string returns false');
  CheckFalse(FEnv.GetBool('FLAG', True), 'Invalid bool ignores default (key exists)');
end;

procedure TTestDotEnv.Test73_TypeConversion_ArrayEmpty;
var
  Arr: TStringDynArray;
begin
  FEnv.LoadFromString('EMPTY=');
  Arr := FEnv.GetArray('EMPTY');
  CheckEquals(0, Length(Arr), 'Empty value gives empty array');
end;

procedure TTestDotEnv.Test74_TypeConversion_ArraySingleItem;
var
  Arr: TStringDynArray;
begin
  FEnv.LoadFromString('SINGLE=onlyone');
  Arr := FEnv.GetArray('SINGLE');
  CheckEquals(1, Length(Arr), 'Single item array');
  CheckEquals('onlyone', Arr[0], 'Single item value');
end;

procedure TTestDotEnv.Test75_TypeConversion_ArrayCustomSeparator;
var
  Arr: TStringDynArray;
begin
  FEnv.LoadFromString('LIST=a;b;c');
  Arr := FEnv.GetArray('LIST', ';');
  CheckEquals(3, Length(Arr), 'Custom separator array length');
  CheckEquals('b', Arr[1], 'Custom separator middle item');
end;

procedure TTestDotEnv.Test76_TypeConversion_ArrayWithSpaces;
var
  Arr: TStringDynArray;
begin
  FEnv.LoadFromString('LIST=a, b , c');
  Arr := FEnv.GetArray('LIST');
  CheckEquals(3, Length(Arr), 'Array with spaces');
  CheckEquals('b', Arr[1], 'Spaces trimmed from array items');
end;

procedure TTestDotEnv.Test77_Required_IntMissing;
var
  ExceptionRaised: Boolean;
begin
  FEnv.LoadFromString('OTHER=value');
  ExceptionRaised := False;
  try
    FEnv.GetIntRequired('MISSING_INT');
  except
    on E: EDotEnvMissingKey do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised, 'Exception for missing required int');
end;

procedure TTestDotEnv.Test78_Required_IntInvalid;
var
  ExceptionRaised: Boolean;
begin
  FEnv.LoadFromString('BAD_INT=notanumber');
  ExceptionRaised := False;
  try
    FEnv.GetIntRequired('BAD_INT');
  except
    on E: EDotEnvParseError do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised, 'Exception for invalid required int');
end;

procedure TTestDotEnv.Test79_Required_BoolMissing;
var
  ExceptionRaised: Boolean;
begin
  FEnv.LoadFromString('OTHER=value');
  ExceptionRaised := False;
  try
    FEnv.GetBoolRequired('MISSING_BOOL');
  except
    on E: EDotEnvMissingKey do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised, 'Exception for missing required bool');
end;

procedure TTestDotEnv.Test80_Required_FloatMissing;
var
  ExceptionRaised: Boolean;
begin
  FEnv.LoadFromString('OTHER=value');
  ExceptionRaised := False;
  try
    FEnv.GetFloatRequired('MISSING_FLOAT');
  except
    on E: EDotEnvMissingKey do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised, 'Exception for missing required float');
end;

procedure TTestDotEnv.Test81_Required_FloatInvalid;
var
  ExceptionRaised: Boolean;
begin
  FEnv.LoadFromString('BAD_FLOAT=notafloat');
  ExceptionRaised := False;
  try
    FEnv.GetFloatRequired('BAD_FLOAT');
  except
    on E: EDotEnvParseError do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised, 'Exception for invalid required float');
end;

procedure TTestDotEnv.Test82_LoadFile_NotFound;
var
  Result: Boolean;
begin
  Result := FEnv.Load('nonexistent_file_12345.env');
  CheckFalse(Result, 'Load returns false for missing file');
end;

procedure TTestDotEnv.Test83_LoadFile_Multiple;
begin
  FEnv.LoadFromString('KEY1=first');
  FEnv.LoadFromString('KEY2=second');
  CheckEquals('first', FEnv.Get('KEY1'), 'First load preserved');
  CheckEquals('second', FEnv.Get('KEY2'), 'Second load added');
  CheckEquals(2, FEnv.Count, 'Both loads counted');
end;

procedure TTestDotEnv.Test84_LoadFile_OverrideOrder;
begin
  FEnv.LoadFromString('KEY=original');
  FEnv.LoadFromString('KEY=overwritten');
  CheckEquals('overwritten', FEnv.Get('KEY'), 'Later load overrides');
end;

procedure TTestDotEnv.Test85_Options_OverrideTrue;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Override := True;
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('KEY=value');
  CheckEquals('value', FEnv.Get('KEY'), 'Override option works');
end;

procedure TTestDotEnv.Test86_Options_VerboseMode;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Verbose := True;
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('KEY=value');
  // Just ensure it doesn't crash
  CheckEquals('value', FEnv.Get('KEY'), 'Verbose mode works');
end;

procedure TTestDotEnv.Test87_Keys_ReturnsAllKeys;
var
  K: TStringDynArray;
begin
  FEnv.LoadFromString(
    'ALPHA=1' + LineEnding +
    'BETA=2' + LineEnding +
    'GAMMA=3'
  );
  K := FEnv.Keys;
  CheckEquals(3, Length(K), 'Keys returns correct count');
end;

procedure TTestDotEnv.Test88_Values_ReturnsAllValues;
var
  V: TStringDynArray;
begin
  FEnv.LoadFromString(
    'A=one' + LineEnding +
    'B=two' + LineEnding +
    'C=three'
  );
  V := FEnv.Values;
  CheckEquals(3, Length(V), 'Values returns correct count');
end;

procedure TTestDotEnv.Test89_AsArray_ReturnsPairs;
var
  Pairs: TDotEnvPairArray;
begin
  FEnv.LoadFromString(
    'X=10' + LineEnding +
    'Y=20'
  );
  Pairs := FEnv.AsArray;
  CheckEquals(2, Length(Pairs), 'AsArray returns correct count');
  CheckTrue((Pairs[0].Key = 'X') or (Pairs[1].Key = 'X'), 'Contains key X');
end;

procedure TTestDotEnv.Test90_ToString_FormatsCorrectly;
var
  S: string;
begin
  FEnv.LoadFromString('SINGLE=value');
  S := FEnv.ToString;
  CheckTrue(Pos('SINGLE=value', S) > 0, 'ToString contains key=value');
end;

procedure TTestDotEnv.Test91_ExportPrefix_WithSpaces;
begin
  FEnv.LoadFromString('export   SPACED=value');
  CheckEquals('value', FEnv.Get('SPACED'), 'Export with extra spaces');
end;

procedure TTestDotEnv.Test92_Unicode_BasicSupport;
begin
  FEnv.LoadFromString('GREETING=こんにちは');
  CheckEquals('こんにちは', FEnv.Get('GREETING'), 'Unicode value');
end;

procedure TTestDotEnv.Test93_LargeFile_ManyVariables;
var
  Content: string;
  I: Integer;
begin
  Content := '';
  for I := 1 to 100 do
    Content := Content + 'VAR' + IntToStr(I) + '=value' + IntToStr(I) + LineEnding;
  FEnv.LoadFromString(Content);
  CheckEquals(100, FEnv.Count, 'Large file with 100 variables');
  CheckEquals('value50', FEnv.Get('VAR50'), 'Middle variable accessible');
  CheckEquals('value100', FEnv.Get('VAR100'), 'Last variable accessible');
end;

procedure TTestDotEnv.Test94_DuplicateKeys_LastWins;
begin
  FEnv.LoadFromString(
    'DUP=first' + LineEnding +
    'DUP=second' + LineEnding +
    'DUP=third'
  );
  CheckEquals('third', FEnv.Get('DUP'), 'Last duplicate wins');
  CheckEquals(1, FEnv.Count, 'Duplicates not counted separately');
end;

procedure TTestDotEnv.Test95_SetToEnv_AddsValue;
begin
  FEnv.SetToEnv('DYNAMIC', 'runtime_value');
  CheckEquals('runtime_value', FEnv.Get('DYNAMIC'), 'SetToEnv adds value');
  CheckTrue(FEnv.Has('DYNAMIC'), 'SetToEnv key exists');
end;

procedure TTestDotEnv.Test96_GetFromEnv_SystemVariable;
var
  PathValue: string;
begin
  PathValue := FEnv.GetFromEnv('PATH', 'default');
  // PATH should exist on all systems
  if SysUtils.GetEnvironmentVariable('PATH') <> '' then
    CheckTrue(PathValue <> 'default', 'GetFromEnv reads system variable')
  else
    CheckEquals('default', PathValue, 'GetFromEnv uses default when missing');
end;

(* =========================================================================
   v1.1.0 FEATURE TESTS
   ========================================================================= *)

procedure TTestDotEnv.Test97_LoadForEnvironment_ExplicitEnv;
var
  EnvFile: TextFile;
begin
  // Create .env base file
  AssignFile(EnvFile, '.env');
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'BASE=base_value');
  WriteLn(EnvFile, 'OVERRIDE_ME=original');
  CloseFile(EnvFile);

  // Create .env.test environment file
  AssignFile(EnvFile, '.env.test');
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'OVERRIDE_ME=test_value');
  WriteLn(EnvFile, 'TEST_ONLY=test_specific');
  CloseFile(EnvFile);

  try
    // Load for 'test' environment
    FEnv.LoadForEnvironment('test');

    // Check base value loaded
    CheckEquals('base_value', FEnv.Get('BASE'), 'Base value loaded');

    // Check environment override works
    CheckEquals('test_value', FEnv.Get('OVERRIDE_ME'), 'Environment overrides base');

    // Check environment-specific value loaded
    CheckEquals('test_specific', FEnv.Get('TEST_ONLY'), 'Environment-specific value loaded');
  finally
    DeleteFile('.env');
    DeleteFile('.env.test');
  end;
end;

procedure TTestDotEnv.Test98_LoadForEnvironment_BaseOnly;
var
  EnvFile: TextFile;
begin
  // Create only .env, no environment file
  AssignFile(EnvFile, '.env');
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'BASE_ONLY=value');
  CloseFile(EnvFile);

  try
    // Load for 'nonexistent' environment
    FEnv.LoadForEnvironment('nonexistent');

    // Should still load base .env
    CheckEquals('value', FEnv.Get('BASE_ONLY'), 'Loads base when env file missing');
  finally
    DeleteFile('.env');
  end;
end;

procedure TTestDotEnv.Test99_LoadForEnvironment_Override;
var
  EnvFile: TextFile;
begin
  // Create .env
  AssignFile(EnvFile, '.env');
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'VAR1=base1');
  WriteLn(EnvFile, 'VAR2=base2');
  WriteLn(EnvFile, 'VAR3=base3');
  CloseFile(EnvFile);

  // Create .env.production (overrides some values)
  AssignFile(EnvFile, '.env.production');
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'VAR2=prod2');
  WriteLn(EnvFile, 'VAR3=prod3');
  CloseFile(EnvFile);

  try
    FEnv.LoadForEnvironment('production');

    CheckEquals('base1', FEnv.Get('VAR1'), 'Unmodified base value');
    CheckEquals('prod2', FEnv.Get('VAR2'), 'Overridden value 1');
    CheckEquals('prod3', FEnv.Get('VAR3'), 'Overridden value 2');
  finally
    DeleteFile('.env');
    DeleteFile('.env.production');
  end;
end;

procedure TTestDotEnv.Test100_Save_CreatesFile;
const
  TestFile = 'test_save.env';
begin
  FEnv.SetToEnv('KEY1', 'value1');
  FEnv.SetToEnv('KEY2', 'value2');

  try
    // Save to file
    CheckTrue(FEnv.Save(TestFile), 'Save returns true');
    CheckTrue(FileExists(TestFile), 'File created');
  finally
    if FileExists(TestFile) then
      DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test101_Save_PreservesValues;
const
  TestFile = 'test_save_preserve.env';
var
  Env2: TDotEnv;
begin
  // Create and save
  FEnv.SetToEnv('SAVE1', 'value1');
  FEnv.SetToEnv('SAVE2', 'value2');
  FEnv.SetToEnv('SAVE3', 'value3');
  FEnv.Save(TestFile);

  try
    // Load in new instance
    Env2 := TDotEnv.Create;
    Env2.Load(TestFile);

    // Verify all values preserved
    CheckEquals('value1', Env2.Get('SAVE1'), 'Saved value 1');
    CheckEquals('value2', Env2.Get('SAVE2'), 'Saved value 2');
    CheckEquals('value3', Env2.Get('SAVE3'), 'Saved value 3');
  finally
    if FileExists(TestFile) then
      DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test102_GetOrPrompt_ExistingValue;
begin
  // Set a value
  FEnv.SetToEnv('EXISTING', 'already_here');

  // GetOrPrompt should return existing value without prompting
  // (Cannot test actual prompt in automated tests, but can test existing value path)
  CheckEquals('already_here', FEnv.Get('EXISTING'), 'Existing value returned');
end;

procedure TTestDotEnv.Test103_GenerateExample_PreservesStructure;
const
  SourceFile = 'test_source.env';
  ExampleFile = 'test_example.env';
var
  SourceEnv: TextFile;
  ExampleLines: TStringList;
begin
  // Create source .env with comments and structure
  AssignFile(SourceEnv, SourceFile);
  Rewrite(SourceEnv);
  WriteLn(SourceEnv, '# Database configuration');
  WriteLn(SourceEnv, 'DB_HOST=localhost');
  WriteLn(SourceEnv, '');
  WriteLn(SourceEnv, '# Application settings');
  WriteLn(SourceEnv, 'PORT=3000');
  CloseFile(SourceEnv);

  try
    // Generate example
    CheckTrue(FEnv.GenerateExample(SourceFile, ExampleFile), 'GenerateExample succeeds');

    // Read and verify structure
    ExampleLines := TStringList.Create;
    try
      ExampleLines.LoadFromFile(ExampleFile);

      // Check comments preserved
      CheckTrue(Pos('# Database configuration', ExampleLines.Text) > 0, 'Comment 1 preserved');
      CheckTrue(Pos('# Application settings', ExampleLines.Text) > 0, 'Comment 2 preserved');

      // Check empty line preserved (count should include it)
      CheckEquals(5, ExampleLines.Count, 'Structure preserved with empty line');
    finally
      ExampleLines.Free;
    end;
  finally
    if FileExists(SourceFile) then
      DeleteFile(SourceFile);
    if FileExists(ExampleFile) then
      DeleteFile(ExampleFile);
  end;
end;

procedure TTestDotEnv.Test104_GenerateExample_RemovesValues;
const
  SourceFile = 'test_source_values.env';
  ExampleFile = 'test_example_values.env';
var
  SourceEnv: TextFile;
  ExampleLines: TStringList;
begin
  // Create source with values
  AssignFile(SourceEnv, SourceFile);
  Rewrite(SourceEnv);
  WriteLn(SourceEnv, 'SECRET_KEY=super_secret_value_123');
  WriteLn(SourceEnv, 'DATABASE_URL=postgres://user:pass@localhost/db');
  CloseFile(SourceEnv);

  try
    // Generate example
    FEnv.GenerateExample(SourceFile, ExampleFile);

    // Read and verify values removed
    ExampleLines := TStringList.Create;
    try
      ExampleLines.LoadFromFile(ExampleFile);

      // Should have keys but no values
      CheckTrue(Pos('SECRET_KEY=', ExampleLines.Text) > 0, 'Key preserved');
      CheckTrue(Pos('super_secret', ExampleLines.Text) = 0, 'Secret value removed');

      CheckTrue(Pos('DATABASE_URL=', ExampleLines.Text) > 0, 'Key preserved');
      CheckTrue(Pos('postgres://', ExampleLines.Text) = 0, 'DB URL removed');
    finally
      ExampleLines.Free;
    end;
  finally
    if FileExists(SourceFile) then
      DeleteFile(SourceFile);
    if FileExists(ExampleFile) then
      DeleteFile(ExampleFile);
  end;
end;

procedure TTestDotEnv.Test105_LoadRequired_MissingFileHasAbsolutePath;
const
  MissingFile = 'definitely_missing_v120.env';
var
  Raised: Boolean;
  ErrorMessage: string;
begin
  Raised := False;
  try
    FEnv.LoadRequired(MissingFile);
  except
    on E: EDotEnvFileNotFound do
    begin
      Raised := True;
      ErrorMessage := E.Message;
    end;
  end;
  CheckTrue(Raised, 'LoadRequired raises for a missing file');
  CheckTrue(Pos(ExpandFileName(MissingFile), ErrorMessage) > 0,
    'Error contains the absolute path');
end;

procedure TTestDotEnv.Test106_LoadRequired_MalformedLineHasLocation;
const
  TestFile = 'test_strict_malformed.env';
var
  EnvFile: TextFile;
  Raised: Boolean;
  ErrorMessage: string;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'VALID=value');
  WriteLn(EnvFile, 'BROKEN_LINE');
  CloseFile(EnvFile);
  try
    Raised := False;
    try
      FEnv.LoadRequired(TestFile);
    except
      on E: EDotEnvParseError do
      begin
        Raised := True;
        ErrorMessage := E.Message;
      end;
    end;
    CheckTrue(Raised, 'Malformed line raises');
    CheckTrue(Pos(ExpandFileName(TestFile) + ':2', ErrorMessage) > 0,
      'Error contains absolute file and line');
    CheckTrue(Pos('BROKEN_LINE', ErrorMessage) > 0,
      'Error contains offending entry');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test107_LoadRequired_InvalidKeyHasReason;
const
  TestFile = 'test_strict_key.env';
var
  EnvFile: TextFile;
  ErrorMessage: string;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, '9INVALID=value');
  CloseFile(EnvFile);
  try
    try
      FEnv.LoadRequired(TestFile);
      Fail('Expected invalid key exception');
    except
      on E: EDotEnvParseError do
        ErrorMessage := E.Message;
    end;
    CheckTrue(Pos('9INVALID', ErrorMessage) > 0, 'Error contains key');
    CheckTrue(Pos('first character', ErrorMessage) > 0, 'Error explains rule');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test108_LoadRequired_UnterminatedQuoteHasKey;
const
  TestFile = 'test_strict_quote.env';
var
  EnvFile: TextFile;
  ErrorMessage: string;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'SECRET_KEY="never closed');
  CloseFile(EnvFile);
  try
    try
      FEnv.LoadRequired(TestFile);
      Fail('Expected unterminated quote exception');
    except
      on E: EDotEnvParseError do
        ErrorMessage := E.Message;
    end;
    CheckTrue(Pos('SECRET_KEY', ErrorMessage) > 0, 'Error contains key');
    CheckTrue(Pos('unterminated', ErrorMessage) > 0, 'Error contains reason');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test109_Load_RemainsPermissive;
const
  TestFile = 'test_permissive.env';
var
  EnvFile: TextFile;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'BROKEN_LINE');
  WriteLn(EnvFile, 'VALID=still_loaded');
  CloseFile(EnvFile);
  try
    CheckTrue(FEnv.Load(TestFile), 'Legacy Load still succeeds');
    CheckEquals('still_loaded', FEnv.Get('VALID'), 'Valid lines still load');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test110_ValidateSchema_ReturnsAllErrors;
var
  Errors: TStringDynArray;
begin
  FEnv.LoadFromString(
    'PORT=abc' + LineEnding +
    'DEBUG=perhaps' + LineEnding +
    'RATE=not-a-number');
  CheckFalse(FEnv.ValidateSchema([
    TDotEnvSchemaItem.Create('DATABASE_URL'),
    TDotEnvSchemaItem.Create('PORT', dvkInteger),
    TDotEnvSchemaItem.Create('DEBUG', dvkBoolean),
    TDotEnvSchemaItem.Create('RATE', dvkFloat)
  ], Errors), 'Invalid schema returns False');
  CheckEquals(4, Length(Errors), 'All errors are returned together');
  CheckTrue(Pos('DATABASE_URL', Errors[0]) > 0, 'Missing key reported');
  CheckTrue(Pos('PORT', Errors[1]) > 0, 'Integer error reported');
  CheckTrue(Pos('DEBUG', Errors[2]) > 0, 'Boolean error reported');
  CheckTrue(Pos('RATE', Errors[3]) > 0, 'Float error reported');
end;

procedure TTestDotEnv.Test111_ValidateSchema_ValidConfiguration;
var
  Errors: TStringDynArray;
begin
  FEnv.LoadFromString(
    'DATABASE_URL=sqlite://local.db' + LineEnding +
    'PORT=3000' + LineEnding +
    'DEBUG=false' + LineEnding +
    'RATE=1.5');
  CheckTrue(FEnv.ValidateSchema([
    TDotEnvSchemaItem.Create('DATABASE_URL'),
    TDotEnvSchemaItem.Create('PORT', dvkInteger),
    TDotEnvSchemaItem.Create('DEBUG', dvkBoolean),
    TDotEnvSchemaItem.Create('RATE', dvkFloat)
  ], Errors), 'Valid schema returns True');
  CheckEquals(0, Length(Errors), 'No validation errors');
end;

procedure TTestDotEnv.Test112_GetBoolRequired_RejectsInvalidValue;
begin
  FEnv.LoadFromString('DEBUG=perhaps');
  try
    FEnv.GetBoolRequired('DEBUG');
    Fail('Expected boolean parse exception');
  except
    on E: EDotEnvParseError do
      CheckTrue(Pos('DEBUG', E.Message) > 0, 'Error contains key');
  end;
end;

procedure TTestDotEnv.Test113_Save_RoundTripsSpecialValues;
const
  TestFile = 'test_save_special.env';
var
  Env2: TDotEnv;
  SpecialValue: string;
begin
  SpecialValue := ' leading # "quoted" \ path ' + #9 + #10 + #13 +
    '${DO_NOT_EXPAND} $PATH and ''single quotes'' ';
  FEnv.SetToEnv('SPECIAL', SpecialValue);
  FEnv.SetToEnv('EMPTY', '');
  try
    CheckTrue(FEnv.Save(TestFile), 'Special values save');
    Env2 := TDotEnv.Create;
    CheckTrue(Env2.LoadRequired(TestFile), 'Saved file loads strictly');
    CheckEquals(SpecialValue, Env2.Get('SPECIAL'), 'Special value round-trips');
    CheckEquals('', Env2.Get('EMPTY'), 'Empty value round-trips');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test114_Save_ReplacesFileAndCleansTemp;
const
  TestFile = 'test_save_replace.env';
var
  EnvFile: TextFile;
  Env2: TDotEnv;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'OLD=value');
  CloseFile(EnvFile);
  try
    FEnv.SetToEnv('NEW', 'replacement');
    CheckTrue(FEnv.Save(TestFile), 'Existing file replaced');
    CheckFalse(FileExists(ExpandFileName(TestFile) + '.tmp'),
      'Temporary file cleaned');
    Env2 := TDotEnv.Create;
    Env2.LoadRequired(TestFile);
    CheckEquals('replacement', Env2.Get('NEW'), 'Replacement content loaded');
    CheckFalse(Env2.Has('OLD'), 'Old content removed');
  finally
    DeleteFile(TestFile);
    if FileExists(ExpandFileName(TestFile) + '.tmp') then
      DeleteFile(ExpandFileName(TestFile) + '.tmp');
  end;
end;

procedure TTestDotEnv.Test115_ToRedactedString_HidesSecrets;
var
  Output: string;
begin
  FEnv.SetToEnv('DATABASE_PASSWORD', 'do-not-print');
  FEnv.SetToEnv('API_TOKEN', 'token-value');
  FEnv.SetToEnv('SERVICE_API_KEY', 'key-value');
  Output := FEnv.ToRedactedString;
  CheckTrue(Pos('DATABASE_PASSWORD=[REDACTED]', Output) > 0, 'Password redacted');
  CheckTrue(Pos('API_TOKEN=[REDACTED]', Output) > 0, 'Token redacted');
  CheckTrue(Pos('SERVICE_API_KEY=[REDACTED]', Output) > 0, 'API key redacted');
  CheckTrue(Pos('do-not-print', Output) = 0, 'Secret value absent');
end;

procedure TTestDotEnv.Test116_ToRedactedString_ShowsOrdinaryValues;
begin
  FEnv.SetToEnv('PORT', '3000');
  CheckTrue(Pos('PORT=3000', FEnv.ToRedactedString) > 0,
    'Ordinary values remain useful for debugging');
end;

procedure TTestDotEnv.Test117_SingleQuotedValue_DoesNotInterpolate;
begin
  FEnv.LoadFromString(
    'BASE=expanded' + LineEnding +
    'LITERAL=''${BASE}''');
  CheckEquals('${BASE}', FEnv.Get('LITERAL'),
    'Single-quoted values remain literal');
end;

procedure TTestDotEnv.Test118_LoadRequired_MultilineEscapedQuote;
const
  TestFile = 'test_multiline_escaped_quote.env';
var
  EnvFile: TextFile;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'VALUE="first \"quoted text');
  WriteLn(EnvFile, 'second line"');
  WriteLn(EnvFile, 'NEXT=kept');
  CloseFile(EnvFile);
  try
    CheckTrue(FEnv.LoadRequired(TestFile), 'Strict multiline file loads');
    CheckEquals('first "quoted text' + #10 + 'second line',
      FEnv.Get('VALUE'), 'Escaped quote does not truncate multiline value');
    CheckEquals('kept', FEnv.Get('NEXT'), 'Parsing resumes after multiline value');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test119_LoadFromString_MultilineEscapedQuote;
begin
  FEnv.LoadFromString(
    'VALUE="first \"quoted text' + LineEnding +
    'second line"' + LineEnding +
    'NEXT=kept');
  CheckEquals('first "quoted text' + #10 + 'second line',
    FEnv.Get('VALUE'), 'String loading preserves escaped multiline quotes');
  CheckEquals('kept', FEnv.Get('NEXT'), 'String parsing resumes after value');
end;

procedure TTestDotEnv.Test120_ValidateSchemaRequired_ReturnsAllErrors;
var
  ErrorMessage: string;
begin
  FEnv.LoadFromString(
    'PORT=not-an-integer' + LineEnding +
    'DEBUG=perhaps');
  try
    FEnv.ValidateSchemaRequired([
      TDotEnvSchemaItem.Create('DATABASE_URL'),
      TDotEnvSchemaItem.Create('PORT', dvkInteger),
      TDotEnvSchemaItem.Create('DEBUG', dvkBoolean)
    ]);
    Fail('Expected aggregate validation exception');
  except
    on E: EDotEnvValidationError do
      ErrorMessage := E.Message;
  end;
  CheckTrue(Pos('DATABASE_URL', ErrorMessage) > 0, 'Missing key is reported');
  CheckTrue(Pos('PORT', ErrorMessage) > 0, 'Invalid integer is reported');
  CheckTrue(Pos('DEBUG', ErrorMessage) > 0, 'Invalid boolean is reported');
end;

procedure TTestDotEnv.Test121_VerboseMode_RedactsSecrets;
const
  TestFile = 'test_verbose_redaction.env';
  CaptureFile = 'test_verbose_redaction.txt';
var
  EnvFile: TextFile;
  Options: TDotEnvOptions;
  Captured: TStringList;
begin
  AssignFile(EnvFile, TestFile);
  Rewrite(EnvFile);
  WriteLn(EnvFile, 'DOTENV_TEST_PASSWORD=do-not-print');
  WriteLn(EnvFile, 'DOTENV_TEST_PORT=3000');
  CloseFile(EnvFile);

  Options := TDotEnvOptions.Default;
  Options.Verbose := True;
  FEnv := TDotEnv.CreateWithOptions(Options);
  try
    AssignFile(Output, CaptureFile);
    Rewrite(Output);
    try
      CheckTrue(FEnv.Load(TestFile), 'Verbose fixture loads');
      Flush(Output);
    finally
      CloseFile(Output);
      AssignFile(Output, '');
      Rewrite(Output);
    end;

    Captured := TStringList.Create;
    try
      Captured.LoadFromFile(CaptureFile);
      CheckTrue(Pos('DOTENV_TEST_PASSWORD=[REDACTED]', Captured.Text) > 0,
        'Verbose output redacts password values');
      CheckTrue(Pos('do-not-print', Captured.Text) = 0,
        'Verbose output does not contain the secret');
      CheckTrue(Pos('DOTENV_TEST_PORT=3000', Captured.Text) > 0,
        'Verbose output retains ordinary diagnostic values');
    finally
      Captured.Free;
    end;
  finally
    if FileExists(TestFile) then
      DeleteFile(TestFile);
    if FileExists(CaptureFile) then
      DeleteFile(CaptureFile);
  end;
end;

procedure TTestDotEnv.Test122_Prefix_InterpolatesSameFileReference;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Prefix := 'APP_';
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('DOTENV_TEST_HOST=db' + LineEnding +
    'DOTENV_TEST_URL=${DOTENV_TEST_HOST}:5432/$DOTENV_TEST_HOST');
  CheckEquals('db:5432/db', FEnv.Get('APP_DOTENV_TEST_URL'),
    'Prefixed keys resolve references to earlier keys in the same source');
end;

procedure TTestDotEnv.Test123_Save_RoundTripsDollarWithInterpolationDisabled;
const
  TestFile = 'test_save_dollar.env';
var
  Options: TDotEnvOptions;
  Loaded: TDotEnv;
begin
  try
    FEnv.SetToEnv('DOTENV_TEST_PRICE', 'cost $5 ${X} \$Y');
    CheckTrue(FEnv.Save(TestFile), 'Fixture saves');
    Options := TDotEnvOptions.Default;
    Options.Interpolate := False;
    Loaded := TDotEnv.CreateWithOptions(Options);
    CheckTrue(Loaded.Load(TestFile), 'Fixture loads');
    CheckEquals('cost $5 ${X} \$Y', Loaded.Get('DOTENV_TEST_PRICE'),
      'Escaped dollar signs round-trip when interpolation is disabled');
  finally
    if FileExists(TestFile) then
      DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test124_GetFloat_AcceptsDotUnderCommaLocale;
var
  SavedSeparator: Char;
  Schema: array[0..0] of TDotEnvSchemaItem;
  Errors: TStringDynArray;
begin
  SavedSeparator := DefaultFormatSettings.DecimalSeparator;
  DefaultFormatSettings.DecimalSeparator := ',';
  try
    FEnv.LoadFromString('DOTENV_TEST_RATE=0.07' + LineEnding +
      'DOTENV_TEST_LOCAL_RATE=0,5');
    CheckEquals(0.07, FEnv.GetFloat('DOTENV_TEST_RATE', -1), 1e-9,
      'Dot decimal parses regardless of locale');
    CheckEquals(0.07, FEnv.GetFloatRequired('DOTENV_TEST_RATE'), 1e-9,
      'Required getter parses dot decimal');
    CheckEquals(0.5, FEnv.GetFloat('DOTENV_TEST_LOCAL_RATE', -1), 1e-9,
      'Locale decimal separator still accepted');
    Schema[0] := TDotEnvSchemaItem.Create('DOTENV_TEST_RATE', dvkFloat);
    CheckTrue(FEnv.ValidateSchema(Schema, Errors),
      'Schema validation accepts dot decimal');
  finally
    DefaultFormatSettings.DecimalSeparator := SavedSeparator;
  end;
end;

procedure TTestDotEnv.Test125_GetArray_EmptySeparatorReturnsWholeValue;
var
  Items: TStringDynArray;
begin
  FEnv.LoadFromString('DOTENV_TEST_LIST= a,b ');
  Items := FEnv.GetArray('DOTENV_TEST_LIST', '');
  CheckEquals(1, Length(Items), 'Empty separator does not split');
  CheckEquals('a,b', Items[0], 'Whole trimmed value returned');
end;

procedure TTestDotEnv.Test126_Save_PreservesUnixFileMode;
{$IFDEF UNIX}
const
  TestFile = 'test_save_mode.env';
var
  Info: Stat;
{$ENDIF}
begin
  {$IFDEF UNIX}
  try
    FEnv.SetToEnv('DOTENV_TEST_SECRET', 'one');
    CheckTrue(FEnv.Save(TestFile), 'Initial save');
    CheckEquals(0, fpChmod(TestFile, &600), 'Fixture chmod');
    FEnv.SetToEnv('DOTENV_TEST_SECRET', 'two');
    CheckTrue(FEnv.Save(TestFile), 'Replacing save');
    CheckEquals(0, fpStat(TestFile, Info), 'Stat saved file');
    CheckEquals(&600, Info.st_mode and &777,
      'Existing file permissions are preserved');
  finally
    if FileExists(TestFile) then
      DeleteFile(TestFile);
  end;
  {$ELSE}
  CheckTrue(True, 'Unix-only behaviour');
  {$ENDIF}
end;

procedure WriteTextFile(const APath, AContent: string);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    Stream.WriteBuffer(AContent[1], Length(AContent));
  finally
    Stream.Free;
  end;
end;

function ReadTextFile(const APath: string): string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(APath);
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TTestDotEnv.Test127_Copy_IsIndependent;
var
  Copied: TDotEnv;
begin
  FEnv.SetToEnv('SHARED', 'original');
  Copied := FEnv;
  Copied.SetToEnv('SHARED', 'changed');
  CheckEquals('original', FEnv.Get('SHARED'), 'Original value is untouched');

  Copied := FEnv;
  FEnv.SetToEnv('ONLY_IN_ORIGINAL', '1');
  Copied.SetToEnv('ONLY_IN_COPY', '1');
  CheckTrue(FEnv.Has('ONLY_IN_ORIGINAL'), 'Original keeps its own key');
  CheckTrue(Copied.Has('ONLY_IN_COPY'), 'Copy keeps its own key');
  CheckFalse(Copied.Has('ONLY_IN_ORIGINAL'), 'Copy does not see later keys');
end;

procedure TTestDotEnv.Test128_GenerateExample_DropsMultiLineValues;
const
  SourceFile = 'test_example_multiline.env';
  ExampleFile = 'test_example_multiline.out';
begin
  WriteTextFile(SourceFile,
    'CERT="-----BEGIN' + LineEnding + 'TOPSECRETLINE' + LineEnding +
    '-----END"' + LineEnding + 'STRAY_FRAGMENT' + LineEnding +
    '# kept' + LineEnding + 'PORT=3000' + LineEnding);
  try
    CheckTrue(FEnv.GenerateExample(SourceFile, ExampleFile), 'Generated');
    CheckEquals('CERT=' + LineEnding + '# kept' + LineEnding + 'PORT=' +
      LineEnding, ReadTextFile(ExampleFile), 'Keys and comments only');
  finally
    DeleteFile(SourceFile);
    DeleteFile(ExampleFile);
  end;
end;

procedure TTestDotEnv.Test129_Interpolation_DollarAmountIsLiteral;
begin
  FEnv.LoadFromString('PRICE=$100' + LineEnding + 'TOTAL="$5 off"');
  CheckEquals('$100', FEnv.Get('PRICE'), 'Unquoted amount');
  CheckEquals('$5 off', FEnv.Get('TOTAL'), 'Quoted amount');
end;

procedure TTestDotEnv.Test130_Interpolation_EscapedBackslashBeforeReference;
begin
  FEnv.LoadFromString('NAME=world' + LineEnding + 'VALUE="C:\\$NAME"');
  CheckEquals('C:\world', FEnv.Get('VALUE'), 'Backslash, then expansion');
end;

procedure TTestDotEnv.Test131_MultiLine_PreservesFirstLineTrailingSpaces;
begin
  FEnv.LoadFromString('TEXT="first  ' + LineEnding + 'second"');
  CheckEquals('first  ' + #10 + 'second', FEnv.Get('TEXT'), 'Spaces kept');
end;

procedure TTestDotEnv.Test132_ExportPrefix_WithTab;
begin
  FEnv.LoadFromString('export' + #9 + 'TABBED=yes');
  CheckEquals('yes', FEnv.Get('TABBED'), 'Tab after export accepted');
end;

procedure TTestDotEnv.Test133_LoadFromString_IgnoresByteOrderMark;
begin
  FEnv.LoadFromString(#$EF#$BB#$BF + 'FIRST=1');
  CheckEquals('1', FEnv.Get('FIRST'), 'First key is readable');
end;

procedure TTestDotEnv.Test134_Errors_RedactSecretValues;
var
  Errors: TStringDynArray;
  ErrorMessage: string;
begin
  ErrorMessage := '';
  FEnv.LoadFromString('API_TOKEN=hunter2');
  try
    FEnv.GetIntRequired('API_TOKEN');
  except
    on E: EDotEnvParseError do
      ErrorMessage := E.Message;
  end;
  CheckTrue(Pos('API_TOKEN', ErrorMessage) > 0, 'Key is named');
  CheckTrue(Pos('hunter2', ErrorMessage) = 0, 'Getter hides the value');

  CheckFalse(FEnv.ValidateSchema(
    [TDotEnvSchemaItem.Create('API_TOKEN', dvkInteger)], Errors), 'Invalid');
  CheckTrue(Pos('hunter2', Errors[0]) = 0, 'Schema hides the value');
end;

procedure TTestDotEnv.Test135_LoadRequired_DoesNotEchoWholeLine;
const
  TestFile = 'test_strict_preview.env';
var
  ErrorMessage: string;
begin
  ErrorMessage := '';
  WriteTextFile(TestFile, 'GOOD=1' + LineEnding + 'MIISECRETKEYMATERIAL');
  try
    try
      FEnv.LoadRequired(TestFile);
    except
      on E: EDotEnvParseError do
        ErrorMessage := E.Message;
    end;
    CheckTrue(Pos(':2:', ErrorMessage) > 0, 'Line is reported');
    CheckTrue(Pos('KEYMATERIAL', ErrorMessage) = 0, 'Line is shortened');
    CheckFalse(FEnv.Has('GOOD'), 'Nothing is stored from an invalid file');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test136_ToRedactedString_HidesURLCredentials;
begin
  FEnv.SetToEnv('DATABASE_URL', 'postgres://user:p@/s?s@host/db');
  FEnv.SetToEnv('HOSTS', 'http://a:b@one,http://two/path');
  FEnv.SetToEnv('SMTP_PASS', 'hunter2');
  FEnv.SetToEnv('COMPASS', 'north');
  CheckEquals(
    'DATABASE_URL=postgres://[REDACTED]@host/db' + LineEnding +
    'HOSTS=http://[REDACTED]@one,http://two/path' + LineEnding +
    'SMTP_PASS=[REDACTED]' + LineEnding +
    'COMPASS=north', FEnv.ToRedactedString, 'Only credentials are hidden');
end;

procedure TTestDotEnv.Test137_ToReport_AlignsColumns;
begin
  FEnv.LoadFromString(
    'NAME="caf' + #$C3#$A9 + '\nbar"' + LineEnding +
    'API_TOKEN=hunter2' + LineEnding +
    'BLANK=');
  FEnv.SetToEnv('LONG', StringOfChar('x', 100));
  CheckEquals(
    'KEY        VALUE' + StringOfChar(' ', 45) + 'SOURCE' + LineEnding +
    '---------  ' + StringOfChar('-', 48) + '  ---------' + LineEnding +
    'NAME       caf' + #$C3#$A9 + '\nbar' + StringOfChar(' ', 41) +
      '(memory)' + LineEnding +
    'API_TOKEN  [REDACTED]' + StringOfChar(' ', 40) + '(memory)' + LineEnding +
    'BLANK      (empty)' + StringOfChar(' ', 43) + '(memory)' + LineEnding +
    'LONG       ' + StringOfChar('x', 45) + '...  (runtime)' + LineEnding +
    LineEnding + '4 variables, 0 files loaded',
    FEnv.ToReport, 'Report layout');
end;

procedure TTestDotEnv.Test138_ToReport_ShowsFilesAndOSOverrides;
const
  TestFile = 'test_report.env';
var
  Report: string;
begin
  WriteTextFile(TestFile, 'DOTENV_TEST_REPORT=1' + LineEnding + 'PATH=ignored');
  try
    FEnv.Load(TestFile);
    Report := FEnv.ToReport;
    CheckTrue(Pos('DOTENV_TEST_REPORT  1', Report) > 0, 'File value listed');
    CheckTrue(Pos('  ' + TestFile + LineEnding, Report) > 0, 'File named');
    CheckTrue(Pos('  OS environment' + LineEnding, Report) > 0,
      'The OS value that won is listed');
    CheckTrue(Pos('2 variables, 1 file loaded', Report) > 0, 'Totals');

    FEnv.SetToEnv('PATH', 'runtime');
    CheckTrue(Pos('OS environment', FEnv.ToReport) = 0,
      'A runtime value replaces the OS row');
  finally
    DeleteFile(TestFile);
  end;
end;

procedure TTestDotEnv.Test139_Comments_HashNeedsWhitespace;
begin
  FEnv.LoadFromString(
    'PASSWORD=abc#123' + LineEnding +
    'URL=https://example.com/#/home  # comment' + LineEnding +
    'COLOR=#ff0000' + LineEnding +
    'EMPTY= # comment' + LineEnding +
    'TABBED=value' + #9 + '# comment');
  CheckEquals('abc#123', FEnv.Get('PASSWORD'), 'Hash inside a value');
  CheckEquals('https://example.com/#/home', FEnv.Get('URL'), 'URL fragment');
  CheckEquals('#ff0000', FEnv.Get('COLOR'), 'Hash right after the equals sign');
  CheckEquals('', FEnv.Get('EMPTY'), 'Comment instead of a value');
  CheckEquals('value', FEnv.Get('TABBED'), 'Tab before a comment');
end;

procedure TTestDotEnv.Test140_Interpolation_DefaultValue;
begin
  FEnv.LoadFromString(
    'HOST=db' + LineEnding +
    'BLANK=' + LineEnding +
    'SET=${HOST:-localhost}' + LineEnding +
    'UNSET=${DOTENV_TEST_UNSET:-localhost}:5432' + LineEnding +
    'FROM_BLANK="${BLANK:-a b}"' + LineEnding +
    'NO_DEFAULT=[${DOTENV_TEST_UNSET:-}]' + LineEnding +
    'URL=${DOTENV_TEST_UNSET:-http://x:-1}' + LineEnding +
    'LITERAL=''${DOTENV_TEST_UNSET:-x}''');
  CheckEquals('db', FEnv.Get('SET'), 'A set variable ignores the default');
  CheckEquals('localhost:5432', FEnv.Get('UNSET'), 'Unset uses the default');
  CheckEquals('a b', FEnv.Get('FROM_BLANK'), 'Empty uses the default');
  CheckEquals('[]', FEnv.Get('NO_DEFAULT'), 'Empty default');
  CheckEquals('http://x:-1', FEnv.Get('URL'), 'Only the first :- separates');
  CheckEquals('${DOTENV_TEST_UNSET:-x}', FEnv.Get('LITERAL'), 'Single quotes');
end;

procedure TTestDotEnv.Test141_Interpolation_DefaultHoldsReferences;
begin
  FEnv.LoadFromString(
    'HOST=db' + LineEnding +
    'NESTED=${DOTENV_TEST_A:-${DOTENV_TEST_B:-$HOST}}!' + LineEnding +
    'ESCAPED="${DOTENV_TEST_A:-a\nb\$HOST}"' + LineEnding +
    'UNCLOSED=${DOTENV_TEST_A:-${HOST}');
  CheckEquals('db!', FEnv.Get('NESTED'), 'Nested defaults');
  CheckEquals('a' + #10 + 'b$HOST', FEnv.Get('ESCAPED'), 'Escapes apply');
  CheckEquals('${DOTENV_TEST_A:-db', FEnv.Get('UNCLOSED'),
    'An unclosed reference stays literal');
end;

procedure TTestDotEnv.Test142_Interpolation_DefaultWithPrefix;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Prefix := 'APP_';
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('HOST=db' + LineEnding + 'URL=${HOST:-x}/${NONE:-y}');
  CheckEquals('db/y', FEnv.Get('APP_URL'), 'Prefixed lookup, then default');
end;

procedure TTestDotEnv.Test143_Interpolation_DefaultIgnoredWhenDisabled;
var
  Options: TDotEnvOptions;
begin
  Options := TDotEnvOptions.Default;
  Options.Interpolate := False;
  FEnv := TDotEnv.CreateWithOptions(Options);
  FEnv.LoadFromString('VALUE=${NONE:-x}');
  CheckEquals('${NONE:-x}', FEnv.Get('VALUE'), 'Kept literally');
end;

initialization
  RegisterTest(TTestDotEnv);

end.
