# Survivor WT

Ein Survivorlike in 16-Bit-Optik, gebaut mit **Godot 4.8** (GDScript).

## Voraussetzungen

- [Godot 4.8](https://godotengine.org/) (Standard-Version, nicht .NET)
- Optional: VS Code mit der Extension *godot-tools* (wird im Workspace empfohlen)

## Starten

Godot-Editor öffnen → *Import* → `project.godot` wählen → **F5**.

Oder per Kommandozeile:

```sh
godot --path .            # Spiel starten
godot --path . --editor   # Editor öffnen
```

## Projekt prüfen

```sh
godot --headless --path . -s res://tools/check_project.gd
```

Prüft Auflösung, Pixel-Art-Einstellungen, Input-Map und Hauptszene. Exit-Code 0 = ok.

## Technische Eckdaten

| | |
|---|---|
| Interne Auflösung | 384 × 216 (16:9), Integer-Scaling auf 1536 × 864 Fenster |
| Texturfilter | Nearest (pixelscharf) |
| Renderer | Compatibility (OpenGL) – leichtgewichtig, Web-Export möglich |
| Steuerung | WASD / Pfeiltasten / Gamepad (Stick + D-Pad), Pause: Esc / Start |

## Ordnerstruktur

```
assets/      Grafiken, Sounds, Fonts (Rohmaterial)
scenes/      Szenen nach Feature, Szene + Skript liegen zusammen (z. B. scenes/player/)
tools/       Hilfs- und Prüfskripte, nicht Teil des Spiels
```

`.uid`- und `.import`-Dateien gehören ins Repo, `.godot/` (Cache) nicht.
