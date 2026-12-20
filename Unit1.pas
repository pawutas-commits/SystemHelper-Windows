unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI, System.SysUtils,
  System.Variants, System.Classes, System.UITypes, System.Win.Registry,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls,
  Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    procedure FormCreate(Sender: TObject);
  private
    LogMemo: TMemo;
    BottomPanel: TPanel;
    StopBtn: TButton;
    ActiveProcessHandle: THandle;
    StopRequested: Boolean;
    procedure AddBtn(ParentTab: TTabSheet; const Title: string; TagID, TopPos, LeftPos: Integer);
    procedure OnToolClick(Sender: TObject);
    procedure OnStopClick(Sender: TObject);
    procedure Log(const Msg: string);
    procedure RunCmdToLog(const Cmd: string);
    procedure RunCmdWindow(const Cmd: string);
    procedure RunShell(const FileName: string; const Params: string = '');
    procedure SetEdgePolicy(Block: Boolean);
    procedure CleanChromeAutoLaunch;
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  Caption := 'Помощник по сети и системе [ADMIN]';
  Width := 760;
  Height := 710;
  Position := poScreenCenter;
  ActiveProcessHandle := 0;

  BottomPanel := TPanel.Create(Self);
  BottomPanel.Parent := Self;
  BottomPanel.Align := alBottom;
  BottomPanel.Height := 215;
  BottomPanel.BevelOuter := bvNone;

  StopBtn := TButton.Create(Self);
  StopBtn.Parent := BottomPanel;
  StopBtn.Align := alTop;
  StopBtn.Height := 30;
  StopBtn.Caption := '⏹ Остановить текущую команду (Пинг)';
  StopBtn.Enabled := False;
  StopBtn.OnClick := OnStopClick;

  LogMemo := TMemo.Create(Self);
  LogMemo.Parent := BottomPanel;
  LogMemo.Align := alClient;
  LogMemo.ReadOnly := True;
  LogMemo.ScrollBars := ssVertical;
  LogMemo.Color := $001E1E1E;
  LogMemo.Font.Color := clLime;
  LogMemo.Font.Name := 'Consolas';
  LogMemo.Font.Size := 10;

  TabSheet1.Caption := 'Сеть и Интернет';
  TabSheet2.Caption := 'Система и Администрирование';
  TabSheet3.Caption := 'Очистка, Диагностика и Браузеры';

  AddBtn(TabSheet1, '1. Проверка интернета (постоянный пинг 8.8.8.8)', 1, 15, 20);
  AddBtn(TabSheet1, '2. Связь с роутером (постоянный пинг 192.168.1.1)', 2, 58, 20);
  AddBtn(TabSheet1, '3. Сброс кэша DNS и обновление IP', 3, 101, 20);
  AddBtn(TabSheet1, '4. Информация о сети (ipconfig /all)', 4, 144, 20);
  AddBtn(TabSheet1, '5. Сетевые подключения (ncpa.cpl)', 5, 187, 20);

  AddBtn(TabSheet2, '6. Диспетчер устройств', 6, 15, 20);
  AddBtn(TabSheet2, '7. Службы Windows', 7, 58, 20);
  AddBtn(TabSheet2, '8. Управление дисками', 8, 101, 20);
  AddBtn(TabSheet2, '9. Редактор реестра', 9, 144, 20);
  AddBtn(TabSheet2, '10. Просмотр событий', 10, 15, 380);
  AddBtn(TabSheet2, '11. Конфигурация системы (msconfig)', 11, 58, 380);
  AddBtn(TabSheet2, '12. Удаление программ', 12, 101, 380);
  AddBtn(TabSheet2, '13. Панель управления', 13, 144, 380);

  AddBtn(TabSheet3, '14. Очистка временных файлов (Temp)', 14, 15, 20);
  AddBtn(TabSheet3, '15. Очистка диска Windows', 15, 58, 20);
  AddBtn(TabSheet3, '16. Полное лечение (DISM + SFC)', 16, 101, 20);
  AddBtn(TabSheet3, '17. Сведения о системе', 17, 144, 20);
  AddBtn(TabSheet3, '18. Монитор ресурсов', 18, 187, 20);
  AddBtn(TabSheet3, '19. Перезагрузка в BIOS / UEFI', 19, 230, 20);
  AddBtn(TabSheet3, '20. Исправить ошибку VSS 13', 20, 273, 20);

  AddBtn(TabSheet3, '21. Очистить журналы событий', 21, 15, 380);
  AddBtn(TabSheet3, '22. Очистить кэш обновлений Windows', 22, 58, 380);
  AddBtn(TabSheet3, '23. Проверка диска (CHKDSK)', 23, 101, 380);
  AddBtn(TabSheet3, '24. Тихая очистка CCleaner', 24, 144, 380);
  AddBtn(TabSheet3, '25. EDGE: Заблокировать установку', 25, 187, 380);
  AddBtn(TabSheet3, '26. EDGE: Разблокировать установку', 26, 230, 380);
  AddBtn(TabSheet3, '27. CHROME: Убрать автозапуск окна', 27, 273, 380);

  Log('Система готова к работе. Выберите нужную команду выше...');
