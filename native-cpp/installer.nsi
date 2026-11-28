Unicode true
Name "CodeWall 3D Native"
OutFile "CodeWall3D-Setup-x64.exe"
InstallDir "$LOCALAPPDATA\Programs\CodeWall3D"
RequestExecutionLevel user
; Fast solid compression keeps CI packaging time reasonable for the bundled Qt runtime.
SetCompressor /SOLID zlib

!define APP_NAME "CodeWall 3D"
!define APP_VERSION "2.0.0"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodeWall3D"

Page directory
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

Section "Install"
  SetOutPath "$INSTDIR"
  File /r "build\Release\*.*"

  CreateDirectory "$SMPROGRAMS\CodeWall 3D"
  CreateShortcut "$SMPROGRAMS\CodeWall 3D\CodeWall 3D.lnk" "$INSTDIR\CodeWall3D.exe"
  CreateShortcut "$DESKTOP\CodeWall 3D.lnk" "$INSTDIR\CodeWall3D.exe"

  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\CodeWall 3D.lnk"
  Delete "$SMPROGRAMS\CodeWall 3D\CodeWall 3D.lnk"
  RMDir "$SMPROGRAMS\CodeWall 3D"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  RMDir /r "$INSTDIR"
SectionEnd
