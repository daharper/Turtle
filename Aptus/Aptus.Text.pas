{-----------------------------------------------------------------------------------------------------------------------
  Project:     Aptus
  Unit:        Aptus.Text
  Author:      David Harper
  License:     MIT
  History:     2026-11-12 Initial version 0.1
  Purpose:     Text processing and utilities
-----------------------------------------------------------------------------------------------------------------------}

unit Aptus.Text;

interface

uses
  System.SysUtils,
  Aptus.Core;

type
  /// <summary>Identifies a position in the source by its offset, line and column.</summary>
  TTextLocation = record
    /// <summary>The zero-based offset from the start of the source in UTF-16 code units.</summary>
    Position: integer;

    /// <summary>The one-based line number. A CRLF pair counts as a single line break.</summary>
    Line: integer;

    /// <summary>The one-based column number in UTF-16 code units.</summary>
    Column: integer;
  end;

  /// <summary>
  ///   Reads and searches text using a movable cursor. Positions and lengths count UTF-16 code units.
  /// </summary>
  TTextCursor = record
  strict private
    fSource: string;
    fPosition: integer;

    function GetCount: integer; inline;

    function GetRemaining: integer; inline;

    function GetAtEnd: boolean; inline;

    function ScanWhile(const aPredicate: TConstPredicate<Char>): integer;

    function ScanUntil(const aDelimiter: string): integer;

    procedure SetPosition(const aValue: integer); inline;
  public
    /// <summary>Returns the complete source text, including the portion already read.</summary>
    property Source: string read fSource;

    /// <summary>
    ///   Gets or sets the zero-based cursor position. A position equal to Count marks the end of the text.
    /// </summary>
    /// <exception cref="EArgumentOutOfRangeException">The assigned position is negative or exceeds Count.</exception>
    property Position: integer read fPosition write SetPosition;

    /// <summary>Returns the total length of the source text.</summary>
    property Count: integer read GetCount;

    /// <summary>Returns the number of UTF-16 code units from the cursor to the end of the text.</summary>
    property Remaining: integer read GetRemaining;

    /// <summary>Returns True when the cursor has reached the end of the source.</summary>
    property AtEnd: boolean read GetAtEnd;

    /// <summary>Moves the cursor forward without returning the skipped text.</summary>
    /// <param name="aCount">The number of UTF-16 code units to skip. Defaults to one.</param>
    /// <exception cref="EArgumentOutOfRangeException">The count is negative or exceeds Remaining.</exception>
    procedure Advance(const aCount: integer = 1); inline;

    /// <summary>Returns a segment of the source without moving the cursor.</summary>
    /// <param name="aStart">The zero-based offset from the start of the source.</param>
    /// <param name="aCount">The number of UTF-16 code units to extract.</param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The start or count is negative, or the range extends beyond the source.
    /// </exception>
    function Extract(const aStart, aCount: integer): string;

    /// <summary>Creates a cursor positioned at the start of the supplied text.</summary>
    /// <param name="aSource">The text to navigate.</param>
    class function From(const aSource: string): TTextCursor; static; inline;

    /// <summary>
    ///   Returns the absolute zero-based position of the first match at or after the cursor, or -1 if absent.
    /// </summary>
    /// <param name="aValue">The case-sensitive text to find. An empty string returns -1.</param>
    function IndexOf(const aValue: string): integer; inline;

    /// <summary>Returns the line and column for a source position without moving the cursor.</summary>
    /// <param name="aPosition">A zero-based offset from zero through Count, inclusive.</param>
    /// <exception cref="EArgumentOutOfRangeException">The position is negative or exceeds Count.</exception>
    /// <remarks>CR, LF and CRLF each count as one line break.</remarks>
    function Locate(const aPosition: integer): TTextLocation;

    /// <summary>Returns the current offset and the one-based line and column numbers.</summary>
    function Location: TTextLocation; inline;

    /// <summary>Checks whether the text at the cursor matches the supplied string without advancing.</summary>
    /// <param name="aValue">The case-sensitive text to compare. An empty string always matches.</param>
    function Matches(const aValue: string): boolean;

    /// <summary>Returns a character at or ahead of the cursor without advancing.</summary>
    /// <param name="aOffset">
    ///   The number of UTF-16 code units to look ahead. Zero selects the current character.
    /// </param>
    /// <exception cref="EArgumentOutOfRangeException">
    ///   The offset is negative or reaches or passes the end of the source.
    /// </exception>
    function Peek(const aOffset: integer = 0): Char; inline;

    /// <summary>Returns the current character and advances by one UTF-16 code unit.</summary>
    /// <exception cref="EArgumentOutOfRangeException">The cursor is at the end of the text.</exception>
    function Read: Char; overload; inline;

    /// <summary>Returns the requested amount of text and advances past it.</summary>
    /// <param name="aCount">The number of UTF-16 code units to read.</param>
    /// <exception cref="EArgumentOutOfRangeException">The count is negative or exceeds Remaining.</exception>
    function Read(const aCount: integer): string; overload;

    /// <summary>
    ///   Reads consecutive matching characters and stops before the first character that fails the test.
    /// </summary>
    /// <param name="aPredicate">Returns True for each character to include.</param>
    /// <exception cref="EArgumentNilException">The predicate is nil.</exception>
    function ReadWhile(const aPredicate: TConstPredicate<Char>): string; inline;

    /// <summary>
    ///   Reads up to the next delimiter without consuming it, or reads the remaining text if it is absent.
    /// </summary>
    /// <param name="aDelimiter">The case-sensitive text that ends the read.</param>
    /// <exception cref="EArgumentException">The delimiter is empty.</exception>
    function ReadUntil(const aDelimiter: string): string; inline;

    /// <summary>Reads up to the next whitespace character or the end of the source.</summary>
    function ReadUntilWhitespace: string;

    /// <summary>
    ///   Skips to the next delimiter or the end of the text and returns the number of code units skipped.
    /// </summary>
    /// <param name="aDelimiter">The case-sensitive text to stop before. The delimiter remains unread.</param>
    /// <exception cref="EArgumentException">The delimiter is empty.</exception>
    function SkipUntil(const aDelimiter: string): integer; inline;

    /// <summary>Skips consecutive matching characters and returns the number of UTF-16 code units skipped.</summary>
    /// <param name="aPredicate">Returns True for each character to skip.</param>
    /// <exception cref="EArgumentNilException">The predicate is nil.</exception>
    function SkipWhile(const aPredicate: TConstPredicate<Char>): integer; inline;

    /// <summary>Skips consecutive whitespace and returns the number of characters skipped.</summary>
    function SkipWhitespace: integer;

    /// <summary>Advances past matching text and returns True. A failed match leaves the cursor unchanged.</summary>
    /// <param name="aValue">The case-sensitive text to consume. An empty string returns False.</param>
    function TryConsume(const aValue: string): boolean; inline;

    /// <summary>Returns True if a character is available at the requested offset, without moving the cursor.</summary>
    /// <param name="aValue">Receives the character on success or #0 on failure.</param>
    /// <param name="aOffset">
    ///   The nonnegative lookahead in UTF-16 code units. Zero selects the current character.
    /// </param>
    function TryPeek(out aValue: Char; const aOffset: integer = 0): boolean; inline;

    /// <summary>Checks for a valid Unicode code point at the requested offset without moving the cursor.</summary>
    /// <param name="aValue">Receives the code point on success or zero on failure.</param>
    /// <param name="aWidth">Receives the width in UTF-16 code units, either 1 or 2 on success and 0 on failure.</param>
    /// <param name="aOffset">
    ///   The nonnegative lookahead in UTF-16 code units. Zero selects the current position.
    /// </param>
    /// <remarks>Returns False for an invalid offset or an unpaired surrogate.</remarks>
    function TryPeekCodePoint(out aValue, aWidth: integer; const aOffset: integer = 0): boolean;

    /// <summary>Reads one character and advances on success. Returns False at the end of the text.</summary>
    /// <param name="aValue">Receives the character on success or #0 at the end of the text.</param>
    function TryRead(out aValue: Char): boolean; inline;

    /// <summary>
    ///   Reads a Unicode code point and advances by its width. Returns False without advancing on invalid or
    ///   missing input.
    /// </summary>
    /// <param name="aValue">Receives the code point on success or zero on failure.</param>
    function TryReadCodePoint(out aValue: integer): boolean; inline;
  end;