end;

procedure TForm1.AddBtn(ParentTab: TTabSheet; const Title: string; TagID, TopPos, LeftPos: Integer);
var
  Btn: TButton;
begin
  Btn := TButton.Create(Self);
  Btn.Parent := ParentTab;
  Btn.Caption := Title;
  Btn.Tag := TagID;
  Btn.Top := TopPos;
  Btn.Left := LeftPos;
  Btn.Width := 340;
  Btn.Height := 34;
  Btn.OnClick := OnToolClick;
end;

procedure TForm1.Log(const Msg: string);
begin
  LogMemo.Lines.Add('[' + FormatDateTime('hh:nn:ss', Now) + '] ' + Msg);
  SendMessage(LogMemo.Handle, EM_LINESCROLL, 0, LogMemo.Lines.Count);
  Application.ProcessMessages;
end;

procedure TForm1.OnStopClick(Sender: TObject);
begin
  StopRequested := True;
  if ActiveProcessHandle <> 0 then
    TerminateProcess(ActiveProcessHandle, 0);
end;
procedure TForm1.RunCmdToLog(const Cmd: string);
var
  SA: TSecurityAttributes;
  ReadPipe, WritePipe: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buffer: array[0..4095] of AnsiChar;
  BytesRead, BytesAvail: DWORD;
  CmdLine: string;
  OemEnc: TEncoding;
  RawBytes: TBytes;
