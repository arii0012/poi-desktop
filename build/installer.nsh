; CodeWall 3D - assisted NSIS installer customization.
; This section is shown on the Components page after the install directory page.
; It is selected by default, but users can clear the checkbox.
!macro customHeader
  Section "Ярлык CodeWall 3D на рабочем столе" SecDesktopShortcut
    CreateShortCut "$DESKTOP\\CodeWall 3D.lnk" "$INSTDIR\\${APP_EXECUTABLE_FILENAME}"
  SectionEnd
!macroend

!macro customPageAfterChangeDir
  !insertmacro MUI_PAGE_COMPONENTS
!macroend
