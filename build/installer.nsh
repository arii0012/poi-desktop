; Custom NSIS pages for CodeWall 3D.
; The desktop shortcut is an optional component on the installer page.
!macro customHeader
  Section /o "Ярлык CodeWall 3D на рабочем столе" SecDesktopShortcut
    CreateShortCut "$DESKTOP\\CodeWall 3D.lnk" "$INSTDIR\\${APP_EXECUTABLE_FILENAME}"
  SectionEnd
!macroend

!macro customPageAfterChangeDir
  !insertmacro MUI_PAGE_COMPONENTS
!macroend
