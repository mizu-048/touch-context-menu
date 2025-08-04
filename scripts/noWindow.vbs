Set objShell = CreateObject("WScript.Shell")
scriptPath = WScript.Arguments(0)
args = ""
For i = 1 To WScript.Arguments.Count - 1
    args = args & " """ & WScript.Arguments(i) & """"
Next
objShell.Run """" & scriptPath & """" & args, 0, False

