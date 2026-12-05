Set fso = CreateObject("Scripting.FileSystemObject")
Set out = fso.CreateTextFile("C:\Audit-Lobby\scan3-resultat.txt", True)
files = Array("C:\Audit-Lobby\POINTEX-COPIE-20261205\DEMONSTRATION\Ecrans\Bienvenue.ECR", "C:\Audit-Lobby\POINTEX-COPIE-20261205\DEMONSTRATION\Ecrans\FirstLogo.ECR", "C:\Audit-Lobby\image-extraite.bmp", "C:\POINTEX\DEMONSTRATION\Ecrans\PTXLogo.GIF")
For Each f In files
  Set stm = CreateObject("ADODB.Stream")
  stm.Type = 1
  stm.Open
  stm.LoadFromFile f
  d = stm.Read
  stm.Close
  n = LenB(d)
  out.WriteLine "FICHIER " & f & " (" & n & " octets)"
  For i = 1 To n - 26
    b1 = AscB(MidB(d, i, 1))
    b2 = AscB(MidB(d, i + 1, 1))
    If b1 = 66 And b2 = 77 Then
      sz = AscB(MidB(d, i + 2, 1)) + 256 * AscB(MidB(d, i + 3, 1)) + 65536 * AscB(MidB(d, i + 4, 1))
      w = AscB(MidB(d, i + 18, 1)) + 256 * AscB(MidB(d, i + 19, 1))
      h = AscB(MidB(d, i + 22, 1)) + 256 * AscB(MidB(d, i + 23, 1))
      If w >= 10 And w <= 4000 And h >= 10 And h <= 4000 And sz > 1000 And (i - 1) + sz <= n + 100 Then
        out.WriteLine "  BMP offset " & (i - 1) & " : " & w & "x" & h & " taille " & sz
        If InStr(f, "Bienvenue") > 0 And w >= 400 And h >= 200 Then
          Set o = CreateObject("ADODB.Stream")
          o.Type = 1
          o.Open
          o.Write MidB(d, i, sz)
          o.SaveToFile "C:\Audit-Lobby\extrait-bienvenue.bmp", 2
          o.Close
          out.WriteLine "  EXTRAIT -> C:\Audit-Lobby\extrait-bienvenue.bmp"
        End If
      End If
    End If
    If b1 = 71 And b2 = 73 Then
      If AscB(MidB(d, i + 2, 1)) = 70 And AscB(MidB(d, i + 3, 1)) = 56 Then
        out.WriteLine "  GIF offset " & (i - 1)
      End If
    End If
  Next
Next
out.Close
