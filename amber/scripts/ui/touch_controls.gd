class_name TouchControls
extends CanvasLayer
## On-screen controls for phones and tablets (the web build in Safari on an iPhone).
## Left side: a move stick that appears where the thumb lands. Right side: drag to
## look. Buttons press the same input actions the keyboard does, so the rest of the
## game doesn't know the difference. Shown on touch screens, or with --touch.

const STICK_R := 110.0
const LOOK_SENS := 0.0045

var pc: PlayerController
var stick_id := -1
var stick_origin := Vector2.ZERO
var stick_pos := Vector2.ZERO
var look_id := -1
var look_last := Vector2.ZERO
var base: Control
var knob: Control
var buttons: Array = []   # [TouchScreenButton, for_survivor, for_killer]
var toggles := {}         # action -> on (run and crouch latch instead of being held)


static func wanted() -> bool:
	return Game.has_arg("touch") or DisplayServer.is_touchscreen_available()


func _init(controller: PlayerController) -> void:
	pc = controller
	layer = 50


func _ready() -> void:
	base = _disc(STICK_R, Color(1, 1, 1, 0.10))
	knob = _disc(STICK_R * 0.45, Color(1, 0.75, 0.35, 0.35))
	base.visible = false
	knob.visible = false
	add_child(base)
	add_child(knob)
	# right-hand cluster, from the bottom-right corner (offsets in 1600x900 canvas units)
	_button("Use", "interact", Vector2(-150, -330), true, true, false)
	_button("Run", "run", Vector2(-330, -150), true, true, true)
	_button("Crouch", "crouch", Vector2(-510, -110), true, false, true)
	_button("Light", "flashlight", Vector2(-150, -510), true, false, false)
	_button("Attack", "primary", Vector2(-150, -150), false, true, false)
	_button("Push", "alt", Vector2(-330, -330), true, false, false)     # survivor: parry
	_button("Grab", "alt", Vector2(-330, -330), false, true, false)    # killer: alt power
	_button("Power", "ability", Vector2(-510, -290), true, true, false)
	_button("View", "camera_toggle", Vector2(-120, -700), true, false, false, 70.0)
	_button("Menu", "pause", Vector2(-120, -820), true, true, false, 60.0)
	_button("Map", "map", Vector2(-270, -820), true, true, false, 60.0)
	_button("Tool", "", Vector2(-510, -470), true, false, false)       # survivor: next tool
	get_viewport().size_changed.connect(_layout)
	_layout()


func _disc(r: float, col: Color) -> Control:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(r))
	sb.border_color = Color(1, 1, 1, 0.25)
	sb.set_border_width_all(3)
	p.add_theme_stylebox_override("panel", sb)
	p.size = Vector2(r * 2, r * 2)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _circle_texture(r: int) -> ImageTexture:
	var img := Image.create(r * 2, r * 2, false, Image.FORMAT_RGBA8)
	for y in r * 2:
		for x in r * 2:
			var d := Vector2(x - r + 0.5, y - r + 0.5).length()
			if d < r - 1:
				var edge := d > r - 6
				img.set_pixel(x, y, Color(1, 1, 1, 0.45) if edge else Color(0.08, 0.06, 0.05, 0.45))
	return ImageTexture.create_from_image(img)


func _button(text: String, action: String, offset: Vector2, surv: bool, killer: bool, toggle: bool, r: float = 80.0) -> void:
	var b := TouchScreenButton.new()
	b.texture_normal = _circle_texture(int(r))
	var shape := CircleShape2D.new()
	shape.radius = r
	b.shape = shape
	b.shape_centered = true
	if action == "":
		b.pressed.connect(func() -> void: pc.touch_next_tool())
	elif not toggle:
		b.action = action
	else:
		b.pressed.connect(func() -> void: _toggle(action))
	b.set_meta("offset", offset)
	b.set_meta("r", r)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 26 if r >= 80.0 else 20)
	l.add_theme_color_override("font_color", Color(1, 0.9, 0.75))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(r * 2, r * 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	add_child(b)
	buttons.append([b, surv, killer, action])


func _toggle(action: String) -> void:
	var on: bool = not toggles.get(action, false)
	toggles[action] = on
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	for e in buttons:
		var b: TouchScreenButton = e[0]
		var off: Vector2 = b.get_meta("offset")
		var r: float = b.get_meta("r")
		b.position = vs + off - Vector2(r, r)


func _process(_dt: float) -> void:
	var a := pc.actor
	var killer := a != null and is_instance_valid(a) and a is Killer
	var playing := a != null and is_instance_valid(a) and not pc.spectating and not pc.ui_block
	for e in buttons:
		var b: TouchScreenButton = e[0]
		b.visible = playing and (e[2] if killer else e[1])
		if e[3] == "pause":
			b.visible = true
	for action in toggles:
		if toggles[action] and not playing:
			toggles[action] = false
			Input.action_release(action)
	if not playing and stick_id != -1:
		_release_stick()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		var vs := get_viewport().get_visible_rect().size
		if t.pressed:
			if _on_button(t.position):
				return
			if t.position.x < vs.x * 0.4 and stick_id == -1:
				stick_id = t.index
				stick_origin = t.position
				_move_stick(t.position)
				base.visible = true
				knob.visible = true
			elif t.position.x >= vs.x * 0.4 and look_id == -1:
				look_id = t.index
				look_last = t.position
		else:
			if t.index == stick_id:
				_release_stick()
			elif t.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == stick_id:
			_move_stick(d.position)
		elif d.index == look_id:
			pc.touch_look((d.position - look_last) * LOOK_SENS)
			look_last = d.position


func _on_button(p: Vector2) -> bool:
	for e in buttons:
		var b: TouchScreenButton = e[0]
		if b.visible and p.distance_to(b.position + Vector2.ONE * float(b.get_meta("r"))) < float(b.get_meta("r")):
			return true
	return false


func _move_stick(p: Vector2) -> void:
	var v := (p - stick_origin).limit_length(STICK_R)
	stick_pos = v
	base.position = stick_origin - Vector2(STICK_R, STICK_R)
	knob.position = stick_origin + v - Vector2.ONE * STICK_R * 0.45
	var n := v / STICK_R
	_axis("move_right", "move_left", n.x)
	_axis("move_back", "move_forward", n.y)


func _axis(pos_action: String, neg_action: String, v: float) -> void:
	if v > 0.15:
		Input.action_press(pos_action, v)
		Input.action_release(neg_action)
	elif v < -0.15:
		Input.action_press(neg_action, -v)
		Input.action_release(pos_action)
	else:
		Input.action_release(pos_action)
		Input.action_release(neg_action)


func _release_stick() -> void:
	stick_id = -1
	base.visible = false
	knob.visible = false
	for a in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(a)
