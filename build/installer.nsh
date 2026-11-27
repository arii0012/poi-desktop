; Custom NSIS pages for CodeWall 3D.
; The desktop shortcut is optional and checked by default.
!macro customPageAfterChangeDir
  !insertmacro MUI_PAGE_COMPONENTS
!macroend

!macro customInit
  SectionSetFlags ${SecDesktopShortcut} ${SF_SELECTED}
!macroend

!macro customInstall
  Section /o "Ярлык CodeWall 3D на рабочем столе" SecDesktopShortcut
    CreateShortCut "$DESKTOP\\CodeWall 3D.lnk" "$INSTDIR\\CodeWall 3D.exe"
  SectionEnd
!macroend
