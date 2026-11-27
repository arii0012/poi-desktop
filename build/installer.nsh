; CodeWall 3D - Windows installer customization.
; A real optional component is displayed on the Components page.
; It is checked by default, and the user may clear it.
!macro customHeader
  Section "Ярлык CodeWall 3D на рабочем столе" SecDesktopShortcut
  SectionEnd
!macroend

; Show the Components page immediately after the installation-folder page.
!macro customPageAfterChangeDir
  !insertmacro MUI_PAGE_COMPONENTS
!macroend

; The application files have been copied by this point, so the shortcut target exists.
!macro customInstall
  SectionGetFlags ${SecDesktopShortcut} $0
  IntOp $0 $0 & ${SF_SELECTED}
  IntCmp $0 0 desktopShortcutDone
  CreateShortCut "$DESKTOP\\CodeWall 3D.lnk" "$INSTDIR\\${APP_EXECUTABLE_FILENAME}"
  desktopShortcutDone:
!macroend
