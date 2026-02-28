extends Node2D

@onready var audio1: AudioStreamPlayer2D = $tyvm
@onready var a2: AudioStreamPlayer2D = $singsingsing

func _ready() -> void:
	audio1.play()
	a2.play()