implementation

uses
  System.Character;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.GetCount: integer;
begin
  Result := Length(fSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.GetRemaining: integer;
begin
  Result := Length(fSource) - fPosition;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.GetAtEnd: boolean;
begin
  Result := fPosition = Length(fSource);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTextCursor.SetPosition(const aValue: integer);
begin
  if (aValue < 0) or (aValue > Count) then
    raise EArgumentOutOfRangeException.Create('Invalid cursor position');

  fPosition := aValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTextCursor.Advance(const aCount: integer);
begin
  if (aCount < 0) or (aCount > Remaining) then
    raise EArgumentOutOfRangeException.Create('Invalid advance count');

  Inc(fPosition, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Extract(const aStart, aCount: integer): string;
begin
  if (aStart < 0) or (aStart > Count) then
    raise EArgumentOutOfRangeException.Create('Invalid extraction position');

  if (aCount < 0) or (aCount > Count - aStart) then
    raise EArgumentOutOfRangeException.Create('Invalid extraction count');

  if aCount = 0 then exit('');

  Result := fSource.Substring(aStart, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TTextCursor.From(const aSource: string): TTextCursor;
begin
  Result.fSource := aSource;
  Result.fPosition := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.IndexOf(const aValue: string): integer;
begin
  if (Length(aValue) = 0) or (Length(aValue) > Remaining) then
    exit(-1);

  Result := System.Pos(aValue, fSource, fPosition + 1) - 1;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Locate(const aPosition: integer): TTextLocation;
begin
  if (aPosition < 0) or (aPosition > Count) then
    raise EArgumentOutOfRangeException.Create('Invalid source position');

  Result.Position := aPosition;
  Result.Line := 1;
  Result.Column := 1;

  var previousCR := false;

  for var i := 0 to Pred(aPosition) do
  begin
    var ch := fSource.Chars[i];

    case ch of
      #13:
        begin
          Inc(Result.Line);
          Result.Column := 1;
        end;

      #10:
        begin
          if not previousCR then
            Inc(Result.Line);

          Result.Column := 1;
        end;
    else
      Inc(Result.Column);
    end;

    previousCR := ch = #13;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Location: TTextLocation;
begin
  Result := Locate(fPosition);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Matches(const aValue: string): boolean;
begin
  var count := Length(aValue);

  if count > Remaining then exit(false);

  for var i := 0 to Pred(count) do
    if fSource.Chars[fPosition + i] <> aValue.Chars[i] then
      exit(false);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Peek(const aOffset: integer): Char;
begin
  if not TryPeek(Result, aOffset) then
    raise EArgumentOutOfRangeException.Create('Invalid lookahead offset');
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Read: Char;
begin
  Result := Peek;
  Inc(fPosition);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.Read(const aCount: integer): string;
begin
  Result := Extract(fPosition, aCount);

  Inc(fPosition, aCount);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.ReadUntil(const aDelimiter: string): string;
begin
  Result := Read(ScanUntil(aDelimiter));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.ReadUntilWhitespace: string;
begin
  Result := ReadWhile(
    function(const aChar: Char): boolean
    begin
      Result := not aChar.IsWhiteSpace;
    end);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.ReadWhile(const aPredicate: TConstPredicate<Char>): string;
begin
  Result := Read(ScanWhile(aPredicate));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.ScanUntil(const aDelimiter: string): integer;
begin
  if Length(aDelimiter) = 0 then
    raise EArgumentException.Create('Delimiter cannot be empty');

  var index := IndexOf(aDelimiter);

  if index = -1 then
    exit(Remaining);

  Result := index - fPosition;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.ScanWhile(const aPredicate: TConstPredicate<Char>): integer;
begin
  if not Assigned(aPredicate) then
    raise EArgumentNilException.Create('aPredicate');

  var index := fPosition;
  var count := Length(fSource);

  while index < count do
  begin
    if not aPredicate(fSource.Chars[index]) then break;

    Inc(index);
  end;

  Result := index - fPosition;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.SkipUntil(const aDelimiter: string): integer;
begin
  Result := ScanUntil(aDelimiter);

  Inc(fPosition, Result);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.SkipWhile(const aPredicate: TConstPredicate<Char>): integer;
begin
  Result := ScanWhile(aPredicate);

  Inc(fPosition, Result);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.SkipWhitespace: integer;
begin
  Result := SkipWhile(
    function(const aChar: Char): boolean
    begin
      Result := aChar.IsWhiteSpace;
    end);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.TryConsume(const aValue: string): boolean;
begin
  Result := (Length(aValue) > 0) and Matches(aValue);

  if Result then
    Inc(fPosition, Length(aValue));
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.TryPeek(out aValue: Char; const aOffset: integer): boolean;
begin
  Result := (aOffset >= 0) and (aOffset < Remaining);

  if Result then
    aValue := fSource.Chars[fPosition + aOffset]
  else
    aValue := #0;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.TryPeekCodePoint(out aValue, aWidth: integer; const aOffset: integer): boolean;
var
  first, second: Char;
begin
  Result := false;

  aValue := 0;
  aWidth := 0;

  if not TryPeek(first, aOffset) then exit;

  var hi := Ord(first);

  // High surrogate: a low surrogate must follow.
  if (hi >= $D800) and (hi <= $DBFF) then
  begin
    if not TryPeek(second, aOffset + 1) then exit;

    var lo := Ord(second);

    if (lo < $DC00) or (lo > $DFFF) then exit;

    aValue := $10000 + ((hi - $D800) shl 10) + lo - $DC00;
    aWidth := 2;

    exit(true);
  end;

  // An isolated low surrogate is invalid.
  if (hi >= $DC00) and (hi <= $DFFF) then exit;

  aValue := hi;
  aWidth := 1;

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.TryRead(out aValue: Char): boolean;
begin
  Result := TryPeek(aValue);

  if Result then
    Inc(fPosition);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TTextCursor.TryReadCodePoint(out aValue: integer): boolean;
var
  width: integer;
begin
  Result := TryPeekCodePoint(aValue, width);

  if Result then
    Inc(fPosition, width);
end;

end.
