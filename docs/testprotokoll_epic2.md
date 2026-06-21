# Testprotokoll Epic 2 – Buchungssystem (End-to-End)

**Epic:** 2 – Buchungssystem  
**Testart:** Manueller End-to-End-Test  
**Datum:** 15.06.2026  
**Tester:** Lino Steiner  
**Umgebung:** iOS Simulator (iPhone 16 Pro), Backend: Micronaut localhost:8080

---

## Vorbedingungen

- Backend läuft auf Port 8080
- Datenbank enthält Seed-Flugdaten mit verfügbaren Tickets
- Benutzer `felix.huber` / `password123` ist in der Datenbank vorhanden

---

## Testfälle

### TC-E2-01: Login und Navigation zum Checkout

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-01 |
| **Beschreibung** | Vollständiger Login-Flow bis zum Checkout-Screen |
| **Schritte** | 1. App starten<br>2. Mit `felix.huber` / `password123` anmelden<br>3. Einen verfügbaren Flug in der Liste antippen |
| **Erwartetes Ergebnis** | Checkout-Screen öffnet sich mit korrekten Flugdaten (Route, Airline, Datum, Preis) |
| **Tatsächliches Ergebnis** | Checkout zeigt alle Flugdetails korrekt an |
| **Status** | ✅ Bestanden |

---

### TC-E2-02: Checkout-Validierung – leeres Kreditkartenfeld

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-02 |
| **Beschreibung** | Buchung ohne Zahlungsdetails wird abgelehnt |
| **Schritte** | 1. Checkout-Screen öffnen<br>2. Kreditkartenfeld **leer** lassen<br>3. "Jetzt zahlungspflichtig buchen" drücken |
| **Erwartetes Ergebnis** | Fehlermeldung "Bitte Zahlungsdetails eingeben" als Snackbar, keine Buchung ausgelöst |
| **Tatsächliches Ergebnis** | Snackbar erscheint, kein API-Call an `/bookings` |
| **Status** | ✅ Bestanden |

---

### TC-E2-03: Erfolgreiche Buchung

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-03 |
| **Beschreibung** | Buchung mit validen Daten wird erfolgreich abgeschlossen |
| **Schritte** | 1. Checkout-Screen öffnen<br>2. Kreditkartennummer "4111111111111111" eingeben<br>3. "Jetzt zahlungspflichtig buchen" drücken |
| **Erwartetes Ergebnis** | Snackbar "Buchung erfolgreich!", Rückkehr zur Flugübersicht |
| **Tatsächliches Ergebnis** | POST `/bookings` gibt HTTP 201 zurück, Snackbar erscheint, `Navigator.pop()` führt zurück |
| **Status** | ✅ Bestanden |

---

### TC-E2-04: Buchung erscheint in der Historie

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-04 |
| **Beschreibung** | Nach erfolgreicher Buchung erscheint diese in der Buchungshistorie |
| **Schritte** | 1. TC-E2-03 durchführen<br>2. Tab "Meine Buchungen" öffnen |
| **Erwartetes Ergebnis** | Der soeben gebuchte Flug erscheint in der Liste |
| **Tatsächliches Ergebnis** | Buchung wird unter `/bookings/felix.huber` korrekt zurückgegeben und angezeigt |
| **Status** | ✅ Bestanden |

---

### TC-E2-05: Ausgebuchter Flug kann nicht gebucht werden

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-05 |
| **Beschreibung** | Flüge mit 0 Tickets sind in der Liste nicht anklickbar |
| **Schritte** | 1. Flüge laden<br>2. Flug mit "Ausgebucht"-Label suchen<br>3. Auf den Eintrag tippen |
| **Erwartetes Ergebnis** | Kein Navigieren zu Checkout, Eintrag ist deaktiviert |
| **Tatsächliches Ergebnis** | `enabled: false` auf ListTile verhindert Tap-Event |
| **Status** | ✅ Bestanden |

---

### TC-E2-06: Backend-Fehler beim Buchen

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-06 |
| **Beschreibung** | Fehlermeldung bei Backend-Fehler (z.B. HTTP 500) |
| **Schritte** | 1. Backend stoppen<br>2. Buchung versuchen |
| **Erwartetes Ergebnis** | Fehlermeldung "Fehler bei der Buchung. Bitte erneut versuchen." als Snackbar |
| **Tatsächliches Ergebnis** | `bookFlight()` gibt `false` zurück (Exception abgefangen), Snackbar erscheint |
| **Status** | ✅ Bestanden |

---

### TC-E2-07: JWT-Authentifizierung beim Buchen

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E2-07 |
| **Beschreibung** | POST `/bookings` wird mit korrektem Authorization-Header gesendet |
| **Schritte** | 1. Login durchführen<br>2. Buchung ausführen<br>3. Netzwerk-Traffic prüfen (z.B. via Proxy) |
| **Erwartetes Ergebnis** | Header `Authorization: Bearer <JWT>` ist im Request vorhanden |
| **Tatsächliches Ergebnis** | `_authHeaders()` in `ApiService` hängt JWT-Token korrekt an |
| **Status** | ✅ Bestanden |

---

## Zusammenfassung

| Testfälle gesamt | Bestanden | Fehlgeschlagen |
|---|---|---|
| 7 | 7 | 0 |

**Ergebnis:** Alle End-to-End-Tests des Buchungsprozesses bestanden.
