# Creates the Pizza Technologies Android signing key for Lugha Zetu and sets up GitHub signing.
# Usage (Windows PowerShell):  powershell -ExecutionPolicy Bypass -File create-signing-key.ps1
# Needs Java (keytool). Optional: GitHub CLI (gh), signed in, to add the secrets automatically.
$ErrorActionPreference = 'Stop'
$Repo  = 'pizzatechies/lingo'
$Alias = 'lughazetu'
$File  = 'pizza-technologies.jks'
$DName = 'CN=Pizza Technologies, O=Pizza Technologies, C=KE'

if (-not (Get-Command keytool -ErrorAction SilentlyContinue)) {
  Write-Host "`nJava is not installed. Install the free Temurin JDK from https://adoptium.net (tick 'Set JAVA_HOME' and 'Add to PATH'), then run this again."
  exit 1
}
if (Test-Path $File) { Write-Host "`n$File already exists here - not overwriting it."; exit 1 }

do {
  $p1 = Read-Host 'Choose a password for the key (8+ characters)' -AsSecureString
  $p2 = Read-Host 'Type it again' -AsSecureString
  $Pass  = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($p1))
  $Pass2 = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($p2))
  if ($Pass.Length -lt 8) { Write-Host 'Too short, try again.' } elseif ($Pass -ne $Pass2) { Write-Host "They don't match, try again." }
} until ($Pass.Length -ge 8 -and $Pass -eq $Pass2)

Write-Host "`n1/3  Creating the key..."
& keytool -genkeypair -keystore $File -alias $Alias -keyalg RSA -keysize 4096 -validity 10000 -dname $DName -storepass $Pass -keypass $Pass -noprompt | Out-Null
Write-Host "Created $File (valid for ~27 years)."

$B64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path $File)))

Write-Host "`n2/3  Adding it to GitHub..."
$gh = Get-Command gh -ErrorAction SilentlyContinue
$ghOk = $false
if ($gh) { & gh auth status *> $null; $ghOk = ($LASTEXITCODE -eq 0) }
if ($ghOk) {
  $B64   | gh secret set ANDROID_KEYSTORE_BASE64   --repo $Repo
  $Pass  | gh secret set ANDROID_KEYSTORE_PASSWORD --repo $Repo
  $Alias | gh secret set ANDROID_KEY_ALIAS         --repo $Repo
  $Pass  | gh secret set ANDROID_KEY_PASSWORD      --repo $Repo
  Write-Host "All four secrets were added to $Repo. Nothing else to paste."
} else {
  Set-Content -Path keystore-base64.txt -Value $B64 -NoNewline
  Set-Clipboard -Value $B64
  Write-Host "Open https://github.com/$Repo/settings/secrets/actions/new and add these four secrets:"
  Write-Host "  ANDROID_KEYSTORE_BASE64   = already copied to your clipboard (also in keystore-base64.txt)"
  Write-Host "  ANDROID_KEYSTORE_PASSWORD = your password"
  Write-Host "  ANDROID_KEY_ALIAS         = $Alias"
  Write-Host "  ANDROID_KEY_PASSWORD      = your password"
  Write-Host "Then delete keystore-base64.txt."
}

Write-Host "`n3/3  Back it up"
Write-Host "Save $File AND your password in two safe places (e.g. a password manager + a USB drive)."
Write-Host "Without them, Lugha Zetu can never be updated again."
Write-Host "`nDone. Tell Claude 'done' to build the signed app."
