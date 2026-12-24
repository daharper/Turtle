{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Dynamic
  Author:      David Harper
  License:     MIT
  History:     2026-12-17 Initial version 0.1
  Purpose:     Provides in-process dynamic dispatch through Delphi custom Variants.
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Dynamic;

interface

uses
  System.SysUtils;

type
  /// <summary>Provides access to methods and properties by name through a Delphi Variant.</summary>
  TDynamic = Variant;

  /// <summary>
  ///   Identifies a method call, a property read or write, or a request that may be either a read or a call.
  /// </summary>
  TInvokeHint = (
    ivUnknown,
    ivMethod,
    ivPropertyGet,
    ivPropertySetValue,
    ivPropertyGetOrMethod
  );

  /// <summary>Describes a dynamic request by member name, operation and positional arguments.</summary>
  TDynamicInvocation = record
  strict private
    fName: string;
    fHint: TInvokeHint;
    fArgs: TArray<Variant>;
  public
    /// <summary>Returns the name of the method or property requested by the caller.</summary>
    property Name: string read fName;

    /// <summary>Indicates how the target should interpret the requested operation.</summary>
    property Hint: TInvokeHint read fHint;

    /// <summary>
    ///   Returns the arguments in call order. For an indexed property write, the assigned value comes last.
    /// </summary>
    property Args: TArray<Variant> read fArgs;

    /// <summary>Returns True when the request includes at least one argument.</summary>
    function HasArgs: boolean; inline;

    /// <summary>Returns the number of arguments, including the assigned value for a property write.</summary>
    function ArgCount: integer; inline;

    /// <summary>Returns a copy of the request with a different operation and the same name and arguments.</summary>
    /// <param name="aHint">The operation to use in the returned request.</param>
    function WithHint(
      const aHint: TInvokeHint): TDynamicInvocation; inline;

    /// <summary>Creates a request to call a method or access a property by name.</summary>
    /// <param name="aName">The name of the method or property to access.</param>
    /// <param name="aHint">The operation the target should perform.</param>
    /// <param name="aArgs">The positional arguments in call order. For a write, put the assigned value last.</param>
    class function Create(
      const aName: string;
      const aHint: TInvokeHint;
      const aArgs: TArray<Variant>): TDynamicInvocation; static; inline;
  end;

  /// <summary>Base exception for failures when accessing a dynamic member.</summary>
  EDynamicError = class(Exception);

  /// <summary>Indicates that the target could not handle the requested member.</summary>
  EDynamicMemberNotFound = class(EDynamicError);

  /// <summary>Indicates that more than one method overload matches the supplied arguments equally well.</summary>
  EDynamicAmbiguousMember = class(EDynamicError);

  /// <summary>Defines how an object handles method calls and property access through a dynamic value.</summary>
  IDynamicDispatch = interface(IInterface)
    ['{C6112DEA-A4CF-4A75-BE3E-419739E069E6}']

    /// <summary>Handles a dynamic request and returns its result to the caller.</summary>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <exception cref="EDynamicMemberNotFound">The target does not handle the requested member.</exception>
    function InvokeMember(const aInvocation: TDynamicInvocation): Variant;
  end;

  /// <summary>Provides a base class for handling dynamic requests by overriding MethodMissing.</summary>
  TExtendedObject = class(TInterfacedObject, IDynamicDispatch)
  protected
    /// <summary>
    ///   Forwards the request to MethodMissing, trying a property read first when a method call is also
    ///   possible.
    /// </summary>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <exception cref="EDynamicMemberNotFound">The target does not handle the requested member.</exception>
    /// <remarks>A method call is tried only if the property handler raises EDynamicMemberNotFound.</remarks>
    function InvokeMember(const aInvocation: TDynamicInvocation): Variant; virtual;

    /// <summary>Override this method to handle requests that have no matching member.</summary>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <exception cref="EDynamicMemberNotFound">
    ///   The default handler raises this exception for every unhandled request.
    /// </exception>
    function MethodMissing(const aInvocation: TDynamicInvocation): Variant; virtual;
  public
    /// <summary>Returns a dynamic value that keeps this object alive while the value is in use.</summary>
    /// <remarks>
    ///   The dynamic value holds an interface reference. Do not free the object while that reference is active.
    /// </remarks>
    function AsDynamic: TDynamic;

    /// <summary>Returns a dynamic representation of this object - shorter alias for AsDynamic.</summary>
    function Dyn: TDynamic;
  end;

  /// <summary>
  ///   Exposes public and published methods and properties with runtime type information to dynamic callers.
  /// </summary>
  TDynamicObject = class(TExtendedObject)
  protected
    /// <summary>Invokes a matching member on this object and returns False if no member handles the request.</summary>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <param name="aResult">
    ///   Receives the result on success. Ignore this value when the function returns False.
    /// </param>
    /// <exception cref="EDynamicAmbiguousMember">Several overloads match the arguments equally well.</exception>
    /// <exception cref="EDynamicError">
    ///   The member cannot accept the request or return its result as a Variant.
    /// </exception>
    function TryResolve(const aInvocation: TDynamicInvocation; out aResult: Variant): boolean; virtual;

    /// <summary>Invokes a matching member or passes the request to MethodMissing when no member is found.</summary>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <exception cref="EDynamicMemberNotFound">The target does not handle the requested member.</exception>
    /// <exception cref="EDynamicAmbiguousMember">Several overloads match the arguments equally well.</exception>
    /// <exception cref="EDynamicError">
    ///   The member cannot accept the request or return its result as a Variant.
    /// </exception>
    function InvokeMember(const aInvocation: TDynamicInvocation): Variant; override;

    /// <summary>
    ///   Invokes a matching member on the supplied object and returns False if no member handles the request.
    /// </summary>
    /// <param name="aTarget">The object on which to look up and invoke the member. Must be assigned.</param>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <param name="aResult">
    ///   Receives the result on success. Ignore this value when the function returns False.
    /// </param>
    /// <exception cref="EDynamicAmbiguousMember">Several overloads match the arguments equally well.</exception>
    /// <exception cref="EDynamicError">
    ///   The member cannot accept the request or return its result as a Variant.
    /// </exception>
    class function TryResolveTarget(
      const aTarget: TObject;
      const aInvocation: TDynamicInvocation;
      out aResult: Variant): boolean; static;
  end;

  /// <summary>
  ///   Adds dynamic access to an existing object, giving the decorator's own dynamic members priority.
  /// </summary>
  TDynamicDecorator<T: class> = class(TDynamicObject)
  private
    fSource: T;
    fOwnsSource: boolean;
  protected
    /// <summary>
    ///   Tries the decorator first, then the attached source, returning False if neither handles the request.
    /// </summary>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <param name="aResult">
    ///   Receives the result on success. Ignore this value when the function returns False.
    /// </param>
    /// <exception cref="EDynamicAmbiguousMember">Several overloads match the arguments equally well.</exception>
    /// <exception cref="EDynamicError">
    ///   The member cannot accept the request or return its result as a Variant.
    /// </exception>
    /// <remarks>Source, ReleaseSource and New are looked up only on the wrapped object during dynamic calls.</remarks>
    function TryResolve(const aInvocation: TDynamicInvocation; out aResult: Variant): boolean; override;
  public
    /// <summary>Returns the wrapped object, or nil after the source has been detached.</summary>
    property Source: T read fSource;

    /// <summary>Detaches and returns the source without freeing it, or returns nil if already detached.</summary>
    /// <remarks>If the decorator owned the source, the caller now owns it.</remarks>
    function ReleaseSource: T;

    /// <summary>Creates a decorator that forwards dynamic requests to the supplied object.</summary>
    /// <param name="aSource">
    ///   The object to expose. A borrowed object must remain alive while the decorator uses it.
    /// </param>
    /// <param name="aOwnsSource">
    ///   Defaults to True. Pass False to retain ownership or when wrapping a TInterfacedObject.
    /// </param>
    /// <exception cref="EArgumentNilException">The source is nil.</exception>
    /// <exception cref="EArgumentException">
    ///   Ownership was requested for a TInterfacedObject or one of its descendants.
    /// </exception>
    constructor Create(const aSource: T; const aOwnsSource: boolean = true); reintroduce;

    /// <summary>Frees the wrapped object if the decorator still owns it.</summary>
    destructor Destroy; override;

    /// <summary>Returns a dynamic value that exposes the supplied object's methods and properties.</summary>
    /// <param name="aSource">
    ///   The object to expose. A borrowed object must remain alive while the decorator uses it.
    /// </param>
    /// <param name="aOwnsSource">
    ///   Defaults to True. Pass False to retain ownership or when wrapping a TInterfacedObject.
    /// </param>
    /// <exception cref="EArgumentNilException">The source is nil.</exception>
    /// <exception cref="EArgumentException">
    ///   Ownership was requested for a TInterfacedObject or one of its descendants.
    /// </exception>
    class function New(const aSource: T; const aOwnsSource: boolean = true): TDynamic; static;
  end;

  /// <summary>Invokes dynamic members when the member name and arguments are supplied at run time.</summary>
  TDynamicDispatch = record
  public
    /// <summary>Sends a method call or property request to a dynamic value and returns the result.</summary>
    /// <param name="aSource">The dynamic value that receives the request.</param>
    /// <param name="aInvocation">The member name, requested operation and positional arguments.</param>
    /// <exception cref="EDynamicMemberNotFound">The target does not handle the requested member.</exception>
    /// <exception cref="EDynamicAmbiguousMember">Several overloads match the arguments equally well.</exception>
    /// <exception cref="EDynamicError">
    ///   The source is not a valid dynamic value or the member cannot accept the request or return its result
    ///   as a Variant.
    /// </exception>
    class function Invoke(
      const aSource: TDynamic;
      const aInvocation: TDynamicInvocation): Variant; static;
  end;

implementation

uses
  System.Variants,
  System.Rtti,
  System.TypInfo,
  System.StrUtils,
  System.SyncObjs,
  System.Generics.Collections,
  System.Generics.Defaults,
  Aptus.Reflection;

type
  // The Variant payload stores one managed interface reference, not a raw object reference.
  PDynamicDispatch = ^IDynamicDispatch;

  TDynamicVariantType = class(TInvokeableVariantType)
  strict private
    function TargetOf(const aData: TVarData): IDynamicDispatch;
    procedure Attach(var aData: TVarData; const aTarget: IDynamicDispatch);
  protected
    procedure DispInvoke(
      Dest: PVarData;
      [Ref] const Source: TVarData;
      CallDesc: PCallDesc;
      Params: Pointer); override;
  public
    procedure Clear(var V: TVarData); override;
    procedure Copy(var Dest: TVarData; const Source: TVarData; const Indirect: boolean); override;

    function IsClear(const V: TVarData): boolean; override;
    function Wrap(const aTarget: IDynamicDispatch): TDynamic;
    function Invoke(const aSource: TDynamic; const aInvocation: TDynamicInvocation): Variant;
  end;

  TDynamicMethodRank = record
    Mode: TValueConversionMode;
    VariantCount: integer;
    ExactCount: integer;
    function CompareTo(const aOther: TDynamicMethodRank): integer; inline;
  end;

  TDynamicClassCache = class;

  TDynamicResolver = record
  strict private
    class function EncodeResult(const aValue: TValue): Variant; static;
    class function SameSignature(const aLeft, aRight: TRttiMethod): boolean; static;
    class function TryPrepareMethod(
      const aMethod: TRttiMethod;
      const aInvocation: TDynamicInvocation;
      out aArgs: TArray<TValue>;
      out aRank: TDynamicMethodRank): boolean; static;
  private
    class function IsExposed(const aMember: TRttiMember): boolean; static;
    class function IsCallable(const aMethod: TRttiMethod): boolean; static;
  public
    class function TryProperty(
      const aTarget: TObject;
      const aCache: TDynamicClassCache;
      const aInvocation: TDynamicInvocation;
      out aResult: Variant): boolean; static;

    class function TryIndexedProperty(
      const aTarget: TObject;
      const aCache: TDynamicClassCache;
      const aInvocation: TDynamicInvocation;
      out aResult: Variant): boolean; static;

    class function TryMethod(
      const aTarget: TObject;
      const aCache: TDynamicClassCache;
      const aInvocation: TDynamicInvocation;
      out aResult: Variant): boolean; static;
  end;

  /// <summary>
  /// Stores the exposed RTTI members of a single class.
  /// The cache is immutable after construction.
  /// </summary>
  TDynamicClassCache = class
  strict private
    fProperties: TDictionary<string, TRttiProperty>;
    fIndexedProperties: TDictionary<string, TRttiIndexedProperty>;
    fMethods: TDictionary<string, TArray<TRttiMethod>>;
  public
    function TryGetProperty(
      const aName: string;
      out aProperty: TRttiProperty): boolean; inline;

    function TryGetIndexedProperty(
      const aName: string;
      out aProperty: TRttiIndexedProperty): boolean; inline;

    function TryGetMethods(
      const aName: string;
      out aMethods: TArray<TRttiMethod>): boolean; inline;

    constructor Create(const aType: TRttiType);
    destructor Destroy; override;
  end;

  /// <summary>
  /// Provides thread-safe, lazy access to per-class dynamic RTTI caches.
  /// </summary>
  TDynamicCache = class
  strict private
    fContext: TRttiContext;
    fLock: TLightweightMREW;
    fClasses: TObjectDictionary<TClass, TDynamicClassCache>;
  public
    function GetCache(const aClass: TClass): TDynamicClassCache;

    constructor Create;
    destructor Destroy; override;
  end;

var
  gDynamicVariantType: TDynamicVariantType;
  gDynamicCache: TDynamicCache;

{$region 'TDynamicClassCache'}

{----------------------------------------------------------------------------------------------------------------------}
constructor TDynamicClassCache.Create(const aType: TRttiType);
begin
  inherited Create;

  fProperties := TDictionary<string, TRttiProperty>.Create(TIStringComparer.Ordinal);

  fIndexedProperties := TDictionary<string, TRttiIndexedProperty>.Create(TIStringComparer.Ordinal);

  fMethods := TDictionary<string, TArray<TRttiMethod>>.Create(TIStringComparer.Ordinal);

  for var prop in aType.GetProperties do
  begin
    if not TDynamicResolver.IsExposed(prop) then continue;

    if not fProperties.ContainsKey(prop.Name) then
      fProperties.Add(prop.Name, prop);
  end;

  for var prop in aType.GetIndexedProperties do
  begin
    if not TDynamicResolver.IsExposed(prop) then continue;

    if not fIndexedProperties.ContainsKey(prop.Name) then
      fIndexedProperties.Add(prop.Name, prop);
  end;

  var candidates: TArray<TRttiMethod>;

  for var method in aType.GetMethods do
  begin
    if not TDynamicResolver.IsCallable(method) then continue;

    if not fMethods.TryGetValue(method.Name, candidates) then
      candidates := nil;

    SetLength(candidates, Length(candidates) + 1);
    candidates[High(candidates)] := method;

    fMethods.AddOrSetValue(method.Name, candidates);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor TDynamicClassCache.Destroy;
begin
  fMethods.Free;
  fIndexedProperties.Free;
  fProperties.Free;

  inherited;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicClassCache.TryGetProperty(const aName: string; out aProperty: TRttiProperty): boolean;
begin
  Result := fProperties.TryGetValue(aName, aProperty);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicClassCache.TryGetIndexedProperty(const aName: string; out aProperty: TRttiIndexedProperty): boolean;
begin
  Result := fIndexedProperties.TryGetValue(aName, aProperty);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicClassCache.TryGetMethods(const aName: string; out aMethods: TArray<TRttiMethod>): boolean;
begin
  Result := fMethods.TryGetValue(aName, aMethods);
end;

{$endregion}

{$region 'TDynamicCache'}

{----------------------------------------------------------------------------------------------------------------------}
constructor TDynamicCache.Create;
begin
  inherited Create;

  fContext := TRttiContext.Create;

  fClasses := TObjectDictionary<TClass, TDynamicClassCache>.Create([doOwnsValues]);
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor TDynamicCache.Destroy;
begin
  fClasses.Free;
  fContext.Free;

  inherited;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicCache.GetCache(const aClass: TClass): TDynamicClassCache;
begin
  fLock.BeginRead;
  try
    if fClasses.TryGetValue(aClass, Result) then exit;
  finally
    fLock.EndRead;
  end;

  fLock.BeginWrite;
  try
    // Another thread may have registered the class
    // while we were waiting for exclusive access.
    if fClasses.TryGetValue(aClass, Result) then exit;

    var cache := TDynamicClassCache.Create(
      fContext.GetType(aClass));

    try
      fClasses.Add(aClass, cache);
    except
      cache.Free;
      raise;
    end;

    Result := cache;
  finally
    fLock.EndWrite;
  end;
end;

{$endregion}

{$region 'TDynamicInvocation'}

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicInvocation.Create(
  const aName: string;
  const aHint: TInvokeHint;
  const aArgs: TArray<Variant>): TDynamicInvocation;
begin
  Result.fName := aName;
  Result.fHint := aHint;
  Result.fArgs := aArgs;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicInvocation.HasArgs: boolean;
begin
  Result := Length(fArgs) > 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicInvocation.ArgCount: integer;
begin
  Result := Length(fArgs);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicInvocation.WithHint(const aHint: TInvokeHint): TDynamicInvocation;
begin
  Result := Self;
  Result.fHint := aHint;
end;

{$endregion}

{$region 'TDynamicDispatch'}

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicDispatch.Invoke(const aSource: TDynamic; const aInvocation: TDynamicInvocation): Variant;
begin
  Result := gDynamicVariantType.Invoke(aSource, aInvocation);
end;

{$endregion}

{$region 'TDynamicRank'}

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicMethodRank.CompareTo(const aOther: TDynamicMethodRank): integer;
begin
  Result := Ord(Mode) - Ord(aOther.Mode);

  if Result <> 0 then exit;

  Result := VariantCount - aOther.VariantCount;

  if Result <> 0 then exit;

  Result := aOther.ExactCount - ExactCount;
end;

{$endregion}

{$region 'TDynamicResolver'}

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.IsExposed(const aMember: TRttiMember): boolean;
begin
  if not (aMember.Visibility in [mvPublic, mvPublished]) then exit(false);

  if not (aMember.Parent is TRttiInstanceType) then exit(false);

  var declaringClass := TRttiInstanceType(aMember.Parent).MetaclassType;

  Result := (declaringClass <> TObject) and
            (declaringClass <> TInterfacedObject) and
            (declaringClass <> TExtendedObject) and
            (declaringClass <> TDynamicObject);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.IsCallable(const aMethod: TRttiMethod): boolean;
const
  ExcludedMethods: array of string = [
    'Free',
    'FreeInstance',
    'NewInstance',
    'AfterConstruction',
    'BeforeDestruction',
    'QueryInterface',
    '_AddRef',
    '_Release',
    'InvokeMember',
    'MethodMissing',
    'AsDynamic'
  ];

begin
  if not IsExposed(aMethod) then exit(false);

  if aMethod.IsConstructor or aMethod.IsDestructor then
    exit(false);

  Result := not MatchText(aMethod.Name, ExcludedMethods);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.EncodeResult(const aValue: TValue): Variant;
begin
  if aValue.Kind = tkClass then
  begin
    var obj := aValue.AsObject;

    if obj is TExtendedObject then
      exit(TExtendedObject(obj).AsDynamic);
  end;

  var encoded := TValueInterop.ToVariant(aValue);

  if encoded.IsNone then
    raise EDynamicError.Create('Unable to represent the member result as a Variant');

  Result := encoded.Value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.TryPrepareMethod(
  const aMethod: TRttiMethod;
  const aInvocation: TDynamicInvocation;
  out aArgs: TArray<TValue>;
  out aRank: TDynamicMethodRank): boolean;
begin
  aRank := Default(TDynamicMethodRank);
  aRank.Mode := vcmStrict;

  var parameters := aMethod.GetParameters;
  var source := aInvocation.Args;

  if Length(parameters) <> Length(source) then exit(false);

  var converted := TValueInterop.ToArgs(parameters, source, vcmStrict);

  if converted.IsNone then
  begin
    aRank.Mode := vcmCoerce;

    converted := TValueInterop.ToArgs(parameters, source, vcmCoerce);
  end;

  if converted.IsNone then exit(false);

  for var i := 0 to High(parameters) do
  begin
    var destType := parameters[i].ParamType.Handle;

    if destType^.Kind = tkVariant then
      Inc(aRank.VariantCount)
    else if TValueInterop.TypeInfoOf(source[i]) = destType then
      Inc(aRank.ExactCount);
  end;

  aArgs := converted.Value;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.SameSignature(const aLeft, aRight: TRttiMethod): boolean;
begin
  var leftParams := aLeft.GetParameters;
  var rightParams := aRight.GetParameters;

  if Length(leftParams) <> Length(rightParams) then
    exit(false);

  for var i := 0 to High(leftParams) do
  begin
    if leftParams[i].ParamType.Handle <> rightParams[i].ParamType.Handle then
      exit(false);

    if leftParams[i].Flags <> rightParams[i].Flags then
      exit(false);
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.TryProperty(
  const aTarget: TObject;
  const aCache: TDynamicClassCache;
  const aInvocation: TDynamicInvocation;
  out aResult: Variant): boolean;
var
  prop: TRttiProperty;
begin
  Result := false;

  if not (aInvocation.Hint in [ivPropertyGet, ivPropertySetValue, ivPropertyGetOrMethod]) then exit;

  if not aCache.TryGetProperty(aInvocation.Name, prop) then exit;

  if aInvocation.Hint = ivPropertySetValue then
  begin
    if not prop.IsWritable then
      raise EDynamicError.CreateFmt('Property "%s" is not writable', [prop.Name]);

    if aInvocation.ArgCount <> 1 then
      raise EDynamicError.CreateFmt('Invalid argument count for property "%s"', [prop.Name]);

    var converted := TValueInterop.ToValue(aInvocation.Args[0], prop.PropertyType, vcmStrict);

    if converted.IsNone then
      converted := TValueInterop.ToValue(aInvocation.Args[0], prop.PropertyType, vcmCoerce);

    if converted.IsNone then
      raise EDynamicError.CreateFmt('Invalid value for property "%s"', [prop.Name]);

    prop.SetValue(aTarget, converted.Value);

    aResult := Unassigned;
  end
  else
  begin
    if not prop.IsReadable then
      raise EDynamicError.CreateFmt('Property "%s" is not readable', [prop.Name]);

    if aInvocation.HasArgs then
      raise EDynamicError.CreateFmt('Invalid argument count for property "%s"', [prop.Name]);

    aResult := EncodeResult(prop.GetValue(aTarget));
  end;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.TryMethod(
  const aTarget: TObject;
  const aCache: TDynamicClassCache;
  const aInvocation: TDynamicInvocation;
  out aResult: Variant): boolean;
var
  methods: TArray<TRttiMethod>;
  method: TRttiMethod;
  bestArgs: TArray<TValue>;
  bestRank: TDynamicMethodRank;
  candidateArgs: TArray<TValue>;
  candidateRank: TDynamicMethodRank;
begin
  Result := false;

  if not (aInvocation.Hint in [ivMethod, ivPropertyGetOrMethod]) then exit;

  if not aCache.TryGetMethods(aInvocation.Name, methods) then exit;

  method := nil;

  var ambiguous := false;

  for var candidate in methods do
  begin
    if not TryPrepareMethod(candidate, aInvocation, candidateArgs, candidateRank) then continue;

    if method = nil then
    begin
      method := candidate;
      bestArgs := candidateArgs;
      bestRank := candidateRank;
      ambiguous := false;

      continue;
    end;

    var comparison := candidateRank.CompareTo(bestRank);

    if comparison < 0 then
    begin
      method := candidate;
      bestArgs := candidateArgs;
      bestRank := candidateRank;
      ambiguous := false;
    end
    else if comparison = 0 then
    begin
      if SameSignature(method, candidate) then
      begin
        // Prefer the most-derived declaration of the same signature.
        var currentClass := TRttiInstanceType(method.Parent).MetaclassType;

        var candidateClass := TRttiInstanceType(candidate.Parent).MetaclassType;

        if (candidateClass <> currentClass) and candidateClass.InheritsFrom(currentClass) then
        begin
          method := candidate;
          bestArgs := candidateArgs;
          bestRank := candidateRank;
        end;
      end
      else
        ambiguous := true;
    end;
  end;

  if method = nil then
    raise EDynamicError.CreateFmt('No compatible overload found for "%s"', [aInvocation.Name]);

  if ambiguous then
    raise EDynamicAmbiguousMember.CreateFmt('Ambiguous overload for "%s"', [aInvocation.Name]);

  if method.IsStatic then
    aResult := EncodeResult(method.Invoke(TValue.Empty, bestArgs))
  else if method.IsClassMethod then
    aResult := EncodeResult(method.Invoke(aTarget.ClassType, bestArgs))
  else
    aResult := EncodeResult(method.Invoke(aTarget, bestArgs));

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicResolver.TryIndexedProperty(
  const aTarget: TObject;
  const aCache: TDynamicClassCache;
  const aInvocation: TDynamicInvocation;
  out aResult: Variant): boolean;
var
  prop: TRttiIndexedProperty;
  accessor: TRttiMethod;
  values: TArray<TValue>;
begin
  Result := false;

  if not (aInvocation.Hint in [ivPropertyGet, ivPropertySetValue, ivPropertyGetOrMethod, ivMethod]) then exit;

  if not aCache.TryGetIndexedProperty(aInvocation.Name, prop) then exit;

  var isWrite := aInvocation.Hint = ivPropertySetValue;

  if isWrite then
  begin
    if not prop.IsWritable then
      raise EDynamicError.CreateFmt('Indexed property "%s" is not writable', [prop.Name]);

    accessor := prop.WriteMethod;
  end
  else
  begin
    if not prop.IsReadable then
      raise EDynamicError.CreateFmt('Indexed property "%s" is not readable', [prop.Name]);

    accessor := prop.ReadMethod;
  end;

  if accessor = nil then
    raise EDynamicError.CreateFmt('Accessor RTTI unavailable for "%s"', [prop.Name]);

  var params := accessor.GetParameters;

  if Length(params) <> aInvocation.ArgCount then
    raise EDynamicError.CreateFmt('Invalid argument count for indexed property "%s"', [prop.Name]);

  var converted := TValueInterop.ToArgs(params, aInvocation.Args, vcmStrict);

  if converted.IsNone then
    converted := TValueInterop.ToArgs(params, aInvocation.Args, vcmCoerce);

  if not converted.TryGetValue(values) then
    raise EDynamicError.CreateFmt('Invalid arguments for indexed property "%s"', [prop.Name]);

  if isWrite then
  begin
    if Length(values) < 2 then
      raise EDynamicError.CreateFmt('Invalid indexed property write for "%s"', [prop.Name]);

    prop.SetValue(aTarget, Copy(values, 0, High(values)), values[High(values)]);

    aResult := Unassigned;
  end
  else
    aResult := EncodeResult(prop.GetValue(aTarget, values));

  Result := true;
end;

{$endregion}

{$region 'TDynamicVariantType'}

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicVariantType.TargetOf(const aData: TVarData): IDynamicDispatch;
var
  data: PVarData;
begin
  if VarDataIsByRef(aData) then
    data := FindVarData(Variant(aData))
  else
    data := @aData;

  if data = nil then
    raise EDynamicError.Create('Invalid dynamic value');

  if data^.VType <> VarType then
    raise EDynamicError.Create('Expected a dynamic value');

  // Assign through a typed, managed interface reference so the target stays alive throughout
  // invocation, even if the original Variant is cleared or replaced by the callback.
  Result := PDynamicDispatch(@data^.VPointer)^;

  if Result = nil then
    raise EDynamicError.Create('Dynamic value has no target');
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TDynamicVariantType.Attach(var aData: TVarData; const aTarget: IDynamicDispatch);
begin
  // This helper receives empty data (Wrap clears its result; the RTL clears a Copy destination).
  // Initialize the pointer before managed assignment, which acquires exactly one reference.
  VarDataInit(aData);
  aData.VPointer := nil;
  PDynamicDispatch(@aData.VPointer)^ := aTarget;
  aData.VType := VarType;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicVariantType.Wrap(const aTarget: IDynamicDispatch): TDynamic;
begin
  if aTarget = nil then
    raise EArgumentNilException.Create('Dynamic target must be assigned');

  VarClear(Result);
  Attach(TVarData(Result), aTarget);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicVariantType.Invoke(const aSource: TDynamic; const aInvocation: TDynamicInvocation): Variant;
begin
  var target := TargetOf(TVarData(aSource));

  Result := target.InvokeMember(aInvocation);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TDynamicVariantType.Clear(var V: TVarData);
begin
  if not VarDataIsByRef(V) then
  begin
    // Mark the value empty before releasing the owning interface reference.
    V.VType := varEmpty;
    PDynamicDispatch(@V.VPointer)^ := nil;
  end;

  SimplisticClear(V);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TDynamicVariantType.Copy(var Dest: TVarData; const Source: TVarData;
  const Indirect: boolean);
begin
  if @Dest = @Source then exit;

  // Match the RTL's custom Variant convention for borrowed, indirect copies.
  if Indirect and VarDataIsByRef(Source) then
  begin
    VarDataCopyNoInd(Dest, Source);
    exit;
  end;

  var target := TargetOf(Source);
  Attach(Dest, target);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicVariantType.IsClear(const V: TVarData): boolean;
var
  data: PVarData;
begin
  if VarDataIsByRef(V) then
    data := FindVarData(Variant(V))
  else
    data := @V;

  if data = nil then exit(true);
  if data^.VType <> VarType then exit(true);

  Result := data^.VPointer = nil;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TDynamicVariantType.DispInvoke(
  Dest: PVarData;
  [Ref] const Source: TVarData;
  CallDesc: PCallDesc;
  Params: Pointer);
const
  CallMethod      = $01;
  CallPropertyGet = $02;
  CallPropertySet = $04;
var
  strings: TStringRefList;
  rawArgs: TVarDataArray;
  args: TArray<Variant>;
  hint: TInvokeHint;
  response: Variant;
begin
  if CallDesc = nil then
    raise EDynamicError.Create('Missing dynamic call descriptor');

  if CallDesc^.NamedArgCount <> 0 then
    raise EDynamicError.Create('Named arguments are not supported');

  var count := CallDesc^.ArgCount;

  case CallDesc^.CallType of
    CallMethod:
      begin
        if (Dest <> nil) and (count = 0) then
          hint := ivPropertyGetOrMethod
        else
          hint := ivMethod;
      end;

    CallPropertyGet:
      begin
        if Dest = nil then
          raise EDynamicError.Create('Property read requires a destination');

        hint := ivPropertyGet;
      end;

    CallPropertySet:
      begin
        if (Dest <> nil) or (count = 0) then
          raise EDynamicError.Create('Invalid dynamic property write');

        hint := ivPropertySetValue;
      end;
  else
    raise EDynamicError.Create('Unsupported dynamic call kind');
  end;

  var target := TargetOf(Source);

  // Retain the spelling supplied by the compiler. Do not uppercase it: descendants such as XML
  // objects may use the name as a case-sensitive data key.
  var name := UTF8ToString(MarshaledAString(@CallDesc^.ArgTypes[count]));

  if name = '' then
    raise EDynamicError.Create('Missing dynamic member name');

  // Ask the RTL to decode its own call descriptor. The string-reference array must be allocated
  // before extracting string arguments.
  if count > 0 then
  begin
    if Params = nil then
      raise EDynamicError.Create('Missing dynamic arguments');

    SetLength(strings, count);
    rawArgs := GetDispatchInvokeArgs(CallDesc, Params, strings, true);
  end;

  try
    SetLength(args, Length(rawArgs));

    // Take independently managed snapshots of the decoded argument values before calling user code.
    for var i := 0 to High(rawArgs) do
    begin
      var data := FindVarData(Variant(rawArgs[i]));

      if (data^.VType and varByRef) <> 0 then
      begin
        if (data^.VType and varArray) <> 0 then
          raise EDynamicError.Create('Indirect array arguments are not supported');

        args[i] := VarAsType(Variant(data^), data^.VType and varTypeMask);
      end
      else
        VarDataCopy(TVarData(args[i]), data^);
    end;

    if CallDesc^.CallType = CallMethod then
      if Length(args) = 1 then
        if VarIsEmptyParam(args[0]) then
          args := nil;

    response := target.InvokeMember(TDynamicInvocation.Create(name, hint, args));

    if Dest <> nil then
      Variant(Dest^) := response;
  finally
    FinalizeDispatchInvokeArgs(CallDesc, rawArgs, true);
  end;
end;

{$endregion}

{$region 'TExtendedObject'}

{----------------------------------------------------------------------------------------------------------------------}
function TExtendedObject.AsDynamic: TDynamic;
var
  target: IDynamicDispatch;
begin
  target := Self;
  Result := gDynamicVariantType.Wrap(target);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TExtendedObject.Dyn: TDynamic;
var
  target: IDynamicDispatch;
begin
  target := Self;
  Result := gDynamicVariantType.Wrap(target);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TExtendedObject.InvokeMember(
  const aInvocation: TDynamicInvocation): Variant;
begin
  if aInvocation.Hint = ivPropertyGetOrMethod then
  begin
    try
      Result := MethodMissing(
        aInvocation.WithHint(ivPropertyGet));
    except
      on E: EDynamicMemberNotFound do
        Result := MethodMissing(
          aInvocation.WithHint(ivMethod));
    end;
  end
  else
    Result := MethodMissing(aInvocation);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TExtendedObject.MethodMissing(const aInvocation: TDynamicInvocation): Variant;
begin
  raise EDynamicMemberNotFound.CreateFmt('%s has no dynamic member "%s"', [ClassName, aInvocation.Name]);
end;

{$endregion}

{$region 'TDynamicObject'}

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicObject.InvokeMember(const aInvocation: TDynamicInvocation): Variant;
begin
  if not TryResolve(aInvocation, Result) then
    Result := inherited InvokeMember(aInvocation);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicObject.TryResolve(const aInvocation: TDynamicInvocation; out aResult: Variant): boolean;
begin
  Result := TryResolveTarget(Self, aInvocation, aResult);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicObject.TryResolveTarget(
  const aTarget: TObject;
  const aInvocation: TDynamicInvocation;
  out aResult: Variant): boolean;
begin
  var cache := gDynamicCache.GetCache(aTarget.ClassType);

  if TDynamicResolver.TryIndexedProperty(
    aTarget, cache, aInvocation, aResult) then exit(true);

  if TDynamicResolver.TryProperty(
    aTarget, cache, aInvocation, aResult) then exit(true);

  if TDynamicResolver.TryMethod(
    aTarget, cache, aInvocation, aResult) then exit(true);

  Result := false;
end;

{$endregion}

{$region 'TDynamicDecorator'}

{----------------------------------------------------------------------------------------------------------------------}
constructor TDynamicDecorator<T>.Create(const aSource: T; const aOwnsSource: boolean);
begin
  inherited Create;

  if not Assigned(aSource) then
    raise EArgumentNilException.Create('aSource');

  if aOwnsSource and (aSource is TInterfacedObject) then
    raise EArgumentException.Create('Reference-counted sources must be borrowed');

  fSource := aSource;
  fOwnsSource := aOwnsSource;
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor TDynamicDecorator<T>.Destroy;
begin
  try
    if fOwnsSource then
      fSource.Free;
  finally
    inherited;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicDecorator<T>.ReleaseSource: T;
begin
  Result := fSource;
  fSource := nil;
  fOwnsSource := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TDynamicDecorator<T>.New(const aSource: T; const aOwnsSource: boolean): TDynamic;
begin
  Result := TDynamicDecorator<T>.Create(aSource, aOwnsSource).AsDynamic;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TDynamicDecorator<T>.TryResolve(const aInvocation: TDynamicInvocation; out aResult: Variant): boolean;
begin
  // Keep the decorator's ownership API strongly typed.
  if not (
    SameText(aInvocation.Name, 'Source') or
    SameText(aInvocation.Name, 'ReleaseSource') or
    SameText(aInvocation.Name, 'New')) then
  begin
    if inherited TryResolve(aInvocation, aResult) then
      exit(true);
  end;

  if Assigned(fSource) then
    exit(TryResolveTarget(fSource, aInvocation, aResult));

  Result := false;
end;

{$endregion}

initialization
  gDynamicVariantType := TDynamicVariantType.Create;
  gDynamicCache := TDynamicCache.Create;

finalization
  FreeAndNil(gDynamicVariantType);
  FreeAndNil(gDynamicCache);

end.

