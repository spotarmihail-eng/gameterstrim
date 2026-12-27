extends CanvasLayer
var _panel := PanelContainer.new()
var _channel := LineEdit.new()
var _key := LineEdit.new()
var _status := Label.new()
var _statuses := {}

func _ready() -> void:
	EventBus.module_status.connect(_on_status)
	var root := VBoxContainer.new()
	root.position = Vector2(12, 12)
	add_child(root)
	var toggle := Button.new()
	toggle.text = "Настройки (F10)"
	toggle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	toggle.pressed.connect(_toggle)
	root.add_child(toggle)
	root.add_child(_panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 360
	_panel.add_child(box)
	_field(box, "Канал Twitch", _channel)
	_field(box, "Ключ DonatePay", _key)
	_key.secret = true
	var save := Button.new()
	save.text = "Сохранить"
	save.pressed.connect(_save)
	box.add_child(save)
	box.add_child(_status)
	_channel.text = CoreSettings.read("twitch", "channel")
	_key.text = CoreSettings.read("donations", "api_key")
	_panel.visible = _channel.text.is_empty()

func _field(box: Control, title: String, edit: LineEdit) -> void:
	var label := Label.new()
	label.text = title
	box.add_child(label)
	box.add_child(edit)

func _toggle() -> void:
	_panel.visible = not _panel.visible

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_F10:
		_toggle()

func _save() -> void:
	if CoreSettings.save(_channel.text, _key.text) != OK:
		_status.text = "Не удалось сохранить настройки"
		return
	_status.text = "Сохранено"
	EventBus.settings_changed.emit()

func _on_status(module: String, ok: bool, message: String) -> void:
	_statuses[module] = "%s %s: %s" % ["✔" if ok else "✖", module, message]
	_status.text = "\n".join(PackedStringArray(_statuses.values()))
