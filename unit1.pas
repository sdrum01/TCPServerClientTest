unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  lNetComponents, lNet, IniFiles;

type

  { TForm1 }
  TForm1 = class(TForm)
    b_saveLog: TButton;
    b_clearLog: TButton;
    ButtonDisconnectClient: TButton;
    ButtonStop: TButton;
    ButtonConnect: TButton;
    ButtonSend: TButton;
    ButtonStart: TButton;
    Cb_autoscroll: TCheckBox;
    EditHostClient: TEdit;
    EditPort: TEdit;
    EditPortClient: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    LTCPServer: TLTCPComponent;
    LTCPClient: TLTCPComponent;
    Memo1: TMemo;
    Memo2: TMemo;
    MemoLog: TMemo;
    procedure b_clearLogClick(Sender: TObject);
    procedure ButtonConnectClick(Sender: TObject);
    procedure ButtonDisconnectClientClick(Sender: TObject);
    procedure ButtonSendClick(Sender: TObject);
    procedure ButtonStartClick(Sender: TObject);
    procedure ButtonStopClick(Sender: TObject);
    procedure b_saveLogClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure LTCPServerAccept(aSocket: TLSocket);
    procedure LTCPServerCanSend(aSocket: TLSocket);
    procedure LTCPServerDisconnect(aSocket: TLSocket);
    procedure LTCPServerError(const msg: string; aSocket: TLSocket);
    procedure LTCPServerReceive(aSocket: TLSocket);
    procedure LTCPClientAccept(aSocket: TLSocket);
    procedure LTCPClientConnect(aSocket: TLSocket);
    procedure LTCPClientDisconnect(aSocket: TLSocket);
    procedure LTCPClientError(const msg: string; aSocket: TLSocket);
    procedure LTCPClientReceive(aSocket: TLSocket);
  private
    procedure LoadSettings;
    procedure SaveSettings;
  public

  end;


var
  Form1: TForm1;

implementation

{$R *.lfm}

function GetIniName: string;
begin
  Result := ExtractFilePath(Application.ExeName) + 'TCPTest.ini';
end;

{ -------------------- Form -------------------- }

procedure TForm1.LoadSettings;
var
  Ini: TIniFile;
begin

  Ini := TIniFile.Create(GetIniName);
  try
    EditPort.Text := Ini.ReadString('Network', 'ServerPort', '5101');
    EditPortClient.Text := Ini.ReadString('Network', 'ClientPort', '5101');
    EditHostClient.Text := Ini.ReadString('Network', 'ClientHost', '127.0.0.1');
  finally
    Ini.Free;
  end;
end;

procedure TForm1.SaveSettings;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(GetIniName);
  try
    Ini.WriteString('Network', 'ServerPort', EditPort.Text);
    Ini.WriteString('Network', 'ClientPort', EditPortClient.Text);
    Ini.WriteString('Network', 'ClientHost', EditHostClient.Text);
  finally
    Ini.Free;
  end;
end;

procedure TForm1.ButtonStartClick(Sender: TObject);
begin
  LTCPServer.Listen(StrToInt(EditPort.Text));
  MemoLog.Lines.Add('Server start');
end;

procedure TForm1.ButtonStopClick(Sender: TObject);
begin
  LTCPServer.Disconnect(true);
  MemoLog.Lines.Add('Server stop');
end;

procedure TForm1.b_saveLogClick(Sender: TObject);
var filename : string;
begin
  filename := ExtractFilePath(Application.ExeName)+'TCPlog_'+ FormatDateTime('yyyymmdd_hhnnss', Now) +'.log';
  memoLog.Lines.SaveToFile(filename);
  if (FileExists(filename))then showMessage('Log saved at '+ filename)
    else showMessage('Error writing log at '+ filename);
end;

procedure TForm1.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  SaveSettings;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  LoadSettings;
end;

procedure TForm1.LTCPServerAccept(aSocket: TLSocket);
begin
  MemoLog.Lines.Add('Server connected');
  memo1.Color:= clLime;
end;

procedure TForm1.LTCPServerCanSend(aSocket: TLSocket);
begin
  memo1.Color:= clYellow;
end;

procedure TForm1.LTCPServerDisconnect(aSocket: TLSocket);
begin
  MemoLog.Lines.Add('Server disconnected');
end;

procedure TForm1.LTCPServerError(const msg: string; aSocket: TLSocket);
begin
  memo1.Color:= clRed;
end;


procedure TForm1.LTCPServerReceive(aSocket: TLSocket);
var
  s, wert: string;
  p: Integer;
begin
  aSocket.GetMessage(s);
  MemoLog.Lines.Add('------------------------------------------------------------------');
  MemoLog.Lines.Add(DateTimeToStr(Now)+ ' Server receive: ' +#13#10+ s);
  Memo2.Lines.Add(s);
  if (CB_autoscroll.Checked) then MemoLog.CaretPos := Point(0, Memo2.Lines.Count-1); // optional
  // Nur senden, wenn Nachricht nicht leer
  //if Length(s) > 0 then
    //aSocket.SendMessage(s); // Echo zurück
end;



procedure TForm1.LTCPClientAccept(aSocket: TLSocket);
begin
  MemoLog.Lines.Add('Client connected');
end;

procedure TForm1.LTCPClientConnect(aSocket: TLSocket);
begin
  memo2.Color:= clLime;
end;

procedure TForm1.LTCPClientDisconnect(aSocket: TLSocket);
begin
  MemoLog.Lines.Add('Client disconnected');
end;

procedure TForm1.LTCPClientError(const msg: string; aSocket: TLSocket);
begin
  memo2.Color:= clRed;
  MemoLog.Lines.Add('Client connection Error');
end;

procedure TForm1.LTCPClientReceive(aSocket: TLSocket);
var
  s: string;
begin
  aSocket.GetMessage(s);
  Memo2.Lines.Add(DateTimeToStr(Now)+ ' Client receive: ' +#13#10+ s);
end;

procedure TForm1.ButtonConnectClick(Sender: TObject);
begin
  LTCPClient.Connect(EditHostClient.Text, StrToInt(EditPortClient.Text));
end;

procedure TForm1.b_clearLogClick(Sender: TObject);
begin
  MemoLog.Clear;
end;

procedure TForm1.ButtonDisconnectClientClick(Sender: TObject);
begin
  LTCPClient.Disconnect(true);
end;

procedure TForm1.ButtonSendClick(Sender: TObject);
begin
  LTCPClient.SendMessage(Memo1.Text);
end;

end.
