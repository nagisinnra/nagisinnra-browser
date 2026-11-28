; Nagisinnra.exe — 専用プロファイルで firefox.exe を起動する小さなランチャー
; makensis -DOUT=<出力exe> -DICON=<ico> launcher.nsi
Unicode true
!include LogicLib.nsh
!include FileFunc.nsh
!insertmacro GetParameters

Name "Nagisinnra Browser"
OutFile "${OUT}"
Icon "${ICON}"
RequestExecutionLevel user
SilentInstall silent
ShowInstDetails nevershow
AutoCloseWindow true

Section
  ${GetParameters} $R0

  ; 既定: %LOCALAPPDATA%\Nagisinnra\profile / ポータブル: portable.txt があれば同じフォルダの profile
  StrCpy $0 "$LOCALAPPDATA\Nagisinnra\profile"
  ${If} ${FileExists} "$EXEDIR\portable.txt"
    StrCpy $0 "$EXEDIR\profile"
  ${EndIf}

  CreateDirectory "$0\chrome"
  CopyFiles /SILENT "$EXEDIR\browser\defaults\profile\chrome\*.css" "$0\chrome"

  System::Call 'Kernel32::SetEnvironmentVariable(t "MOZ_APP_REMOTINGNAME", t "nagisinnra")'
  System::Call 'Kernel32::SetEnvironmentVariable(t "MOZ_CRASHREPORTER_DISABLE", t "1")'
  Exec '"$EXEDIR\firefox.exe" --profile "$0" --name nagisinnra $R0'
SectionEnd
