Pferdegeflüster

Eine Chat-App für Pferdemenschen. Registrieren, anmelden und in Echtzeit mit anderen Reiterinnen und Reitern chatten.

Tech-Stack

Flutter / Dart – Cross-Platform-Frontend (Android, Web getestet)
Firebase Authentication – E-Mail/Passwort-Anmeldung
Cloud Firestore – Echtzeit-Chat-Datenbank

Funktionen

Registrierung und Login per E-Mail/Passwort
Echtzeit-Chat zwischen Nutzern
Eigenes App-Icon und Branding
Release-Build für Android (signiert, App Bundle & APK)

Status

Die App lief erfolgreich auf einem echten Android-Gerät (Samsung Galaxy Note20 Ultra) und wurde bereits in den internen Test-Track der Google Play Console hochgeladen. Login und Chat wurden zusätzlich im Web getestet und funktionieren.

Installation & Start

flutter pub get
flutter run -d chrome   # oder: flutter run -d android

Für einen eigenen Android-Release-Build wird eine eigene android/key.properties-Datei mit den Signierungsdaten benötigt (siehe android/app/build.gradle.kts).

Was ich dabei gelernt habe

Vollständiger Android-Release-Prozess: Keystore-Erstellung, App-Signierung, Umgang mit Application-ID und Paketpfaden
Sichere Verwaltung von Signierungs-Credentials über key.properties statt Klartext im Code
Einrichtung und Konfiguration der Google Play Console (Store-Eintrag, Datensicherheit, Altersfreigabe, interne Tester)
Firebase-Konfiguration für mehrere Plattformen (Android, Web) über die FlutterFire CLI
Echtzeit-Datenanbindung mit Cloud Firestore

Hintergrund

Entstanden als Projekt im Rahmen der Ausbildung zur AI Mobile App Developer (AppAkademie), mit Fokus auf dem kompletten Weg von der Entwicklung bis zur Veröffentlichungsreife einer Android-App.
