' Double-click this file to start the proxy with one click.
' It launches start-proxy.bat minimized (the window sits in your taskbar,
' so you can click it any time to see status or close it to stop the proxy).
Set sh  = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
batPath = fso.BuildPath(fso.GetParentFolderName(WScript.ScriptFullName), "start-proxy.bat")
' Window style 7 = minimized and not focused. (Not hidden — you can still see/stop it.)
sh.Run """" & batPath & """", 7, False
