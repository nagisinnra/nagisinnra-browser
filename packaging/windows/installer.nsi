; Nagisinnra Browser インストーラー (ユーザー単位 / 管理者権限不要)
; makensis -DOUT=<出力exe> -DSRC=<展開済みフォルダ> -DICON=<ico> -DVERSION=0.3.1 installer.nsi
Unicode true
!include MUI2.nsh

!ifndef VERSION
  !define VERSION "0.3.1"
!endif
!define APP "Nagisinnra Browser"
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\NagisinnraBrowser"
!define CAPS "Software\Clients\StartMenuInternet\Nagisinnra"

Name "${APP}"
OutFile "${OUT}"
InstallDir "$LOCALAPPDATA\Programs\Nagisinnra"
InstallDirRegKey HKCU "${UNKEY}" "InstallLocation"
RequestExecutionLevel user
AllowRootDirInstall false
SetOverwrite on
SetCompressor /SOLID lzma
SetCompressorDictSize 32
BrandingText "${APP} ${VERSION}"

!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\Nagisinnra.exe"

!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Japanese"
!insertmacro MUI_LANGUAGE "English"

Section "Install"
  SetShellVarContext current

  ; 前の版が起動中だと firefox.exe を上書きできず失敗する → 先に検知して案内する
  CheckLock:
  IfFileExists "$INSTDIR\firefox.exe" 0 NoLock
    ClearErrors
    FileOpen $0 "$INSTDIR\firefox.exe" a
    IfErrors Locked 0
    FileClose $0
    Goto NoLock
  Locked:
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Nagisinnra Browser が起動中のため上書きできません。ブラウザを閉じてから「再試行」を押してください。" IDRETRY CheckLock
    Abort
  NoLock:

  SetOutPath "$INSTDIR"
  File /r "${SRC}/*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateShortcut "$SMPROGRAMS\${APP}.lnk" "$INSTDIR\Nagisinnra.exe" "" "$INSTDIR\nagisinnra.ico"

  ; アンインストール情報
  WriteRegStr HKCU "${UNKEY}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\nagisinnra.ico"
  WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1

  ; 「既定のアプリ」に出す
  WriteRegStr HKCU "${CAPS}" "" "${APP}"
  WriteRegStr HKCU "${CAPS}\Capabilities" "ApplicationName" "${APP}"
  WriteRegStr HKCU "${CAPS}\Capabilities" "ApplicationDescription" "Nagisinnra Browser"
  WriteRegStr HKCU "${CAPS}\Capabilities\URLAssociations" "http" "NagisinnraURL"
  WriteRegStr HKCU "${CAPS}\Capabilities\URLAssociations" "https" "NagisinnraURL"
  WriteRegStr HKCU "${CAPS}\Capabilities\FileAssociations" ".htm" "NagisinnraHTML"
  WriteRegStr HKCU "${CAPS}\Capabilities\FileAssociations" ".html" "NagisinnraHTML"
  WriteRegStr HKCU "${CAPS}\DefaultIcon" "" "$INSTDIR\nagisinnra.ico,0"
  WriteRegStr HKCU "${CAPS}\shell\open\command" "" '"$INSTDIR\Nagisinnra.exe"'
  WriteRegStr HKCU "Software\RegisteredApplications" "Nagisinnra" "${CAPS}\Capabilities"

  WriteRegStr HKCU "Software\Classes\NagisinnraURL" "" "Nagisinnra URL"
  WriteRegStr HKCU "Software\Classes\NagisinnraURL" "URL Protocol" ""
  WriteRegStr HKCU "Software\Classes\NagisinnraURL\DefaultIcon" "" "$INSTDIR\nagisinnra.ico,0"
  WriteRegStr HKCU "Software\Classes\NagisinnraURL\shell\open\command" "" '"$INSTDIR\Nagisinnra.exe" -osint -url "%1"'
  WriteRegStr HKCU "Software\Classes\NagisinnraHTML" "" "Nagisinnra HTML Document"
  WriteRegStr HKCU "Software\Classes\NagisinnraHTML\DefaultIcon" "" "$INSTDIR\nagisinnra.ico,0"
  WriteRegStr HKCU "Software\Classes\NagisinnraHTML\shell\open\command" "" '"$INSTDIR\Nagisinnra.exe" -osint -url "%1"'
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\${APP}.lnk"
  DeleteRegKey HKCU "${UNKEY}"
  DeleteRegKey HKCU "${CAPS}"
  DeleteRegValue HKCU "Software\RegisteredApplications" "Nagisinnra"
  DeleteRegKey HKCU "Software\Classes\NagisinnraURL"
  DeleteRegKey HKCU "Software\Classes\NagisinnraHTML"
  RMDir /r "$INSTDIR"
  ; プロファイル (%LOCALAPPDATA%\Nagisinnra\profile) は残します。不要なら手動で削除してください。
SectionEnd
