{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Reflection
  Author:      David Harper
  License:     MIT
  History:     2026-12-17 Initial version 0.1
  Purpose:     Provides lightweight RTTI type inspection, variant conversions, and interface discovery.
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Reflection;

interface

uses
  System.SysUtils,
  System.TypInfo,
  System.Rtti,
  System.Variants,
  Aptus.Core;

type
  /// <summary>
  ///   Inspects Delphi types, searches their inheritance hierarchy and discovers supported interfaces.
  /// </summary>
  TReflection = record
  public
    { Type metadata }

    /// <summary>Returns the type kind, or tkUnknown if type information is unavailable.</summary>
    /// <param name="aType">The type information to inspect, or nil if unavailable.</param>
    class function KindOf(const aType: PTypeInfo): TTypeKind; overload; static; inline;

    /// <summary>Returns the type kind, or tkUnknown if type information is unavailable.</summary>
    class function KindOf<T>: TTypeKind; overload; static; inline;

    /// <summary>Returns the type name without its unit name, or an empty string if unavailable.</summary>
    /// <param name="aType">The type information to inspect, or nil if unavailable.</param>
    class function NameOf(const aType: PTypeInfo): string; overload; static;

    /// <summary>Returns the type name without its unit name, or an empty string if unavailable.</summary>
    class function NameOf<T>: string; overload; static; inline;

    /// <summary>Returns the qualified type name, falling back to the short name or an empty string.</summary>
    /// <param name="aType">The type information to inspect, or nil if unavailable.</param>
    class function QualifiedNameOf(const aType: PTypeInfo): string; overload; static;

    /// <summary>Returns the qualified type name, falling back to the short name or an empty string.</summary>
    class function QualifiedNameOf<T>: string; overload; static; inline;

    { Type classification }

    /// <summary>Returns True if T is a class type.</summary>
    class function IsClass<T>: boolean; static; inline;

    /// <summary>Returns True if T is a class reference type.</summary>
    class function IsClassRef<T>: boolean; static; inline;

    /// <summary>Returns True if T is an interface type.</summary>
    class function IsInterface<T>: boolean; static; inline;

    /// <summary>Returns True if T is a record, including a managed record.</summary>
    class function IsRecord<T>: boolean; static; inline;

    /// <summary>Returns True if T is an integer, character, Boolean, enumeration or ordinal subrange.</summary>
    class function IsOrdinal<T>: boolean; static; inline;

    /// <summary>Returns True if T is a floating-point type, including Currency and date or time types.</summary>
    class function IsFloat<T>: boolean; static; inline;

    /// <summary>Returns True for a Boolean type and False for missing type information.</summary>
    /// <param name="aType">The type information to inspect, or nil if unavailable.</param>
    class function IsBoolean(const aType: PTypeInfo): boolean; static;

    /// <summary>Returns True if T is a Delphi string type.</summary>
    class function IsString<T>: boolean; static; inline;

    /// <summary>Returns True if T is a single ANSI or Unicode character type.</summary>
    class function IsCharacter<T>: boolean; static; inline;

    /// <summary>Returns True if T is a set type.</summary>
    class function IsSet<T>: boolean; static; inline;

    /// <summary>Returns True if T is a fixed-length or dynamic array.</summary>
    class function IsArray<T>: boolean; static; inline;

    /// <summary>Returns True if T is an array with fixed bounds.</summary>
    class function IsStaticArray<T>: boolean; static; inline;

    /// <summary>Returns True if T is a dynamic array.</summary>
    class function IsDynamicArray<T>: boolean; static; inline;

    /// <summary>Returns True if T is a method pointer type.</summary>
    class function IsMethod<T>: boolean; static; inline;

    /// <summary>Returns True if T is a pointer type.</summary>
    class function IsPointer<T>: boolean; static; inline;

    /// <summary>Returns True if T is a Variant type.</summary>
    class function IsVariant<T>: boolean; static; inline;

    /// <summary>Searches the type and its ancestors for the first match, returning nil if none matches.</summary>
    /// <param name="aType">The starting type, or nil to return no match.</param>
    /// <param name="aPredicate">A required function that returns True for the type to select.</param>
    class function FindType(const aType: TRttiType; const aPredicate: TConstPredicate<TRttiType>): TRttiType; static;

    /// <summary>Finds a public or published parameterless Create constructor, or returns nil if unavailable.</summary>
    /// <param name="aType">The class type whose constructors to search.</param>
    /// <remarks>
    ///   The search stops at the first class that declares Create, even if none of its overloads qualify.
    /// </remarks>
    class function FindConstructor(const aType: TRttiType): TRttiMethod; static;

    { Arrays }

    /// <summary>Returns the element type of a fixed or dynamic array, or None if unavailable.</summary>
    /// <param name="aType">The type information to inspect, or nil if unavailable.</param>
    class function ElementTypeOf(const aType: PTypeInfo): TOption<PTypeInfo>; overload; static;

    /// <summary>Returns the element type of a fixed or dynamic array, or None if unavailable.</summary>
    class function ElementTypeOf<T>: TOption<PTypeInfo>; overload; static; inline;

    { Interfaces }

    /// <summary>Returns the interface GUID, or None if the type is not an interface or its GUID is missing or zero.</summary>
    /// <param name="aType">The type information to inspect, or nil if unavailable.</param>
    class function InterfaceGuidOf(const aType: PTypeInfo): TOption<TGUID>; overload; static;

    /// <summary>Returns the interface GUID, or None if the type is not an interface or its GUID is missing or zero.</summary>
    class function InterfaceGuidOf<T>: TOption<TGUID>; overload; static; inline;

    /// <summary>Checks whether the class supports TService without creating an instance.</summary>
    /// <param name="aClass">The class to inspect. A nil class returns False.</param>
    /// <remarks>TService must have a nonzero GUID for this check to succeed.</remarks>
    class function Implements<TService: IInterface>(const aClass: TClass): boolean; overload; static;

    /// <summary>Checks whether TObjectType supports TService without creating an instance.</summary>
    /// <remarks>TService must have a nonzero GUID for this check to succeed.</remarks>
    class function Implements<TObjectType: class; TService: IInterface>: boolean; overload; static;

    /// <summary>Requests TService from an object and returns None if it is unavailable.</summary>
    /// <param name="aSource">The object to query, or nil to return None.</param>
    /// <remarks>
    ///   TService must have a nonzero GUID. Acquiring and releasing the interface can affect the lifetime of a
    ///   reference-counted object.
    /// </remarks>
    class function Query<TService: IInterface>(const aSource: TObject): TOption<TService>; overload; static;

    /// <summary>Requests TService from an interface and returns None if it is unavailable.</summary>
    /// <param name="aSource">The interface to query, or nil to return None.</param>
    /// <remarks>TService must have a nonzero GUID.</remarks>
    class function Query<TService: IInterface>(const aSource: IInterface): TOption<TService>; overload; static;
  end;

  /// <summary>
  ///   Controls whether conversions require compatible values or also accept alternative representations.
  /// </summary>
  /// <remarks>
  ///   vcmStrict requires compatible values. vcmCoerce also accepts invariant text and permits floating-point
  ///   rounding. Neither mode truncates integers or allows integer overflow.
  /// </remarks>
  TValueConversionMode = (vcmStrict, vcmCoerce);

  /// <summary>Converts between TValue and Variant and prepares arguments for method calls through RTTI.</summary>
  /// <remarks>
  ///   Date and time conversions preserve the supplied time zone convention. No local time conversion is
  ///   applied.
  /// </remarks>
  TValueInterop = record
  public
    /// <summary>Converts a supported TValue to a Variant, returning None if conversion fails.</summary>
    /// <param name="aValue">The value to encode. Objects must support an interface.</param>
    /// <remarks>
    ///   Static arrays, Comp, arbitrary records and sets larger than eight bytes are unsupported. An interface
    ///   held by the result can keep an object alive.
    /// </remarks>
    class function ToVariant(const aValue: TValue): TOption<Variant>; static;

    /// <summary>Converts a Variant to the exact requested Delphi type, returning None if conversion fails.</summary>
    /// <param name="aValue">The Variant to convert.</param>
    /// <param name="aDestType">Type information for the required result, or nil to return None.</param>
    /// <param name="aMode">Defaults to vcmStrict. Use vcmCoerce to accept alternative representations.</param>
    /// <remarks>
    ///   A Variant destination preserves Null and Empty. Only one-dimensional Variant arrays can be decoded, with
    ///   nested arrays supplied as elements.
    /// </remarks>
    class function ToValue(
      const aValue: Variant;
      const aDestType: PTypeInfo;
      const aMode: TValueConversionMode = vcmStrict): TOption<TValue>; overload; static;

    /// <summary>Converts a Variant to the exact requested Delphi type, returning None if conversion fails.</summary>
    /// <param name="aValue">The Variant to convert.</param>
    /// <param name="aDestType">The requested result type, or nil to return None.</param>
    /// <param name="aMode">Defaults to vcmStrict. Use vcmCoerce to accept alternative representations.</param>
    /// <remarks>
    ///   A Variant destination preserves Null and Empty. Only one-dimensional Variant arrays can be decoded, with
    ///   nested arrays supplied as elements.
    /// </remarks>
    class function ToValue(
      const aValue: Variant;
      const aDestType: TRttiType;
      const aMode: TValueConversionMode = vcmStrict): TOption<TValue>; overload; static;

    /// <summary>
    ///   Prepares arguments for a method call, returning None if the counts differ or any conversion fails.
    /// </summary>
    /// <param name="aParams">
    ///   The method parameters in declaration order. Var, out and open-array parameters are unsupported.
    /// </param>
    /// <param name="aArgs">One input value for each parameter, in the same order.</param>
    /// <param name="aMode">Defaults to vcmStrict. Use vcmCoerce to accept alternative representations.</param>
    class function ToArgs(
      const aParams: TArray<TRttiParameter>;
      const aArgs: TArray<Variant>;
      const aMode: TValueConversionMode = vcmStrict): TOption<TArray<TValue>>; static;

    /// <summary>Returns the Delphi type of a supported scalar Variant, or nil if no type can be determined.</summary>
    /// <param name="aValue">The Variant to inspect without converting its contents.</param>
    class function TypeInfoOf(const aValue: Variant): PTypeInfo; static;

    /// <summary>Formats a scalar value as locale-independent text, returning None for unsupported values.</summary>
    /// <param name="aValue">The value to format. Enumeration values use their declared names.</param>
    class function ToText(const aValue: TValue): TOption<string>; static;
  end;

implementation

uses
  System.Math,
  Aptus.Conversions;

type
  // A signed magnitude avoids overflowing Int64 when a Variant contains a large UInt64.
  TIntegerValue = record
    Negative: boolean;
    Magnitude: UInt64;
  end;

const
  SignedLimit = UInt64($8000000000000000);

{$region 'Helpers'}

{----------------------------------------------------------------------------------------------------------------------}
function FromSigned(const aValue: Int64): TIntegerValue;
begin
  Result.Negative := aValue < 0;

  if Result.Negative then
    Result.Magnitude := UInt64(-(aValue + 1)) + 1
  else
    Result.Magnitude := UInt64(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TrySigned(const aValue: TIntegerValue; out aResult: Int64): boolean;
begin
  if aValue.Negative then
  begin
    if aValue.Magnitude > SignedLimit then exit(false);
    if aValue.Magnitude = SignedLimit then
      aResult := Low(Int64)
    else
      aResult := -Int64(aValue.Magnitude);
  end
  else
  begin
    if aValue.Magnitude >= SignedLimit then exit(false);
    aResult := Int64(aValue.Magnitude);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function VariantKind(const aValue: Variant): TVarType; inline;
begin
  Result := VarType(aValue) and varTypeMask;
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsStringVariant(const aValue: Variant): boolean;
begin
  case VariantKind(aValue) of
    varOleStr, varString, varUString: Result := true;
  else
    Result := false;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsUnsigned64(const aType: PTypeInfo): boolean;
begin
  var data := GetTypeData(aType);
  Result := (aType = TypeInfo(UInt64)) or
            ((data^.MinInt64Value = 0) and (data^.MaxInt64Value = -1));
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsBooleanType(const aType: PTypeInfo): boolean;
begin
  Result := (aType = TypeInfo(Boolean)) or (aType = TypeInfo(ByteBool)) or
            (aType = TypeInfo(WordBool)) or (aType = TypeInfo(LongBool));

  if not Result and (aType^.Kind = tkEnumeration) then
  begin
    var base := GetTypeData(aType)^.BaseType;
    if base <> nil then
      Result := (base^ = TypeInfo(Boolean)) or (base^ = TypeInfo(ByteBool)) or
                (base^ = TypeInfo(WordBool)) or (base^ = TypeInfo(LongBool));
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsFinite(const aValue: Extended): boolean; inline;
begin
  Result := not (IsNan(aValue) or IsInfinite(aValue));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryReadInteger(
  const aValue: Variant;
  const aMode: TValueConversionMode;
  out aResult: TIntegerValue): boolean;
var
  signed: Int64;
  unsigned: UInt64;
  realValue: Double;
  money: Currency;
  scaled: Int64;
begin
  aResult := Default(TIntegerValue);

  case VariantKind(aValue) of
    varShortInt, varSmallint, varInteger, varInt64:
      begin
        signed := aValue;
        aResult := FromSigned(signed);
        exit(true);
      end;

    varByte, varWord, varLongWord, varUInt64:
      begin
        unsigned := aValue;
        aResult.Magnitude := unsigned;
        exit(true);
      end;
  end;

  if aMode <> vcmCoerce then exit(false);

  case VariantKind(aValue) of
    varOleStr, varString, varUString:
      begin
        var text := Trim(VarToStr(aValue));

        if TConvert.ToInt64(text).TryGetValue(signed) then
          aResult := FromSigned(signed)
        else if TConvert.ToUInt64(text).TryGetValue(unsigned) then
          aResult.Magnitude := unsigned
        else
          exit(false);
      end;

    varCurrency:
      begin
        money := aValue;
        Move(money, scaled, SizeOf(scaled));
        if scaled mod 10000 <> 0 then exit(false);
        aResult := FromSigned(scaled div 10000);
      end;

    varSingle, varDouble:
      begin
        realValue := aValue;
        if not IsFinite(realValue) then exit(false);
        if Frac(realValue) <> 0 then exit(false);
        if (realValue < -9223372036854775808.0) or
           (realValue >= 18446744073709551616.0) then exit(false);

        if realValue >= 9223372036854775808.0 then
          aResult.Magnitude := SignedLimit + UInt64(Trunc(realValue - 9223372036854775808.0))
        else
          aResult := FromSigned(Trunc(realValue));
      end;
  else
    exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeInteger(
  const aValue: TIntegerValue;
  const aType: PTypeInfo;
  out aResult: TValue): boolean;
var
  signed: Int64;
  unsigned: UInt64;
  sb: ShortInt;
  ub: Byte;
  sw: SmallInt;
  uw: Word;
  sl: Integer;
  ul: Cardinal;
begin
  var data := GetTypeData(aType);

  if aType^.Kind = tkInt64 then
  begin
    if IsUnsigned64(aType) then
    begin
      if aValue.Negative then exit(false);
      unsigned := aValue.Magnitude;
      TValue.Make(@unsigned, aType, aResult);
    end
    else
    begin
      if not TrySigned(aValue, signed) then exit(false);
      if (signed < data^.MinInt64Value) or (signed > data^.MaxInt64Value) then exit(false);
      TValue.Make(@signed, aType, aResult);
    end;

    exit(true);
  end;

  if not TrySigned(aValue, signed) then exit(false);

  // The RTTI bounds of unsigned 32-bit types are stored in signed 32-bit fields.
  if data^.OrdType = otULong then
  begin
    if (signed < 0) or (signed > High(Cardinal)) then exit(false);
    if (signed < Int64(Cardinal(data^.MinValue))) or
       (signed > Int64(Cardinal(data^.MaxValue))) then exit(false);
  end
  else if (signed < data^.MinValue) or (signed > data^.MaxValue) then
    exit(false);

  case data^.OrdType of
    otSByte: begin sb := ShortInt(signed); TValue.Make(@sb, aType, aResult); end;
    otUByte: begin ub := Byte(signed); TValue.Make(@ub, aType, aResult); end;
    otSWord: begin sw := SmallInt(signed); TValue.Make(@sw, aType, aResult); end;
    otUWord: begin uw := Word(signed); TValue.Make(@uw, aType, aResult); end;
    otSLong: begin sl := Integer(signed); TValue.Make(@sl, aType, aResult); end;
    otULong: begin ul := Cardinal(signed); TValue.Make(@ul, aType, aResult); end;
  else
    exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeBoolean(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode; out aResult: TValue): boolean;
var
  flag: Boolean;
  number: TIntegerValue;
  sb: Byte;
  sw: Word;
  sl: Cardinal;
begin
  if VariantKind(aValue) = varBoolean then
    flag := aValue
  else if aMode = vcmCoerce then
  begin
    if IsStringVariant(aValue) then
    begin
      if not TConvert.ToBool(VarToStr(aValue)).TryGetValue(flag) then exit(false);
    end
    else
    begin
      if not TryReadInteger(aValue, vcmStrict, number) then exit(false);
      if number.Magnitude > 1 then exit(false);
      flag := number.Magnitude <> 0;
    end;
  end
  else
    exit(false);

  case GetTypeData(aType)^.OrdType of
    otSByte, otUByte: begin sb := Ord(flag); TValue.Make(@sb, aType, aResult); end;
    otSWord, otUWord: begin sw := Ord(flag); TValue.Make(@sw, aType, aResult); end;
    otSLong, otULong: begin sl := Ord(flag); TValue.Make(@sl, aType, aResult); end;
  else
    exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function FitsPrecision(const aValue: UInt64; const aBits: integer): boolean;
begin
  if aBits >= 64 then exit(true);

  var n := aValue;
  var limit := UInt64(1) shl aBits;

  while n > limit do
  begin
    if (n and 1) <> 0 then exit(false);
    n := n shr 1;
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryReadReal(
  const aValue: Variant;
  const aMode: TValueConversionMode;
  out aResult: Extended;
  out aInteger: TIntegerValue;
  out aIsInteger: boolean): boolean;
var
  d: Double;
  s: Single;
  c: Currency;
begin
  aIsInteger := TryReadInteger(aValue, vcmStrict, aInteger);

  if aIsInteger then
  begin
    aResult := aInteger.Magnitude;
    if aInteger.Negative then aResult := -aResult;
    exit(true);
  end;

  case VariantKind(aValue) of
    varSingle: begin s := aValue; aResult := s; end;
    varDouble: begin d := aValue; aResult := d; end;
    varCurrency: begin c := aValue; aResult := c; end;
    varOleStr, varString, varUString:
      begin
        if aMode <> vcmCoerce then exit(false);
        if not TryStrToFloat(Trim(VarToStr(aValue)), aResult, TFormatSettings.Invariant) then exit(false);
      end;
  else
    exit(false);
  end;

  Result := IsFinite(aResult);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeCurrency(
  const aValue: Variant;
  const aMode: TValueConversionMode;
  const aType: PTypeInfo;
  out aResult: TValue): boolean;
var
  c: Currency;
  scaled, signed: Int64;
  number: TIntegerValue;
  d: Double;
  s: Single;
begin
  if VariantKind(aValue) = varCurrency then
    c := aValue
  else if TryReadInteger(aValue, vcmStrict, number) then
  begin
    if not TrySigned(number, signed) then exit(false);
    if (signed < Low(Int64) div 10000) or (signed > High(Int64) div 10000) then exit(false);
    scaled := signed * 10000;
    Move(scaled, c, SizeOf(c));
  end
  else if IsStringVariant(aValue) then
  begin
    if aMode <> vcmCoerce then exit(false);
    if not TConvert.ToCurrency(VarToStr(aValue)).TryGetValue(c) then exit(false);
  end
  else
    case VariantKind(aValue) of
      varSingle:
        begin
          s := aValue;
          if not IsFinite(s) then exit(false);
          if (s < -922337203685477.5808) or (s >= 922337203685477.5808) then exit(false);
          c := s;
          if (aMode = vcmStrict) and (Single(c) <> s) then exit(false);
        end;
      varDouble:
        begin
          d := aValue;
          if not IsFinite(d) then exit(false);
          if (d < -922337203685477.5808) or (d >= 922337203685477.5808) then exit(false);
          c := d;
          if (aMode = vcmStrict) and (Double(c) <> d) then exit(false);
        end;
    else
      exit(false);
    end;

  TValue.Make(@c, aType, aResult);
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeReal(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode;
  out aResult: TValue): boolean;
var
  realValue: Extended;
  number: TIntegerValue;
  isInteger: boolean;
  s: Single;
  d: Double;
  c: Currency;
  bits: integer;
begin
  var data := GetTypeData(aType);

  if data^.FloatType = ftCurr then
    exit(TryMakeCurrency(aValue, aMode, aType, aResult));

  if not TryReadReal(aValue, aMode, realValue, number, isInteger) then exit(false);

  case data^.FloatType of
    ftSingle: bits := 24;
    ftDouble: bits := 53;
    ftExtended:
      if SizeOf(Extended) > SizeOf(Double) then bits := 64 else bits := 53;
  else
    exit(false); // Comp is not part of the initial transport contract.
  end;

  if (aMode = vcmStrict) and isInteger then
    if not FitsPrecision(number.Magnitude, bits) then exit(false);

  case data^.FloatType of
    ftSingle:
      begin
        s := realValue;
        if not IsFinite(s) then exit(false);
        if (aMode = vcmStrict) and (Extended(s) <> realValue) then exit(false);
        TValue.Make(@s, aType, aResult);
      end;
    ftDouble:
      begin
        d := realValue;
        if not IsFinite(d) then exit(false);
        if (aMode = vcmStrict) and (Extended(d) <> realValue) then exit(false);
        TValue.Make(@d, aType, aResult);
      end;
    ftExtended:
      TValue.Make(@realValue, aType, aResult);
  end;

  // Currency must also round-trip in its original representation.
  if (aMode = vcmStrict) and (VariantKind(aValue) = varCurrency) then
  begin
    c := aValue;
    if Currency(aResult.AsExtended) <> c then exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsDateType(const aType: PTypeInfo): boolean; inline;
begin
  Result := (aType = TypeInfo(TDateTime)) or (aType = TypeInfo(TDate)) or
            (aType = TypeInfo(TTime));
end;

{----------------------------------------------------------------------------------------------------------------------}
function IsValidDate(const aValue: TDateTime; const aType: PTypeInfo): boolean;
begin
  if not IsFinite(aValue) then exit(false);
  if (aValue <= EncodeDate(1, 1, 1) - 1) or
     (aValue >= EncodeDate(9999, 12, 31) + 1) then exit(false);

  if aType = TypeInfo(TDate) then
    exit(Frac(aValue) = 0);

  if aType = TypeInfo(TTime) then
    exit((aValue >= 0) and (aValue < 1));

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeDate(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode;
  out aResult: TValue): boolean;
var
  dt: TDateTime;
  date: TDate;
  time: TTime;
begin
  if VariantKind(aValue) = varDate then
    dt := VarToDateTime(aValue)
  else if (aMode = vcmCoerce) and IsStringVariant(aValue) then
  begin
    var text := VarToStr(aValue);

    if aType = TypeInfo(TDate) then
    begin
      if not TConvert.ToDate(text).TryGetValue(date) then exit(false);
      dt := date;
    end
    else if aType = TypeInfo(TTime) then
    begin
      if not TConvert.ToTime(text).TryGetValue(time) then exit(false);
      dt := time;
    end
    else if not TConvert.ToDateTime(text).TryGetValue(dt) then
      exit(false);
  end
  else
    exit(false);

  if not IsValidDate(dt, aType) then exit(false);

  TValue.Make(@dt, aType, aResult);
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryReadText(
  const aValue: Variant;
  const aMode: TValueConversionMode;
  out aResult: string): boolean;
var
  signed: Int64;
  unsigned: UInt64;
  d: Double;
  s: Single;
  c: Currency;
  b: boolean;
  dt: TDateTime;
begin
  if IsStringVariant(aValue) then
  begin
    aResult := VarToStr(aValue);
    exit(true);
  end;

  if aMode <> vcmCoerce then exit(false);

  case VariantKind(aValue) of
    varShortInt, varSmallint, varInteger, varInt64:
      begin signed := aValue; aResult := TConvert.ToStr(signed); end;
    varByte, varWord, varLongWord, varUInt64:
      begin unsigned := aValue; aResult := TConvert.ToStr(unsigned); end;
    varSingle:
      begin s := aValue; if not IsFinite(s) then exit(false); aResult := TConvert.ToStr(s); end;
    varDouble:
      begin d := aValue; if not IsFinite(d) then exit(false); aResult := TConvert.ToStr(d); end;
    varCurrency:
      begin c := aValue; aResult := TConvert.ToStr(c); end;
    varBoolean:
      begin b := aValue; aResult := TConvert.ToStr(b); end;
    varDate:
      begin dt := VarToDateTime(aValue); aResult := TConvert.DateTimeToStr(dt); end;
  else
    exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeText(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode; out aResult: TValue): boolean;
var
  text: string;
  wide: WideString;
  ansi: RawByteString;
  short: ShortString;
  wc: WideChar;
  ac: AnsiChar;
begin
  if not TryReadText(aValue, aMode, text) then exit(false);

  case aType^.Kind of
    tkUString:
      TValue.Make(@text, aType, aResult);

    tkWString:
      begin wide := WideString(text); TValue.Make(@wide, aType, aResult); end;

    tkLString:
      begin
        var codePage := GetTypeData(aType)^.CodePage;
        // RawByteString has no fixed encoding. Choose UTF-8 for newly created values.
        if codePage = $FFFF then codePage := 65001;
        ansi := UTF8String(text);
        SetCodePage(ansi, codePage, true);
        if string(ansi) <> text then exit(false);
        TValue.Make(@ansi, aType, aResult);
      end;

    tkString:
      begin
        ansi := AnsiString(text);
        if string(ansi) <> text then exit(false);
        if Length(ansi) > GetTypeData(aType)^.MaxLength then exit(false);
        short := ShortString(ansi);
        TValue.Make(@short, aType, aResult);
      end;

    tkWChar:
      begin
        if Length(text) <> 1 then exit(false);
        wc := text[1];
        TValue.Make(@wc, aType, aResult);
      end;

    tkChar:
      begin
        if Length(text) <> 1 then exit(false);
        ansi := AnsiString(text);
        if (Length(ansi) <> 1) or (string(ansi) <> text) then exit(false);
        ac := ansi[1];
        TValue.Make(@ac, aType, aResult);
      end;
  else
    exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TrySetLayout(const aType: PTypeInfo; out aSize: integer; out aAllowed: UInt64): boolean;
begin
  var data := GetTypeData(aType);
  if data^.CompType = nil then exit(false);
  if data^.CompType^ = nil then exit(false);

  var element := GetTypeData(data^.CompType^);
  var lo := element^.MinValue;
  var hi := element^.MaxValue;

  if (lo < 0) or (hi > 255) or (hi < lo) then exit(false);

  var context := TRttiContext.Create;
  try
    var rttiType := context.GetType(aType);
    if rttiType = nil then exit(false);
    aSize := rttiType.TypeSize;
  finally
    context.Free;
  end;

  // Set storage starts at the byte containing the lowest ordinal, not at its lowest bit.
  if (aSize < (hi div 8) - (lo div 8) + 1) or (aSize > SizeOf(UInt64)) then exit(false);

  aAllowed := 0;
  for var i := lo to hi do
    aAllowed := aAllowed or (UInt64(1) shl (i - (lo div 8) * 8));

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryMakeSet(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode;
  out aResult: TValue): boolean;
var
  size: integer;
  allowed, mask: UInt64;
  signed: Int64;
  number: TIntegerValue;
begin
  if not TrySetLayout(aType, size, allowed) then exit(false);
  if not TryReadInteger(aValue, aMode, number) then exit(false);

  if number.Negative then
  begin
    if not TrySigned(number, signed) then exit(false);
    Move(signed, mask, SizeOf(mask));
  end
  else
    mask := number.Magnitude;

  if (mask and not allowed) <> 0 then exit(false);

  TValue.Make(@mask, aType, aResult);
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryEncode(const aValue: TValue; out aResult: Variant): boolean; forward;

{----------------------------------------------------------------------------------------------------------------------}
function TryDecode(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode;
  out aResult: TValue): boolean; forward;

{----------------------------------------------------------------------------------------------------------------------}
function TryEncodeArray(const aValue: TValue; out aResult: Variant): boolean;
var
  elementType: PTypeInfo;
  item, values: Variant;
  kind: TVarType;
begin
  if not TReflection.ElementTypeOf(aValue.TypeInfo).TryGetValue(elementType) then exit(false);

  var count := aValue.GetArrayLength;

  if elementType = TypeInfo(Byte) then kind := varByte else kind := varVariant;

  if count = 0 then
  begin
    // RTLs differ in their handling of zero-length Variant arrays.
    try
      values := VarArrayCreate([0, -1], kind);
    except
      on E: EVariantError do
      begin
        values := VarArrayCreate([0, 0], kind);
        VarArrayRedim(values, -1);
      end;
    end;
  end
  else
    values := VarArrayCreate([0, Pred(count)], kind);

  for var i := 0 to Pred(count) do
  begin
    if not TryEncode(aValue.GetArrayElement(i), item) then exit(false);
    values[i] := item;
  end;

  aResult := values;
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryDecodeArray(
  const aValue: Variant;
  const aType: PTypeInfo;
  const aMode: TValueConversionMode;
  out aResult: TValue): boolean;
var
  elementType: PTypeInfo;
  items: TArray<TValue>;
  nilArray: Pointer;
begin
  if not VarIsArray(aValue) then exit(false);
  if VarArrayDimCount(aValue) <> 1 then exit(false);
  if not TReflection.ElementTypeOf(aType).TryGetValue(elementType) then exit(false);

  var lo := VarArrayLowBound(aValue, 1);
  var hi := VarArrayHighBound(aValue, 1);
  var count := Int64(hi) - lo + 1;

  if (count < 0) or (count > High(Integer)) then exit(false);

  if count = 0 then
  begin
    nilArray := nil;
    TValue.Make(@nilArray, aType, aResult);
    exit(true);
  end;

  SetLength(items, Integer(count));

  for var i := 0 to High(items) do
  begin
    if not TryDecode(aValue[lo + i], elementType, aMode, items[i]) then exit(false);
    if items[i].TypeInfo <> elementType then exit(false);
  end;

  aResult := TValue.FromArray(aType, items);
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryEncodeInterface(const aSource: IInterface; out aResult: Variant): boolean;
{$IFDEF MSWINDOWS}
var
  dispatch: IDispatch;
{$ENDIF}
begin
  if aSource = nil then
    aResult := Null
{$IFDEF MSWINDOWS}
  else if Supports(aSource, IDispatch, dispatch) then
    aResult := dispatch
{$ENDIF}
  else
    aResult := IUnknown(aSource);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryDecodeInterface(const aValue: Variant; const aType: PTypeInfo; out aResult: TValue): boolean;
var
  source, target: IInterface;
  guid: TGUID;
begin
  if not TReflection.InterfaceGuidOf(aType).TryGetValue(guid) then exit(false);

  case VariantKind(aValue) of
    varUnknown: source := IUnknown(aValue);
{$IFDEF MSWINDOWS}
    varDispatch: source := IDispatch(aValue);
{$ENDIF}
  else
    exit(false);
  end;

  if source = nil then
    target := nil
  else if not Supports(source, guid, target) then
    exit(false);

  // target holds the requested interface pointer, not merely the source's IUnknown pointer.
  TValue.Make(@target, aType, aResult);
  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryEncode(const aValue: TValue; out aResult: Variant): boolean;
var
  mask: UInt64;
  allowed: UInt64;
  size: integer;
  signed: Int64;
  d: Double;
  e: Extended;
  c: Currency;
  obj: TObject;
  intf: IInterface;
  guid: TGUID;
begin
  var info := aValue.TypeInfo;

  if info = nil then
  begin
    aResult := Unassigned;
    exit(true);
  end;

  case info^.Kind of
    tkVariant:
      begin
        aResult := aValue.AsVariant;
        if (VarType(aResult) and varByRef) <> 0 then exit(false);
      end;

    tkUString, tkWString, tkLString, tkString:
      aResult := aValue.ToString;

    tkChar:  aResult := string(AnsiChar(aValue.AsOrdinal));
    tkWChar: aResult := string(WideChar(aValue.AsOrdinal));

    tkInteger:
      if GetTypeData(info)^.OrdType = otULong then
        aResult := aValue.AsUInt64
      else
        aResult := aValue.AsOrdinal;

    tkInt64:
      if IsUnsigned64(info) then
        aResult := aValue.AsUInt64
      else
        aResult := aValue.AsInt64;

    tkEnumeration:
      if IsBooleanType(info) then
        aResult := aValue.AsOrdinal <> 0
      else
        aResult := aValue.AsOrdinal;

    tkSet:
      begin
        if not TrySetLayout(info, size, allowed) then exit(false);
        if aValue.DataSize <> size then exit(false);

        mask := 0;
        var raw := aValue.GetReferenceToRawData;
        if raw = nil then exit(false);
        Move(raw^, mask, size);
        if (mask and not allowed) <> 0 then exit(false);
        Move(mask, signed, SizeOf(signed));
        aResult := signed;
      end;

    tkFloat:
      begin
        if IsDateType(info) then
        begin
          d := aValue.AsExtended;
          if not IsValidDate(d, info) then exit(false);
          aResult := VarFromDateTime(d);
        end
        else
          case GetTypeData(info)^.FloatType of
            ftCurr:
              begin
                if info = TypeInfo(Currency) then
                  c := aValue.AsType<Currency>
                else
                begin
                  var raw := aValue.GetReferenceToRawData;
                  if raw = nil then exit(false);
                  if aValue.DataSize <> SizeOf(c) then exit(false);
                  Move(raw^, c, SizeOf(c));
                end;
                aResult := c;
              end;
            ftSingle:
              begin
                e := aValue.AsExtended;
                if not IsFinite(e) then exit(false);
                aResult := VarAsType(Double(e), varSingle);
              end;
            ftDouble, ftExtended:
              begin
                e := aValue.AsExtended;
                if not IsFinite(e) then exit(false);
                d := e;
                if not IsFinite(d) then exit(false);
                if Extended(d) <> e then exit(false);
                aResult := d;
              end;
          else
            exit(false);
          end;
      end;

    tkInterface:
      exit(TryEncodeInterface(aValue.AsInterface, aResult));

    tkClass:
      begin
        obj := aValue.AsObject;

        if obj = nil then
          aResult := Null
        else
        begin
          if not Supports(obj, IInterface, intf) then exit(false);
          exit(TryEncodeInterface(intf, aResult));
        end;
      end;

    tkDynArray:
      exit(TryEncodeArray(aValue, aResult));

    tkRecord:
      begin
        if info <> TypeInfo(TGUID) then exit(false);
        guid := aValue.AsType<TGUID>;
        aResult := TConvert.ToStr(guid);
      end;
  else
    exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TryDecode(const aValue: Variant; const aType: PTypeInfo;
  const aMode: TValueConversionMode; out aResult: TValue): boolean;
var
  number: TIntegerValue;
  ordinal: integer;
  guid: TGUID;
  value: Variant;
  nilRef: Pointer;
begin
  if aType = nil then exit(false);
  if (VarType(aValue) and varByRef) <> 0 then exit(false);

  if aType^.Kind = tkVariant then
  begin
    value := aValue;
    TValue.Make(@value, aType, aResult);
    exit(true);
  end;

  // Null and Empty are not silently converted to zero, false or an empty string.
  if VarIsNull(aValue) or VarIsEmpty(aValue) then
  begin
    if not (aType^.Kind in [tkClass, tkInterface]) then exit(false);
    nilRef := nil;
    TValue.Make(@nilRef, aType, aResult);
    exit(true);
  end;

  if VarIsArray(aValue) then
  begin
    if aType^.Kind <> tkDynArray then exit(false);
    exit(TryDecodeArray(aValue, aType, aMode, aResult));
  end;

  case aType^.Kind of
    tkUString, tkWString, tkLString, tkString, tkChar, tkWChar:
      exit(TryMakeText(aValue, aType, aMode, aResult));

    tkInteger, tkInt64:
      begin
        if not TryReadInteger(aValue, aMode, number) then exit(false);
        exit(TryMakeInteger(number, aType, aResult));
      end;

    tkEnumeration:
      begin
        if IsBooleanType(aType) then exit(TryMakeBoolean(aValue, aType, aMode, aResult));

        if IsStringVariant(aValue) then
        begin
          ordinal := GetEnumValue(aType, VarToStr(aValue));
          if ordinal >= 0 then
            exit(TryMakeInteger(FromSigned(ordinal), aType, aResult));
        end;

        if not TryReadInteger(aValue, aMode, number) then exit(false);
        exit(TryMakeInteger(number, aType, aResult));
      end;

    tkFloat:
      if IsDateType(aType) then
        exit(TryMakeDate(aValue, aType, aMode, aResult))
      else
        exit(TryMakeReal(aValue, aType, aMode, aResult));

    tkSet:
      exit(TryMakeSet(aValue, aType, aMode, aResult));

    tkInterface:
      exit(TryDecodeInterface(aValue, aType, aResult));

    tkRecord:
      begin
        if aType <> TypeInfo(TGUID) then exit(false);
        if not IsStringVariant(aValue) then exit(false);
        if not TConvert.ToGuid(VarToStr(aValue)).TryGetValue(guid) then exit(false);
        TValue.Make(@guid, aType, aResult);
        exit(true);
      end;
  end;

  Result := false;
end;

{$endregion}

{$region 'TValueInterop'}

{----------------------------------------------------------------------------------------------------------------------}
class function TValueInterop.ToVariant(const aValue: TValue): TOption<Variant>;
var
  value: Variant;
begin
  Result := TOption<Variant>.None;

  try
    if TryEncode(aValue, value) then
      Result := TOption<Variant>.Some(value);
  except
    on E: EVariantError do exit;
    on E: EConvertError do exit;
    on E: EInvalidCast do exit;
    on E: ERangeError do exit;
    on E: EIntOverflow do exit;
    on E: EMathError do exit;
    on E: EArgumentException do exit;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TValueInterop.TypeInfoOf(const aValue: Variant): PTypeInfo;
begin
  case VarType(aValue) of
    varShortInt: Result := TypeInfo(ShortInt);
    varByte:     Result := TypeInfo(Byte);
    varSmallint: Result := TypeInfo(SmallInt);
    varWord:     Result := TypeInfo(Word);
    varInteger:  Result := TypeInfo(integer);
    varLongWord: Result := TypeInfo(Cardinal);
    varInt64:    Result := TypeInfo(Int64);
    varUInt64:   Result := TypeInfo(UInt64);

    varSingle:   Result := TypeInfo(Single);
    varDouble:   Result := TypeInfo(Double);
    varCurrency: Result := TypeInfo(Currency);

    varBoolean:  Result := TypeInfo(boolean);
    varDate:     Result := TypeInfo(TDateTime);

    varString:   Result := TypeInfo(AnsiString);
    varOleStr:   Result := TypeInfo(WideString);
    varUString:  Result := TypeInfo(string);
  else
    Result := nil;
  end;
end;
{----------------------------------------------------------------------------------------------------------------------}
class function TValueInterop.ToText(const aValue: TValue): TOption<string>;
begin
  Result := TOption<string>.None;

  var info := aValue.TypeInfo;

  if not Assigned(info) then exit;

  case info^.Kind of
    tkString, tkLString, tkWString, tkUString,
    tkChar, tkWChar,
    tkInteger, tkInt64:
      ;

    tkEnumeration:
      if not TReflection.IsBoolean(info) then
      begin
        var ordinal := aValue.AsOrdinal;
        var data := GetTypeData(info);

        if (ordinal < data^.MinValue) or
           (ordinal > data^.MaxValue) then exit;

        var text := GetEnumName(info, integer(ordinal));

        if text <> '' then
          Result := TOption<string>.Some(text);

        exit;
      end;

    tkFloat:
      if IsDateType(info) then
      begin
        try
          var dt: TDateTime := aValue.AsExtended;

          if not IsValidDate(dt, info) then exit;

          var text: string;

          if info = TypeInfo(TDate) then
            text := TConvert.DateToStr(dt)
          else if info = TypeInfo(TTime) then
            text := TConvert.TimeToStr(dt)
          else
            text := TConvert.DateTimeToStr(dt);

          Result := TOption<string>.Some(text);
        except
          on e: EArgumentException do exit;
          on e: EConvertError do exit;
          on e: ERangeError do exit;
          on e: EIntOverflow do exit;
          on e: EMathError do exit;
        end;

        exit;
      end;
    tkRecord:
      if info <> TypeInfo(TGUID) then exit;
  else
    exit;
  end;

  var encoded := ToVariant(aValue);

  var data: Variant;

  if not encoded.TryGetValue(data) then exit;

  var converted := ToValue(data, TypeInfo(string), vcmCoerce);

  var value: TValue;

  if converted.TryGetValue(value) then
    Result := TOption<string>.Some(value.AsString);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TValueInterop.ToValue(
  const aValue: Variant;
  const aDestType: PTypeInfo;
  const aMode: TValueConversionMode): TOption<TValue>;
var
  value: TValue;
begin
  Result := TOption<TValue>.None;

  try
    if TryDecode(aValue, aDestType, aMode, value) then
      if value.TypeInfo = aDestType then
        Result := TOption<TValue>.Some(value);
  except
    on E: EVariantError do exit;
    on E: EConvertError do exit;
    on E: EInvalidCast do exit;
    on E: ERangeError do exit;
    on E: EIntOverflow do exit;
    on E: EMathError do exit;
    on E: EArgumentException do exit;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TValueInterop.ToValue(
  const aValue: Variant;
  const aDestType: TRttiType;
  const aMode: TValueConversionMode): TOption<TValue>;
begin
  if aDestType = nil then exit(TOption<TValue>.None);

  Result := ToValue(aValue, aDestType.Handle, aMode);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TValueInterop.ToArgs(
  const aParams: TArray<TRttiParameter>;
  const aArgs: TArray<Variant>;
  const aMode: TValueConversionMode): TOption<TArray<TValue>>;
begin
  Result := TOption<TArray<TValue>>.None;

  if Length(aParams) <> Length(aArgs) then exit;

  var values: TArray<TValue>;
  SetLength(values, Length(aParams));

  for var i := 0 to High(aParams) do
  begin
    var param := aParams[i];
    if param = nil then exit;
    if param.ParamType = nil then exit;
    if param.Flags * [pfVar, pfOut, pfArray] <> [] then exit;

    if not ToValue(aArgs[i], param.ParamType, aMode).TryGetValue(values[i]) then exit;
  end;

  Result := TOption<TArray<TValue>>.Some(values);
end;

{$endregion}

{$region 'Type metadata'}

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.KindOf(const aType: PTypeInfo): TTypeKind;
begin
  if aType = nil then
    Result := tkUnknown
  else
    Result := aType^.Kind;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.KindOf<T>: TTypeKind;
begin
  Result := KindOf(TypeInfo(T));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.NameOf(const aType: PTypeInfo): string;
begin
  if aType = nil then
    Result := ''
  else
    Result := GetTypeName(aType);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.NameOf<T>: string;
begin
  Result := NameOf(TypeInfo(T));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.QualifiedNameOf(const aType: PTypeInfo): string;
begin
  if aType = nil then exit('');

  var context := TRttiContext.Create;

  try
    var rttiType := context.GetType(aType);

    if rttiType <> nil then
    begin
      Result := rttiType.QualifiedName;

      if Result <> '' then exit;
    end;

    Result := NameOf(aType);
  finally
    context.Free;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.QualifiedNameOf<T>: string;
begin
  Result := QualifiedNameOf(TypeInfo(T));
end;

{$endregion}

{$region 'Type classification'}

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsClass<T>: boolean;
begin
  Result := KindOf<T> = tkClass;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsClassRef<T>: boolean;
begin
  Result := KindOf<T> = tkClassRef;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsInterface<T>: boolean;
begin
  Result := KindOf<T> = tkInterface;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsRecord<T>: boolean;
begin
  Result := KindOf<T> = tkRecord;

  {$IF DECLARED(tkMRecord)}
  Result := Result or (KindOf<T> = tkMRecord);
  {$IFEND}
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsOrdinal<T>: boolean;
begin
  Result := KindOf<T> in [tkInteger, tkInt64, tkEnumeration, tkChar, tkWChar];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsBoolean(const aType: PTypeInfo): boolean;
begin
  if not Assigned(aType) then
    exit(false);

  Result := IsBooleanType(aType);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsFloat<T>: boolean;
begin
  Result := KindOf<T> = tkFloat;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsString<T>: boolean;
begin
  Result := KindOf<T> in [tkString, tkLString, tkWString, tkUString];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsCharacter<T>: boolean;
begin
  Result := KindOf<T> in [tkChar, tkWChar];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsSet<T>: boolean;
begin
  Result := KindOf<T> = tkSet;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsArray<T>: boolean;
begin
  Result := KindOf<T> in [tkArray, tkDynArray];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsStaticArray<T>: boolean;
begin
  Result := KindOf<T> = tkArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsDynamicArray<T>: boolean;
begin
  Result := KindOf<T> = tkDynArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsMethod<T>: boolean;
begin
  Result := KindOf<T> = tkMethod;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsPointer<T>: boolean;
begin
  Result := KindOf<T> = tkPointer;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.IsVariant<T>: boolean;
begin
  Result := KindOf<T> = tkVariant;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.FindType(const aType: TRttiType; const aPredicate: TConstPredicate<TRttiType>): TRttiType;
begin
  Result := aType;

  while Assigned(Result) do
  begin
    if aPredicate(Result) then exit;

    Result := Result.BaseType;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.FindConstructor(const aType: TRttiType): TRttiMethod;
begin
  Result := nil;

  if not (aType is TRttiInstanceType) then exit;

  var current := aType;

  while Assigned(current) do
  begin
    var found := false;

    for var method in current.GetDeclaredMethods do
    begin
      if not method.IsConstructor then continue;
      if not SameText(method.Name, 'Create') then continue;

      found := true;

      if not (method.Visibility in [mvPublic, mvPublished]) then continue;
      if Length(method.GetParameters) <> 0 then continue;

      exit(method);
    end;

    if found then exit;

    current := current.BaseType;
  end;
end;

{$endregion}

{$region 'Arrays'}

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.ElementTypeOf(const aType: PTypeInfo): TOption<PTypeInfo>;
var
  element: PPTypeInfo;
begin
  Result := TOption<PTypeInfo>.None;

  if aType = nil then exit;

  var data := GetTypeData(aType);

  case aType^.Kind of
    tkArray:    element := data^.ArrayData.ElType;
    tkDynArray: element := data^.DynArrElType;
  else
    exit;
  end;

  if element = nil then exit;
  if element^ = nil then exit;

  Result := TOption<PTypeInfo>.Some(element^);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.ElementTypeOf<T>: TOption<PTypeInfo>;
begin
  Result := ElementTypeOf(TypeInfo(T));
end;

{$endregion}

{$region 'Interfaces'}

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.InterfaceGuidOf(const aType: PTypeInfo): TOption<TGUID>;
begin
  Result := TOption<TGUID>.None;

  if KindOf(aType) <> tkInterface then exit;

  var data := GetTypeData(aType);

  if not (ifHasGuid in data^.IntfFlags) then exit;

  var guid := data^.Guid;

  if IsEqualGUID(guid, Default(TGUID)) then exit;

  Result := TOption<TGUID>.Some(guid);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.InterfaceGuidOf<T>: TOption<TGUID>;
begin
  Result := InterfaceGuidOf(TypeInfo(T));
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.Implements<TService>(const aClass: TClass): boolean;
var
  guid: TGUID;
begin
  if aClass = nil then exit(false);

  var option := InterfaceGuidOf<TService>;

  if not option.TryGetValue(guid) then exit(false);

  Result := System.SysUtils.Supports(aClass, guid);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.Implements<TObjectType, TService>: boolean;
var
  guid: TGUID;
begin
  var info: PTypeInfo := TypeInfo(TObjectType);

  if KindOf(info) <> tkClass then exit(false);

  var option := InterfaceGuidOf<TService>;

  if not option.TryGetValue(guid) then exit(false);

  Result := System.SysUtils.Supports(GetTypeData(info)^.ClassType, guid);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.Query<TService>(const aSource: TObject): TOption<TService>;
var
  guid: TGUID;
  target: TService;
begin
  Result := TOption<TService>.None;

  if aSource = nil then exit;

  // Validate the actual type before passing an untyped interface output parameter to Supports.
  var option := InterfaceGuidOf<TService>;

  if not option.TryGetValue(guid) then exit;

  if System.SysUtils.Supports(aSource, guid, target) then
    Result := TOption<TService>.Some(target);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TReflection.Query<TService>(const aSource: IInterface): TOption<TService>;
var
  guid: TGUID;
  target: TService;
begin
  Result := TOption<TService>.None;

  if aSource = nil then exit;

  var option := InterfaceGuidOf<TService>;

  if not option.TryGetValue(guid) then exit;

  if System.SysUtils.Supports(aSource, guid, target) then
    Result := TOption<TService>.Some(target);
end;

{$endregion}

end.