begin
  if ActiveProcessHandle <> 0 then Exit;
  LogMemo.Clear;
  Log('Выполняется команда...');
  StopRequested := False;
  StopBtn.Enabled := True;
  OemEnc := TEncoding.GetEncoding(866);
  try
    SA.nLength := SizeOf(TSecurityAttributes);
    SA.bInheritHandle := True;
    SA.lpSecurityDescriptor := nil;
    if not CreatePipe(ReadPipe, WritePipe, @SA, 0) then Exit;
    try
      SetHandleInformation(ReadPipe, HANDLE_FLAG_INHERIT, 0);
      ZeroMemory(@SI, SizeOf(TStartupInfo));
      SI.cb := SizeOf(TStartupInfo);
      SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
      SI.wShowWindow := SW_HIDE;
      SI.hStdOutput := WritePipe;
      SI.hStdError := WritePipe;
      CmdLine := 'cmd.exe /c ' + Cmd;
      UniqueString(CmdLine);
      if CreateProcess(nil, PChar(CmdLine), nil, nil, True, CREATE_NO_WINDOW, nil, nil, SI, PI) then
      begin
        ActiveProcessHandle := PI.hProcess;
        CloseHandle(WritePipe);
        WritePipe := 0;
        try
          while True do
          begin
            BytesAvail := 0;
            PeekNamedPipe(ReadPipe, nil, 0, nil, @BytesAvail, nil);
            if BytesAvail > 0 then
            begin
              if ReadFile(ReadPipe, Buffer, SizeOf(Buffer) - 1, BytesRead, nil) and (BytesRead > 0) then
              begin
                SetLength(RawBytes, BytesRead);
                Move(Buffer[0], RawBytes[0], BytesRead);
                LogMemo.Text := LogMemo.Text + OemEnc.GetString(RawBytes);
                SendMessage(LogMemo.Handle, EM_LINESCROLL, 0, LogMemo.Lines.Count);
              end;
            end
            else if WaitForSingleObject(PI.hProcess, 50) = WAIT_OBJECT_0 then
              Break;
            Application.ProcessMessages;
            if Application.Terminated or StopRequested then Break;
          end;
        finally
          ActiveProcessHandle := 0;
          CloseHandle(PI.hProcess);
          CloseHandle(PI.hThread);
        end;
      end;
    finally
      if WritePipe <> 0 then CloseHandle(WritePipe);
      CloseHandle(ReadPipe);
      StopBtn.Enabled := False;
    end;
  finally
    OemEnc.Free;
  end;
  if StopRequested then
    Log('Остановлено пользователем.')
  else
    Log('Готово!');
end;

procedure TForm1.RunCmdWindow(const Cmd: string);
begin
  Log('Запуск в отдельном окне...');
  ShellExecute(Handle, 'open', 'cmd.exe', PChar('/k ' + Cmd), nil, SW_SHOWNORMAL);
end;

procedure TForm1.RunShell(const FileName, Params: string);
var
  Ext: string;
begin
  Log('Открытие: ' + FileName);
  Ext := LowerCase(ExtractFileExt(FileName));
  if Ext = '.cpl' then
    ShellExecute(Handle, 'open', 'control.exe', PChar(FileName), nil, SW_SHOWNORMAL)
  else if Ext = '.msc' then
    ShellExecute(Handle, 'open', 'mmc.exe', PChar(FileName), nil, SW_SHOWNORMAL)
  else
    ShellExecute(Handle, 'open', PChar(FileName), PChar(Params), nil, SW_SHOWNORMAL);
end;

procedure TForm1.SetEdgePolicy(Block: Boolean);
var
  Reg: TRegistry;
begin
  LogMemo.Clear;
  Reg := TRegistry.Create(KEY_WRITE or KEY_WOW64_64KEY);
  try
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Block then
    begin
      if Reg.OpenKey('SOFTWARE\Microsoft\EdgeUpdate', True) then
      begin
        Reg.WriteInteger('DoNotUpdateToEdgeWithChromium', 1);
        Reg.WriteInteger('InstallDefault', 0);
        Reg.CloseKey;
      end;
      if Reg.OpenKey('SOFTWARE\Policies\Microsoft\EdgeUpdate', True) then
      begin
        Reg.WriteInteger('InstallDefault', 0);
        Reg.WriteInteger('UpdateDefault', 0);
        Reg.CloseKey;
      end;
      Log('Политики блокировки Edge записаны в реестр.');
    end
    else
    begin
      if Reg.OpenKey('SOFTWARE\Microsoft\EdgeUpdate', False) then
      begin
        Reg.DeleteValue('DoNotUpdateToEdgeWithChromium');
        Reg.DeleteValue('InstallDefault');
        Reg.CloseKey;
      end;
      if Reg.OpenKey('SOFTWARE\Policies\Microsoft\EdgeUpdate', False) then
      begin
        Reg.DeleteValue('InstallDefault');
        Reg.DeleteValue('UpdateDefault');
        Reg.CloseKey;
      end;
      Log('Политики блокировки Edge удалены из реестра.');
    end;
  finally
    Reg.Free;
  end;
  Log('Готово!');
