; Build via make-installer.py. The generated manifests enumerate the same
; immutable list of files on installation and removal. Never recurse on delete.
Unicode true
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 64

!include "MUI2.nsh"
!include "x64.nsh"

Name "Federfuchs"
OutFile "${FF_OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\Federfuchs"
ShowInstDetails show
ShowUninstDetails show
BrandingText "Federfuchs für Windows x64"

!define REGKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Federfuchs"
!define MUI_ICON "${FF_ICON}"
!define MUI_UNICON "${FF_ICON}"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Federfuchs installieren"
!define MUI_WELCOMEPAGE_TEXT "Die App wird für dein Benutzerkonto in diesem Ordner installiert:$\r$\n$\r$\n$LOCALAPPDATA\Programs\Federfuchs$\r$\n$\r$\nDu findest sie anschließend im Startmenü. Dein Spielstand bleibt erhalten. Die optionale Browsererweiterung wird nur mitgeliefert.$\r$\n$\r$\nBeende Federfuchs vor der Installation."
!define MUI_FINISHPAGE_TEXT "Du kannst Federfuchs jetzt im Startmenü öffnen. Die Anleitung findest du als README.md im Programmordner."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "German"

Function .onInit
    ${IfNot} ${RunningX64}
        MessageBox MB_OK|MB_ICONSTOP "Federfuchs benötigt ein 64-Bit-Windows."
        Abort
    ${EndIf}
    SetShellVarContext current
    StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Federfuchs"
FunctionEnd

Section "Federfuchs"
    !include "${FF_INSTALL_LIST}"
    SetOutPath "$INSTDIR"
    WriteUninstaller "$INSTDIR\Uninstall.exe"
    CreateDirectory "$SMPROGRAMS\Federfuchs"
    CreateShortCut "$SMPROGRAMS\Federfuchs\Federfuchs.lnk" "$INSTDIR\Federfuchs.exe"
    WriteRegStr HKCU "${REGKEY}" "DisplayName" "Federfuchs"
    WriteRegStr HKCU "${REGKEY}" "DisplayIcon" "$INSTDIR\Federfuchs.exe"
    WriteRegStr HKCU "${REGKEY}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "${REGKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegDWORD HKCU "${REGKEY}" "NoModify" 1
    WriteRegDWORD HKCU "${REGKEY}" "NoRepair" 1
SectionEnd

Function un.onInit
    SetShellVarContext current
    StrCpy $INSTDIR "$LOCALAPPDATA\Programs\Federfuchs"
FunctionEnd

Section "Uninstall"
    !include "${FF_REMOVE_LIST}"
    Delete "$SMPROGRAMS\Federfuchs\Federfuchs.lnk"
    RMDir "$SMPROGRAMS\Federfuchs"
    DeleteRegKey HKCU "${REGKEY}"
    Delete "$INSTDIR\Uninstall.exe"
    RMDir "$INSTDIR"
SectionEnd
