extends Node3D
@onready var inthistown: AudioStreamPlayer = $inthistown
@onready var killing: AudioStreamPlayer = $killing
@onready var bgmusic: AudioStreamPlayer = $Bgmusic
@onready var door_opening: AudioStreamPlayer = $doorOpening
@onready var huss_sound: AudioStreamPlayer = $HussSound
@onready var Hcontainer: HBoxContainer = $UI/Sequence
@onready var game_over: ColorRect = $UI/GameOver
@onready var final_score: Label = $UI/GameOver/VBoxContainer/FinalScore
var isGameOver = false
var score = 0
@onready var score_label = $UI/Scorer/scorer
var sequence = []
var progress = 0
var can_type = true
@onready var key_labels = [$UI/Sequence/Key1, $UI/Sequence/Key2, $UI/Sequence/Key3]
@onready var sequence_box = $UI/Sequence
var letters_tween
var timer = 5
var hold_time = 0.5   
var fade_time = 0.5   
var lid_closed_y = 0.16
var lid_open_y = 0.591
var box_x = -1.6
var time_limit = 5.0
var time_left = 5.0
var timer_running = false
var mistakes = 0
var max_mistakes = 3

@onready var timer_label = $UI/Timer
@onready var mistakes_label = $UI/Mistakes

func _process(delta: float) -> void:
	if not timer_running:
		return
	time_left -= delta
	timer_label.text = str(snapped(time_left, 0.1))
	if time_left <= 0:
		time_out()
func inthis():
	inthistown.play()
func _ready():	
	await get_tree().create_timer(3.0).timeout
	update_score()
	await start_new_box()
	make_sequence()
	update_mistakes()
	start_timer()
	

func play_music():
	bgmusic.play()
	
func make_sequence():
	var letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	sequence.clear()
	for i in 3:
		sequence.append(letters [randi() % 26])
	progress = 0
	show_letter()
	print(sequence)

func do_fold(step):
	if step == 0:
		close_front()
	elif step == 1:
		close_sides()
	elif step == 2:
		print("LID CLOSE")
		close_lid()
		
func _unhandled_input(event):
	if isGameOver:
		if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return
		
	if not can_type:
		return
	
	if event is InputEventKey and event.pressed and not event.echo:
		var letter = OS.get_keycode_string(event.keycode)
		
		if letter == sequence[progress]:
			do_fold(progress)
			progress += 1
			if progress == 3:
				huss_sound.play()
				print("Present complete!")
				score += 1
				update_score()
				progress_mode()
				finish_present()
		else:
			open_wrap()
			progress = 0
			show_letter()

func show_letter():
	if letters_tween and letters_tween.is_valid():
		letters_tween.kill()
	for i in 3:
		key_labels[i].text = sequence[i]
		key_labels[i].modulate.a = 1.0
	sequence_box.modulate.a = 1.0
	letters_tween = create_tween()
	letters_tween.tween_interval(hold_time)
	letters_tween.tween_property(sequence_box, "modulate:a", 0.0, fade_time)
			
func finish_present():
	timer_running = false
	can_type = false
	await get_tree().create_timer(1.0).timeout
	await slide_box("x", 1.6).finished
	await start_new_box()
	make_sequence()
	start_timer()
	can_type = true
	
func open_wrap():
	$workshop/Box/FrontPivot.rotation_degrees.x = 0.0
	$workshop/Box/LeftPivot.rotation_degrees.z = 0.0
	$workshop/Box/RightPivot.rotation_degrees.z = 0.0
	$workshop/Box/Lid.position.y = lid_open_y
	
func move_flap(pivot, axis, angle):
	var tween = create_tween()
	tween.tween_property(pivot, "rotation_degrees:" + axis, angle, 0.3)

func close_front():
	move_flap($workshop/Box/FrontPivot, "x", -90.0)
	
func close_sides():
	move_flap($workshop/Box/LeftPivot, "z", -90.0)
	move_flap($workshop/Box/RightPivot, "z", 90.0)

func close_lid():
	var tween = create_tween()
	tween.tween_property($workshop/Box/Lid, "position:y", lid_closed_y, 0.3)

func slide_box(axis, target):
	var tween = create_tween()
	tween.tween_property($workshop/Box, "position:" + axis, target, 0.4)
	return tween
	
func start_new_box():
	open_wrap()
	$workshop/Box.position.x = box_x   
	await slide_box("x", 0.0).finished 
	
func update_score():
	score_label.text = "SCORE: " + str(score)

func progress_mode():
	if score >= 10:
		Hcontainer.add_theme_constant_override("separation", 470)
		hold_time = 0.1
		time_limit = 3.0
	elif score >= 5:
		Hcontainer.position = Vector2(450, 170)
		hold_time = 0.3
		time_limit = 3.0
	else:
		hold_time = 0.5
		time_limit = 5.0
func time_out():
	timer_running = false
	can_type = false
	mistakes += 1
	update_mistakes()
	if mistakes >= max_mistakes:
		Game_over()
		return
	await slide_box("x", 1.6).finished
	await start_new_box()
	make_sequence()
	can_type = true
	start_timer()
	
func update_mistakes():
	mistakes_label.text = "MISTAKES: " + str(mistakes) + "/" + str(max_mistakes)

func start_timer():
	time_left = time_limit
	timer_running = true

func santa_Hands():
	var tween = create_tween()
	tween.tween_property($PolyarmsL, "position:x", -0.47, 1)
	tween.tween_property($PolyarmsR, "position:x", 0.47, 1)
		
func Game_over():
	isGameOver = true
	can_type = false
	bgmusic.stop()
	door_opening.play()
	await get_tree().create_timer(9.0).timeout
	santa_Hands()
	await get_tree().create_timer(3.0).timeout
	killing.play()
	await get_tree().create_timer(3.0).timeout
	var tween = create_tween()
	final_score.text = "PRESENTS WRAPPED: " + str(score)
	game_over.modulate.a = 0.0
	game_over.visible = true
	tween.tween_property(game_over, "modulate:a", 1.0, 1.0)
	
