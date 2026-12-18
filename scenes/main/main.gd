extends Node2D
## Einstiegsszene. Wird im naechsten Schritt durch die eigentliche Spielszene ersetzt.


func _ready() -> void:
	print("Survivor WT %s gestartet" % ProjectSettings.get_setting("application/config/version"))
