# Testprotokoll Epic 1 – Flugübersicht & Suchmaske

**Epic:** 1 – Flugübersicht & Filter  
**Testart:** Manueller UI-Test  
**Datum:** 15.06.2026  
**Tester:** Lino Steiner  
**Umgebung:** iOS Simulator (iPhone 16 Pro), Backend: Micronaut localhost:8080

---

## Vorbedingungen

- Backend läuft auf Port 8080
- Datenbank enthält Seed-Flugdaten
- App ist gestartet und Benutzer ist eingeloggt als `felix.huber`
- Tab "Flüge suchen" ist aktiv

---

## Testfälle

### TC-E1-01: Alle Flüge werden beim Start geladen

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-01 |
| **Beschreibung** | Nach dem Login werden automatisch alle verfügbaren Flüge geladen |
| **Vorbedingung** | Benutzer ist eingeloggt |
| **Schritte** | 1. App starten<br>2. Mit `felix.huber` / `password123` einloggen<br>3. Tab "Flüge suchen" beobachten |
| **Erwartetes Ergebnis** | Liste aller Flüge erscheint, Ladeindikator (Spinner) wird kurz angezeigt |
| **Tatsächliches Ergebnis** | Flüge werden korrekt aus `/flights` geladen und als Cards angezeigt |
| **Status** | ✅ Bestanden |

---

### TC-E1-02: Filter nach Abflugort

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-02 |
| **Beschreibung** | Eingabe eines Abflugortes filtert die Ergebnisse |
| **Schritte** | 1. "Von"-Feld mit "Zürich" befüllen<br>2. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge mit Abflugort "Zürich" werden angezeigt |
| **Tatsächliches Ergebnis** | Ergebnisse korrekt gefiltert (Parameter `departure=Zürich` an `/flights` gesendet) |
| **Status** | ✅ Bestanden |

---

### TC-E1-03: Filter nach Zielort

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-03 |
| **Beschreibung** | Eingabe eines Zielorts filtert die Ergebnisse |
| **Schritte** | 1. "Nach"-Feld mit "Berlin" befüllen<br>2. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge mit Zielort "Berlin" werden angezeigt |
| **Tatsächliches Ergebnis** | Korrekt gefiltert (Parameter `destination=Berlin`) |
| **Status** | ✅ Bestanden |

---

### TC-E1-04: Filter nach Fluggesellschaft

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-04 |
| **Beschreibung** | Eingabe einer Airline filtert die Ergebnisse |
| **Schritte** | 1. "Fluggesellschaft"-Feld mit "Swiss" befüllen<br>2. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge der Swiss werden angezeigt |
| **Tatsächliches Ergebnis** | Parameter `airline=Swiss` wird korrekt übergeben |
| **Status** | ✅ Bestanden |

---

### TC-E1-05: Filter nach Datum

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-05 |
| **Beschreibung** | Datumsauswahl via Datepicker filtert nach Abflugdatum |
| **Schritte** | 1. Auf "Datum"-Feld tippen<br>2. Datum aus Datepicker wählen<br>3. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge am gewählten Datum werden angezeigt |
| **Tatsächliches Ergebnis** | Parameter `date=YYYY-MM-DD` korrekt im API-Call |
| **Status** | ✅ Bestanden |

---

### TC-E1-06: Filter nach Maximalpreis

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-06 |
| **Beschreibung** | Eingabe eines Maximalpreises filtert teure Flüge heraus |
| **Schritte** | 1. "Max. Preis (CHF)"-Feld mit "300" befüllen<br>2. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge bis 300 CHF werden angezeigt |
| **Tatsächliches Ergebnis** | Parameter `maxPrice=300` korrekt übergeben |
| **Status** | ✅ Bestanden |

---

### TC-E1-07: Filter nach Ticketverfügbarkeit

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-07 |
| **Beschreibung** | Toggle "Nur verfügbar" blendet ausgebuchte Flüge aus |
| **Schritte** | 1. "Nur verfügbar"-Toggle aktivieren<br>2. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge mit `availableTickets > 0` werden angezeigt |
| **Tatsächliches Ergebnis** | Parameter `minAvailableTickets=1` korrekt übergeben; ausgebuchte Flüge verschwinden |
| **Status** | ✅ Bestanden |

---

### TC-E1-08: Kombinierter Filter

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-08 |
| **Beschreibung** | Mehrere Filter gleichzeitig aktiv |
| **Schritte** | 1. "Von": "Zürich", "Max. Preis": "500", "Nur verfügbar": ein<br>2. "Suchen" drücken |
| **Erwartetes Ergebnis** | Nur Flüge aus Zürich, unter 500 CHF, mit freien Tickets |
| **Tatsächliches Ergebnis** | Alle drei Parameter korrekt kombiniert im API-Call |
| **Status** | ✅ Bestanden |

---

### TC-E1-09: Filter zurücksetzen

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-09 |
| **Beschreibung** | "Zurücksetzen"-Button löscht alle Filter und lädt alle Flüge neu |
| **Schritte** | 1. Beliebige Filter setzen<br>2. "Zurücksetzen" drücken |
| **Erwartetes Ergebnis** | Alle Felder leer, alle Flüge werden erneut geladen |
| **Tatsächliches Ergebnis** | Felder werden geleert, ungefilterter API-Call wird ausgelöst |
| **Status** | ✅ Bestanden |

---

### TC-E1-10: Ausgebuchter Flug in der Liste

| Feld | Inhalt |
|------|--------|
| **Test-ID** | TC-E1-10 |
| **Beschreibung** | Flüge mit 0 verfügbaren Tickets sind deaktiviert |
| **Schritte** | 1. Alle Flüge laden<br>2. Flug mit 0 Tickets suchen<br>3. Auf diesen Flug tippen |
| **Erwartetes Ergebnis** | Eintrag ist deaktiviert ("Ausgebucht"-Label), kein Weiternavigieren möglich |
| **Tatsächliches Ergebnis** | `enabled: false`, "Ausgebucht"-Text rot angezeigt |
| **Status** | ✅ Bestanden |

---

## Zusammenfassung

| Testfälle gesamt | Bestanden | Fehlgeschlagen |
|---|---|---|
| 10 | 10 | 0 |

**Ergebnis:** Alle UI-Tests der Suchmaske bestanden.
