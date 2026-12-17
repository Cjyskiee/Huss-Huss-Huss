extends Node3D
var cardboard_material
var wrapper_material



func _ready():
	var box = $workshop/Box
	cardboard_material = box.material
	wrapper_material = $workshop/Box/FrontPivot/CSGBox3D.material
	await get_tree().create_timer(1.0).timeout
	fold_flap($workshop/Box/FrontPivot, "x")
	await get_tree().create_timer(0.5).timeout
	fold_flap($workshop/Box/BackPivot, "x")
	await get_tree().create_timer(0.5).timeout
	fold_flap($workshop/Box/LeftPivot, "z")
	fold_flap($workshop/Box/RightPivot, "z")
	
func fold_flap(pivot, axis):
	var tween = create_tween()
	tween.tween_property(pivot, "rotation_degrees:" + axis, 0.0, 0.3)

func wrap_box():
	$workshop/Box.material = wrapper_material

func unwrap_box():
	$workshop/Box.material = cardboard_material
