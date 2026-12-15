class_name BloodSpurt
extends Node3D

@onready var blood: GPUParticles3D = %Blood
@onready var sparks: GPUParticles3D = %Sparks

var is_sparks_shown := true

func _ready() -> void:
	blood.emitting = true
	if is_sparks_shown:
		sparks.emitting = true
	blood.finished.connect(on_particles_done)

func on_particles_done() -> void:
	queue_free()