end;

procedure TForm1.CleanChromeAutoLaunch;
var
  Reg: TRegistry;
  Names: TStringList;
  I: Integer;
begin
  LogMemo.Clear;
  Names := TStringList.Create;
  Reg := TRegistry.Create(KEY_ALL_ACCESS or KEY_WOW64_64KEY);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Run', False) then
    begin
      Reg.GetValueNames(Names);
      for I := 0 to Names.Count - 1 do
        if Pos('GoogleChromeAutoLaunch', Names[I]) > 0 then
        begin
          Reg.DeleteValue(Names[I]);
          Log('Удалён ключ автозапуска: ' + Names[I]);
        end;
      Reg.CloseKey;
    end;
    Names.Clear;
    if Reg.OpenKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run', False) then
    begin
      Reg.GetValueNames(Names);
      for I := 0 to Names.Count - 1 do
        if Pos('GoogleChromeAutoLaunch', Names[I]) > 0 then
        begin
          Reg.DeleteValue(Names[I]);
          Log('Удалён кэш записи: ' + Names[I]);
        end;
      Reg.CloseKey;
    end;
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Reg.OpenKey('SOFTWARE\Policies\Google\Chrome', True) then
    begin
      Reg.WriteInteger('BackgroundModeEnabled', 0);
      Reg.CloseKey;
      Log('Установлена политика запрета фонового режима Chrome.');
    end;
  finally
    Reg.Free;
    Names.Free;
  end;
  Log('Очистка автозапуска Chrome завершена!');
end;

procedure TForm1.OnToolClick(Sender: TObject);
begin
  case (Sender as TButton).Tag of
    1: RunCmdToLog('ping 8.8.8.8 -t');
    2: RunCmdToLog('ping 192.168.1.1 -t');
    3: RunCmdToLog('ipconfig /flushdns & ipconfig /release & ipconfig /renew');
    4: RunCmdToLog('ipconfig /all');
    5: RunShell('ncpa.cpl');
    6: RunShell('devmgmt.msc');
    7: RunShell('services.msc');
    8: RunShell('diskmgmt.msc');
    9: RunShell('regedit.exe');
    10: RunShell('eventvwr.msc');
    11: RunShell('msconfig.exe');
    12: RunShell('appwiz.cpl');
    13: RunShell('control.exe');
    14: RunCmdToLog('del /q /f /s "%TEMP%\*" & del /q /f /s "%SystemRoot%\Temp\*" & echo Временные файлы очищены.');
    15: RunShell('cleanmgr.exe');
    16: RunCmdWindow('DISM /Online /Cleanup-Image /RestoreHealth & sfc /scannow & pause');
    17: RunShell('msinfo32.exe');
    18: RunShell('resmon.exe');
    19: if MessageDlg('Перезагрузить компьютер прямо в BIOS/UEFI?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
          RunCmdToLog('shutdown /r /fw /t 0');
    20: RunCmdToLog('sc config VSS start= demand & sc config swprv start= demand');
    21: RunCmdToLog('for /F "tokens=*" %G in (''wevtutil.exe el'') DO wevtutil.exe cl "%G" & echo Журналы очищены.');
    22: RunCmdToLog('net stop wuauserv & net stop bits & del /q /f /s "%SystemRoot%\SoftwareDistribution\Download\*" & net start wuauserv & net start bits');
    23: RunCmdWindow('echo Y | chkdsk %SystemDrive% /f /r & pause');
    24: if FileExists('C:\Program Files\CCleaner\CCleaner64.exe') then
          RunShell('C:\Program Files\CCleaner\CCleaner64.exe', '/AUTO')
        else
          Log('ОШИБКА: CCleaner не найден.');
    25: SetEdgePolicy(True);
    26: SetEdgePolicy(False);
    27: CleanChromeAutoLaunch;
  end;
end;

end.

