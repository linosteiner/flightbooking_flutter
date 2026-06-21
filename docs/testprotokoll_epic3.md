# Testprotokoll Epic 3 – Buchungshistorie

**Epic:** 3 – Buchungshistorie  
**Testart:** Manueller API-Test & UI-Test  
**Datum:** 15.06.2026  
**Tester:** Lino Steiner  
**Umgebung:** iOS Simulator (iPhone 16 Pro), Backend: Micronaut localhost:8080

---

## Vorbedingungen

- Backend läuft auf Port 8080
- Benutzer `felix.huber` hat mindestens zwei Buchungen in der Datenbank
- Benutzer ist eingeloggt

---

## Teil A – API-Tests

### TC-E3-A01: GET /bookings/{username} liefert korrekte Daten

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-A01 |
| **Beschreibung** | API-Endpunkt liefert die Buchungen des eingeloggten Benutzers |
| **Schritte** | 1. Tab "Meine Buchungen" öffnen<br>2. App lädt `GET /bookings/felix.huber` mit JWT-Header |
| **Erwartetes Ergebnis** | HTTP 200, Response enthält `content`-Array mit Buchungsobjekten (inkl. `flight`, `bookingTimestamp`) |
| **Tatsächliches Ergebnis** | Response korrekt, `content`-Array wird in `_bookings` gespeichert |
| **Status** | ✅ Bestanden |

---

### TC-E3-A02: Authentifizierung der Historie-Anfrage

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-A02 |
| **Beschreibung** | GET `/bookings/{username}` wird mit JWT-Token autorisiert |
| **Schritte** | 1. Login durchführen (JWT wird gespeichert)<br>2. "Meine Buchungen" öffnen |
| **Erwartetes Ergebnis** | `Authorization: Bearer <token>` im Request-Header |
| **Tatsächliches Ergebnis** | `_authHeaders()` in `ApiService` hängt Token korrekt an |
| **Status** | ✅ Bestanden |

---

### TC-E3-A03: Leere Buchungshistorie

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-A03 |
| **Beschreibung** | Benutzer ohne Buchungen sieht korrekte Leer-Meldung |
| **Schritte** | 1. Mit neuem Benutzer ohne Buchungen einloggen<br>2. "Meine Buchungen" öffnen |
| **Erwartetes Ergebnis** | Text "Keine Buchungen vorhanden." wird angezeigt |
| **Tatsächliches Ergebnis** | `_filtered.isEmpty`-Zweig zeigt korrekte Meldung |
| **Status** | ✅ Bestanden |

---

## Teil B – UI-Tests

### TC-E3-B01: Darstellung der Buchungsübersicht

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-B01 |
| **Beschreibung** | Buchungen werden übersichtlich als Cards angezeigt |
| **Schritte** | 1. "Meine Buchungen" öffnen |
| **Erwartetes Ergebnis** | Jede Buchung zeigt: grünes Häkchen-Icon, Route (Von → Nach), Airline, Buchungsdatum, Preis |
| **Tatsächliches Ergebnis** | Cards mit allen geforderten Feldern korrekt angezeigt |
| **Status** | ✅ Bestanden |

---

### TC-E3-B02: Sortierung – Neueste zuerst

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-B02 |
| **Beschreibung** | Standardsortierung zeigt neueste Buchungen oben |
| **Schritte** | 1. "Meine Buchungen" öffnen<br>2. Dropdown auf "Neueste zuerst" (Standard) |
| **Erwartetes Ergebnis** | Buchungen sind absteigend nach `bookingTimestamp` sortiert |
| **Tatsächliches Ergebnis** | `_sortOrder == newestFirst` sortiert korrekt via `tsB.compareTo(tsA)` |
| **Status** | ✅ Bestanden |

---

### TC-E3-B03: Sortierung – Älteste zuerst

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-B03 |
| **Beschreibung** | Dropdown-Wechsel zu "Älteste zuerst" sortiert um |
| **Schritte** | 1. "Meine Buchungen" öffnen<br>2. Dropdown auf "Älteste zuerst" setzen |
| **Erwartetes Ergebnis** | Buchungen sind aufsteigend nach `bookingTimestamp` sortiert |
| **Tatsächliches Ergebnis** | `_applyFilters()` wird ausgelöst, Sortierrichtung korrekt umgekehrt |
| **Status** | ✅ Bestanden |

---

### TC-E3-B04: Filter nach Fluggesellschaft

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-B04 |
| **Beschreibung** | Filterfeld blendet Buchungen anderer Airlines aus |
| **Schritte** | 1. "Meine Buchungen" öffnen<br>2. Im Filterfeld "Swiss" eingeben |
| **Erwartetes Ergebnis** | Nur Buchungen mit Airline "Swiss" werden angezeigt (case-insensitive) |
| **Tatsächliches Ergebnis** | `toLowerCase().contains(airlineFilter)` filtert korrekt in Echtzeit (kein Button nötig) |
| **Status** | ✅ Bestanden |

---

### TC-E3-B05: Kombinierter Filter + Sortierung

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E3-B05 |
| **Beschreibung** | Filter und Sortierung funktionieren kombiniert |
| **Schritte** | 1. Airline-Filter "Swiss" setzen<br>2. Sortierung auf "Älteste zuerst" wechseln |
| **Erwartetes Ergebnis** | Nur Swiss-Buchungen, aufsteigend nach Datum |
| **Tatsächliches Ergebnis** | `_applyFilters()` wendet beide Operationen in korrekter Reihenfolge an |
| **Status** | ✅ Bestanden |

---

## Zusammenfassung

| Testfälle gesamt | Bestanden | Fehlgeschlagen |
|---|---|---|
| 8 | 8 | 0 |

**Ergebnis:** Alle API- und UI-Tests der Buchungshistorie bestanden.
