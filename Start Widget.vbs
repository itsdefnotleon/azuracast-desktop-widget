Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
' conhost --headless stops Windows Terminal from opening a visible window/taskbar icon
CreateObject("WScript.Shell").Run "conhost.exe --headless powershell -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & dir & "\AzuraWidget.ps1""", 0, False
