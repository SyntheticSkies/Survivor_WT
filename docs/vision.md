# Survivor WT – Vision

> Arbeitstitel. Stand: 18.12.2026. Lebendes Dokument – Änderungen per Commit.

## Pitch

Ein gemütlich-märchenhaftes Survivorlike in 16-Bit-Optik: Du spielst einen kleinen **Igel**, der in einer festen Arena Welle um Welle gegen Monster besteht – nicht mit Waffen, sondern mit **elementaren Kräften**, die du im Lauf eines Runs freischaltest, steigerst und spezialisierst.

## Säulen

1. **Build-Entscheidungen zählen.** Jede Kraft hat Stufen und ab Stufe 5 eine Spezialisierung, die ihr Wachstum verändert. Zwei Runs mit derselben Klasse fühlen sich unterschiedlich an.
2. **Lesbares Chaos.** Eine Arena = ein Bildschirm. Gegner kündigen Spawns und Angriffe an; man stirbt durch eigene Fehler, nicht durch Unsichtbares.
3. **Cozy statt grimmig.** Märchenhafte Welt, warme Farben, niedliche Helden – Herausforderung ja, Düsternis nein.

## Kern-Loop

```
Welle (30–90 s): bewegen, ausweichen, Kräfte wirken automatisch
   → Gegner droppen XP → XP einsammeln → Level-Up: 1 aus 3 wählen
Wellenende: restliche XP wird eingesammelt
   → Shop (Reroll möglich) → nächste Welle
~20 Wellen / 15–20 min → Endboss → Run-Ende
   → Meta-Fortschritt: Skillbaum der Klasse
```

## Entscheidungen

| Bereich | Entscheidung |
|---|---|
| Ziel | Hobbyprojekt, Veröffentlichung (Steam/itch.io) möglich |
| Plattform | Windows; Tastatur + Maus, Gamepad optional |
| Struktur | Wellen; Shop mit Reroll nur jede 3. Welle, sonst kurze Pause |
| Run-Länge | 15–20 Minuten |
| Level-Up | Wahl aus 3 Optionen (neue Kraft, Kraft-Stufe, passiver Wert); pausiert sofort. XP-Kurve: frühe Level-Ups schnell, spätere langsamer |
| Passive Skills | eigene Slots (max. 6), z. B. **Hog Wild** (Bewegungstempo, +12 % auf Lv1, +8 % je Stufe). Grundtempo bewusst langsam |
| Kräfte | max. 6 gleichzeitig; wirken automatisch. Manche zielen per Maus, Auto-Aim zuschaltbar (nächster / stärkster Gegner in Reichweite) |
| Kraft-Progression | Flache Stufen (z. B. +Schaden). Nach 5 Stufen Wahl einer **Spezialisierung**, die eigene Stufenwerte hinzufügt (z. B. Firebolt → Frostfirebolt: +Schaden **und** +Slow) |
| Elemente | Feuer, Eis, Wind, Blitz, Natur, Schatten, Licht, Gift, Metall |
| Meta-Fortschritt | Skillbaum pro Klasse/Archetyp (z. B. Druide → Gestaltwandel oder Naturschaden) |
| Klassen | **Mönch** (Igel): Standardangriff Melee „Pawnch“ – trifft nur in Reichweite. **Elementarmagier** (Eule, Platzhalter): Standardangriff Firebolt. Jede Klasse hat Grundwerte und einen eigenen Skill-Pool; Klassenwahl vor jedem Run |
| Sounds | CC0-Platzhalter (OpenGameArt), Quellen in CREDITS.md |
| Gegner | Start mit 3 Typen: Nahkämpfer, Fernkampf-Magier, Charger. Spawns mit 1 s Vorwarnung; Nahkämpfer spawnen näher am Spieler, Fernkämpfer weiter weg |
| Bosse | Elite-Gegner zwischendurch und Endboss |
| Beute | XP mit verbesserbarem Sammelradius, Auto-Sammeln am Wellenende, Heiltränke, Truhen |
| Arena | Eine Arena, keine Hindernisse; gesamter Bildschirm, kein Scrolling |
| Auflösung | 640×360, ganzzahlig skaliert (×3 = 1080p); feinere Pixel als Enter the Gungeon (480×270) |
| Arena-Layout | Bild 640×360: HUD-Leiste 20 px, obere Wand 40 px, Seiten-/Unterwand 16 px, Boden 608×304 (38×19 Kacheln à 16 px). Vorlage: docs/arena_template.png |
| Grafik | Schräge Draufsicht, eher steiler à la Cult of the Lamb. Figuren 32×32, normale Gegner ca. 24×24. Eigene Pixel-Art in Aseprite. Etwas größere Palette, damit 9 Elemente unterscheidbar bleiben |
| Ton | Cozy, märchenhaft. Spielfiguren sind Igel |
| Audio | Zunächst freie Platzhalter |
| Sprache | Spiel und Code auf Englisch; Deutsch später möglich |

## Offene Fragen

- **Mini-Challenges** zwischen den Gegnern für Bonus-XP/Tränke – Form und Häufigkeit?
- **UI-Grafiken:** HP-Balken 96×10, XP-Balken 128×6 (Ebenen under/progress/over) – in Arbeit.
- **Shop:** Was wird gekauft (passive Gegenstände, Kräfte, Tränke)? Welche Währung (Gold, Seelen …)?
- **Spezialisierungen:** pro Kraft 2–4 Optionen – wer entwirft die erste Liste?
- **Mönch:** Welche Kräfte und Elemente gehören zum Kern der Klasse? (Prototyp: Chi Bolt/Licht, Wind Ward/Wind, Thunder Palm/Blitz)
- **Zeitbudget** pro Woche → davon hängt der Umfang von v1.0 ab.

## Bewusst nicht in v1.0

- Mehrspieler, Story-Kampagne, mehrere Arenen, prozedurale Level, Mobile-Version.

## Meilensteine

| # | Inhalt | Status |
|---|---|---|
| M1 | Kern-Loop-Prototyp mit Platzhaltergrafik: Bewegung, 3 Gegnertypen, Spawn-Warnung, Wellen, XP, Level-Up, 3 Kräfte, Zielmodi | ✅ erledigt |
| M2 | Spezialisierungen ab Stufe 5, Shop mit Reroll, zweite Währung, Heiltrank-Drops | |
| M3 | Erste echte Grafik: Igel-Mönch, 3 Gegner, Arena-Tileset, Pixel-Font; Palette festlegen | |
| M4 | Elite-Gegner, Endboss, 20 Wellen, Balancing für 15–20 min | |
| M5 | Meta-Fortschritt: Skillbaum Mönch, Speichern/Laden | |
