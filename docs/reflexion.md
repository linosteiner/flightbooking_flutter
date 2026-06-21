# Reflexion – Case Study Mobile Apps (MOA)

**Autor:** Lino Steiner  
**Datum:** 21.06.2026  
**Modul:** Mobile Apps MOA (Z-TIA-23-T-a)

---

## Rückblick auf die Umsetzung

Die Entwicklung der Flutter-App für das Flugbuchungssystem war insgesamt eine lehrreiche Erfahrung, die sowohl
technische als auch konzeptionelle Herausforderungen mit sich brachte.

Der Einstieg in Flutter war dank meiner bestehenden Kenntnisse in objektorientierter Programmierung und Webentwicklung
schneller als erwartet. Das Widget-Konzept von Flutter ist zwar auf den ersten Blick ungewohnt, alles ist ein Widget,
von der gesamten App bis zum Padding, lässt sich jedoch mit React-Komponenten vergleichen, was
das mentale Modell erleichterte.

Die Anbindung des bestehenden Micronaut-Backends verlief reibungslos, da die REST-API bereits aus der WEE Case Study
bekannt war. Die initiale Herausforderung war die Android-Emulator-Netzwerkkonfiguration: `localhost` funktioniert im
Emulator nicht, sondern muss durch `10.0.2.2` ersetzt werden. Im Code konnte das über`Platform.isAndroid` gelöst werden. 
Ein weiteres Learning betraf die paginierten API-Antworten von Micronaut: 
Die Buchungshistorie zeigte anfangs nur einen Teil der Daten, weil nur die erste Seite geladen wurde. Nachdem das Problem anlaysiert war,
wurde eine mit Pagination-Loop so lange pages abgefragt, bis `last: true` war. 
Dies ist analog zur bereits funktionierenden Flugsuche. 
Ausserdem erfordert Darts asynchrones Modell nach jedem `await` eine Prüfung, ob das
Widget noch im Widget-Baum vorhanden ist (`mounted`), bevor auf den UI-Kontext zugegriffen wird. Das ist ein
Flutter-spezifisches Detail und kann, falls ignoriert, zu Laufzeitfehlern führen.

Als verbesserungswürdig sehe ich rückblickend den Entscheid, auf eine State-Management-Bibliothek (z. B. Provider oder
Riverpod) zu verzichten. Für eine App dieser Grösse ist der `setState()`-Ansatz ausreichend und übersichtlich. Bei
wachsender Komplexität, beispielsweise für eine Produktiv-Umgebung, würde ich eine State-Management-Library
verwenden, um die Trennung zwischen UI und Business-Logik klarer zu gestalten.

Insgesamt hat die Case Study gezeigt, dass Flutter ein leistungsfähiges Framework für plattformübergreifende Mobile-Apps
ist. Mit einer einzigen Codebasis lässt sich sowohl Android als auch iOS abdecken. Die ist ein Vorteil gegenüber
nativer Entwicklung. Ausserdem lässt sich die App mit wenig Aufwand im MaterialUI und "Cuptertino" Design darstellen.
Dazu sind diverse Komponenten direkt ohne eigenes Styling verfügbar.
