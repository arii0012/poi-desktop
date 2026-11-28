Unicode true
Name "poidester Native"
OutFile "poidester-Setup-x64.exe"
InstallDir "$LOCALAPPDATA\Programs\poidester"
RequestExecutionLevel user
; Fast solid compression keeps CI packaging time reasonable for the bundled Qt runtime.
SetCompressor /SOLID zlib

!define APP_NAME "poidester"
!define APP_VERSION "2.0.0"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\poidester"

Page directory
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

Section "Install"
  SetOutPath "$INSTDIR"
  File /r "build\Release\*.*"

  CreateDirectory "$SMPROGRAMS\poidester"
  CreateShortcut "$SMPROGRAMS\poidester\poidester.lnk" "$INSTDIR\poidester.exe"
  CreateShortcut "$DESKTOP\poidester.lnk" "$INSTDIR\poidester.exe"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\poidester.lnk"
  Delete "$SMPROGRAMS\poidester\poidester.lnk"
  RMDir "$SMPROGRAMS\poidester"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  RMDir /r "$INSTDIR"
SectionEnd
