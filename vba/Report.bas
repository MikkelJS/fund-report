Attribute VB_Name = "Module1"
Option Explicit

Sub RefreshAndSavePDF()
    Dim conn As WorkbookConnection
    Dim reportDate As Date
    Dim filePath As String

    ' Wait for each query instead of running it in the background
    For Each conn In ThisWorkbook.Connections
        If conn.Type = xlConnectionTypeOLEDB Then
            conn.OLEDBConnection.BackgroundQuery = False
        End If
    Next conn

    ThisWorkbook.RefreshAll
    Application.Calculate

    ' Stop if the checks sheet finds errors
    If ThisWorkbook.Names("CheckErrors").RefersToRange.Value <> 0 Then
        MsgBox "Errors found in the data. See the Checks sheet.", vbExclamation
        Exit Sub
    End If

    reportDate = ThisWorkbook.Names("ReportDate").RefersToRange.Value

     ' Stop if the comment belongs to another month
    If ThisWorkbook.Names("CommentDate").RefersToRange.Value <> reportDate Then
        MsgBox "Figures updated to " & reportDate & ". Write the comment, change the comment date and press the button again.", vbInformation
        Exit Sub
    End If

    If MsgBox("Data runs to " & reportDate & ". Save PDF?", vbYesNo) = vbNo Then Exit Sub

    filePath = ThisWorkbook.Path & "/reports/Fund_report_" & _
               Year(reportDate) & "-" & Format(Month(reportDate), "00") & ".pdf"
    ThisWorkbook.Worksheets("Report").ExportAsFixedFormat Type:=xlTypePDF, FileName:=filePath
    MsgBox "Saved: " & filePath
End Sub

