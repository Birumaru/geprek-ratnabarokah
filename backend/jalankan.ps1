# Menjalankan backend dengan database Firebase Firestore.
# Taruh file kunci layanan Firebase di folder ini dengan nama: firebase-key.json
$kunci = Join-Path $PSScriptRoot "firebase-key.json"
if (-not (Test-Path $kunci)) {
  Write-Host "File firebase-key.json tidak ditemukan di $PSScriptRoot" -ForegroundColor Red
  Write-Host "Unduh dari Firebase Console > Project settings > Service accounts > Generate new private key."
  exit 1
}
$env:GOOGLE_APPLICATION_CREDENTIALS = $kunci
Set-Location $PSScriptRoot
if (-not (Test-Path "node_modules")) { npm install }
npm start
