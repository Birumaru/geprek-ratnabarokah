#!/usr/bin/env bash
# Membuat folder platform (android/ios/web) lalu mengatur izin internet + HTTP lokal.
set -e
flutter create --org com.ratnabarokah --project-name geprek_ratna_barokah --platforms=android,ios,web .
M=android/app/src/main/AndroidManifest.xml
if ! grep -q "android.permission.INTERNET" "$M"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$M"
fi
if ! grep -q usesCleartextTraffic "$M"; then
  sed -i 's#<application#<application android:usesCleartextTraffic="true"#' "$M"
fi
flutter pub get
echo "Selesai. Jalankan: flutter run --dart-define=API_URL=http://10.0.2.2:3000"
