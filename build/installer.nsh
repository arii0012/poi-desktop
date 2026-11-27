; CodeWall 3D - Windows assisted installer.
; Keep the optional desktop shortcut as a real install section so the
; Components page remains interactive and the selection is honored.
!macro customHeader
  Section "Ярлык CodeWall 3D на рабочем столе" SecDesktopShortcut
    CreateShortCut "$DESKTOP\\CodeWall 3D.lnk" "$INSTDIR\\${APP_EXECUTABLE_FILENAME}"
  SectionEnd
!macroend

; This page is inserted after the directory picker and before installation.
!macro customPageAfterChangeDir
  !insertmacro MUI_PAGE_COMPONENTS
!macroend
