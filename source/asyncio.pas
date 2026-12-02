unit asyncio;

// Background file writes using the Unleashed compiler's async/await keywords.
// The project builds only with the Unleashed compiler.

{$mode unleashed}
{$H+}

interface

uses
  Classes;

// Writes the whole stream to FileName on a worker thread while the calling
// thread keeps pumping messages, so the UI stays responsive. Write errors
// (for example EFCreateError) are re-raised here.
procedure SaveStreamToFileAsync(S: TStream; const FileName: String);

implementation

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

end.
