!ifndef BUILD_UNINSTALLER
  !include nsDialogs.nsh

  Var DesktopShortcutCheckbox
  Var DesktopShortcutState

  !macro customHeader
    LangString ShortcutPageTitle ${LANG_ENGLISH} "Desktop shortcut"
    LangString ShortcutPageTitle ${LANG_RUSSIAN} "Ярлык на рабочем столе"
    LangString ShortcutPageDescription ${LANG_ENGLISH} "Choose whether to add a desktop shortcut."
    LangString ShortcutPageDescription ${LANG_RUSSIAN} "Выберите, нужен ли ярлык для запуска приложения."
    LangString ShortcutOption ${LANG_ENGLISH} "Create a desktop shortcut"
    LangString ShortcutOption ${LANG_RUSSIAN} "Создать ярлык на рабочем столе"

    Function ShowDesktopShortcutPage
      ${If} ${isUpdated}
        Abort
      ${EndIf}
      !insertmacro MUI_HEADER_TEXT "$(ShortcutPageTitle)" "$(ShortcutPageDescription)"
      nsDialogs::Create 1018
      Pop $0
      ${If} $0 == error
        Abort
      ${EndIf}

      ${NSD_CreateCheckbox} 0 8u 100% 12u "$(ShortcutOption)"
      Pop $DesktopShortcutCheckbox
      ${If} $DesktopShortcutState == ""
        !insertmacro setLinkVars
        ${If} ${FileExists} "$oldDesktopLink"
          StrCpy $DesktopShortcutState ${BST_CHECKED}
        ${Else}
          StrCpy $DesktopShortcutState ${BST_UNCHECKED}
        ${EndIf}
      ${EndIf}
      ${NSD_SetState} $DesktopShortcutCheckbox $DesktopShortcutState
      nsDialogs::Show
    FunctionEnd

    Function SaveDesktopShortcutChoice
      ${NSD_GetState} $DesktopShortcutCheckbox $DesktopShortcutState
    FunctionEnd
  !macroend

  !macro customPageAfterChangeDir
    Page custom ShowDesktopShortcutPage SaveDesktopShortcutChoice
  !macroend

  !macro customInstall
    ${If} $oldDesktopLink != $newDesktopLink
    ${AndIf} ${FileExists} "$oldDesktopLink"
      ${If} $DesktopShortcutState == ""
        StrCpy $DesktopShortcutState ${BST_CHECKED}
      ${EndIf}
      WinShell::UninstShortcut "$oldDesktopLink"
      Delete "$oldDesktopLink"
    ${EndIf}
    ${If} $DesktopShortcutState == ${BST_CHECKED}
      CreateShortCut "$newDesktopLink" "$appExe" "" "$appExe" 0
      WinShell::SetLnkAUMI "$newDesktopLink" "${APP_ID}"
    ${ElseIf} $DesktopShortcutState == ${BST_UNCHECKED}
    ${AndIf} ${FileExists} "$newDesktopLink"
      WinShell::UninstShortcut "$newDesktopLink"
      Delete "$newDesktopLink"
    ${EndIf}
  !macroend
!endif

!macro customUnInstall
  ${IfNot} ${isKeepShortcuts}
    ${If} ${FileExists} "$oldDesktopLink"
      WinShell::UninstShortcut "$oldDesktopLink"
      Delete "$oldDesktopLink"
    ${EndIf}
  ${EndIf}
!macroend
