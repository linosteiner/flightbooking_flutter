# TEKO FlightBooking – Installationsanleitung

## Verwendete Software & Versionen

| Software | Version |
|----------|---------|
| Flutter SDK | 3.44.0 (stable) |
| Dart | 3.12.0 |
| Android SDK | 37.0.0 |
| Xcode (iOS) | 26.5 |
| Java (für Backend) | 21 (LTS) |
| Micronaut (Backend) | 4.x |
| Datenbank | H2 (In-Memory, wird automatisch befüllt) |

---

## Voraussetzungen

### Flutter installieren
Folge der offiziellen Anleitung: https://docs.flutter.dev/get-started/install

Nach der Installation verifizieren:
```bash
flutter doctor
flutter --version
```

### Backend (Micronaut)
Das Backend ist die bestehende Middleware aus der Case Study "Web Engineering WEE".
Es läuft standardmässig auf Port **8080**.

---

## Projekt starten

### 1. Backend starten
```bash
# Im Micronaut-Projektverzeichnis (WEE):
./mvnw mn:run
# oder via Gradle:
./gradlew run
```
Das Backend startet auf `http://localhost:8080`.  
Die H2-Datenbank wird automatisch initialisiert und mit Seed-Daten befüllt.

### 2. Flutter-Dependencies installieren
```bash
cd flightbooking_flutter
flutter pub get
```

### 3. App starten

**iOS Simulator:**
```bash
flutter run -d ios
```

**Android Emulator:**
```bash
flutter run -d android
```

> **Hinweis Android:** Der Emulator erreicht den Host-Rechner über `10.0.2.2` statt `localhost`. Dies ist im Code bereits konfiguriert (`ApiService`).

**Alle verfügbaren Geräte anzeigen:**
```bash
flutter devices
```

---

## Logins (Seed-Daten)

| Benutzername | Passwort |
|---|---|
| `felix.huber` | `password123` |

Die App ist mit diesen Credentials vorausgefüllt. Weitere Benutzer können direkt über das Backend-Seed-Script angelegt werden.

---

## Datenbankskript

Die Datenbank wird durch Micronaut automatisch beim Start angelegt. Seed-Daten befinden sich im WEE-Backend-Projekt unter `src/main/resources/`.

Beispielstruktur der Tabellen:
```sql
-- Wird automatisch durch das Backend erstellt
CREATE TABLE flight (
    id                BIGINT PRIMARY KEY AUTO_INCREMENT,
    departure_city    VARCHAR(100),
    destination_city  VARCHAR(100),
    airline           VARCHAR(100),
    departure_date    DATE,
    departure_time    TIME,
    price             DECIMAL(10,2),
    available_tickets INT
);

CREATE TABLE booking (
    id                BIGINT PRIMARY KEY AUTO_INCREMENT,
    username          VARCHAR(100),
    flight_id         BIGINT REFERENCES flight(id),
    booking_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

---

## Projektstruktur

```
flightbooking_flutter/
├── lib/
│   ├── main.dart                       # App-Einstiegspunkt
│   ├── screens/
│   │   ├── login_screen.dart           # Login-Maske
│   │   ├── home_screen.dart            # Tab-Navigation
│   │   ├── flight_search_screen.dart   # Flugsuche & Filter
│   │   ├── checkout_screen.dart        # Buchungs-Checkout
│   │   └── booking_history_screen.dart # Buchungshistorie
│   └── services/
│       └── api_service.dart            # REST-API-Client (Singleton)
├── docs/
│   ├── testprotokoll_epic1.md          # UI-Tests Suchmaske
│   ├── testprotokoll_epic2.md          # E2E-Tests Buchungsprozess
│   ├── testprotokoll_epic3.md          # API- & UI-Tests Historie
│   └── reflexion.md                    # Persönliche Reflexion
└── README.md                           # Diese Datei
```
