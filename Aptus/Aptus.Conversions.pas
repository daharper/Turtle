{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Conversions
  Author:      David Harper
  License:     MIT
  History:     2026-12-17 Initial version 0.1
  Purpose:     Provides predictable conversions between common data types.
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Conversions;

interface

uses
  System.SysUtils,
  Aptus.Core;

type
  /// <summary>Converts common values to and from text and translates between local time and UTC.</summary>
  /// <remarks>
  ///   Parsing returns None for invalid or out-of-range input. Text is trimmed unless stated otherwise.
  ///   Numeric conversions use a decimal point unless regional settings are supplied.
  /// </remarks>
  TConvert = record
  public
    { Integers }

    /// <summary>Parses a signed 32-bit integer in decimal notation.</summary>
    /// <param name="aValue">Decimal digits with an optional leading plus or minus sign.</param>
    class function ToInt(const aValue: string): TOption<integer>; static;

    /// <summary>Parses a signed 64-bit integer in decimal notation.</summary>
    /// <param name="aValue">Decimal digits with an optional leading plus or minus sign.</param>
    class function ToInt64(const aValue: string): TOption<Int64>; static;

    /// <summary>Parses an unsigned 32-bit integer in decimal notation.</summary>
    /// <param name="aValue">Decimal digits with an optional leading plus sign. A minus sign is invalid.</param>
    class function ToUInt32(const aValue: string): TOption<UInt32>; static;

    /// <summary>Parses an unsigned 64-bit integer in decimal notation.</summary>
    /// <param name="aValue">Decimal digits with an optional leading plus sign. A minus sign is invalid.</param>
    class function ToUInt64(const aValue: string): TOption<UInt64>; static;

    /// <summary>Formats a signed 32-bit integer as decimal text.</summary>
    /// <param name="aValue">The integer to format.</param>
    class function ToStr(const aValue: integer): string; overload; static;

    /// <summary>Formats a signed 64-bit integer as decimal text.</summary>
    /// <param name="aValue">The integer to format.</param>
    class function ToStr(const aValue: Int64): string; overload; static;

    /// <summary>Formats an unsigned 32-bit integer as decimal text.</summary>
    /// <param name="aValue">The integer to format.</param>
    class function ToStr(const aValue: UInt32): string; overload; static;

    /// <summary>Formats an unsigned 64-bit integer as decimal text.</summary>
    /// <param name="aValue">The integer to format.</param>
    class function ToStr(const aValue: UInt64): string; overload; static;

    { Floating point }

    /// <summary>Parses a finite single-precision number using a decimal point.</summary>
    /// <param name="aValue">Decimal text with an optional exponent and no grouping separators.</param>
    class function ToSingle(const aValue: string): TOption<Single>; overload; static;

    /// <summary>Parses a finite single-precision number using the supplied decimal separator.</summary>
    /// <param name="aValue">Decimal text with an optional exponent and no grouping separators.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    class function ToSingle(const aValue: string; const aFormat: TFormatSettings): TOption<Single>; overload; static;

    /// <summary>Parses a finite double-precision number using a decimal point.</summary>
    /// <param name="aValue">Decimal text with an optional exponent and no grouping separators.</param>
    class function ToDouble(const aValue: string): TOption<Double>; overload; static;

    /// <summary>Parses a finite double-precision number using the supplied decimal separator.</summary>
    /// <param name="aValue">Decimal text with an optional exponent and no grouping separators.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    class function ToDouble(const aValue: string; const aFormat: TFormatSettings): TOption<Double>; overload; static;

    /// <summary>Formats a single-precision number in general notation using a decimal point.</summary>
    /// <param name="aValue">The finite number to format.</param>
    /// <exception cref="EArgumentException">The value is NaN or infinite.</exception>
    class function ToStr(const aValue: Single): string; overload; static;

    /// <summary>Formats a single-precision number in general notation using the supplied decimal separator.</summary>
    /// <param name="aValue">The finite number to format.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    /// <exception cref="EArgumentException">The value is NaN or infinite.</exception>
    class function ToStr(const aValue: Single; const aFormat: TFormatSettings): string; overload; static;

    /// <summary>Formats a double-precision number in general notation using a decimal point.</summary>
    /// <param name="aValue">The finite number to format.</param>
    /// <exception cref="EArgumentException">The value is NaN or infinite.</exception>
    class function ToStr(const aValue: Double): string; overload; static;

    /// <summary>Formats a double-precision number in general notation using the supplied decimal separator.</summary>
    /// <param name="aValue">The finite number to format.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    /// <exception cref="EArgumentException">The value is NaN or infinite.</exception>
    class function ToStr(const aValue: Double; const aFormat: TFormatSettings): string; overload; static;

    { Currency and money }

    /// <summary>Parses a currency amount with up to four decimal places, without rounding.</summary>
    /// <param name="aValue">
    ///   A signed or unsigned decimal amount using a point, without currency symbols or grouping.
    /// </param>
    class function ToCurrency(const aValue: string): TOption<Currency>; overload; static;

    /// <summary>
    ///   Parses a currency amount with up to four decimal places using the supplied decimal separator.
    /// </summary>
    /// <param name="aValue">A decimal amount without currency symbols or grouping separators.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    class function ToCurrency(const aValue: string; const aFormat: TFormatSettings): TOption<Currency>; overload; static;

    /// <summary>Parses an amount without rounding, returning None if it has too many decimal places.</summary>
    /// <param name="aValue">A decimal amount using a point, without currency symbols or grouping separators.</param>
    /// <param name="aDecimals">The maximum number of decimal places to accept, from 0 to 4. Defaults to 2.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The number of decimal places is outside the range 0 to 4.
    /// </exception>
    class function ToMoney(const aValue: string; const aDecimals: integer = 2): TOption<Currency>; overload; static;

    /// <summary>Parses an amount without rounding, returning None if it has too many decimal places.</summary>
    /// <param name="aValue">A decimal amount without currency symbols or grouping separators.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    /// <param name="aDecimals">The maximum number of decimal places to accept, from 0 to 4. Defaults to 2.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The number of decimal places is outside the range 0 to 4.
    /// </exception>
    class function ToMoney(const aValue: string; const aFormat: TFormatSettings;
      const aDecimals: integer = 2): TOption<Currency>; overload; static;

    /// <summary>Formats an amount using a decimal point, returning None if rounding would be required.</summary>
    /// <param name="aValue">The amount to format exactly.</param>
    /// <param name="aDecimals">The number of decimal places to display, from 0 to 4. Defaults to 2.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The number of decimal places is outside the range 0 to 4.
    /// </exception>
    class function MoneyToStr(const aValue: Currency; const aDecimals: integer = 2): TOption<string>; overload; static;

    /// <summary>
    ///   Formats an amount using the supplied decimal separator, returning None if rounding is needed.
    /// </summary>
    /// <param name="aValue">The amount to format exactly.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    /// <param name="aDecimals">The number of decimal places to display, from 0 to 4. Defaults to 2.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The number of decimal places is outside the range 0 to 4.
    /// </exception>
    class function MoneyToStr(const aValue: Currency; const aFormat: TFormatSettings;
      const aDecimals: integer = 2): TOption<string>; overload; static;

    /// <summary>Formats a currency amount with a decimal point and exactly four decimal places.</summary>
    /// <param name="aValue">The amount to format.</param>
    class function ToStr(const aValue: Currency): string; overload; static;

    /// <summary>Formats a currency amount with four decimal places using the supplied decimal separator.</summary>
    /// <param name="aValue">The amount to format.</param>
    /// <param name="aFormat">The settings that provide the decimal separator.</param>
    class function ToStr(const aValue: Currency; const aFormat: TFormatSettings): string; overload; static;

    { Boolean }

    /// <summary>Parses a Boolean value without regard to letter case.</summary>
    /// <param name="aValue">True accepts true, t, yes, y, 1 and -1. False accepts false, f, no, n and 0.</param>
    class function ToBool(const aValue: string): TOption<boolean>; static;

    /// <summary>Formats a Boolean value as lowercase true or false.</summary>
    /// <param name="aValue">The Boolean value to format.</param>
    class function ToStr(const aValue: boolean): string; overload; static;

    { Characters and Unicode }

    /// <summary>Returns a Char only when the text contains exactly one UTF-16 code unit.</summary>
    /// <param name="aValue">The text to read without trimming whitespace.</param>
    class function ToChar(const aValue: string): TOption<Char>; static;

    /// <summary>Returns the numeric value of a single decimal digit, or None for any other character.</summary>
    /// <param name="aValue">An ASCII digit from 0 to 9.</param>
    class function ToDecimalValue(const aValue: Char): TOption<integer>; static;

    /// <summary>Returns the numeric value of a hexadecimal digit, or None for any other character.</summary>
    /// <param name="aValue">A digit from 0 to 9 or a letter from A to F in either case.</param>
    class function ToHexValue(const aValue: Char): TOption<integer>; static;

    /// <summary>Converts a Unicode scalar value to a string containing one character.</summary>
    /// <param name="aValue">A code point from U+0000 to U+10FFFF, excluding the surrogate range.</param>
    class function CodePointToStr(const aValue: integer): TOption<string>; static;

    /// <summary>Returns the Unicode code point of a single character, including a valid surrogate pair.</summary>
    /// <param name="aValue">Exactly one Unicode character, without trimming whitespace.</param>
    class function ToCodePoint(const aValue: string): TOption<integer>; static;

    { Date }

    /// <summary>Parses a calendar date without applying a time zone conversion.</summary>
    /// <param name="aValue">A date in yyyy-mm-dd format.</param>
    class function ToDate(const aValue: string): TOption<TDate>; overload; static;

    /// <summary>Parses a calendar date using the supplied regional settings.</summary>
    /// <param name="aValue">The date text to parse.</param>
    /// <param name="aFormat">The regional settings for reading the date.</param>
    class function ToDate(const aValue: string; const aFormat: TFormatSettings): TOption<TDate>; overload; static;

    /// <summary>Formats the date as yyyy-mm-dd, ignoring the time of day.</summary>
    /// <param name="aValue">The date and time from which to read the date.</param>
    /// <exception cref="EArgumentOutOfRangeException">The date and time are outside the supported range.</exception>
    class function DateToStr(const aValue: TDateTime): string; static;

    { Time }

    /// <summary>Parses a time of day with optional fractional seconds.</summary>
    /// <param name="aValue">A time in hh:mm:ss format, optionally followed by a point and one to three digits.</param>
    class function ToTime(const aValue: string): TOption<TTime>; overload; static;

    /// <summary>Parses a time of day using the supplied regional settings.</summary>
    /// <param name="aValue">The time text to parse.</param>
    /// <param name="aFormat">The regional settings for reading the time.</param>
    class function ToTime(const aValue: string; const aFormat: TFormatSettings): TOption<TTime>; overload; static;

    /// <summary>Formats the time as hh:mm:ss, adding milliseconds only when they are nonzero.</summary>
    /// <param name="aValue">The date and time from which to read the time of day.</param>
    /// <exception cref="EArgumentOutOfRangeException">The date and time are outside the supported range.</exception>
    class function TimeToStr(const aValue: TDateTime): string; static;

    { DateTime }

    /// <summary>Parses a timestamp with an explicit time zone and returns the corresponding UTC instant.</summary>
    /// <param name="aValue">
    ///   A yyyy-mm-ddThh:mm:ss timestamp with optional fractional seconds and a Z or signed hh:mm offset.
    /// </param>
    /// <remarks>Fractional seconds may contain one to three digits.</remarks>
    class function ToDateTime(const aValue: string): TOption<TDateTime>; static;

    /// <summary>Formats a UTC timestamp as yyyy-mm-ddThh:mm:ss.fffZ without converting the time zone.</summary>
    /// <param name="aValue">The date and time already expressed in UTC.</param>
    /// <exception cref="EArgumentOutOfRangeException">The date and time are outside the supported range.</exception>
    class function DateTimeToStr(const aValue: TDateTime): string; static;

    { Time zones }

    /// <summary>Converts system local time to UTC, returning None for ambiguous or nonexistent local times.</summary>
    /// <param name="aValue">The local date and time to convert.</param>
    class function ToUtc(const aValue: TDateTime): TOption<TDateTime>; overload; static;

    /// <summary>Parses a local date and optional time and converts it to UTC using the system time zone.</summary>
    /// <param name="aValue">
    ///   A date with an optional time. A date alone means local midnight. A time alone is invalid.
    /// </param>
    /// <param name="aFormat">The regional settings for reading the local date and time.</param>
    /// <remarks>Ambiguous or nonexistent local times return None.</remarks>
    class function ToUtc(const aValue: string; const aFormat: TFormatSettings): TOption<TDateTime>; overload; static;

    /// <summary>Converts a UTC instant to the equivalent date and time in the system time zone.</summary>
    /// <param name="aValue">The UTC date and time to convert.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The UTC input or the resulting local time is outside the supported range.
    /// </exception>
    class function ToLocal(const aValue: TDateTime): TDateTime; static;

    { GUID }

    /// <summary>Parses a GUID in compact or hyphenated form.</summary>
    /// <param name="aValue">A string of 32 hexadecimal digits or a hyphenated GUID with optional braces.</param>
    class function ToGuid(const aValue: string): TOption<TGUID>; static;

    /// <summary>Formats a GUID as uppercase hexadecimal text with hyphens and no braces.</summary>
    /// <param name="aValue">The GUID to format.</param>
    class function ToStr(const aValue: TGUID): string; overload; static;

    { Enumerations }

    /// <summary>Looks up an enumeration value by name or, when enabled, by decimal ordinal.</summary>
    /// <param name="aValue">The member name or decimal ordinal to look up.</param>
    /// <param name="aIgnoreCase">If True, matches names without regard to case. Defaults to True.</param>
    /// <param name="aAllowOrdinal">
    ///   If True, also accepts an ordinal in the enumeration range. Defaults to False.
    /// </param>
    /// <remarks>Returns None if the type lacks enumeration information or the value is unknown.</remarks>
    class function ToEnum<T>(
      const aValue: string;
      const aIgnoreCase: boolean = true;
      const aAllowOrdinal: boolean = false): TOption<T>; static;

    { Binary }

    /// <summary>Encodes each byte as two uppercase hexadecimal digits without separators.</summary>
    /// <param name="aValue">The bytes to encode.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The encoded text would exceed the maximum string length.
    /// </exception>
    class function ToHex(const aValue: TBytes): string; static;

    /// <summary>Decodes hexadecimal pairs into bytes. Empty input returns an empty byte array.</summary>
    /// <param name="aValue">An even number of hexadecimal digits in either case, with no internal separators.</param>
    class function FromHex(const aValue: string): TOption<TBytes>; static;

    /// <summary>Encodes bytes as standard padded Base64 without line breaks.</summary>
    /// <param name="aValue">The bytes to encode.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The encoded text would exceed the maximum string length.
    /// </exception>
    class function ToBase64(const aValue: TBytes): string; static;

    /// <summary>Decodes standard Base64 into bytes. Empty input returns an empty byte array.</summary>
    /// <param name="aValue">Base64 text with correct padding, zero unused bits and no internal whitespace.</param>
    class function FromBase64(const aValue: string): TOption<TBytes>; static;
  end;

implementation

uses
  System.Math,
  System.DateUtils,
  System.TypInfo;

const
  CHexChars = '0123456789ABCDEF';
  CBase64Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  CMillisPerDay = 86400000;
  CMillisPerMinute = 60000;
  CLastDateStamp = 3652059;

{$region 'Helpers'}

{----------------------------------------------------------------------------------------------------------------------}
function InvariantFormat: TFormatSettings;
begin
  Result := TFormatSettings.Invariant;
  Result.ThousandSeparator := #0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function DecimalDigit(const aChar: Char): integer;
begin
  if (aChar >= '0') and (aChar <= '9') then
    Result := Ord(aChar) - Ord('0')
  else
    Result := -1;
end;

{----------------------------------------------------------------------------------------------------------------------}
function HexDigit(const aChar: Char): integer;
begin
  case aChar of
    '0'..'9': Result := Ord(aChar) - Ord('0');
    'a'..'f': Result := Ord(aChar) - Ord('a') + 10;
    'A'..'F': Result := Ord(aChar) - Ord('A') + 10;
  else
    Result := -1;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function AppendDigit(var aMagnitude: UInt64; const aDigit: integer; const aLimit: UInt64): boolean;
begin
  if (aMagnitude > aLimit div 10) or ((aMagnitude = aLimit div 10) and (UInt64(aDigit) > aLimit mod 10)) then
    exit(false);

  aMagnitude := aMagnitude * 10 + UInt64(aDigit);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function MagnitudeToInt64(const aMagnitude: UInt64; const aNegative: boolean): Int64;
begin
  if not aNegative then exit(Int64(aMagnitude));

  if aMagnitude = UInt64(High(Int64)) + 1 then exit(Low(Int64));

  Result := -Int64(aMagnitude);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryDecimalInteger(
  const aValue: string;
  const aSigned: boolean;
  const aPositiveLimit, aNegativeLimit: UInt64;
  out aMagnitude: UInt64;
  out aNegative: boolean): boolean;
begin
  aMagnitude := 0;
  aNegative := false;

  var input := Trim(aValue);
  var len := Length(input);

  if len = 0 then exit(false);

  var i := 1;

  if (input[i] = '+') or (input[i] = '-') then
  begin
    aNegative := input[i] = '-';

    if aNegative and not aSigned then exit(false);

    Inc(i);
  end;

  if i > len then exit(false);

  var limit := aPositiveLimit;

  if aNegative then
    limit := aNegativeLimit;

  while i <= len do
  begin
    var digit := DecimalDigit(input[i]);

    if digit < 0 then exit(false);
    if not AppendDigit(aMagnitude, digit, limit) then exit(false);

    Inc(i);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsFloatText(const aValue: string; const aSeparator: Char): boolean;
begin
  var len := Length(aValue);

  if len = 0 then exit(false);

  var i := 1;
  var digits := 0;

  if (aValue[i] = '+') or (aValue[i] = '-') then
    Inc(i);

  while i <= len do
  begin
    if DecimalDigit(aValue[i]) < 0 then break;

    Inc(digits);
    Inc(i);
  end;

  if i <= len then
    if aValue[i] = aSeparator then
    begin
      Inc(i);

      while i <= len do
      begin
        if DecimalDigit(aValue[i]) < 0 then break;

        Inc(digits);
        Inc(i);
      end;
    end;

  if digits = 0 then exit(false);

  if i <= len then
    if (aValue[i] = 'e') or (aValue[i] = 'E') then
    begin
      Inc(i);

      if i <= len then
        if (aValue[i] = '+') or (aValue[i] = '-') then
          Inc(i);

      var start := i;

      while i <= len do
      begin
        if DecimalDigit(aValue[i]) < 0 then break;

        Inc(i);
      end;

      if i = start then exit(false);
    end;

  Result := i > len;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure CheckScale(const aDecimals: integer);
begin
  if (aDecimals < 0) or (aDecimals > 4) then
    raise EArgumentOutOfRangeException.Create('Currency scale must be between zero and four');
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryFixedCurrency(
  const aValue: string;
  const aSeparator: Char;
  const aDecimals: integer;
  out aCurrency: Currency): boolean;
begin
  CheckScale(aDecimals);

  var input := Trim(aValue);
  var len := Length(input);

  if len = 0 then exit(false);

  var i := 1;
  var negative := false;

  if (input[i] = '+') or (input[i] = '-') then
  begin
    negative := input[i] = '-';
    Inc(i);
  end;

  var limit := UInt64(High(Int64));

  if negative then Inc(limit);

  var magnitude: UInt64 := 0;
  var sawDigit := false;
  var sawSeparator := false;
  var fractionDigits := 0;

  while i <= len do
  begin
    if input[i] = aSeparator then
    begin
      if sawSeparator then exit(false);
      sawSeparator := true;
    end
    else
    begin
      var digit := DecimalDigit(input[i]);

      if digit < 0 then exit(false);

      sawDigit := true;

      if sawSeparator then
      begin
        Inc(fractionDigits);
        if fractionDigits > aDecimals then exit(false);
      end;

      if not AppendDigit(magnitude, digit, limit) then exit(false);
    end;

    Inc(i);
  end;

  if not sawDigit then exit(false);

  // Currency stores an Int64 scaled by 10000. Pad the fractional part without using a float.
  for var j := fractionDigits to 3 do
    if not AppendDigit(magnitude, 0, limit) then exit(false);

  var scaled := MagnitudeToInt64(magnitude, negative);

  Move(scaled, aCurrency, SizeOf(scaled));
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryDigits(const aValue: string; const aStart, aCount: integer; out aNumber: Word): boolean;
begin
  aNumber := 0;

  if (aStart < 1) or (aStart > Length(aValue) - aCount + 1) then exit(false);

  for var i := aStart to aStart + aCount - 1 do
  begin
    var digit := DecimalDigit(aValue[i]);

    if digit < 0 then exit(false);

    aNumber := aNumber * 10 + digit;
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryCanonicalDate(const aValue: string; out aDate: TDateTime): boolean;
var
  year, month, day: Word;
begin
  if Length(aValue) <> 10 then exit(false);
  if (aValue[5] <> '-') or (aValue[8] <> '-') then exit(false);

  if not TryDigits(aValue, 1, 4, year) then exit(false);
  if not TryDigits(aValue, 6, 2, month) then exit(false);
  if not TryDigits(aValue, 9, 2, day) then exit(false);

  Result := TryEncodeDate(year, month, day, aDate);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryCanonicalTime(const aValue: string; out aTime: TDateTime): boolean;
var
  hour, minute, second, millisecond: Word;
begin
  var len := Length(aValue);

  if (len <> 8) and ((len < 10) or (len > 12)) then exit(false);
  if (aValue[3] <> ':') or (aValue[6] <> ':') then exit(false);

  if not TryDigits(aValue, 1, 2, hour) then exit(false);
  if not TryDigits(aValue, 4, 2, minute) then exit(false);
  if not TryDigits(aValue, 7, 2, second) then exit(false);

  // Neither 24:00:00 nor leap seconds form part of our canonical representation.
  if (hour > 23) or (minute > 59) or (second > 59) then exit(false);

  millisecond := 0;

  if len > 8 then
  begin
    if aValue[9] <> '.' then exit(false);
    if not TryDigits(aValue, 10, len - 9, millisecond) then exit(false);

    for var i := len - 9 to 2 do
      millisecond := millisecond * 10;
  end;

  Result := TryEncodeTime(hour, minute, second, millisecond, aTime);
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsRepresentableDateTime(const aValue: TDateTime): boolean;
begin
  if IsNan(aValue) or IsInfinite(aValue) then exit(false);

  // Bounds include the fractional part of the earliest and latest representable days.
  if (aValue <= -693594.0) or (aValue >= 2958466.0) then exit(false);

  var stamp := DateTimeToTimeStamp(aValue);

  Result := (stamp.Date >= 1) and (stamp.Date <= CLastDateStamp) and (stamp.Time >= 0) and (stamp.Time < CMillisPerDay);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryShiftMinutes(
  const aDate, aTime: TDateTime;
  const aMinutes: integer;
  out aValue: TDateTime): boolean;
begin
  // Work in integer day/time components so pre-epoch TDateTime values are handled correctly.
  var stamp := DateTimeToTimeStamp(aDate);
  var millis := DateTimeToTimeStamp(aTime).Time + Int64(aMinutes) * CMillisPerMinute;

  while millis < 0 do
  begin
    Dec(stamp.Date);
    Inc(millis, CMillisPerDay);
  end;

  while millis >= CMillisPerDay do
  begin
    Inc(stamp.Date);
    Dec(millis, CMillisPerDay);
  end;

  if (stamp.Date < 1) or (stamp.Date > CLastDateStamp) then exit(false);

  stamp.Time := integer(millis);

  aValue := TimeStampToDateTime(stamp);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function Base64Digit(const aChar: Char): integer;
begin
  case aChar of
    'A'..'Z': Result := Ord(aChar) - Ord('A');
    'a'..'z': Result := Ord(aChar) - Ord('a') + 26;
    '0'..'9': Result := Ord(aChar) - Ord('0') + 52;
    '+': Result := 62;
    '/': Result := 63;
  else
    Result := -1;
  end;
end;

{$endregion}

{$region 'Integers'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToInt(const aValue: string): TOption<integer>;
var
  magnitude: UInt64;
  negative: boolean;
begin
  if not TryDecimalInteger(aValue, true, UInt64(High(integer)), UInt64(High(integer)) + 1, magnitude, negative) then
    exit(TOption<integer>.None);

  Result := TOption<integer>.Some(integer(MagnitudeToInt64(magnitude, negative)));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToInt64(const aValue: string): TOption<Int64>;
var
  magnitude: UInt64;
  negative: boolean;
begin
  if not TryDecimalInteger(aValue, true, UInt64(High(Int64)), UInt64(High(Int64)) + 1, magnitude, negative) then
    exit(TOption<Int64>.None);

  Result := TOption<Int64>.Some(MagnitudeToInt64(magnitude, negative));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToUInt32(const aValue: string): TOption<UInt32>;
var
  magnitude: UInt64;
  negative: boolean;
begin
  if not TryDecimalInteger(aValue, false, UInt64(High(UInt32)), 0, magnitude, negative) then
    exit(TOption<UInt32>.None);

  Result := TOption<UInt32>.Some(UInt32(magnitude));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToUInt64(const aValue: string): TOption<UInt64>;
var
  magnitude: UInt64;
  negative: boolean;
begin
  if not TryDecimalInteger(aValue, false, High(UInt64), 0, magnitude, negative) then
    exit(TOption<UInt64>.None);

  Result := TOption<UInt64>.Some(magnitude);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: integer): string;
begin
  Result := IntToStr(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Int64): string;
begin
  Result := IntToStr(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: UInt32): string;
begin
  Result := UIntToStr(UInt64(aValue));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: UInt64): string;
