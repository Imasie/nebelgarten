Unicode true
!include "MUI2.nsh"
Name "Flucht aus dem Nebelgarten"
OutFile "${OUTFILE}"
InstallDir "$LOCALAPPDATA\Programs\Nebelgarten"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 64
!define MUI_ICON "icon.ico"
!define MUI_UNICON "icon.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Nebelgarten.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Spiel jetzt starten"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "German"
VIProductVersion "1.0.${GAMEVER}.0"
VIAddVersionKey /LANG=${LANG_GERMAN} "ProductName" "Flucht aus dem Nebelgarten"
VIAddVersionKey /LANG=${LANG_GERMAN} "FileDescription" "Flucht aus dem Nebelgarten Setup"
VIAddVersionKey /LANG=${LANG_GERMAN} "FileVersion" "1.0.${GAMEVER}"
VIAddVersionKey /LANG=${LANG_GERMAN} "LegalCopyright" "Patrick"
Section "Spiel"
  nsExec::Exec 'taskkill /IM Nebelgarten.exe /F'
  SetOutPath "$INSTDIR"
  File /r "pkg\*.*"
  File "icon.ico"
  WriteUninstaller "$INSTDIR\Deinstallieren.exe"
  CreateShortCut "$DESKTOP\Nebelgarten.lnk" "$INSTDIR\Nebelgarten.exe" "" "$INSTDIR\icon.ico"
  CreateDirectory "$SMPROGRAMS\Nebelgarten"
  CreateShortCut "$SMPROGRAMS\Nebelgarten\Flucht aus dem Nebelgarten.lnk" "$INSTDIR\Nebelgarten.exe" "" "$INSTDIR\icon.ico"
  CreateShortCut "$SMPROGRAMS\Nebelgarten\Deinstallieren.lnk" "$INSTDIR\Deinstallieren.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten" "DisplayName" "Flucht aus dem Nebelgarten"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten" "UninstallString" '"$INSTDIR\Deinstallieren.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten" "DisplayIcon" "$INSTDIR\icon.ico"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten" "DisplayVersion" "${GAMEVER}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten" "Publisher" "Patrick"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten" "NoModify" 1
SectionEnd
Section "Uninstall"
  nsExec::Exec 'taskkill /IM Nebelgarten.exe /F'
  Delete "$DESKTOP\Nebelgarten.lnk"
  RMDir /r "$SMPROGRAMS\Nebelgarten"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Nebelgarten"
SectionEnd
