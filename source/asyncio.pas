unit asyncio;

// Background file writes. The async/await/sync keywords need the Unleashed
// compiler, which always defines UNLEASHED. Other compilers get a plain
// synchronous write, so one source tree builds with both.

{$IFDEF UNLEASHED}{$mode unleashed}{$ENDIF}
{$H+}

interface

uses
  Classes;

// Writes the whole stream to FileName. On Unleashed the write runs on a worker
// thread while the calling thread keeps pumping messages, so the UI stays
// responsive. Write errors (for example EFCreateError) are re-raised here.
procedure SaveStreamToFileAsync(S: TStream; const FileName: String);

implementation

{$IFDEF UNLEASHED}
uses
  SysUtils, Forms;

procedure WriteStream(S: TStream; const FileName: String);
var
  F: TFileStream;
begin
  F := TFileStream.Create(FileName, fmCreate);
  try
    S.Position := 0;
    F.CopyFrom(S, S.Size);
  finally
    F.Free;
  end;
end;

procedure SaveStreamToFileAsync(S: TStream; const FileName: String);
var
  Writing: future;
begin
  Writing := async begin
    WriteStream(S, FileName);
  end;
  while not Writing.Done do begin
    Application.ProcessMessages;
    Sleep(10);
  end;
  await Writing;
end;
{$ELSE}
uses
  SysUtils;

procedure SaveStreamToFileAsync(S: TStream; const FileName: String);
var
  F: TFileStream;
begin
  F := TFileStream.Create(FileName, fmCreate);
  try
    S.Position := 0;
    F.CopyFrom(S, S.Size);
  finally
    F.Free;
  end;
end;
{$ENDIF}

end.