begin
  Result := UIntToStr(aValue);
end;

{$endregion}

{$region 'Floating point'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToSingle(const aValue: string): TOption<Single>;
begin
  Result := ToSingle(aValue, InvariantFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToSingle(const aValue: string; const aFormat: TFormatSettings): TOption<Single>;
var
  value: Single;
begin
  Result := TOption<Single>.None;

  var input := Trim(aValue);

  if not IsFloatText(input, aFormat.DecimalSeparator) then exit;

  try
    if TryStrToFloat(input, value, aFormat) then
      if not IsNan(value) and not IsInfinite(value) then
        Result := TOption<Single>.Some(value);
  except
    on E: EMathError do
      Result := TOption<Single>.None;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToDouble(const aValue: string): TOption<Double>;
begin
  Result := ToDouble(aValue, InvariantFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToDouble(const aValue: string; const aFormat: TFormatSettings): TOption<Double>;
var
  value: Double;
begin
  Result := TOption<Double>.None;

  var input := Trim(aValue);

  if not IsFloatText(input, aFormat.DecimalSeparator) then exit;

  try
    if TryStrToFloat(input, value, aFormat) then
      if not IsNan(value) and not IsInfinite(value) then
        Result := TOption<Double>.Some(value);
  except
    on E: EMathError do
      Result := TOption<Double>.None;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Single): string;
begin
  Result := ToStr(aValue, InvariantFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Single; const aFormat: TFormatSettings): string;
begin
  if IsNan(aValue) or IsInfinite(aValue) then
    raise EArgumentException.Create('Expected a finite Single');

  // Request sufficient significant digits; actual precision depends on the platform RTL.
  Result := FloatToStrF(aValue, ffGeneral, 9, 0, aFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Double): string;
begin
  Result := ToStr(aValue, InvariantFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Double; const aFormat: TFormatSettings): string;
begin
  if IsNan(aValue) or IsInfinite(aValue) then
    raise EArgumentException.Create('Expected a finite Double');

  Result := FloatToStrF(aValue, ffGeneral, 17, 0, aFormat);
end;

{$endregion}

{$region 'Currency and money'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToCurrency(const aValue: string): TOption<Currency>;
begin
  Result := ToCurrency(aValue, InvariantFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToCurrency(const aValue: string; const aFormat: TFormatSettings): TOption<Currency>;
begin
  Result := ToMoney(aValue, aFormat, 4);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToMoney(const aValue: string; const aDecimals: integer): TOption<Currency>;
begin
  Result := ToMoney(aValue, InvariantFormat, aDecimals);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToMoney(
  const aValue: string;
  const aFormat: TFormatSettings;
  const aDecimals: integer): TOption<Currency>;
var
  value: Currency;
begin
  if TryFixedCurrency(aValue, aFormat.DecimalSeparator, aDecimals, value) then
    Result := TOption<Currency>.Some(value)
  else
    Result := TOption<Currency>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.MoneyToStr(const aValue: Currency; const aDecimals: integer): TOption<string>;
begin
  Result := MoneyToStr(aValue, InvariantFormat, aDecimals);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.MoneyToStr(const aValue: Currency; const aFormat: TFormatSettings;
  const aDecimals: integer): TOption<string>;
var
  scaled: Int64;
begin
  CheckScale(aDecimals);
  Move(aValue, scaled, SizeOf(scaled));

  var factor := 1;

  for var i := aDecimals to 3 do
    factor := factor * 10;

  if (scaled mod factor) <> 0 then exit(TOption<string>.None);

  var value := ToStr(aValue, aFormat);

  if aDecimals = 0 then
    SetLength(value, Length(value) - 5)
  else
    SetLength(value, Length(value) - (4 - aDecimals));

  Result := TOption<string>.Some(value);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Currency): string;
begin
  Result := ToStr(aValue, InvariantFormat);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: Currency; const aFormat: TFormatSettings): string;
var
  scaled: Int64;
  magnitude: UInt64;
begin
  Move(aValue, scaled, SizeOf(scaled));

  if scaled < 0 then
    magnitude := UInt64(-(scaled + 1)) + 1
  else
    magnitude := UInt64(scaled);

  var fraction := UIntToStr(magnitude mod 10000);

  Result := UIntToStr(magnitude div 10000) + aFormat.DecimalSeparator +
    StringOfChar('0', 4 - Length(fraction)) + fraction;

  if scaled < 0 then
    Result := '-' + Result;
end;

{$endregion}

{$region 'Boolean'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToBool(const aValue: string): TOption<boolean>;
begin
  var input := Trim(aValue);

  if SameText(input, 'true') or
     SameText(input, 't') or
     SameText(input, 'yes') or
     SameText(input, 'y') or
     (input = '1') or
     (input = '-1') then
    exit(TOption<boolean>.Some(true));

  if SameText(input, 'false') or
     SameText(input, 'f') or
     SameText(input, 'no') or
     SameText(input, 'n') or
     (input = '0') then
    exit(TOption<boolean>.Some(false));

  Result := TOption<boolean>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: boolean): string;
begin
  if aValue then
    Result := 'true'
  else
    Result := 'false';
end;

{$endregion}

{$region 'Characters and Unicode'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToChar(const aValue: string): TOption<Char>;
begin
  if Length(aValue) = 1 then
    Result := TOption<Char>.Some(aValue[1])
  else
    Result := TOption<Char>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToDecimalValue(const aValue: Char): TOption<integer>;
begin
  var digit := DecimalDigit(aValue);

  if digit >= 0 then
    Result := TOption<integer>.Some(digit)
  else
    Result := TOption<integer>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToHexValue(const aValue: Char): TOption<integer>;
begin
  var digit := HexDigit(aValue);

  if digit >= 0 then
    Result := TOption<integer>.Some(digit)
  else
    Result := TOption<integer>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.CodePointToStr(const aValue: integer): TOption<string>;
begin
  if (aValue < 0) or (aValue > $10FFFF) or ((aValue >= $D800) and (aValue <= $DFFF)) then
    exit(TOption<string>.None);

  var code := aValue;

  if code <= $FFFF then
    exit(TOption<string>.Some(string(Char(code))));

  Dec(code, $10000);

  var value: string;

  SetLength(value, 2);
  value[1] := Char($D800 + (code shr 10));
  value[2] := Char($DC00 + (code and $3FF));

  Result := TOption<string>.Some(value);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToCodePoint(const aValue: string): TOption<integer>;
begin
  case Length(aValue) of
    1:
    begin
      var code := Ord(aValue[1]);

      if (code >= $D800) and (code <= $DFFF) then exit(TOption<integer>.None);

      exit(TOption<integer>.Some(code));
    end;

    2:
    begin
      var hi := Ord(aValue[1]);
      var lo := Ord(aValue[2]);

      if (hi < $D800) or (hi > $DBFF) or (lo < $DC00) or (lo > $DFFF) then
        exit(TOption<integer>.None);

      exit(TOption<integer>.Some($10000 + ((hi - $D800) shl 10) + lo - $DC00));
    end;
  end;

  Result := TOption<integer>.None;
end;

{$endregion}

{$region 'Date'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToDate(const aValue: string): TOption<TDate>;
var
  value: TDateTime;
begin
  if TryCanonicalDate(Trim(aValue), value) then
    Result := TOption<TDate>.Some(TDate(value))
  else
    Result := TOption<TDate>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToDate(const aValue: string; const aFormat: TFormatSettings): TOption<TDate>;
var
  value: TDateTime;
begin
  if TryStrToDate(Trim(aValue), value, aFormat) then
    Result := TOption<TDate>.Some(TDate(DateOf(value)))
  else
    Result := TOption<TDate>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.DateToStr(const aValue: TDateTime): string;
begin
  if not IsRepresentableDateTime(aValue) then
    raise EArgumentOutOfRangeException.Create('Expected a representable date and time');

  Result := FormatDateTime('yyyy"-"mm"-"dd', aValue, InvariantFormat);
end;

{$endregion}

{$region 'Time'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToTime(const aValue: string): TOption<TTime>;
var
  value: TDateTime;
begin
  if TryCanonicalTime(Trim(aValue), value) then
    Result := TOption<TTime>.Some(TTime(value))
  else
    Result := TOption<TTime>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToTime(const aValue: string; const aFormat: TFormatSettings): TOption<TTime>;
var
  value: TDateTime;
begin
  if TryStrToTime(Trim(aValue), value, aFormat) then
    if (value >= 0) and (value < 1) then
      exit(TOption<TTime>.Some(TTime(value)));

  Result := TOption<TTime>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.TimeToStr(const aValue: TDateTime): string;
begin
  if not IsRepresentableDateTime(aValue) then
    raise EArgumentOutOfRangeException.Create('Expected a representable date and time');

  if MilliSecondOf(aValue) = 0 then
    Result := FormatDateTime('hh":"nn":"ss', aValue, InvariantFormat)
  else
    Result := FormatDateTime('hh":"nn":"ss"."zzz', aValue, InvariantFormat);
end;

{$endregion}

{$region 'DateTime'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToDateTime(const aValue: string): TOption<TDateTime>;
var
  dateValue, timeValue, utcValue: TDateTime;
  offsetHours, offsetMinutes: Word;
begin
  Result := TOption<TDateTime>.None;

  var input := Trim(aValue);
  var len := Length(input);

  if len < 20 then exit;
  if input[11] <> 'T' then exit;

  if not TryCanonicalDate(Copy(input, 1, 10), dateValue) then exit;

  var shift := 0;
  var zoneStart := len;

  if input[len] <> 'Z' then
  begin
    if len < 25 then exit;

    zoneStart := len - 5;

    if (input[zoneStart] <> '+') and (input[zoneStart] <> '-') then exit;
    if input[zoneStart + 3] <> ':' then exit;

    if not TryDigits(input, zoneStart + 1, 2, offsetHours) then exit;
    if not TryDigits(input, zoneStart + 4, 2, offsetMinutes) then exit;

    if (offsetHours > 23) or (offsetMinutes > 59) then exit;

    shift := integer(offsetHours) * 60 + offsetMinutes;

    if input[zoneStart] = '+' then
      shift := -shift;
  end;

  if not TryCanonicalTime(Copy(input, 12, zoneStart - 12), timeValue) then exit;
  if not TryShiftMinutes(dateValue, timeValue, shift, utcValue) then exit;

  Result := TOption<TDateTime>.Some(utcValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.DateTimeToStr(const aValue: TDateTime): string;
begin
  if not IsRepresentableDateTime(aValue) then
    raise EArgumentOutOfRangeException.Create('Expected a representable UTC date and time');

  Result := FormatDateTime('yyyy"-"mm"-"dd"T"hh":"nn":"ss"."zzz"Z"', aValue, InvariantFormat);
end;

{$endregion}

{$region 'Time zones'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToUtc(const aValue: TDateTime): TOption<TDateTime>;
begin
  Result := TOption<TDateTime>.None;

  if not IsRepresentableDateTime(aValue) then exit;

  var zone := TTimeZone.Local;

  if zone.IsInvalidTime(aValue) or zone.IsAmbiguousTime(aValue) then exit;

  var utc := zone.ToUniversalTime(aValue);

  if IsRepresentableDateTime(utc) then
    Result := TOption<TDateTime>.Some(utc);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToUtc(const aValue: string; const aFormat: TFormatSettings): TOption<TDateTime>;
var
  value: TDateTime;
begin
  Result := TOption<TDateTime>.None;

  var input := Trim(aValue);

  // The local date must be present: never silently use today's date for time-only input.
  if TryStrToTime(input, value, aFormat) then exit;
  if not TryStrToDateTime(input, value, aFormat) then exit;

  Result := ToUtc(value);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToLocal(const aValue: TDateTime): TDateTime;
begin
  if not IsRepresentableDateTime(aValue) then
    raise EArgumentOutOfRangeException.Create('Expected a representable UTC date and time');

  Result := TTimeZone.Local.ToLocalTime(aValue);

  if not IsRepresentableDateTime(Result) then
    raise EArgumentOutOfRangeException.Create('Local date and time are outside the supported range');
end;

{$endregion}

{$region 'GUID'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToGuid(const aValue: string): TOption<TGUID>;
begin
  Result := TOption<TGUID>.None;

  var input := Trim(aValue);

  if Length(input) = 38 then
  begin
    if (input[1] <> '{') or (input[38] <> '}') then exit;
    input := Copy(input, 2, 36);
  end;

  if Length(input) = 32 then
    input := Copy(input, 1, 8) + '-' + Copy(input, 9, 4) + '-' + Copy(input, 13, 4) +
      '-' + Copy(input, 17, 4) + '-' + Copy(input, 21, 12);

  if Length(input) <> 36 then exit;

  for var i := 1 to 36 do
    case i of
      9, 14, 19, 24:
        if input[i] <> '-' then exit;
    else
      if HexDigit(input[i]) < 0 then exit;
    end;

  try
    Result := TOption<TGUID>.Some(StringToGUID('{' + input + '}'));
  except
    on E: EConvertError do
      Result := TOption<TGUID>.None;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToStr(const aValue: TGUID): string;
begin
  Result := UpperCase(Copy(GUIDToString(aValue), 2, 36));
end;

{$endregion}

{$region 'Enumerations'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToEnum<T>(
  const aValue: string;
  const aIgnoreCase: boolean;
  const aAllowOrdinal: boolean): TOption<T>;
var
  value: T;
  ordinal: integer;
  b: Byte;
  sb: ShortInt;
  w: Word;
  sw: SmallInt;
  l: Cardinal;
  sl: integer;
begin
  Result := TOption<T>.None;

  var info: PTypeInfo := TypeInfo(T);

  if info = nil then exit;
  if info^.Kind <> tkEnumeration then exit;

  var data := GetTypeData(info);
  var input := Trim(aValue);
  var found := false;
  var hasOrdinal := false;

  if aAllowOrdinal then
  begin
    var parsed := ToInt(input);
    hasOrdinal := parsed.TryGetValue(ordinal);
  end;

  if hasOrdinal then
    found := (ordinal >= data^.MinValue) and (ordinal <= data^.MaxValue)
  else
    for var i := data^.MinValue to data^.MaxValue do
    begin
      var name := GetEnumName(info, i);

      if (aIgnoreCase and SameText(name, input)) or (not aIgnoreCase and (name = input)) then
      begin
        ordinal := i;
        found := true;
        break;
      end;
    end;

  if not found then exit;

  // Write an ordinal of the same storage width as the enumeration.
  case data^.OrdType of
    otUByte: begin b  := Byte(ordinal); Move(b, value, SizeOf(b)); end;
    otSByte: begin sb := ShortInt(ordinal); Move(sb, value, SizeOf(sb)); end;
    otUWord: begin w  := Word(ordinal); Move(w, value, SizeOf(w)); end;
    otSWord: begin sw := SmallInt(ordinal); Move(sw, value, SizeOf(sw)); end;
    otULong: begin l  := Cardinal(ordinal); Move(l, value, SizeOf(l)); end;
    otSLong: begin sl := integer(ordinal); Move(sl, value, SizeOf(sl)); end;
  else
    exit;
  end;

  Result := TOption<T>.Some(value);
end;

{$endregion}

{$region 'Binary'}

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToHex(const aValue: TBytes): string;
begin
  if Length(aValue) > MaxInt div 2 then
    raise EArgumentOutOfRangeException.Create('Hexadecimal output exceeds the string size limit');

  SetLength(Result, Length(aValue) * 2);

  for var i := 0 to High(aValue) do
  begin
    var b := aValue[i];

    Result[i * 2 + 1] := CHexChars[(b shr 4) + 1];
    Result[i * 2 + 2] := CHexChars[(b and $0F) + 1];
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.FromHex(const aValue: string): TOption<TBytes>;
begin
  Result := TOption<TBytes>.None;

  var input := Trim(aValue);
  var len := Length(input);

  if Odd(len) then exit;

  var bytes: TBytes;

  SetLength(bytes, len div 2);

  for var i := 0 to High(bytes) do
  begin
    var hi := HexDigit(input[i * 2 + 1]);
    var lo := HexDigit(input[i * 2 + 2]);

    if (hi < 0) or (lo < 0) then exit;

    bytes[i] := Byte((hi shl 4) or lo);
  end;

  Result := TOption<TBytes>.Some(bytes);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.ToBase64(const aValue: TBytes): string;
begin
  var len := Length(aValue);
  var outputLength := ((Int64(len) + 2) div 3) * 4;

  if outputLength > MaxInt then
    raise EArgumentOutOfRangeException.Create('Base64 output exceeds the string size limit');

  SetLength(Result, integer(outputLength));

  var i := 0;
  var j := 1;

  while i < len do
  begin
    var a := integer(aValue[i]);
    var b := 0;
    var c := 0;
    var remaining := len - i;

    if remaining > 1 then b := aValue[i + 1];
    if remaining > 2 then c := aValue[i + 2];

    Result[j] := CBase64Chars[(a shr 2) + 1];
    Result[j + 1] := CBase64Chars[(((a and 3) shl 4) or (b shr 4)) + 1];

    if remaining > 1 then
      Result[j + 2] := CBase64Chars[(((b and 15) shl 2) or (c shr 6)) + 1]
    else
      Result[j + 2] := '=';

    if remaining > 2 then
      Result[j + 3] := CBase64Chars[(c and 63) + 1]
    else
      Result[j + 3] := '=';

    if remaining <= 3 then break;

    Inc(i, 3);
    Inc(j, 4);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TConvert.FromBase64(const aValue: string): TOption<TBytes>;
begin
  Result := TOption<TBytes>.None;

  var input := Trim(aValue);
  var len := Length(input);
  var bytes: TBytes;

  if len = 0 then exit(TOption<TBytes>.Some(nil));
  if (len mod 4) <> 0 then exit;

  var pad := 0;

  if input[len] = '=' then
  begin
    pad := 1;

    if input[len - 1] = '=' then
      pad := 2;
  end;

  SetLength(bytes, (len div 4) * 3 - pad);

  var i := 1;
  var j := 0;

  while i <= len do
  begin
    var a := Base64Digit(input[i]);
    var b := Base64Digit(input[i + 1]);
    var c := Base64Digit(input[i + 2]);
    var d := Base64Digit(input[i + 3]);
    var last := i = len - 3;

    if (a < 0) or (b < 0) then exit;

    if last and (pad = 2) then
    begin
      if (b and 15) <> 0 then exit;
      bytes[j] := Byte((a shl 2) or (b shr 4));
      break;
    end;

    if c < 0 then exit;

    bytes[j] := Byte((a shl 2) or (b shr 4));
    bytes[j + 1] := Byte(((b and 15) shl 4) or (c shr 2));

    if last and (pad = 1) then
    begin
      if (c and 3) <> 0 then exit;
      break;
    end;

    if d < 0 then exit;

    bytes[j + 2] := Byte(((c and 3) shl 6) or d);

    if last then break;

    Inc(i, 4);
    Inc(j, 3);
  end;

  Result := TOption<TBytes>.Some(bytes);
end;

{$endregion}

end.

