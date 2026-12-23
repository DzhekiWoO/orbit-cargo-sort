extends Node3D
## Оркестратор склада: связывает сигналы предметов и стеллажей,
## спавнит предметы без пересечений, хранит выбор и обрабатывает рестарт.

@export var cargo_item_scene: PackedScene
@export var cargo_types: Array[CargoData] = []
@export var spawn_area_size: Vector2 = Vector2(7.5, 3.2)
@export var spawn_center: Vector3 = Vector3(0.0, 0.4, 2.5)
## Минимальная дистанция между центрами двух бочек (чуть больше диаметра)
@export var min_item_spacing: float = 0.9

@onready var shelves_container: Node3D = $ShelvesContainer
@onready var items_container: Node3D = $ItemsContainer
@onready var status_label: Label = $HUD/StatusLabel
@onready var restart_button: Button = $HUD/RestartButton

var _selected_item: CargoItem = null
var _shelves: Array[Shelf] = []


func _ready() -> void:
	_connect_shelves()
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	_spawn_all_items()
	_update_status("Выбери предмет на полу и кликни по нужному стеллажу")


func _connect_shelves() -> void:
	for child in shelves_container.get_children():
		if child is Shelf:
			_shelves.append(child)
			child.clicked.connect(_on_shelf_clicked)
			child.shelf_completed.connect(_on_shelf_completed)
			child.item_rejected.connect(_on_item_rejected)


func _spawn_all_items() -> void:
	if cargo_item_scene == null:
		push_error("Warehouse: не назначен cargo_item_scene в инспекторе!")
		return

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var used_positions: Array[Vector3] = []

	for cargo_data in cargo_types:
		for i in range(cargo_data.required_count):
			var spawn_pos := _find_free_position(used_positions, rng, used_positions.size())
			used_positions.append(spawn_pos)

			var item: CargoItem = cargo_item_scene.instantiate()
			item.data = cargo_data
			items_container.add_child(item)
			item.position = spawn_pos
			item.clicked.connect(_on_item_clicked)


## Ищет свободную точку с учётом min_item_spacing.
## Если за 60 попыток место не нашлось (много предметов), ставит аккуратно по сетке.
func _find_free_position(used_positions: Array[Vector3], rng: RandomNumberGenerator, fallback_index: int) -> Vector3:
	for _attempt in range(60):
		var candidate := Vector3(
			spawn_center.x + rng.randf_range(-spawn_area_size.x * 0.5, spawn_area_size.x * 0.5),
			spawn_center.y,
			spawn_center.z + rng.randf_range(-spawn_area_size.y * 0.5, spawn_area_size.y * 0.5)
		)
		var is_free := true
		for pos in used_positions:
			if candidate.distance_to(pos) < min_item_spacing:
				is_free = false
				break
		if is_free:
			return candidate

	# Запасной вариант: детерминированная сетка, чтобы игра никогда не зависла
	var cols := maxi(1, int(spawn_area_size.x / min_item_spacing))
	var col := fallback_index % cols
	var row := fallback_index / cols
	return Vector3(
		spawn_center.x - spawn_area_size.x * 0.5 + col * min_item_spacing,
		spawn_center.y,
		spawn_center.z - spawn_area_size.y * 0.5 + row * min_item_spacing
	)


func _on_item_clicked(item: CargoItem) -> void:
	if _selected_item == item:
		item.set_selected(false)
		_selected_item = null
		_update_status("Выбор снят")
		return

	if _selected_item != null:
		_selected_item.set_selected(false)

	_selected_item = item
	_selected_item.set_selected(true)
	_update_status("Выбрано: %s. Кликни на подходящий стеллаж." % item.data.display_name)


func _on_shelf_clicked(shelf: Shelf) -> void:
	if _selected_item == null:
		_update_status("Сначала выбери предмет!")
		return

	if shelf.try_accept_item(_selected_item):
		var placed_name := _selected_item.data.display_name
		_selected_item = null
		_update_status("Принято: %s" % placed_name)
		_check_victory()


func _on_item_rejected(shelf: Shelf, _item: CargoItem) -> void:
	_update_status("Сюда нельзя! Этот стеллаж только для: %s" % shelf.accepted_data.display_name)


func _on_shelf_completed(shelf: Shelf) -> void:
	_update_status("Стеллаж %s полностью заполнен!" % shelf.accepted_data.display_name)


func _on_restart_pressed() -> void:
	_selected_item = null
	for child in items_container.get_children():
		child.queue_free()
	for shelf in _shelves:
		shelf.reset_shelf()
	_spawn_all_items()
	_update_status("Склад перезапущен! Выбери предмет.")


func _check_victory() -> void:
	for shelf in _shelves:
		if not shelf.is_full():
			return
	_update_status("Смена окончена! Весь груз рассортирован.")


func _update_status(text: String) -> void:
	if status_label:
		status_label.text = text
