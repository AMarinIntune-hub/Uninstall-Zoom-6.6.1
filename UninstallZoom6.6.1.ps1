$TargetVersion = "6.6.1"

$UninstallKeys = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$Apps = Get-ItemProperty $UninstallKeys -ErrorAction SilentlyContinue |
    Where-Object {
        $_.DisplayName -like "*Zoom*" -and $_.DisplayVersion -eq $TargetVersion
    }

foreach ($App in $Apps) {

    Write-Output "Uninstalling $($App.DisplayName) version $($App.DisplayVersion)"

    if ($App.UninstallString -match "msiexec") {
        $ProductCode = ($App.UninstallString -split "{")[1] -replace "}", ""
        Start-Process "msiexec.exe" -ArgumentList "/x {$ProductCode} /qn /norestart" -Wait
    }
    else {
        $UninstallCmd = $App.UninstallString.Replace('"', '')
        Start-Process "cmd.exe" -ArgumentList "/c $UninstallCmd /quiet /silent /norestart" -Wait
    }
}
