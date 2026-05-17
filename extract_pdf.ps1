$pdfPath = 'c:\Users\jhon_\Downloads\titulación\ilide.info-form-033-pr_5e950c753c6c88951db6b8cefcafe059.pdf'
$bytes = [System.IO.File]::ReadAllBytes($pdfPath)
$content = [System.Text.Encoding]::GetEncoding('ISO-8859-1').GetString($bytes)
$regexMatches = [regex]::Matches($content, '\(([^)]{2,})\)')
$textParts = @()
foreach($m in $regexMatches) {
    $val = $m.Groups[1].Value
    if($val.Length -gt 1 -and $val -notmatch '^\W+$') {
        $textParts += $val
    }
}
$textParts -join "`n" | Out-File -FilePath 'c:\Users\jhon_\Downloads\titulación\pdf_extracted.txt' -Encoding UTF8
Write-Host "Extracted $($textParts.Count) text segments"
