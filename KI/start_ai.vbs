Option Explicit

Dim shell
Dim folder
Dim batchFile

Set shell = CreateObject("WScript.Shell")

folder = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
batchFile = folder & "\ai.bat"

shell.CurrentDirectory = folder

shell.Run """" & batchFile & """", 0, False

Set shell = Nothing