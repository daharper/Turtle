{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Core
  Author:      David Harper
  License:     MIT
  History:     2026-11-12 Initial version 0.1
  Purpose:     Provides foundational classes.
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Core;

interface

uses
  System.SysUtils,
  System.TypInfo,
  System.DateUtils,
  System.Generics.Collections,
  System.Generics.Defaults,
  System.SyncObjs;

const
  MinInt   = Low(integer);
  // MaxInt is already defined in System.
  MinInt64 = Low(Int64);
  MaxInt64 = High(Int64);

type
  {--------- semantic abstractions for interface management--------- }

  /// <summary>Base class for objects whose lifetime is managed independently of interface references.</summary>
  TSingleton = class(TNoRefCountObject);

  /// <summary>Base class for objects kept alive by their interface references.</summary>
  TTransient = class(TInterfacedObject);

  {------------ reduce generics bloat for common types ------------- }

  /// <summary>An array of integers.</summary>
  TInts = TArray<integer>;

  /// <summary>An array of strings.</summary>
  TStrs = TArray<string>;

  /// <summary>An array of double-precision numbers.</summary>
  TNums = TArray<double>;

  {------------- for working with anonymous functions -------------- }

  { predicates }

  /// <summary>Tests a value passed by reference.</summary>
  /// <param name="aItem">The value to test.</param>
  TRefPredicate<T> = reference to function(const [ref] aItem: T): Boolean;

  /// <summary>Tests a value.</summary>
  /// <param name="aItem">The value to process.</param>
  TConstPredicate<T> = reference to function(const aItem: T): Boolean;

  /// <summary>Tests two values.</summary>
  /// <param name="aLeft">The first value.</param>
  /// <param name="aRight">The second value.</param>
  TConstPredicate<T,U> = reference to function(const aLeft: T; const aRight: U): Boolean;

  /// <summary>Tests a value and may update the value.</summary>
  /// <param name="aItem">The value to inspect or update.</param>
  TVarPredicate<T> = reference to function(var aItem: T): Boolean;

  { predicate with a var argument }

  /// <summary>Performs an action that may update its argument.</summary>
  /// <param name="Arg1">The value to inspect or update.</param>
  TProcvar<T> = reference to procedure (var Arg1: T);

  { for working with most types }

  /// <summary>Performs an action on a value.</summary>
  /// <param name="Arg1">The value to process.</param>
  TConstProc<T> = reference to procedure (const Arg1: T);

  /// <summary>Performs an action on two values.</summary>
  /// <param name="Arg1">The first value.</param>
  /// <param name="Arg2">The second value.</param>
  TConstProc<T1,T2> = reference to procedure (const Arg1: T1; const Arg2: T2);

  /// <summary>Performs an action on three values.</summary>
  /// <param name="Arg1">The first value.</param>
  /// <param name="Arg2">The second value.</param>
  /// <param name="Arg3">The third value.</param>
  TConstProc<T1,T2,T3> = reference to procedure (const Arg1: T1; const Arg2: T2; const Arg3: T3);

  /// <summary>Performs an action on four values.</summary>
  /// <param name="Arg1">The first value.</param>
  /// <param name="Arg2">The second value.</param>
  /// <param name="Arg3">The third value.</param>
  /// <param name="Arg4">The fourth value.</param>
  TConstProc<T1,T2,T3,T4> = reference to procedure (const Arg1: T1; const Arg2: T2; const Arg3: T3; const Arg4: T4);

  /// <summary>Supplies a value on demand.</summary>
  TConstFunc<T> = reference to function: T;

  /// <summary>Computes a result from a value.</summary>
  /// <param name="Arg1">The value to process.</param>
  TConstFunc<T,R> = reference to function (const Arg1: T): R;

  /// <summary>Computes a result from two values.</summary>
  /// <param name="Arg1">The first value.</param>
  /// <param name="Arg2">The second value.</param>
  TConstFunc<T1,T2,R> = reference to function (const Arg1: T1; const Arg2: T2): R;

  /// <summary>Computes a result from three values.</summary>
  /// <param name="Arg1">The first value.</param>
  /// <param name="Arg2">The second value.</param>
  /// <param name="Arg3">The third value.</param>
  TConstFunc<T1,T2,T3,R> = reference to function (const Arg1: T1; const Arg2: T2; const Arg3: T3): R;

  /// <summary>Computes a result from four values.</summary>
  /// <param name="Arg1">The first value.</param>
  /// <param name="Arg2">The second value.</param>
  /// <param name="Arg3">The third value.</param>
  /// <param name="Arg4">The fourth value.</param>
  TConstFunc<T1,T2,T3,T4,R> = reference to function (const Arg1: T1; const Arg2: T2; const Arg3: T3; const Arg4: T4): R;

  { for efficiently working with records }

  /// <summary>Performs an action on a record.</summary>
  /// <param name="Arg1">The record to process.</param>
  TConstRefProc<T: record> = reference to procedure (const [ref] Arg1: T);

  /// <summary>Performs an action on two records.</summary>
  /// <param name="Arg1">The first record.</param>
  /// <param name="Arg2">The second record.</param>
  TConstRefProc<T1,T2: record> = reference to procedure (const [ref] Arg1: T1; const [ref] Arg2: T2);

  /// <summary>Performs an action on three records.</summary>
  /// <param name="Arg1">The first record.</param>
  /// <param name="Arg2">The second record.</param>
  /// <param name="Arg3">The third record.</param>
  TConstRefProc<T1,T2,T3: record> = reference to procedure (const [ref] Arg1: T1; const [ref] Arg2: T2; const [ref] Arg3: T3);

  /// <summary>Performs an action on four records.</summary>
  /// <param name="Arg1">The first record.</param>
  /// <param name="Arg2">The second record.</param>
  /// <param name="Arg3">The third record.</param>
  /// <param name="Arg4">The fourth record.</param>
  TConstRefProc<T1,T2,T3,T4: record> = reference to procedure (const [ref] Arg1: T1; const [ref] Arg2: T2; const [ref] Arg3: T3; const [ref] Arg4: T4);

  /// <summary>Computes a result from a record.</summary>
  /// <param name="Arg1">The record to process.</param>
  TConstRefFunc<T:record; R> = reference to function (const [ref] Arg1: T): R;

  /// <summary>Computes a result from two records.</summary>
  /// <param name="Arg1">The first record.</param>
  /// <param name="Arg2">The second record.</param>
  TConstRefFunc<T1,T2: record; R> = reference to function (const [ref] Arg1: T1; const [ref] Arg2: T2): R;

  /// <summary>Computes a result from three records.</summary>
  /// <param name="Arg1">The first record.</param>
  /// <param name="Arg2">The second record.</param>
  /// <param name="Arg3">The third record.</param>
  TConstRefFunc<T1,T2,T3: record; R> = reference to function (const [ref] Arg1: T1; const [ref] Arg2: T2; const [ref] Arg3: T3): R;

  /// <summary>Computes a result from four records.</summary>
  /// <param name="Arg1">The first record.</param>
  /// <param name="Arg2">The second record.</param>
  /// <param name="Arg3">The third record.</param>
  /// <param name="Arg4">The fourth record.</param>
  TConstRefFunc<T1,T2,T3,T4: record; R> = reference to function (const [ref] Arg1: T1; const [ref] Arg2: T2; const [ref] Arg3: T3; const [ref] Arg4: T4): R;

  {------------------------------ Useful Records ----------------------------------}

  /// <summary>Holds the minimum and maximum values of a selection.</summary>
  TMinMax<T> = record
    Min: T;
    Max: T;
  end;

  /// <summary>Pairs a selected item with its original index.</summary>
  TSelectionEntry<T> = record
    Item: T;
    Index: integer;
  end;

  /// <summary>Groups a selected item with its key and original index.</summary>
  TKeyedSelectionEntry<T, K> = record
    Item: T;
    Key: K;
    Index: integer;
  end;

  /// <summary>Represents a range from Lower inclusive to Upper exclusive.</summary>
  TIndexRange = record
    Lower: integer;
    Upper: integer;
    /// <summary>Returns the number of indices in the range.</summary>
    function Count: integer; inline;

    /// <summary>Returns True when the bounds are equal.</summary>
    function IsEmpty: boolean; inline;
  end;

  {----------------------- Essential Validation Types -----------------------------}

  /// <summary>Describes a validation failure.</summary>
  TValidationError = record
    MemberName: string;
    Details: string;

    /// <summary>Describes a validation failure for a member.</summary>
    /// <param name="aMemberName">The name of the affected member.</param>
    /// <param name="aDetails">An explanation of the failure.</param>
    constructor Create(const aMemberName, aDetails: string);
  end;

  /// <summary>Represents one or more validation failures.</summary>
  EValidationError = class(Exception)
  private
    fErrors: TArray<TValidationError>;
  public
    /// <summary>Lists the validation failures.</summary>
    property Errors: TArray<TValidationError> read fErrors;

    /// <summary>Creates an exception for the supplied validation failures.</summary>
    /// <param name="aErrors">The failures to report.</param>
    constructor Create(const aErrors: TArray<TValidationError>); reintroduce;
  end;

  {--------------------- Predefined IComparer<T> helpers --------------------------}

  { mostly thin wrappers over RTL singletons }
  /// <summary>Provides orderings for sorting and comparing values.</summary>
  Comparers = record
  strict private
    type
      TDescendingComparer<T> = class(TInterfacedObject, IComparer<T>)
      private
        fBase: IComparer<T>;
      public
        constructor Create(const ABase: IComparer<T>);
        function Compare(const aLeft, aRight: T): Integer;
      end;

      TKeyComparer<T, K> = class(TInterfacedObject, IComparer<T>)
      private
        fKeySelector: TConstFunc<T, K>;
        fComparer: IComparer<K>;
      public
        constructor Create(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K>);
        function Compare(const aLeft, aRight: T): integer;
      end;

      TCompositeComparer<T> = class(TInterfacedObject, IComparer<T>)
      private
        fPrimary: IComparer<T>;
        fSecondary: IComparer<T>;
      public
        constructor Create(const aPrimary, aSecondary: IComparer<T>);
        function Compare(const aLeft, aRight: T): integer;
      end;

      TNilComparer<T: class> = class(TInterfacedObject, IComparer<T>)
      private
        fBase: IComparer<T>;
        fNilFirst: boolean;
      public
        constructor Create(const aBase: IComparer<T>; const aNilFirst: boolean);
        function Compare(const aLeft, aRight: T): integer;
      end;

  public
    /// <summary>Returns the default ascending order for values of this type.</summary>
    class function Ascending<T>: IComparer<T>; static; inline;

    /// <summary>Orders items by the key selected for each item.</summary>
    /// <param name="aKeySelector">Selects the key for each item.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    class function By<T, K>(
      const aKeySelector: TConstFunc<T, K>;
      const aComparer: IComparer<K> = nil): IComparer<T>; static;

    /// <summary>Returns the default ordering for values of this type.</summary>
    class function Default<T>: IComparer<T>; static;

    /// <summary>Reverses the specified or default ordering.</summary>
    /// <param name="aBase">The underlying ordering, or nil for the default.</param>
    class function Descending<T>(const aBase: IComparer<T> = nil): IComparer<T>; static;

    /// <summary>Uses a second comparison to break ties in the first.</summary>
    /// <param name="aPrimary">The first comparer to apply.</param>
    /// <param name="aSecondary">The comparer to apply to tied items.</param>
    /// <exception cref="EEnsureError">Either comparer is nil.</exception>
    class function ThenBy<T>(const aPrimary, aSecondary: IComparer<T>): IComparer<T>; static;

    /// <summary>Sorts nil references before all objects.</summary>
    /// <param name="aBase">The underlying ordering, or nil for the default.</param>
    class function NilFirst<T: class>(const aBase: IComparer<T> = nil): IComparer<T>; static;

    /// <summary>Sorts nil references after all objects.</summary>
    /// <param name="aBase">The underlying ordering, or nil for the default.</param>
    class function NilLast<T: class>(const aBase: IComparer<T> = nil): IComparer<T>; static;

    /// <summary>Orders strings using case-insensitive ordinal comparison.</summary>
    class function StringIgnoreCase: IComparer<string>; static;

    /// <summary>Orders strings using case-sensitive ordinal comparison.</summary>
    class function StringOrdinal: IComparer<string>; static;
  end;

  { Predefined IEqualityComparer<T> helpers (mostly thin wrappers over RTL singletons) }
  /// <summary>Provides equality comparers for matching values and using them as keys.</summary>
  Equality = record
  strict private
    type
      TKeyEqualityComparer<T, K> = class(TInterfacedObject, IEqualityComparer<T>)
      private
        fKeySelector: TConstFunc<T, K>;
        fComparer: IEqualityComparer<K>;
      public
        constructor Create(const aKeySelector: TConstFunc<T, K>; const aComparer: IEqualityComparer<K>);
        function Equals(const aLeft, aRight: T): boolean; reintroduce;
        function GetHashCode(const aValue: T): integer; reintroduce;
      end;

      TReferenceEqualityComparer<T: class> = class(TInterfacedObject, IEqualityComparer<T>)
      public
        function Equals(const aLeft, aRight: T): boolean; reintroduce;
        function GetHashCode(const aValue: T): integer; reintroduce;
      end;
  public
    /// <summary>Compares items for equality and hashes them by their selected keys.</summary>
    /// <param name="aKeySelector">Selects the key for each item.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    /// <exception cref="EEnsureError">The key selector is nil.</exception>
    class function By<T, K>(const aKeySelector: TConstFunc<T, K>;
      const aComparer: IEqualityComparer<K> = nil): IEqualityComparer<T>; static;

    /// <summary>Returns the default equality comparer for this type.</summary>
    class function Default<T>: IEqualityComparer<T>; static;

    /// <summary>Treats references as equal when they refer to the same object or are both nil.</summary>
    class function Reference<T: class>: IEqualityComparer<T>; static;

    /// <summary>Tests strings for ordinal equality without regard to case.</summary>
    class function StringIgnoreCase: IEqualityComparer<string>; static;

    /// <summary>Tests strings for case-sensitive ordinal equality.</summary>
    class function StringOrdinal: IEqualityComparer<string>; static;
  end;

  {-------------------------- exceptions ---------------------------- }

  /// <summary>Signals a failed precondition check.</summary>
  EEnsureError = class(Exception);

  /// <summary>Signals that too few values were supplied for the requested assignments.</summary>
  ELetException = class(Exception);

  {------------------ language extension functions ------------------ }

  /// <summary>Provides helpers for assigning values, creating arrays and choosing comparers.</summary>
  TLx = record
  strict private
    class procedure RaiseNotEnoughValues(const Need, Got: Integer); static;
  public
    { --- important: use Let for initialization and use Swap for exchanging values --- }

    // initialise the lhs values with the rhs values
    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    class procedure Let<T>(out A, B: T; const V1, V2: T); overload; static;

    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="C">Receives V3.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    /// <param name="V3">The value for C.</param>
    class procedure Let<T>(out A, B, C: T; const V1, V2, V3: T); overload; static;

    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="C">Receives V3.</param>
    /// <param name="D">Receives V4.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    /// <param name="V3">The value for C.</param>
    /// <param name="V4">The value for D.</param>
    class procedure Let<T>(out A, B, C, D: T; const V1, V2, V3, V4: T); overload; static;

    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="C">Receives V3.</param>
    /// <param name="D">Receives V4.</param>
    /// <param name="E">Receives V5.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    /// <param name="V3">The value for C.</param>
    /// <param name="V4">The value for D.</param>
    /// <param name="V5">The value for E.</param>
    class procedure Let<T>(out A, B, C, D, E: T; const V1, V2, V3, V4, V5: T); overload; static;

    // initialise the lhs values with the rhs values
    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    class procedure Let<T1, T2>(out A: T1; out B: T2; const V1: T1; const V2: T2); overload; static;

    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="C">Receives V3.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    /// <param name="V3">The value for C.</param>
    class procedure Let<T1, T2, T3>(out A: T1; out B: T2; out C: T3; const V1: T1; const V2: T2; const V3: T3); overload; static;

    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="C">Receives V3.</param>
    /// <param name="D">Receives V4.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    /// <param name="V3">The value for C.</param>
    /// <param name="V4">The value for D.</param>
    class procedure Let<T1, T2, T3, T4>(out A: T1; out B: T2; out C: T3; out D: T4; const V1: T1; const V2: T2; const V3: T3; const V4: T4); overload; static;

    /// <summary>Assigns each input to the corresponding output in order.</summary>
    /// <param name="A">Receives V1.</param>
    /// <param name="B">Receives V2.</param>
    /// <param name="C">Receives V3.</param>
    /// <param name="D">Receives V4.</param>
    /// <param name="E">Receives V5.</param>
    /// <param name="V1">The value for A.</param>
    /// <param name="V2">The value for B.</param>
    /// <param name="V3">The value for C.</param>
    /// <param name="V4">The value for D.</param>
    /// <param name="V5">The value for E.</param>
    class procedure Let<T1, T2, T3, T4, T5>(out A: T1; out B: T2; out C: T3; out D: T4; out E: T5; const V1: T1; const V2: T2; const V3: T3; const V4: T4; const V5: T5); overload; static;

    // initialise the lhs values with the rhs values
    /// <summary>Assigns array elements to the outputs in order.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    /// <exception cref="ELetException">The array contains fewer than 2 elements.</exception>
    class procedure Let<T>(out A, B: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    /// <exception cref="ELetException">The array contains fewer than 3 elements.</exception>
    class procedure Let<T>(out A, B, C: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="D">Receives element 3.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    /// <exception cref="ELetException">The array contains fewer than 4 elements.</exception>
    class procedure Let<T>(out A, B, C, D: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="D">Receives element 3.</param>
    /// <param name="E">Receives element 4.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    /// <exception cref="ELetException">The array contains fewer than 5 elements.</exception>
    class procedure Let<T>(out A, B, C, D, E: T; const Values: array of T); overload; static;

    // initialise the lhs values with the rhs values, use the default value if the rhs value is missing
    /// <summary>Assigns array elements to the outputs in order, using the default value of T for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOrDefault<T>(out A, B: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order, using the default value of T for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOrDefault<T>(out A, B, C: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order, using the default value of T for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="D">Receives element 3.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOrDefault<T>(out A, B, C, D: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order, using the default value of T for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="D">Receives element 3.</param>
    /// <param name="E">Receives element 4.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOrDefault<T>(out A, B, C, D, E: T; const Values: array of T); overload; static;

    // initialise the lhs values with the rhs values, use a fallback value if the rhs value is missing
    /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="Fallback">The value to use for each missing element.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOr<T>(out A, B: T; const Fallback: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="Fallback">The value to use for each missing element.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOr<T>(out A, B, C: T; const Fallback: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="D">Receives element 3.</param>
    /// <param name="Fallback">The value to use for each missing element.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOr<T>(out A, B, C, D: T; const Fallback: T; const Values: array of T); overload; static;

    /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
    /// <param name="A">Receives element 0.</param>
    /// <param name="B">Receives element 1.</param>
    /// <param name="C">Receives element 2.</param>
    /// <param name="D">Receives element 3.</param>
    /// <param name="E">Receives element 4.</param>
    /// <param name="Fallback">The value to use for each missing element.</param>
    /// <param name="Values">The source array. Extra elements are ignored.</param>
    class procedure LetOr<T>(out A, B, C, D, E: T; const Fallback: T; const Values: array of T); overload; static;

    /// <summary>Returns the supplied comparer or the default comparer if nil.</summary>
    /// <param name="aComparer">The preferred comparer.</param>
    class function Ensure<T>(const aComparer: IEqualityComparer<T> = nil): IEqualityComparer<T>; overload; static; inline;

    /// <summary>Returns the supplied comparer or the default comparer if nil.</summary>
    /// <param name="aComparer">The preferred comparer.</param>
    class function Ensure<T>(const aComparer: IComparer<T>): IComparer<T>; overload; static; inline;

    /// <summary>Exchanges the values of two variables.</summary>
    /// <param name="lhs">The first variable.</param>
    /// <param name="rhs">The second variable.</param>
    class procedure Swap<T>(var lhs: T; var rhs: T); static; inline;

    /// <summary>Creates an array containing the supplied items in order.</summary>
    /// <param name="aItems">The items to copy.</param>
    class function Arr<T>(const aItems: array of T): TArray<T>; static;
  end;

  {---------------------------- Outcome based types ------------------------- }

  /// <summary>Indicates whether an option contains a value.</summary>
  TOptionState = (
    // none has been set
    osNone,
    // some value has been set
    osSome);

  /// <summary>Indicates whether a result contains a successful value or a failure.</summary>
  TResultState = (
    // err has been set
    rsErr,
    // ok has been set
    rsOk);

  /// <summary>Indicates whether an operation succeeded or failed.</summary>
  TStatusState = (
    // ok has been set
    ssOk,
    // err has been set
    ssErr);

  {$region 'TOption<T>'}

  /// <summary>Represents an optional value that is absent by default.</summary>
  TOption<T> = record
  strict private
    fState: TOptionState;
    fValue: T;

    function GetValue: T;
    function GetValueOrDefault: T;
  public
    /// <summary>Returns the contained value.</summary>
    /// <exception cref="EEnsureError">The option is empty.</exception>
    property Value: T read GetValue;

    /// <summary>Returns the contained value or the default value of T when absent.</summary>
    property ValueOrDefault: T read GetValueOrDefault;

    /// <summary>Returns True if a value is present.</summary>
    function IsSome: Boolean;

    /// <summary>Returns True if no value is present.</summary>
    function IsNone: Boolean;

    /// <summary>Returns the value or a fallback when absent.</summary>
    /// <param name="aFallback">The value to return instead.</param>
    function OrElse(const aFallback: T): T;

    /// <summary>Computes a fallback only when the value is absent.</summary>
    /// <param name="aFunc">Computes the fallback value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function OrElseGet(const aFunc: TConstFunc<T>): T;

    /// <summary>Calls the procedure with the value when present.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure IfSome(const aProc: TConstProc<T>);

    /// <summary>Calls the procedure only when the value is absent.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure IfNone(const aProc: TProc);

    /// <summary>Runs the procedure that corresponds to the presence or absence of a value.</summary>
    /// <param name="aSomeProc">Receives the value when present.</param>
    /// <param name="aNoneProc">Runs when no value is present.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure Match(const aSomeProc: TConstProc<T>; const aNoneProc: TProc); overload;

    /// <summary>Returns the result of the function for the current option state.</summary>
    /// <param name="aSomeFunc">Computes the result from the value.</param>
    /// <param name="aNoneFunc">Computes the result when no value is present.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Match<R>(const aSomeFunc: TConstFunc<T, R>; const aNoneFunc: TFunc<R>): R; overload;

    /// <summary>Returns the option if its value passes the test, or None otherwise.</summary>
    /// <param name="aPredicate">Tests the value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Filter(const aPredicate: TConstFunc<T, Boolean>): TOption<T>;

    /// <summary>Runs an action on a present value and returns the original option.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Tap(const aProc: TConstProc<T>): TOption<T>;

    /// <summary>Stores a value in the option.</summary>
    /// <param name="aValue">The value to store.</param>
    procedure SetSome(const aValue: T); inline;

    /// <summary>Clears the option.</summary>
    procedure SetNone; inline;

    /// <summary>Returns True and supplies the value when present.</summary>
    /// <param name="aValue">Receives the value on success or the default value of T otherwise.</param>
    function TryGetValue(out aValue: T): boolean; inline;

    /// <summary>Returns True only if a value is present and passes the test.</summary>
    /// <param name="aPredicate">Tests the value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function IsSomeAnd(const aPredicate: TConstFunc<T, Boolean>): boolean;

    /// <summary>Creates an option containing the supplied value.</summary>
    /// <param name="aValue">The value to store.</param>
    class function Some(const aValue: T): TOption<T>; static; inline;

    /// <summary>Creates an empty option.</summary>
    class function None: TOption<T>; static; inline;

    /// <summary>Returns the computed value as an option, or None if the function raises an exception.</summary>
    /// <param name="aFunc">Computes the value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TryGet(const aFunc: TConstFunc<T>): TOption<T>; static; inline;

    /// <summary>Wraps a value in an option.</summary>
    /// <param name="aValue">The value to store.</param>
    class operator Implicit(const aValue: T): TOption<T>; overload; static; inline;

    /// <summary>Extracts the value from an option.</summary>
    /// <param name="aOption">The option to read.</param>
    /// <exception cref="EEnsureError">The option is empty.</exception>
    class operator Implicit(const aOption: TOption<T>): T; overload; static; inline;

    /// <summary>Starts the option with no value.</summary>
    class operator Initialize;
  end;

  {$endregion}

  {$region 'TStatus'}

  /// <summary>Reports success or failure for an operation that produces no value. The default is success.</summary>
  TStatus = record
  strict private
    fState: TStatusState;
    fError: string;
    fErrorToken: string;
    fErrorDetails: string;
  public
    /// <summary>Returns the failure message.</summary>
    property Error: string read fError;

    /// <summary>Returns the optional identifier for the failure.</summary>
    property ErrorToken: string read fErrorToken;

    /// <summary>Returns additional information about the failure.</summary>
    property ErrorDetails: string read fErrorDetails;

    /// <summary>Marks the operation as successful and clears any error.</summary>
    procedure SetOk;

    /// <summary>Records a failure with an optional message.</summary>
    /// <param name="aMessage">The failure message.</param>
    procedure SetErr(const aMessage: string = ''); overload;

    /// <summary>Records a failure with a formatted message.</summary>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    procedure SetErr(const aFormat: string; const aArgs: array of const); overload;

    /// <summary>Records a failure with an identifier, details and a message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aMessage">The failure message.</param>
    procedure SetErrEx(const aToken: string; const aDetails: string; const aMessage: string); overload;

    /// <summary>Records a failure with an identifier, details and a formatted message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    procedure SetErrEx(const aToken: string; const aDetails: string; const aFormat: string; const aArgs: array of const); overload;

    /// <summary>Runs the procedure on success.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure IfOk(const aProc: TProc);

    /// <summary>Runs the procedure on failure.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure IfErr(const aProc: TProc);

    /// <summary>Runs the procedure for the outcome of the operation.</summary>
    /// <param name="aOkProc">Runs on success.</param>
    /// <param name="aErrProc">Runs on failure.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure Match(const aOkProc: TProc; const aErrProc: TProc); overload;

    /// <summary>Returns the value computed for the outcome of the operation.</summary>
    /// <param name="aOkFunc">Computes the return value on success.</param>
    /// <param name="aErrFunc">Computes the return value from the failure message.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Match<R>(const aOkFunc: TConstFunc<R>; const aErrFunc: TConstFunc<string, R>): R; overload;

    /// <summary>Returns True if the operation failed.</summary>
    function IsErr: Boolean;

    /// <summary>Returns True if the operation succeeded.</summary>
    function IsOk: Boolean;

    /// <summary>Returns a copy with additional details appended on failure.</summary>
    /// <param name="aDetails">Additional information about the failure.</param>
    function WithContext(const aDetails: string): TStatus;

    /// <summary>Runs an action on success and returns the original status.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Tap(const aProc: TProc): TStatus;

    /// <summary>Passes the failure message to an action and returns the original status.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function TapError(const aProc: TConstProc<string>): TStatus;

    /// <summary>Runs an action and returns success or a failure with the exception message.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TryRun(const aProc: TProc): TStatus; static;

    /// <summary>Creates a successful status.</summary>
    class function Ok: TStatus; static; inline;

    /// <summary>Creates a failed status with an optional message.</summary>
    /// <param name="aMessage">The failure message.</param>
    class function Err(const aMessage: string = ''): TStatus; overload; static; inline;

    /// <summary>Creates a failed status with a formatted message.</summary>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    class function Err(const aFormat: string; const aArgs: array of const): TStatus; overload; static;

    /// <summary>Creates a failed status with an identifier, details and a message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aMessage">The failure message.</param>
    class function ErrEx(const aToken: string; const aDetails: string; const aMessage: string): TStatus; overload; static;

    /// <summary>Creates a failed status with an identifier, details and a formatted message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    class function ErrEx(const aToken: string; const aDetails: string; const aFormat: string; const aArgs: array of const): TStatus; overload; static;

    /// <summary>Starts the status as successful.</summary>
    class operator Initialize;
  end;

  {$endregion}

  {$region 'TResult<T>'}

  /// <summary>Represents a successful value or a failure. The default is failure.</summary>
  TResult<T> = record
  strict private
    fState: TResultState;
    fError: string;
    fErrorToken: string;
    fErrorDetails: string;
    fValue: T;

    function GetValue: T;
  public
    /// <summary>Returns the value of a successful result.</summary>
    /// <exception cref="EEnsureError">The result represents failure.</exception>
    property Value: T read GetValue;

    /// <summary>Returns the failure message.</summary>
    property Error: string read fError;

    /// <summary>Returns the optional identifier for the failure.</summary>
    property ErrorToken: string read fErrorToken;

    /// <summary>Returns additional information about the failure.</summary>
    property ErrorDetails: string read fErrorDetails;

    /// <summary>Returns True if the operation failed.</summary>
    function IsErr: Boolean;

    /// <summary>Returns True if the operation succeeded.</summary>
    function IsOk: Boolean;

    /// <summary>Returns the value on success or a fallback on failure.</summary>
    /// <param name="aFallback">The value to return instead.</param>
    function OrElse(const aFallback: T): T;

    /// <summary>Returns the value on success and computes a fallback only on failure.</summary>
    /// <param name="aFunc">Computes the fallback value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function OrElseGet(const aFunc: TConstFunc<T>): T;

    /// <summary>Passes the value to the procedure on success.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure IfOk(const aProc: TConstProc<T>);

    /// <summary>Runs the procedure on failure.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure IfErr(const aProc: TProc);

    /// <summary>Runs the procedure for the outcome of the operation.</summary>
    /// <param name="aOkProc">Receives the successful value.</param>
    /// <param name="aErrProc">Runs on failure.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    procedure Match(const aOkProc: TConstProc<T>; const aErrProc: TProc); overload;

    /// <summary>Returns the value computed for the outcome of the operation.</summary>
    /// <param name="aOkFunc">Computes the return value from the successful value.</param>
    /// <param name="aErrFunc">Computes the return value from the failure message.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Match<R>(const aOkFunc: TConstFunc<T, R>; const aErrFunc: TConstFunc<string, R>): R; overload;

    /// <summary>Passes the successful value to an action and returns the original result.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Tap(const aProc: TConstProc<T>): TResult<T>;

    /// <summary>Passes the failure message to an action and returns the original result.</summary>
    /// <param name="aProc">The action to run.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function TapError(const aProc: TConstProc<string>): TResult<T>;

    /// <summary>Turns a successful result into a failure if the value fails the test.</summary>
    /// <param name="aPredicate">Tests the value.</param>
    /// <param name="aError">The message to use on failure.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Validate(const aPredicate: TConstFunc<T, Boolean>; const aError: string): TResult<T>; overload;

    /// <summary>Returns a failure with a computed message if a successful value fails the test.</summary>
    /// <param name="aPredicate">Tests the value.</param>
    /// <param name="aErrorFunc">Builds the failure message from the rejected value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Validate(const aPredicate: TConstFunc<T, Boolean>; const aErrorFunc: TConstFunc<T, string>): TResult<T>; overload;

    /// <summary>Returns True and supplies the value on success.</summary>
    /// <param name="aValue">Receives the value on success or the default value of T otherwise.</param>
    function TryGetValue(out aValue: T): Boolean;

    /// <summary>Transforms a successful value and preserves any existing failure.</summary>
    /// <param name="aFunc">Transforms the successful value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    function Map<R>(const aFunc: TConstFunc<T, R>): TResult<R>;

    /// <summary>Returns a copy with additional details appended on failure.</summary>
    /// <param name="aDetails">Additional information about the failure.</param>
    function WithContext(const aDetails: string): TResult<T>;

    /// <summary>Stores a successful value and clears any error.</summary>
    /// <param name="aValue">The value to store.</param>
    procedure SetOk(const aValue: T);

    /// <summary>Stores the value from the option as a success or records a failure if it is absent.</summary>
    /// <param name="aOption">The option to read.</param>
    /// <param name="aError">The message to use on failure.</param>
    procedure SetOption(const aOption: TOption<T>; const aError: string);

    /// <summary>Records a failure with an optional message.</summary>
    /// <param name="aMessage">The failure message.</param>
    procedure SetErr(const aMessage: string = ''); overload;

    /// <summary>Records a failure with a formatted message.</summary>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    procedure SetErr(const aFormat: string; const aArgs: array of const); overload;

    /// <summary>Copies the failure from a status.</summary>
    /// <param name="aStatus">The failed status to copy.</param>
    /// <exception cref="EEnsureError">The status represents success.</exception>
    procedure SetErr(const aStatus: TStatus); overload;

    /// <summary>Records a failure with an identifier, details and a message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aMessage">The failure message.</param>
    procedure SetErrEx(const aToken: string; const aDetails: string; const aMessage: string); overload;

    /// <summary>Records a failure with an identifier, details and a formatted message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    procedure SetErrEx(const aToken: string; const aDetails: string; const aFormat: string; const aArgs: array of const); overload;

    /// <summary>Returns the computed value as a success or the exception message as a failure.</summary>
    /// <param name="aFunc">Computes the value.</param>
    /// <exception cref="EEnsureError">A required callback is nil.</exception>
    class function TryGet(const aFunc: TConstFunc<T>): TResult<T>; static; inline;

    /// <summary>Creates a successful result containing the given value.</summary>
    /// <param name="aValue">The value to store.</param>
    class function Ok(const aValue: T): TResult<T>; static; inline;

    /// <summary>Creates a failed result with an optional message.</summary>
    /// <param name="aMessage">The failure message.</param>
    class function Err(const aMessage: string = ''): TResult<T>; overload; static; inline;

    /// <summary>Creates a failed result with a formatted message.</summary>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    class function Err(const aFormat: string; const aArgs: array of const): TResult<T>; overload; static;

    /// <summary>Creates a failed result from an unsuccessful status.</summary>
    /// <param name="aStatus">The failed status to copy.</param>
    /// <exception cref="EEnsureError">The status represents success.</exception>
    class function Err(const aStatus: TStatus): TResult<T>; overload; static;

    /// <summary>Creates a failed result with an identifier, details and a message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aMessage">The failure message.</param>
    class function ErrEx(const aToken: string; const aDetails: string; const aMessage: string): TResult<T>; overload; static;

    /// <summary>Creates a failed result with an identifier, details and a formatted message.</summary>
    /// <param name="aToken">An identifier for the failure.</param>
    /// <param name="aDetails">Additional information about the failure.</param>
    /// <param name="aFormat">The format string for the failure message.</param>
    /// <param name="aArgs">The values to insert into the message.</param>
    /// <exception cref="EConvertError">The format string is invalid or its arguments do not match.</exception>
    class function ErrEx(const aToken: string; const aDetails: string; const aFormat: string; const aArgs: array of const): TResult<T>; overload; static;

    /// <summary>Converts a present value to success and an empty option to failure.</summary>
    /// <param name="aOption">The option to read.</param>
    /// <param name="aError">The message to use on failure.</param>
    class function Option(const aOption: TOption<T>; const aError: string): TResult<T>; overload; static; inline;

    /// <summary>Extracts the successful value from a result.</summary>
    /// <param name="aResult">The result to read.</param>
    /// <exception cref="EEnsureError">The result represents failure.</exception>
    class operator Implicit(const aResult: TResult<T>): T; overload; static; inline;

    /// <summary>Wraps a value in a successful result.</summary>
    /// <param name="aValue">The value to store.</param>
    class operator Implicit(const aValue: T): TResult<T>; overload; static; inline;

    /// <summary>Starts the result as a failure.</summary>
    class operator Initialize;
  end;

  {$endregion}

  {$region 'TLazy<T>'}

  /// <summary>Defers evaluation of a value until it is requested.</summary>
  /// <remarks>Not thread-safe. Copies maintain independent cached states.</remarks>
  TLazy<T> = record
  private
    fFunc: TFunc<T>;
    fValue: T;
    fHasValue: boolean;

    function GetValue: T;
  public
    /// <summary>Creates a lazy value from the specified factory.</summary>
    class function Create(const aFunc: TFunc<T>): TLazy<T>; static;

    /// <summary>Returns true if the value has been successfully evaluated.</summary>
    function IsEvaluated: boolean;

    /// <summary>Discards the cached value, allowing subsequent re-evaluation.</summary>
    procedure Reset;

    /// <summary>Attempts to retrieve the cached value without evaluating it.</summary>
    function TryValue(out aValue: T): boolean;

    /// <summary>Evaluates the factory if necessary and returns the cached value.</summary>
    property Value: T read GetValue;
  end;

  {$endregion}

  {$region 'TScope'}

  /// <summary>Runs deferred actions and frees owned objects when the scope ends.</summary>
  /// <remarks>Actions run in reverse registration order before objects are freed. Do not copy a scope while it holds objects or actions.</remarks>
  TScope = record
  strict private
{$IFDEF DEBUG}
    fInitialized: Boolean;
{$ENDIF}

    fItems: TArray<TObject>;
    fCount: Integer;
    fActions: TArray<TProc>;
    fActionCount: Integer;

    function Remove(aObj: TObject): Boolean;

    procedure Add(aObj: TObject);
    procedure Clear;
  public
    /// <summary>Returns ownership of a registered object to the caller, or nil if it was not registered.</summary>
    /// <param name="aObj">The object to release.</param>
    function Release<T: class>(aObj: T): T;

    /// <summary>Registers an object for automatic cleanup and returns it.</summary>
    /// <param name="aObj">The object to register, or nil to skip registration.</param>
    function Owns<T: class>(aObj: T): T; overload;

    /// <summary>Schedules an action to run when the scope ends.</summary>
    /// <param name="aAction">The action to run, or nil to do nothing.</param>
    procedure Defer(const aAction: System.SysUtils.TProc); overload;

    /// <summary>Allows assignment only between empty scopes.</summary>
    /// <param name="Dest">The destination scope.</param>
    /// <param name="Src">The source scope.</param>
    /// <exception cref="Exception">Either scope owns objects or has pending actions.</exception>
    class operator Assign(var  Dest: TScope; const [ref] Src: TScope);

    /// <summary>Starts an empty scope.</summary>
    class operator Initialize;

    /// <summary>Runs deferred actions before freeing owned objects.</summary>
    class operator Finalize;
  end;

  {$endregion}

  /// <summary>Receives an error notification.</summary>
  /// <param name="Sender">The service reporting the error.</param>
  /// <param name="Msg">The error message.</param>
  TErrorEvent = procedure(Sender: TObject; const Msg: string) of object;

  /// <summary>Reports errors to a shared handler and optionally raises exceptions.</summary>
  TError = class
  private
    fOnError: TErrorEvent;

    class var
      fInstance: TError;
  public
    /// <summary>Gets or sets the handler for error notifications.</summary>
    property OnError: TErrorEvent read fOnError write fOnError;

    /// <summary>Notifies the handler before raising an exception.</summary>
    /// <param name="aMsg">The error message.</param>
    /// <exception cref="Exception">Always raised with the supplied message.</exception>
    procedure Throw(const aMsg: string); overload;
    /// <summary>Notifies the handler before raising an exception.</summary>
    /// <param name="aException">The exception to raise.</param>
    /// <exception cref="Exception">The supplied exception is raised even if the handler fails.</exception>
    procedure Throw(const aException: Exception); overload;

    /// <summary>Sends the error message to the handler if one is assigned.</summary>
    /// <param name="aMsg">The error message.</param>
    procedure Notify(const aMsg: string); overload;
    /// <summary>Sends the error message to the handler if one is assigned.</summary>
    /// <param name="aException">The exception whose message to report.</param>
    procedure Notify(const aException: Exception); overload;

    /// <summary>Initialises the shared error service.</summary>
    class constructor Create;
    /// <summary>Releases the shared error service.</summary>
    class destructor Destroy;
  end;

  {$region 'TEnsure'}

  /// <summary>Checks preconditions in sequence and stops at the first failure.</summary>
  TEnsure = class
  private
    class var
      fInstance: TEnsure;

    procedure Throw(const aMsg: string); overload;
    procedure Throw(const aMessage, aDefault: string); overload;

    function HasItem<T>(
      const aItem: T;
      const aSource: TEnumerable<T>;
      const aComparer: IEqualityComparer<T>): boolean; overload;

    function HasItem<T>(
      const aItem: T;
      const aSource: TArray<T>;
      const aComparer: IEqualityComparer<T>): boolean; overload;

  public
    { Boolean validation }

    /// <summary>Checks that the condition evaluates to true.</summary>
    /// <param name="aCondition">The condition to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The condition is false.</exception>
    function IsTrue(const aCondition: boolean; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the condition evaluates to false.</summary>
    /// <param name="aCondition">The condition to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The condition is true.</exception>
    function IsFalse(const aCondition: boolean; const aMessage: string = ''): TEnsure;

    { Reference validation }

    /// <summary>Checks that the object reference is not nil.</summary>
    /// <param name="aObject">The object reference to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The object reference is nil.</exception>
    function IsAssigned(const aObject: TObject; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the interface reference is not nil.</summary>
    /// <param name="aInterface">The interface reference to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The interface reference is nil.</exception>
    function IsAssigned(const aInterface: IInterface; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the object reference is nil.</summary>
    /// <param name="aObject">The object reference to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The object reference is not nil.</exception>
    function IsNotAssigned(const aObject: TObject; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the interface reference is nil.</summary>
    /// <param name="aInterface">The interface reference to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The interface reference is not nil.</exception>
    function IsNotAssigned(const aInterface: IInterface; const aMessage: string = ''): TEnsure; overload;

    { Equality validation }

    /// <summary>Checks that the actual integer value equals the expected value.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The values are not equal.</exception>
    function AreEqual(const aExpected, aActual: int64; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the actual floating-point value equals the expected value.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The values compare as unequal.</exception>
    function AreEqual(const aExpected, aActual: double; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the actual string equals the expected string, using a case-sensitive comparison.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The strings are not equal.</exception>
    function AreEqual(const aExpected, aActual: string; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the actual integer value differs from the expected value.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The values are equal.</exception>
    function AreNotEqual(const aExpected, aActual: int64; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the actual floating-point value differs from the expected value.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The values compare as equal.</exception>
    function AreNotEqual(const aExpected, aActual: double; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the actual string differs from the expected string, using a case-sensitive comparison.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The strings are equal.</exception>
    function AreNotEqual(const aExpected, aActual: string; const aMessage: string = ''): TEnsure; overload;

    { Text validation }

    /// <summary>Checks that the actual string equals the expected string, ignoring differences in character case.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The strings differ under case-insensitive comparison.</exception>
    function AreEqualText(const aExpected, aActual: string; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the actual string differs from the expected string, ignoring differences in character case.</summary>
    /// <param name="aExpected">The reference value.</param>
    /// <param name="aActual">The value to compare.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The strings are equal under case-insensitive comparison.</exception>
    function AreNotEqualText(const aExpected, aActual: string; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the string is empty or consists entirely of whitespace characters.</summary>
    /// <param name="aText">The text to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The string contains one or more non-whitespace characters.</exception>
    function IsBlank(const aText: string; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the string contains at least one non-whitespace character.</summary>
    /// <param name="aText">The text to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The string is empty or consists entirely of whitespace.</exception>
    function IsNotBlank(const aText: string; const aMessage: string = ''): TEnsure;

    { Relational validation }

    /// <summary>Checks that the integer value is strictly less than the maximum.</summary>
    /// <param name="aMaximum">The upper limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value is greater than or equal to the maximum.</exception>
    function IsLess(const aMaximum, aValue: int64; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the floating-point value is strictly less than the maximum.</summary>
    /// <param name="aMaximum">The upper limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value does not compare as less than the maximum.</exception>
    function IsLess(const aMaximum, aValue: double; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the integer value is less than or equal to the maximum.</summary>
    /// <param name="aMaximum">The upper limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value is greater than the maximum.</exception>
    function IsLessOrEqual(const aMaximum, aValue: int64; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the floating-point value is less than or equal to the maximum.</summary>
    /// <param name="aMaximum">The upper limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value does not compare as less than or equal to the maximum.</exception>
    function IsLessOrEqual(const aMaximum, aValue: double; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the integer value is strictly greater than the minimum.</summary>
    /// <param name="aMinimum">The lower limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value is less than or equal to the minimum.</exception>
    function IsGreater(const aMinimum, aValue: int64; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the floating-point value is strictly greater than the minimum.</summary>
    /// <param name="aMinimum">The lower limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value does not compare as greater than the minimum.</exception>
    function IsGreater(const aMinimum, aValue: double; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the integer value is greater than or equal to the minimum.</summary>
    /// <param name="aMinimum">The lower limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value is less than the minimum.</exception>
    function IsGreaterOrEqual(const aMinimum, aValue: int64; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the floating-point value is greater than or equal to the minimum.</summary>
    /// <param name="aMinimum">The lower limit.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value does not compare as greater than or equal to the minimum.</exception>
    function IsGreaterOrEqual(const aMinimum, aValue: double; const aMessage: string = ''): TEnsure; overload;

    { Range validation }

    /// <summary>Checks that the integer value lies within an inclusive range.</summary>
    /// <param name="aMin">The inclusive lower bound.</param>
    /// <param name="aMax">The inclusive upper bound.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value lies outside the specified range.</exception>
    function InRange(const aMin, aMax, aValue: integer; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the integer value lies outside an inclusive range.</summary>
    /// <param name="aMin">The inclusive lower bound.</param>
    /// <param name="aMax">The inclusive upper bound.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value lies within the specified range.</exception>
    function NotInRange(const aMin, aMax, aValue: integer; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the integer value lies within a range with an inclusive lower bound and an exclusive upper bound.</summary>
    /// <param name="aMin">The inclusive lower bound.</param>
    /// <param name="aExclusiveMax">The exclusive upper bound.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value lies outside the specified range.</exception>
    function InExcRange(const aMin, aExclusiveMax, aValue: integer; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the integer value lies outside a range with an inclusive lower bound and an exclusive upper bound.</summary>
    /// <param name="aMin">The inclusive lower bound.</param>
    /// <param name="aExclusiveMax">The exclusive upper bound.</param>
    /// <param name="aValue">The value to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The value lies within the specified range.</exception>
    function NotInExcRange(const aMin, aExclusiveMax, aValue: integer; const aMessage: string = ''): TEnsure;

    { Collection validation }

    /// <summary>Checks that the list exists and contains no elements.</summary>
    /// <param name="aList">The list to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The list is nil or contains one or more elements.</exception>
    function IsEmpty<T>(const aList: TList<T>; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the dynamic array contains no elements.</summary>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The array contains one or more elements.</exception>
    function IsEmpty<T>(const aSource: TArray<T>; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the enumerable exists and yields no elements.</summary>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The enumerable is nil or yields one or more elements.</exception>
    function IsEmpty<T>(const aSource: TEnumerable<T>; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the list exists and contains at least one element.</summary>
    /// <param name="aList">The list to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The list is nil or empty.</exception>
    function IsNotEmpty<T>(const aList: TList<T>; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the dynamic array contains at least one element.</summary>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The array is nil or empty.</exception>
    function IsNotEmpty<T>(const aSource: TArray<T>; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the enumerable exists and yields at least one element.</summary>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The enumerable is nil or yields no elements.</exception>
    function IsNotEmpty<T>(const aSource: TEnumerable<T>; const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the enumerable contains at least one element equal to the item.</summary>
    /// <param name="aItem">The item to find.</param>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The enumerable is nil or contains no matching element.</exception>
    function Contains<T>(
      const aItem: T;
      const aSource: TEnumerable<T>;
      const aComparer: IEqualityComparer<T> = nil;
      const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the dynamic array contains at least one element equal to the item.</summary>
    /// <param name="aItem">The item to find.</param>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The array contains no matching element.</exception>
    function Contains<T>(
      const aItem: T;
      const aSource: TArray<T>;
      const aComparer: IEqualityComparer<T> = nil;
      const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the enumerable contains no element equal to the item.</summary>
    /// <param name="aItem">The item to find.</param>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The enumerable is nil or contains a matching element.</exception>
    function DoesNotContain<T>(
      const aItem: T;
      const aSource: TEnumerable<T>;
      const aComparer: IEqualityComparer<T> = nil;
      const aMessage: string = ''): TEnsure; overload;

    /// <summary>Checks that the dynamic array contains no element equal to the item.</summary>
    /// <param name="aItem">The item to find.</param>
    /// <param name="aSource">The sequence to check.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The array contains a matching element.</exception>
    function DoesNotContain<T>(
      const aItem: T;
      const aSource: TArray<T>;
      const aComparer: IEqualityComparer<T> = nil;
      const aMessage: string = ''): TEnsure; overload;

    { Filesystem validation }

    /// <summary>Checks that a file exists at the specified filesystem path.</summary>
    /// <param name="aFilePath">The file name or path to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The file existence check returns false.</exception>
    function FileExists(const aFilePath: string; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that no file exists at the specified filesystem path.</summary>
    /// <param name="aFilePath">The file name or path to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The file existence check returns true.</exception>
    function FileDoesNotExist(const aFilePath: string; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the filesystem path exists.</summary>
    /// <param name="aPath">The path to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The path existence check returns false.</exception>
    function PathExists(const aPath: string; const aMessage: string = ''): TEnsure;

    /// <summary>Checks that the filesystem path does not exist.</summary>
    /// <param name="aPath">The path to check.</param>
    /// <param name="aMessage">Optional message to use if the check fails.</param>
    /// <exception cref="EEnsureError">The path existence check returns true.</exception>
    function PathDoesNotExist(const aPath: string; const aMessage: string = ''): TEnsure;

    { Lifecycle }

    /// <summary>Initialises the shared TEnsure instance.</summary>
    class constructor Create;

    /// <summary>Releases the shared TEnsure instance.</summary>
    class destructor Destroy;
  end;

  {$endregion}

  {$region 'Match and Select'}

  /// <summary>Supports selecting a result by matching a value against candidates.</summary>
  TMatch<T, R> = class
  private
    type
      IMatcher = interface
        ['{932B887C-6260-49A5-86A4-E8D51EFC1EDF}']
        /// <summary>Selects the result if this is the first matching candidate.</summary>
        /// <param name="aMatch">The candidate to compare.</param>
        /// <param name="aResult">The result to select.</param>
        function By(const aMatch: T; const aResult: R): IMatcher;

        /// <summary>Returns the selected result or the fallback if nothing matched.</summary>
        /// <param name="aResult">The fallback result.</param>
        function Default(const aResult: R): R;

        /// <summary>Returns the selected result or raises an exception if nothing matched.</summary>
        /// <param name="aMsg">The exception message.</param>
        /// <exception cref="Exception">No match was found.</exception>
        function Throw(const aMsg: string): R;

        /// <summary>Returns the selected result as an option, or None if nothing matched.</summary>
        function ToOption: TOption<R>;

        /// <summary>Returns the selected result as a success, or a failure if nothing matched.</summary>
        /// <param name="aError">The failure message.</param>
        function ToResult(const aError: string): TResult<R>;
      end;

      Matcher = class(TTransient, IMatcher)
      private
        fResult: R;
        fValue: T;
        fMatched: boolean;
        fComparer: IEqualityComparer<T>;

        constructor Create(const aValue: T; const aComparer: IEqualityComparer<T>);
      public
        function By(const aMatch: T; const aResult: R): IMatcher;
        function Default(const aResult: R): R;
        function Throw(const aMsg: string): R;
        function ToOption: TOption<R>;
        function ToResult(const aError: string): TResult<R>;
      end;
  end;

  /// <summary>Supports selecting a result by testing conditions in order.</summary>
  TSelect<R> = class
  private
    type
      ISelector = interface
        ['{3BA6F1FD-48E9-43C0-AE69-D9B23DCB3ED2}']
        /// <summary>Selects the result if this is the first true condition.</summary>
        /// <param name="aCondition">The condition to test.</param>
        /// <param name="aResult">The result to select.</param>
        function By(const aCondition: boolean; const aResult: R): ISelector;

        /// <summary>Returns the selected result or the fallback if nothing matched.</summary>
        /// <param name="aResult">The fallback result.</param>
        function Default(const aResult: R): R;

        /// <summary>Returns the selected result or raises an exception if nothing matched.</summary>
        /// <param name="aMsg">The exception message.</param>
        /// <exception cref="Exception">No match was found.</exception>
        function Throw(const aMsg: string): R;

        /// <summary>Returns the selected result as an option, or None if nothing matched.</summary>
        function ToOption: TOption<R>;

        /// <summary>Returns the selected result as a success, or a failure if nothing matched.</summary>
        /// <param name="aError">The failure message.</param>
        function ToResult(const aError: string): TResult<R>;
      end;

      Selector = class(TTransient, ISelector)
      private
        fResult: R;
        fMatched: boolean;

        constructor Create;
      public
        function By(const aCondition: boolean; const aResult: R): ISelector;
        function Default(const aResult: R): R;
        function Throw(const aMsg: string): R;
        function ToOption: TOption<R>;
        function ToResult(const aError: string): TResult<R>;
      end;
  end;

  /// <summary>Selects the result of the first true condition.</summary>
  Select<R> = class
  public
    /// <summary>Selects the result if this is the first true condition.</summary>
    /// <param name="aCondition">The condition to test.</param>
    /// <param name="aResult">The result to select.</param>
    class function By(const aCondition: boolean; const aResult: R): TSelect<R>.ISelector;
  end;

  /// <summary>Selects the result of the first matching candidate.</summary>
  Match<T, R> = class(TMatch<T, R>)
  public
    /// <summary>Starts a search for the first matching candidate.</summary>
    /// <param name="aValue">The value to match.</param>
    /// <param name="aComparer">The comparer to use, or nil for the default.</param>
    class function Given(const aValue: T; const aComparer: IEqualityComparer<T> = nil): TMatch<T, R>.IMatcher;
  end;

  /// <summary>Matches the first equal string using case-insensitive ordinal comparison.</summary>
  MatchText<R> = class(TMatch<string, R>)
  public
    /// <summary>Starts a case-insensitive search for the first matching candidate.</summary>
    /// <param name="aValue">The value to match.</param>
    class function Given(const aValue: string): TMatch<string, R>.IMatcher;
  end;

  /// <summary>Matches the first equal string using case-sensitive ordinal comparison.</summary>
  MatchStr<R> = class(TMatch<string, R>)
  public
    /// <summary>Starts a case-sensitive search for the first matching candidate.</summary>
    /// <param name="aValue">The value to match.</param>
    class function Given(const aValue: string): TMatch<string, R>.IMatcher;
  end;

  {$endregion}

  /// <summary>Returns the shared validator for chaining precondition checks.</summary>
  /// <remarks>Do not free the shared validator.</remarks>
  function Ensure: TEnsure;

  /// <summary>Returns the shared error notification service.</summary>
  /// <remarks>Do not free the shared service.</remarks>
  function Error: TError;

  /// <summary>Assigns each input to the corresponding output in order.</summary>
  /// <param name="a">Receives v1.</param>
  /// <param name="b">Receives v2.</param>
  /// <param name="v1">The value for a.</param>
  /// <param name="v2">The value for b.</param>
  procedure Let(out a, b: integer; v1, v2: integer); overload;

  /// <summary>Assigns each input to the corresponding output in order.</summary>
  /// <param name="a">Receives v1.</param>
  /// <param name="b">Receives v2.</param>
  /// <param name="c">Receives v3.</param>
  /// <param name="v1">The value for a.</param>
  /// <param name="v2">The value for b.</param>
  /// <param name="v3">The value for c.</param>
  procedure Let(out a, b, c: integer; v1, v2, v3: integer); overload;

  /// <summary>Assigns each input to the corresponding output in order.</summary>
  /// <param name="a">Receives v1.</param>
  /// <param name="b">Receives v2.</param>
  /// <param name="c">Receives v3.</param>
  /// <param name="d">Receives v4.</param>
  /// <param name="v1">The value for a.</param>
  /// <param name="v2">The value for b.</param>
  /// <param name="v3">The value for c.</param>
  /// <param name="v4">The value for d.</param>
  procedure Let(out a, b, c, d: integer; v1, v2, v3, v4: integer); overload;

  /// <summary>Assigns each input to the corresponding output in order.</summary>
  /// <param name="a">Receives v1.</param>
  /// <param name="b">Receives v2.</param>
  /// <param name="c">Receives v3.</param>
  /// <param name="d">Receives v4.</param>
  /// <param name="e">Receives v5.</param>
  /// <param name="v1">The value for a.</param>
  /// <param name="v2">The value for b.</param>
  /// <param name="v3">The value for c.</param>
  /// <param name="v4">The value for d.</param>
  /// <param name="v5">The value for e.</param>
  procedure Let(out a, b, c, d, e: integer; v1, v2, v3, v4, v5: integer); overload;

  /// <summary>Assigns each input to the corresponding output in order.</summary>
  /// <param name="a">Receives v1.</param>
  /// <param name="b">Receives v2.</param>
  /// <param name="c">Receives v3.</param>
  /// <param name="d">Receives v4.</param>
  /// <param name="e">Receives v5.</param>
  /// <param name="f">Receives v6.</param>
  /// <param name="v1">The value for a.</param>
  /// <param name="v2">The value for b.</param>
  /// <param name="v3">The value for c.</param>
  /// <param name="v4">The value for d.</param>
  /// <param name="v5">The value for e.</param>
  /// <param name="v6">The value for f.</param>
  procedure Let(out a, b, c, d, e, f: integer; v1, v2, v3, v4, v5, v6: integer); overload;

  /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
  /// <param name="a">Receives element 0.</param>
  /// <param name="b">Receives element 1.</param>
  /// <param name="fallback">The value to use for each missing element.</param>
  /// <param name="Values">The source array. Extra elements are ignored.</param>
  procedure Let(out a, b: integer; const fallback: integer; const Values: array of integer); overload;

  /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
  /// <param name="a">Receives element 0.</param>
  /// <param name="b">Receives element 1.</param>
  /// <param name="c">Receives element 2.</param>
  /// <param name="fallback">The value to use for each missing element.</param>
  /// <param name="Values">The source array. Extra elements are ignored.</param>
  procedure Let(out a, b, c: integer; const fallback: integer; const Values: array of integer); overload;

  /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
  /// <param name="a">Receives element 0.</param>
  /// <param name="b">Receives element 1.</param>
  /// <param name="c">Receives element 2.</param>
  /// <param name="d">Receives element 3.</param>
  /// <param name="fallback">The value to use for each missing element.</param>
  /// <param name="Values">The source array. Extra elements are ignored.</param>
  procedure Let(out a, b, c, d: integer; const fallback: integer; const Values: array of integer); overload;

  /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
  /// <param name="a">Receives element 0.</param>
  /// <param name="b">Receives element 1.</param>
  /// <param name="c">Receives element 2.</param>
  /// <param name="d">Receives element 3.</param>
  /// <param name="e">Receives element 4.</param>
  /// <param name="fallback">The value to use for each missing element.</param>
  /// <param name="Values">The source array. Extra elements are ignored.</param>
  procedure Let(out a, b, c, d, e: integer; const fallback: integer; const Values: array of integer); overload;

  /// <summary>Assigns array elements to the outputs in order, using the fallback for missing elements.</summary>
  /// <param name="a">Receives element 0.</param>
  /// <param name="b">Receives element 1.</param>
  /// <param name="c">Receives element 2.</param>
  /// <param name="d">Receives element 3.</param>
  /// <param name="e">Receives element 4.</param>
  /// <param name="f">Receives element 5.</param>
  /// <param name="fallback">The value to use for each missing element.</param>
  /// <param name="Values">The source array. Extra elements are ignored.</param>
  procedure Let(out a, b, c, d, e, f: integer; const fallback: integer; const Values: array of integer); overload;

  /// <summary>Creates an array containing the supplied items in order.</summary>
  /// <param name="aItems">The items to copy.</param>
  function IntArr(const aItems: array of integer): TInts;

  /// <summary>Creates an array containing the supplied items in order.</summary>
  /// <param name="aItems">The items to copy.</param>
  function StrArr(const aItems: array of string): TStrs;

  /// <summary>Creates an array containing the supplied items in order.</summary>
  /// <param name="aItems">The items to copy.</param>
  function NumArr(const aItems: array of double): TNums;

const
  STATE_INIT_ERROR   = 'State has already been initialized error.';
  STATE_ACCESS_ERROR = 'Cannot access value of None';

implementation

uses
  System.Classes,
  System.IOUtils;

{ functions }

{----------------------------------------------------------------------------------------------------------------------}
function Ensure: TEnsure;
begin
  Result := TEnsure.fInstance;
end;

{----------------------------------------------------------------------------------------------------------------------}
function Error: TError;
begin
  Result := TError.fInstance;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b: integer; v1, v2: integer);
begin
  a := v1;
  b := v2;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c: integer; v1, v2, v3: integer);
begin
  a := v1;
  b := v2;
  c := v3;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c, d: integer; v1, v2, v3, v4: integer);
begin
  a := v1;
  b := v2;
  c := v3;
  d := v4;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c, d, e: integer; v1, v2, v3, v4, v5: integer);
begin
  a := v1;
  b := v2;
  c := v3;
  d := v4;
  e := v5;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c, d, e, f: integer; v1, v2, v3, v4, v5, v6: integer);
begin
  a := v1;
  b := v2;
  c := v3;
  d := v4;
  e := v5;
  f := v6;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b: integer; const fallback: integer; const values: array of integer);
begin
  a := fallback;
  b := fallback;

  if Length(values) = 0 then exit;
  a := values[0];

  if Length(values) > 1 then
    b := values[1];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c: integer; const fallback: integer; const values: array of integer);
begin
  a := fallback;
  b := fallback;
  c := fallback;

  if Length(values) = 0 then exit;
  a := values[0];

  if Length(values) = 1 then exit;
  b := values[1];

  if Length(values) > 2 then
    c := values[2];
end;


{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c, d: integer; const fallback: integer; const values: array of integer);
begin
  a := fallback;
  b := fallback;
  c := fallback;
  d := fallback;

  if Length(values) = 0 then exit;
  a := values[0];

  if Length(values) = 1 then exit;
  b := values[1];

  if Length(values) = 2 then exit;
  c := values[2];

  if Length(values) > 3 then
    d := values[3];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c, d, e: integer; const fallback: integer; const values: array of integer);
begin
  a := fallback;
  b := fallback;
  c := fallback;
  d := fallback;
  e := fallback;

  if Length(values) = 0 then exit;
  a := values[0];

  if Length(values) = 1 then exit;
  b := values[1];

  if Length(values) = 2 then exit;
  c := values[2];

  if Length(values) = 3 then exit;
  d := values[3];

  if Length(values) > 4 then
  e := values[4];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure Let(out a, b, c, d, e, f: integer; const fallback: integer; const values: array of integer);
begin
  a := fallback;
  b := fallback;
  c := fallback;
  d := fallback;
  e := fallback;
  f := fallback;

  if Length(values) = 0 then exit;
  a := values[0];

  if Length(values) = 1 then exit;
  b := values[1];

  if Length(values) = 2 then exit;
  c := values[2];

  if Length(values) = 3 then exit;
  d := values[3];

  if Length(values) = 4 then exit;
  e := values[4];

  if Length(values) > 5 then
  f := values[5];
end;

{----------------------------------------------------------------------------------------------------------------------}
function IntArr(const aItems: array of integer): TInts;
begin
  Result := TLx.Arr<integer>(aItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function StrArr(const aItems: array of string): TStrs;
begin
  Result := TLx.Arr<string>(aItems);
end;

{----------------------------------------------------------------------------------------------------------------------}
function NumArr(const aItems: array of double): TNums;
begin
  Result := TLx.Arr<double>(aItems);
end;

{ Validations }

{----------------------------------------------------------------------------------------------------------------------}
constructor TValidationError.Create(const aMemberName, aDetails: string);
begin
  MemberName := aMemberName;
  Details    := aDetails;
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor EValidationError.Create(const aErrors: TArray<TValidationError>);
begin
  var details: string;

  case Length(aErrors) of
    0: details := 'Validation failed';
    1: details := aErrors[0].Details;
  else
    details := Format('Validation failed (%d errors)', [Length(aErrors)])
  end;

  inherited Create(details);

  fErrors := Copy(aErrors, 0, Length(aErrors));
end;

{ TLx }

{----------------------------------------------------------------------------------------------------------------------}
class function TLx.Arr<T>(const aItems: array of T): TArray<T>;
begin
  SetLength(Result, Length(aItems));

  for var i := 0 to High(aItems) do
    Result[i] := aItems[i];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Swap<T>(var lhs: T; var rhs: T);
var
  lTemp: T;
begin
  lTemp := lhs;
  lhs   := rhs;
  rhs   := lTemp;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.RaiseNotEnoughValues(const Need, Got: Integer);
begin
  raise ELetException.CreateFmt('Let: expected at least %d value(s) but got %d.', [Need, Got]);
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B: T; const V1, V2: T);
begin
  A := V1;
  B := V2;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B, C: T; const V1, V2, V3: T);
begin
  A := V1;
  B := V2;
  C := V3;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B, C, D: T; const V1, V2, V3, V4: T);
begin
  A := V1;
  B := V2;
  C := V3;
  D := V4;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B, C, D, E: T; const V1, V2, V3, V4, V5: T);
begin
  A := V1;
  B := V2;
  C := V3;
  D := V4;
  E := V5;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T1, T2>(out A: T1; out B: T2; const V1: T1; const V2: T2);
begin
  A := V1;
  B := V2;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T1, T2, T3>(out A: T1; out B: T2; out C: T3; const V1: T1; const V2: T2; const V3: T3);
begin
  A := V1;
  B := V2;
  C := V3;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T1, T2, T3, T4>(out A: T1; out B: T2; out C: T3; out D: T4; const V1: T1; const V2: T2; const V3: T3; const V4: T4);
begin
  A := V1;
  B := V2;
  C := V3;
  D := V4;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T1, T2, T3, T4, T5>(out A: T1; out B: T2; out C: T3; out D: T4; out E: T5; const V1: T1; const V2: T2; const V3: T3; const V4: T4; const V5: T5);
begin
  A := V1;
  B := V2;
  C := V3;
  D := V4;
  E := V5;
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B: T; const Values: array of T);
begin
  if Length(Values) < 2 then
    RaiseNotEnoughValues(2, Length(Values));

  A := Values[0];
  B := Values[1];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B, C: T; const Values: array of T);
begin
  if Length(Values) < 3 then
    RaiseNotEnoughValues(3, Length(Values));

  A := Values[0];
  B := Values[1];
  C := Values[2];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B, C, D: T; const Values: array of T);
begin
  if Length(Values) < 4 then
    RaiseNotEnoughValues(4, Length(Values));

  A := Values[0];
  B := Values[1];
  C := Values[2];
  D := Values[3];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.Let<T>(out A, B, C, D, E: T; const Values: array of T);
begin
  if Length(Values) < 5 then
    RaiseNotEnoughValues(5, Length(Values));

  A := Values[0];
  B := Values[1];
  C := Values[2];
  D := Values[3];
  E := Values[4];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOrDefault<T>(out A, B: T; const Values: array of T);
begin
  A := Default(T);
  B := Default(T);

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOrDefault<T>(out A, B, C: T; const Values: array of T);
begin
  A := Default(T);
  B := Default(T);
  C := Default(T);

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
  if Length(Values) > 2 then C := Values[2];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOrDefault<T>(out A, B, C, D: T; const Values: array of T);
begin
  A := Default(T);
  B := Default(T);
  C := Default(T);
  D := Default(T);

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
  if Length(Values) > 2 then C := Values[2];
  if Length(Values) > 3 then D := Values[3];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOrDefault<T>(out A, B, C, D, E: T; const Values: array of T);
begin
  A := Default(T);
  B := Default(T);
  C := Default(T);
  D := Default(T);
  E := Default(T);

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
  if Length(Values) > 2 then C := Values[2];
  if Length(Values) > 3 then D := Values[3];
  if Length(Values) > 4 then E := Values[4];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOr<T>(out A, B: T; const Fallback: T; const Values: array of T);
begin
  A := Fallback;
  B := Fallback;

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOr<T>(out A, B, C: T; const Fallback: T; const Values: array of T);
begin
  A := Fallback;
  B := Fallback;
  C := Fallback;

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
  if Length(Values) > 2 then C := Values[2];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOr<T>(out A, B, C, D: T; const Fallback: T; const Values: array of T);
begin
  A := Fallback;
  B := Fallback;
  C := Fallback;
  D := Fallback;

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
  if Length(Values) > 2 then C := Values[2];
  if Length(Values) > 3 then D := Values[3];
end;

{----------------------------------------------------------------------------------------------------------------------}
class procedure TLx.LetOr<T>(out A, B, C, D, E: T; const Fallback: T; const Values: array of T);
begin
  A := Fallback;
  B := Fallback;
  C := Fallback;
  D := Fallback;
  E := Fallback;

  if Length(Values) > 0 then A := Values[0];
  if Length(Values) > 1 then B := Values[1];
  if Length(Values) > 2 then C := Values[2];
  if Length(Values) > 3 then D := Values[3];
  if Length(Values) > 4 then E := Values[4];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TLx.Ensure<T>(const aComparer: IEqualityComparer<T>): IEqualityComparer<T>;
begin
 Result := if Assigned(aComparer) then aComparer else TEqualityComparer<T>.Default;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TLx.Ensure<T>(const aComparer: IComparer<T>): IComparer<T>;
begin
 Result := if Assigned(aComparer) then aComparer else TComparer<T>.Default;
end;

{ TIndexRange }

{----------------------------------------------------------------------------------------------------------------------}
function TIndexRange.Count: integer;
begin
  Result := Upper - Lower;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TIndexRange.IsEmpty: boolean;
begin
  Result := Lower = Upper;
end;

{$region 'TOption<T>'}

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.IsNone: Boolean;
begin
  Result := fState <> osSome;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.IsSome: Boolean;
begin
  Result := fState = osSome;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.GetValue: T;
begin
  Ensure.IsTrue(fState = osSome, STATE_ACCESS_ERROR);

  Result := fValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.GetValueOrDefault: T;
begin
  if fState = osSome then
    Result := fValue
  else
    Result := default(T);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TOption<T>.SetSome(const aValue: T);
begin
  fValue := aValue;
  fState := osSome;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TOption<T>.SetNone;
begin
  fValue := Default(T);
  fState := osNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.Filter(const aPredicate: TConstFunc<T, Boolean>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Expected (filter) function is missing');

  if fState <> osSome then exit(self);

  if aPredicate(self.Value) then
    exit(self);

  Result := TOption<T>.None;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.OrElse(const aFallback: T): T;
begin
  if fState = osSome then
    Result := fValue
  else
    Result := aFallback;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.OrElseGet(const aFunc: TConstFunc<T>): T;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Expected (else) function is missing');

  if fState = osSome then
    Result := fValue
  else
    Result := aFunc;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TOption<T>.Match(const aSomeProc: TConstProc<T>; const aNoneProc: TProc);
begin
  Ensure.IsTrue(Assigned(aSomeProc), 'Expected (some) procedure is missing')
        .IsTrue(Assigned(aNoneProc), 'Expected (none) procedure is missing');

  if fState = osSome then
    aSomeProc(fValue)
  else
    aNoneProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.Match<R>(const aSomeFunc: TConstFunc<T, R>; const aNoneFunc: TFunc<R>): R;
begin
  Ensure.IsTrue(Assigned(aSomeFunc), 'Expected (some) procedure is missing')
        .IsTrue(Assigned(aNoneFunc), 'Expected (none) procedure is missing');

 if fState = osSome then
    Result := aSomeFunc(fValue)
  else
    Result := aNoneFunc();
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TOption<T>.IfNone(const aProc: TProc);
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (none) procedure is missing');

  if fState <> osSome then
    aProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TOption<T>.IfSome(const aProc: TConstProc<T>);
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (some) procedure is missing');

  if fState = osSome then
    aProc(fValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.Tap(const aProc: TConstProc<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (tap) procedure is missing');

  if self.IsSome then
    aProc(Self.Value);

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TOption<T>.TryGet(const aFunc: TConstFunc<T>): TOption<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Expected function is missing');

  try
    Result.SetSome(aFunc());
  except
    Result.SetNone;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.TryGetValue(out aValue: T): boolean;
begin
  if IsSome then
  begin
    aValue := fValue;
    exit(true);
  end;

  aValue := default(T);
  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TOption<T>.IsSomeAnd(const aPredicate: TConstFunc<T, Boolean>): boolean;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Expected predicate is missing');

  if IsNone then exit(false);

  Result := aPredicate(fValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TOption<T>.Some(const aValue: T): TOption<T>;
begin
  Result.SetSome(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TOption<T>.None: TOption<T>;
begin
  Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TOption<T>.Implicit(const aOption: TOption<T>): T;
begin
  Result := aOption.Value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TOption<T>.Implicit(const aValue: T): TOption<T>;
begin
  Result.SetSome(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TOption<T>.Initialize;
begin
  fState := osNone;
end;

{$endregion}

{$region 'TResult<T>'}

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.IsErr: Boolean;
begin
  Result := fState <> rsOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.IsOk: Boolean;
begin
  Result := fState = rsOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.Validate(const aPredicate: TConstFunc<T, Boolean>; const aError: string): TResult<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Expected predicate is missing');

  if (fState <> rsOk) then
    exit(Self);

  if (aPredicate(fValue)) then
    exit(Self);

  Result := TResult<T>.Err(aError);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.Validate(const aPredicate: TConstFunc<T, Boolean>; const aErrorFunc: TConstFunc<T, string>): TResult<T>;
begin
  Ensure.IsTrue(Assigned(aPredicate), 'Expected predicate is missing');
  Ensure.IsTrue(Assigned(aErrorFunc), 'Expected error function is missing');

  if (fState <> rsOk) then
    exit(Self);

  if (aPredicate(fValue)) then
    exit(Self);

  Result := TResult<T>.Err(aErrorFunc(fValue));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.GetValue: T;
begin
  Ensure.IsTrue(fState = rsOk, STATE_ACCESS_ERROR);

  Result := fValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.OrElse(const aFallback: T): T;
begin
  if fState = rsOk then
    Result := fValue
  else
    Result := aFallback;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.OrElseGet(const aFunc: TConstFunc<T>): T;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Expected (else) function is missing');

  if fState = rsOk then
    Result := fValue
  else
    Result := aFunc;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.IfErr(const aProc: TProc);
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (err) procedure is missing');

  if fState <> rsOk then
    aProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.IfOk(const aProc: TConstProc<T>);
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (ok) procedure is missing');

  if fState = rsOk then
    aProc(fValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.Match(const aOkProc: TConstProc<T>; const aErrProc: TProc);
begin
  Ensure.IsTrue(Assigned(aOkProc),  'Expected (ok) procedure is missing')
        .IsTrue(Assigned(aErrProc), 'Expected (err) procedure is missing');

  if fState = rsOk then
    aOkProc(fValue)
  else
    aErrProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.Match<R>(const aOkFunc: TConstFunc<T, R>; const aErrFunc: TConstFunc<string, R>): R;
begin
  Ensure.IsTrue(Assigned(aOkFunc),  'Expected (ok) procedure is missing')
        .IsTrue(Assigned(aErrFunc), 'Expected (err) procedure is missing');

  if fState = rsOk then
    Result := aOkFunc(fValue)
  else
    Result := aErrFunc(fError);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetOk(const aValue: T);
begin
  fValue := aValue;

  fError := '';
  fErrorToken := '';
  fErrorDetails := '';

  fState := rsOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetOption(const aOption: TOption<T>; const aError: string);
begin
  if aOption.IsSome then
    SetOk(aOption.Value)
  else
    SetErr(aError);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetErr(const aMessage: string);
begin
  SetErrEx('', '', aMessage);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetErr(const aFormat: string; const aArgs: array of const);
begin
  SetErrEx('', '', Format(aFormat, aArgs));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetErr(const aStatus: TStatus);
begin
  Ensure.IsTrue(aStatus.IsErr, 'Expected an unsuccessful status');

  SetErrEx(aStatus.ErrorToken, aStatus.ErrorDetails, aStatus.Error);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetErrEx(const aToken, aDetails, aFormat: string; const aArgs: array of const);
begin
  SetErrEx(aToken, aDetails, Format(aFormat, aArgs));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TResult<T>.SetErrEx(const aToken, aDetails, aMessage: string);
begin
  fValue := Default(T);

  fError := aMessage;
  fErrorToken := aToken;
  fErrorDetails := aDetails;

  fState := rsErr;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.WithContext(const aDetails: string): TResult<T>;
begin
  Result := Self;

  if (Result.fState <> rsOk) and (aDetails <> '') then
  begin
    if Result.fErrorDetails <> '' then
      Result.fErrorDetails := Result.fErrorDetails + sLineBreak;

    Result.fErrorDetails := Result.fErrorDetails + aDetails;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.Tap(const aProc: TConstProc<T>): TResult<T>;
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (tap) procedure is missing');

  if fState = rsOk then
    aProc(fValue);

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.TapError(const aProc: TConstProc<string>): TResult<T>;
begin
  Ensure.IsTrue(Assigned(aProc), 'Expected (tap error) procedure is missing');

  if fState <> rsOk then
    aProc(fError);

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.TryGetValue(out aValue: T): Boolean;
begin
  Result := fState = rsOk;

  if Result then
    aValue := fValue
  else
    aValue := Default(T);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TResult<T>.Map<R>(const aFunc: TConstFunc<T, R>): TResult<R>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Expected map function is missing');

  if IsOk then
    Result := TResult<R>.Ok(aFunc(fValue))
  else
    Result := TResult<R>.ErrEx(fErrorToken, fErrorDetails, fError);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.TryGet(const aFunc: TConstFunc<T>): TResult<T>;
begin
  Ensure.IsTrue(Assigned(aFunc), 'Expected function is missing');

  try
    Result.SetOk(aFunc());
  except on e: Exception do
    Result.SetErr(e.Message);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.Err(const aMessage: string): TResult<T>;
begin
  Result.SetErr(aMessage);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.Err(const aFormat: string; const aArgs: array of const): TResult<T>;
begin
  Result.SetErr(aFormat, aArgs);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.Err(const aStatus: TStatus): TResult<T>;
begin
  Result.SetErr(aStatus);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.ErrEx(const aToken, aDetails, aMessage: string): TResult<T>;
begin
  Result.SetErrEx(aToken, aDetails, aMessage);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.ErrEx(const aToken, aDetails, aFormat: string; const aArgs: array of const): TResult<T>;
begin
  Result.SetErrEx(aToken, aDetails, aFormat, aArgs);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.Ok(const aValue: T): TResult<T>;
begin
  Result.SetOk(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TResult<T>.Option(const aOption: TOption<T>; const aError: string): TResult<T>;
begin
  Result.SetOption(aOption, aError);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TResult<T>.Implicit(const aValue: T): TResult<T>;
begin
  Result.SetOk(aValue);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TResult<T>.Implicit(const aResult: TResult<T>): T;
begin
  Result := aResult.Value;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TResult<T>.Initialize;
begin
  fState := rsErr;
end;

{$endregion}

{$region 'TStatus' }

{----------------------------------------------------------------------------------------------------------------------}
function TStatus.IsOk: Boolean;
begin
   Result := fState <> ssErr;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.SetOk;
begin
  fError := '';
  fErrorToken := '';
  fErrorDetails := '';

  fState := ssOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TStatus.Ok: TStatus;
begin
  Result.SetOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TStatus.IsErr: Boolean;
begin
  Result := fState = ssErr;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.SetErr(const aMessage: string);
begin
  SetErrEx('', '', aMessage);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.SetErr(const aFormat: string; const aArgs: array of const);
begin
  SetErrEx('', '', Format(aFormat, aArgs));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.SetErrEx(const aToken, aDetails, aFormat: string; const aArgs: array of const);
begin
  SetErrEx(aToken, aDetails, Format(aFormat, aArgs));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.SetErrEx(const aToken, aDetails, aMessage: string);
begin
  fError := aMessage;
  fErrorToken := aToken;
  fErrorDetails := aDetails;

  fState := ssErr;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TStatus.WithContext(const aDetails: string): TStatus;
begin
  Result := Self;

  if (fState = ssErr) and (aDetails <> '') then
  begin
    if Result.fErrorDetails <> '' then
      Result.fErrorDetails := Result.fErrorDetails + sLineBreak;

    Result.fErrorDetails := Result.fErrorDetails + aDetails;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.IfOk(const aProc: TProc);
begin
  Ensure.IsTrue(Assigned(aProc), 'Procedure must be assigned');

  if (fState <> ssErr) then
    aProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.IfErr(const aProc: TProc);
begin
  Ensure.IsTrue(Assigned(aProc), 'Procedure must be assigned');

  if (fState = ssErr) then
    aProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TStatus.Match(const aOkProc: TProc; const aErrProc: TProc);
begin
  Ensure.IsTrue(Assigned(aOkProc), 'Success procedure must be assigned')
        .IsTrue(Assigned(aErrProc), 'Error procedure must be assigned');

  if (fState <> ssErr) then
    aOkProc()
  else
    aErrProc();
end;

{----------------------------------------------------------------------------------------------------------------------}
function TStatus.Match<R>(const aOkFunc: TConstFunc<R>; const aErrFunc: TConstFunc<string, R>): R;
begin
  Ensure.IsTrue(Assigned(aOkFunc), 'Success function must be assigned')
        .IsTrue(Assigned(aErrFunc), 'Error function must be assigned');

  if (fState <> ssErr) then
    Result := aOkFunc()
  else
    Result := aErrFunc(fError);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TStatus.Tap(const aProc: TProc): TStatus;
begin
  Ensure.IsTrue(Assigned(aProc), 'Procedure must be assigned');

  if (fState <> ssErr) then
    aProc();

  Result := Self;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TStatus.TryRun(const aProc: TProc): TStatus;
begin
  Ensure.IsTrue(Assigned(aProc), 'Procedure must be assigned');

  try
    aProc();

    Result.SetOk;
  except
    on e: Exception do
      Result.SetErr(e.Message);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TStatus.TapError(const aProc: TConstProc<string>): TStatus;
begin
  Ensure.IsTrue(Assigned(aProc), 'Procedure must be assigned');

  if (fState = ssErr) then
    aProc(fError);

  Result := Self;
end;


{----------------------------------------------------------------------------------------------------------------------}
class function TStatus.Err(const aMessage: string): TStatus;
begin
  Result.SetErr(aMessage);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TStatus.Err(const aFormat: string; const aArgs: array of const): TStatus;
begin
  Result.SetErr(aFormat, aArgs);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TStatus.ErrEx(const aToken, aDetails, aMessage: string): TStatus;
begin
  Result.SetErrEx(aToken, aDetails, aMessage);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TStatus.ErrEx(const aToken, aDetails, aFormat: string; const aArgs: array of const): TStatus;
begin
  Result.SetErrEx(aToken, aDetails, aFormat, aArgs);
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TStatus.Initialize;
begin
  fState := ssOk;
end;

{$endregion}

{ TEnsure }

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsTrue(const aCondition: boolean; const aMessage: string): TEnsure;
begin
  if not aCondition then
    Throw(aMessage, 'Expected condition to be true.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsFalse(const aCondition: boolean; const aMessage: string): TEnsure;
begin
  if aCondition then
    Throw(aMessage, 'Expected condition to be false.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsAssigned(const aObject: TObject; const aMessage: string): TEnsure;
begin
  if not Assigned(aObject) then
    Throw(aMessage, 'Expected an assigned object reference.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsAssigned(const aInterface: IInterface; const aMessage: string): TEnsure;
begin
  if not Assigned(aInterface) then
    Throw(aMessage, 'Expected an assigned interface reference.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsNotAssigned(const aObject: TObject; const aMessage: string): TEnsure;
begin
  if Assigned(aObject) then
    Throw(aMessage, 'Expected a nil object reference.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsNotAssigned(const aInterface: IInterface; const aMessage: string): TEnsure;
begin
  if Assigned(aInterface) then
    Throw(aMessage, 'Expected a nil interface reference.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreEqual(const aExpected, aActual: int64; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be equal to %d.';
begin
  if aActual <> aExpected then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreEqual(const aExpected, aActual: double; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%.17g) to be equal to %.17g.';
begin
  if aActual <> aExpected then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreEqual(const aExpected, aActual: string; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value ("%s") to be equal to "%s".';
begin
  if CompareStr(aActual, aExpected) <> 0 then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreNotEqual(const aExpected, aActual: int64; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) not to be equal to %d.';
begin
  if aActual = aExpected then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreNotEqual(const aExpected, aActual: double; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%.17g) not to be equal to %.17g.';
begin
  if aActual = aExpected then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreNotEqual(const aExpected, aActual: string; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value ("%s") not to be equal to "%s".';
begin
  if CompareStr(aActual, aExpected) = 0 then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreEqualText(const aExpected, aActual, aMessage: string): TEnsure;
const
  ERROR = 'Expected the values to be the same (case-insensitive): "%s" <> "%s".';
begin
  if CompareText(aActual, aExpected) <> 0 then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.AreNotEqualText(const aExpected, aActual, aMessage: string): TEnsure;
const
  ERROR = 'Expected the values to be different (case-insensitive): "%s" = "%s".';
begin
  if CompareText(aActual, aExpected) = 0 then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aActual, aExpected]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsBlank(const aText, aMessage: string): TEnsure;
begin
  if not string.IsNullOrWhiteSpace(aText) then
    Throw(aMessage, 'Expected value to be blank.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsNotBlank(const aText, aMessage: string): TEnsure;
begin
  if string.IsNullOrWhiteSpace(aText) then
    Throw(aMessage, 'Expected value not to be blank.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsLess(const aMaximum, aValue: int64; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be less than %d.';
begin
  if aValue >= aMaximum then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMaximum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsLess(const aMaximum, aValue: double; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%.17g) to be less than %.17g.';
begin
  if not (aValue < aMaximum) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMaximum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsLessOrEqual(const aMaximum, aValue: int64; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be less than or equal to %d.';
begin
  if aValue > aMaximum then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMaximum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsLessOrEqual(const aMaximum, aValue: double; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%.17g) to be less than or equal to %.17g.';
begin
  if not (aValue <= aMaximum) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMaximum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsGreater(const aMinimum, aValue: int64; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be greater than %d.';
begin
  if aValue <= aMinimum then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMinimum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsGreater(const aMinimum, aValue: double; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%.17g) to be greater than %.17g.';
begin
  if not (aValue > aMinimum) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMinimum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsGreaterOrEqual(const aMinimum, aValue: int64; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be greater than or equal to %d.';
begin
  if aValue < aMinimum then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMinimum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsGreaterOrEqual(const aMinimum, aValue: double; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%.17g) to be greater than or equal to %.17g.';
begin
  if not (aValue >= aMinimum) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMinimum]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.InRange(const aMin, aMax, aValue: integer; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be in the range [%d, %d].';
begin
  if (aValue < aMin) or (aValue > aMax) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMin, aMax]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.NotInRange(const aMin, aMax, aValue: integer; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) not to be in the range [%d, %d].';
begin
  if (aValue >= aMin) and (aValue <= aMax) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMin, aMax]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.InExcRange(const aMin, aExclusiveMax, aValue: integer; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) to be in the (exclusive high) range [%d, %d).';
begin
  if (aValue < aMin) or (aValue >= aExclusiveMax) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMin, aExclusiveMax]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.NotInExcRange(const aMin, aExclusiveMax, aValue: integer; const aMessage: string): TEnsure;
const
  ERROR = 'Expected the value (%d) not to be in the (exclusive high) range [%d, %d).';
begin
  if (aValue >= aMin) and (aValue < aExclusiveMax) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else Format(ERROR, [aValue, aMin, aExclusiveMax]);

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsEmpty<T>(const aList: TList<T>; const aMessage: string): TEnsure;
begin
  IsAssigned(aList, aMessage);

  if not aList.IsEmpty then
    Throw(aMessage, 'Expected an empty list.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsEmpty<T>(const aSource: TArray<T>; const aMessage: string): TEnsure;
begin
  if Length(aSource) > 0 then
    Throw(aMessage, 'Expected an empty array.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsEmpty<T>(const aSource: TEnumerable<T>; const aMessage: string): TEnsure;
begin
  IsAssigned(aSource, aMessage);

  var enumerator := aSource.GetEnumerator;

  try
    if enumerator.MoveNext then
      Throw(aMessage, 'Expected an empty enumerable.');
  finally
    enumerator.Free;
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsNotEmpty<T>(const aList: TList<T>; const aMessage: string): TEnsure;
begin
  IsAssigned(aList, aMessage);

  if aList.IsEmpty then
    Throw(aMessage, 'Expected a nonempty list.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsNotEmpty<T>(const aSource: TArray<T>; const aMessage: string): TEnsure;
begin
  if Length(aSource) = 0 then
    Throw(aMessage, 'Expected a nonempty array.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.IsNotEmpty<T>(const aSource: TEnumerable<T>; const aMessage: string): TEnsure;
begin
  IsAssigned(aSource, aMessage);

  var enumerator := aSource.GetEnumerator;

  try
    if not enumerator.MoveNext then
      Throw(aMessage, 'Expected a nonempty enumerable.');
  finally
    enumerator.Free;
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.HasItem<T>(
  const aItem: T;
  const aSource: TEnumerable<T>;
  const aComparer: IEqualityComparer<T>): boolean;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  for var item in aSource do
    if comparer.Equals(item, aItem) then
      Exit(true);

  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.HasItem<T>(
  const aItem: T;
  const aSource: TArray<T>;
  const aComparer: IEqualityComparer<T>): boolean;
begin
  var comparer := TLx.Ensure<T>(aComparer);

  for var i := 0 to High(aSource) do
    if comparer.Equals(aSource[i], aItem) then
      Exit(true);

  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.Contains<T>(
  const aItem: T;
  const aSource: TArray<T>;
  const aComparer: IEqualityComparer<T>;
  const aMessage: string): TEnsure;
begin
  if not HasItem<T>(aItem, aSource, aComparer) then
    Throw(aMessage, 'Expected the collection to contain the specified item.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.Contains<T>(
  const aItem: T;
  const aSource: TEnumerable<T>;
  const aComparer: IEqualityComparer<T>;
  const aMessage: string): TEnsure;
begin
  IsAssigned(aSource, aMessage);

  if not HasItem<T>(aItem, aSource, aComparer) then
    Throw(aMessage, 'Expected the collection to contain the specified item.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.DoesNotContain<T>(
  const aItem: T;
  const aSource: TArray<T>;
  const aComparer: IEqualityComparer<T>;
  const aMessage: string): TEnsure;
begin
  if HasItem<T>(aItem, aSource, aComparer) then
    Throw(aMessage, 'Expected the collection not to contain the specified item.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.DoesNotContain<T>(
  const aItem: T;
  const aSource: TEnumerable<T>;
  const aComparer: IEqualityComparer<T>;
  const aMessage: string): TEnsure;
begin
  IsAssigned(aSource, aMessage);

  if HasItem<T>(aItem, aSource, aComparer) then
    Throw(aMessage, 'Expected the collection not to contain the specified item.');

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.FileExists(const aFilePath, aMessage: string): TEnsure;
const
  ERROR = 'File does not exist: ';
begin
  if not TFile.Exists(aFilePath) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else ERROR + aFilePath;

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.FileDoesNotExist(const aFilePath, aMessage: string): TEnsure;
const
  ERROR = 'File already exists: ';
begin
  if TFile.Exists(aFilePath) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else ERROR + aFilePath;

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.PathExists(const aPath, aMessage: string): TEnsure;
const
  ERROR = 'Path does not exist: ';
begin
  if not TPath.Exists(aPath) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else ERROR + aPath;

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TEnsure.PathDoesNotExist(const aPath, aMessage: string): TEnsure;
const
  ERROR = 'Path already exists: ';
begin
  if TPath.Exists(aPath) then
  begin
    var msg := if Length(aMessage) > 0 then aMessage else ERROR + aPath;

    Throw(msg);
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TEnsure.Throw(const aMsg: string);
begin
  Error.Throw(EEnsureError.Create(aMsg));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TEnsure.Throw(const aMessage, aDefault: string);
begin
  Throw(if Length(aMessage) > 0 then aMessage else aDefault);
end;

{----------------------------------------------------------------------------------------------------------------------}
class constructor TEnsure.Create;
begin
  fInstance := TEnsure.Create;
end;

{----------------------------------------------------------------------------------------------------------------------}
class destructor TEnsure.Destroy;
begin
  FreeAndNil(fInstance);
end;

{ TLazy<T> }

{----------------------------------------------------------------------------------------------------------------------}
class function TLazy<T>.Create(const aFunc: TFunc<T>): TLazy<T>;
begin
  if not Assigned(aFunc) then
    raise EArgumentNilException.Create('aFunc');

  Result.fFunc     := aFunc;
  Result.fValue    := Default(T);
  Result.fHasValue := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TLazy<T>.GetValue: T;
begin
  if not fHasValue then
  begin
    if not Assigned(fFunc) then
      raise Exception.Create('Lazy value has no factory');

    fValue    := fFunc();
    fHasValue := true;
  end;

  Result := fValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TLazy<T>.IsEvaluated: boolean;
begin
  Result := fHasValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TLazy<T>.Reset;
begin
  fHasValue := false;
  fValue    := Default(T);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TLazy<T>.TryValue(out aValue: T): boolean;
begin
  Result := fHasValue;

  if Result then
    aValue := fValue
  else
    aValue := Default(T);
end;

{ TScope }

{----------------------------------------------------------------------------------------------------------------------}
function TScope.Owns<T>(aObj: T): T;
begin
  if aObj = nil then exit(nil);

  for var i := 0 to Pred(fCount) do
    if fItems[i] = TObject(aObj) then exit(aObj);

  Add(aObj);

  Result := AObj;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TScope.Release<T>(aObj: T): T;
begin
  if Remove(aObj) then exit(aObj);

  Result := nil;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TScope.Add(aObj: TObject);
begin
  if aObj = nil then exit;

  if Length(fItems) = fCount then
  begin
    var NewCap := Length(fItems);
    if NewCap = 0 then NewCap := 4 else NewCap := NewCap * 2;
    SetLength(fItems, NewCap);
  end;

  fItems[fCount] := aObj;
  Inc(fCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TScope.Remove(aObj: TObject): Boolean;
begin
  if fCount = 0 then exit(false);

  for var i := 0 to Pred(fCount) do
  begin
    if fItems[i] = TObject(AObj) then
    begin
      Dec(fCount);
      fItems[i] := fItems[fCount];
      fItems[fCount] := nil;
      Exit(True);
    end;
  end;

  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TScope.Defer(const aAction: TProc);
begin
{$IFDEF DEBUG}
  Assert(fInitialized, 'TScope was not initialized');
{$ENDIF}

  if not Assigned(aAction) then
    Exit;

  if Length(fActions) = fActionCount then
  begin
    var NewCap := Length(fActions);

    if NewCap = 0 then
      NewCap := 1
    else
      NewCap := NewCap * 2;

    SetLength(fActions, NewCap);
  end;

  fActions[fActionCount] := aAction;
  Inc(fActionCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TScope.Clear;
const
  ERR_MESSAGE = 'Error occurred freeing scoped item: %d %s %s';
begin
  for var i := Pred(fCount) downto 0 do
  begin
    try
      var item := fItems[i];
      fItems[i] := nil;

      if Assigned(item) then
        item.Free
    except
      on E: Exception do
      begin
        try
          var msg := Format(ERR_MESSAGE, [i, E.ClassName, E.Message]);
          Error.Notify(msg);
        except
          // Continue freeing items.
        end;
      end;
    end;
  end;

  fCount := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TScope.Assign(var Dest: TScope; const [ref] Src: TScope);
begin
  if (Dest.fCount <> 0) or (Src.fCount <> 0) then
    raise Exception.Create('TScope has scoped items, it should be constrained to scope; do not copy/assign it while owning instances.');

  if (Dest.fActionCount <> 0) or (Src.fActionCount <> 0) then
    raise Exception.Create('Cannot assign a TScope with pending deferred actions');
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TScope.Initialize;
begin
{$IFDEF DEBUG}
  fInitialized := True;
{$ENDIF}

  SetLength(fActions, 1);
  fActionCount := 0;

  SetLength(fItems, 4);
  fCount := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
class operator TScope.Finalize;
const
  ERR_MESSAGE = 'Error occurred executing action on exiting scope: %s %s';
begin
{$IFDEF DEBUG}
  Assert(fInitialized, 'TScope was not initialized');
{$ENDIF}

  // Detach to protect against reentrancy
  var actions := fActions;
  var actionCount := if actions = nil then 0 else fActionCount;

  fActions := nil;
  fActionCount := 0;

  try
    while actionCount > 0 do
    begin
      Dec(actionCount);

      var action := actions[actionCount];
      actions[actionCount] := nil;

      try
        if Assigned(action) then
          action();
      except
        on E: Exception do
        begin
          try
            var msg := Format(ERR_MESSAGE, [E.ClassName, E.Message]);
            Error.Notify(msg);
          except
            // continue running the deferred actions.
          end;
        end;
      end;

    end; { while }

    // Even if something went wrong above, still attempt to clear items.
    try
      Clear;
    except
      // defensive: finalizer must not raise.
    end;
  finally
    fCount := 0;
    fItems := nil;
  end;
end;

{ Match<T, R>.Matcher }

{----------------------------------------------------------------------------------------------------------------------}
function TMatch<T, R>.Matcher.By(const aMatch: T; const aResult: R): IMatcher;
begin
  Result := self;

  if fMatched then exit;

  if fComparer.Equals(fValue, aMatch) then
  begin
    fResult  := aResult;
    fMatched := true;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMatch<T, R>.Matcher.Default(const aResult: R): R;
begin
  Result := if fMatched then fResult else aResult;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMatch<T, R>.Matcher.Throw(const aMsg: string): R;
begin
  if not fMatched then
    raise Exception.Create(aMsg);

  Result := fResult;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMatch<T, R>.Matcher.ToOption: TOption<R>;
begin
  if fMatched then
    Result.SetSome(fResult)
  else
    Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMatch<T, R>.Matcher.ToResult(const aError: string): TResult<R>;
begin
  if fMatched then
    Result.SetOk(fResult)
  else
    Result.SetErr(aError);
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor TMatch<T, R>.Matcher.Create(const aValue: T; const aComparer: IEqualityComparer<T>);
begin
  fValue    := aValue;
  fMatched  := false;
  fComparer := TLx.Ensure<T>(aComparer);
end;

{ Match<T, R> }

{----------------------------------------------------------------------------------------------------------------------}
class function Match<T, R>.Given(const aValue: T; const aComparer: IEqualityComparer<T>): TMatch<T, R>.IMatcher;
begin
  Result := Matcher.Create(aValue, aComparer);
end;

{ MatchText<R> }

{----------------------------------------------------------------------------------------------------------------------}
class function MatchText<R>.Given(const aValue: string): TMatch<string, R>.IMatcher;
begin
  Result := Matcher.Create(aValue, Equality.StringIgnoreCase);
end;

{ MatchStr<R> }

{----------------------------------------------------------------------------------------------------------------------}
class function MatchStr<R>.Given(const aValue: string): TMatch<string, R>.IMatcher;
begin
  Result := Matcher.Create(aValue, Equality.StringOrdinal);
end;

{ TSelect<R>.Selector }

{----------------------------------------------------------------------------------------------------------------------}
function TSelect<R>.Selector.By(const aCondition: boolean; const aResult: R): ISelector;
begin
  if (not fMatched) and (aCondition) then
  begin
    fResult  := aResult;
    fMatched := true;
  end;

  Result := self;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSelect<R>.Selector.Default(const aResult: R): R;
begin
  Result := if fMatched then fResult else aResult;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSelect<R>.Selector.Throw(const aMsg: string): R;
begin
  if not fMatched then
    raise Exception.Create(aMsg);

  Result := fResult;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSelect<R>.Selector.ToOption: TOption<R>;
begin
  if fMatched then
    Result.SetSome(fResult)
  else
    Result.SetNone;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TSelect<R>.Selector.ToResult(const aError: string): TResult<R>;
begin
  if fMatched then
    Result.SetOk(fResult)
  else
    Result.SetErr(aError);
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor TSelect<R>.Selector.Create;
begin
  fMatched  := false;
end;

{ Select<R> }

{----------------------------------------------------------------------------------------------------------------------}
class function Select<R>.By(const aCondition: boolean; const aResult: R): TSelect<R>.ISelector;
begin
  Result := TSelect<R>.Selector.Create.By(aCondition, aResult);
end;

{ Comparers.TDescendingComparer<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor Comparers.TDescendingComparer<T>.Create(const aBase: IComparer<T>);
begin
  inherited Create;

  fBase := aBase;

  if fBase = nil then
    fBase := TComparer<T>.Default;
end;

{----------------------------------------------------------------------------------------------------------------------}
function Comparers.TDescendingComparer<T>.Compare(const aLeft, aRight: T): Integer;
begin
  // Reverse order
  Result := fBase.Compare(aRight, aLeft);
end;

{ Comparers.TKeyComparer<T, K> }

{----------------------------------------------------------------------------------------------------------------------}
constructor Comparers.TKeyComparer<T, K>.Create(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K>);
begin
  inherited Create;

  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  fKeySelector := aKeySelector;
  fComparer := TLx.Ensure<K>(aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function Comparers.TKeyComparer<T, K>.Compare(const aLeft, aRight: T): integer;
begin
  var leftKey := fKeySelector(aLeft);
  var rightKey := fKeySelector(aRight);

  Result := fComparer.Compare(leftKey, rightKey);
end;

{ Comparers.TCompositeComparer<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor Comparers.TCompositeComparer<T>.Create(const aPrimary, aSecondary: IComparer<T>);
begin
  inherited Create;

  Ensure.IsTrue(aPrimary <> nil, 'Primary comparer is nil')
        .IsTrue(aSecondary <> nil, 'Secondary comparer is nil');

  fPrimary := aPrimary;
  fSecondary := aSecondary;
end;

{----------------------------------------------------------------------------------------------------------------------}
function Comparers.TCompositeComparer<T>.Compare(const aLeft, aRight: T): integer;
begin
  Result := fPrimary.Compare(aLeft, aRight);

  if Result = 0 then
    Result := fSecondary.Compare(aLeft, aRight);
end;

{ Comparers.TNilComparer<T> }

{----------------------------------------------------------------------------------------------------------------------}
constructor Comparers.TNilComparer<T>.Create(const aBase: IComparer<T>; const aNilFirst: boolean);
begin
  inherited Create;
  fBase := TLx.Ensure<T>(aBase);
  fNilFirst := aNilFirst;
end;

{----------------------------------------------------------------------------------------------------------------------}
function Comparers.TNilComparer<T>.Compare(const aLeft, aRight: T): integer;
begin
  if aLeft = nil then
  begin
    if aRight = nil then exit(0);
    if fNilFirst then exit(-1);
    exit(1);
  end;
  if aRight = nil then
  begin
    if fNilFirst then exit(1);
    exit(-1);
  end;
  Result := fBase.Compare(aLeft, aRight);
end;

{ Comparers }

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.Ascending<T>: IComparer<T>;
begin
  Result := TComparer<T>.Default;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.By<T, K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IComparer<K>): IComparer<T>;
begin
  Result := TKeyComparer<T, K>.Create(aKeySelector, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.Default<T>: IComparer<T>;
begin
  Result := TComparer<T>.Default;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.Descending<T>(const aBase: IComparer<T>): IComparer<T>;
begin
  Result := TDescendingComparer<T>.Create(aBase);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.NilFirst<T>(const aBase: IComparer<T>): IComparer<T>;
begin
  Result := TNilComparer<T>.Create(aBase, true);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.NilLast<T>(const aBase: IComparer<T>): IComparer<T>;
begin
  Result := TNilComparer<T>.Create(aBase, false);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.StringIgnoreCase: IComparer<string>;
begin
  // TIStringComparer.Ordinal is case-insensitive ordinal and implements IComparer<string>
  Result := TIStringComparer.Ordinal;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.StringOrdinal: IComparer<string>;
begin
  // TStringComparer.Ordinal is case-sensitive ordinal and implements IComparer<string>
  Result := TStringComparer.Ordinal;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Comparers.ThenBy<T>(const aPrimary, aSecondary: IComparer<T>): IComparer<T>;
begin
  Result := TCompositeComparer<T>.Create(aPrimary, aSecondary);
end;

{ Equality.TKeyEqualityComparer<T, K> }

{----------------------------------------------------------------------------------------------------------------------}
constructor Equality.TKeyEqualityComparer<T, K>.Create(const aKeySelector: TConstFunc<T, K>; const aComparer: IEqualityComparer<K>);
begin
  inherited Create;

  Ensure.IsTrue(Assigned(aKeySelector), 'KeySelector is nil');

  fKeySelector := aKeySelector;
  fComparer := TLx.Ensure<K>(aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
function Equality.TKeyEqualityComparer<T, K>.Equals(const aLeft, aRight: T): boolean;
begin
  var leftKey := fKeySelector(aLeft);
  var rightKey := fKeySelector(aRight);

  Result := fComparer.Equals(leftKey, rightKey);
end;

{----------------------------------------------------------------------------------------------------------------------}
function Equality.TKeyEqualityComparer<T, K>.GetHashCode(const aValue: T): integer;
begin
  Result := fComparer.GetHashCode(fKeySelector(aValue));
end;

{ Equality.TReferenceEqualityComparer<T> }

{----------------------------------------------------------------------------------------------------------------------}
function Equality.TReferenceEqualityComparer<T>.Equals(const aLeft, aRight: T): boolean;
begin
  Result := Pointer(aLeft) = Pointer(aRight);
end;

{----------------------------------------------------------------------------------------------------------------------}
function Equality.TReferenceEqualityComparer<T>.GetHashCode(const aValue: T): integer;
begin
  var address := UInt64(NativeUInt(Pointer(aValue)));

  // Fold both halves of the address into a 32-bit hash.
  Result := integer(Cardinal(address and $FFFFFFFF) xor Cardinal(address shr 32));
end;

{ Equality }

{----------------------------------------------------------------------------------------------------------------------}
class function Equality.Default<T>: IEqualityComparer<T>;
begin
  Result := TEqualityComparer<T>.Default;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Equality.By<T, K>(const aKeySelector: TConstFunc<T, K>; const aComparer: IEqualityComparer<K>): IEqualityComparer<T>;
begin
  Result := TKeyEqualityComparer<T, K>.Create(aKeySelector, aComparer);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Equality.Reference<T>: IEqualityComparer<T>;
begin
  Result := TReferenceEqualityComparer<T>.Create;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Equality.StringIgnoreCase: IEqualityComparer<string>;
begin
  // TIStringComparer.Ordinal also implements IEqualityComparer<string>
  Result := TIStringComparer.Ordinal;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function Equality.StringOrdinal: IEqualityComparer<string>;
begin
  Result := TStringComparer.Ordinal;
end;

{ TError }

{----------------------------------------------------------------------------------------------------------------------}
class constructor TError.Create;
begin
  fInstance := TError.Create;
end;

{----------------------------------------------------------------------------------------------------------------------}
class destructor TError.Destroy;
begin
  FreeAndNil(fInstance);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TError.Notify(const aMsg: string);
begin
  if Assigned(fOnError) then
    fOnError(self, aMsg);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TError.Notify(const aException: Exception);
begin
  if Assigned(fOnError) then
    fOnError(self, aException.Message);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TError.Throw(const aException: Exception);
begin
  try
    Notify(aException.Message);
  except
    // Preserve the original exception if notification fails.
  end;

  raise aException;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TError.Throw(const aMsg: string);
begin
  try
    Notify(aMsg);
  except
    // Preserve the original exception if notification fails.
  end;

  raise Exception.Create(aMsg);
end;

end.

