class_name Shelf
extends Area3D
## Стеллаж для одного типа груза. Сам ведёт счётчик, обновляет Label3D
## и раскладывает принятые предметы аккуратными рядами на своей поверхности.

signal clicked(shelf: Shelf)
signal shelf_completed(shelf: Shelf)
signal item_rejected(shelf: Shelf, item: CargoItem)

@export var accepted_data: CargoData
## Настройки сетки выкладки прямо на полке
@export var columns: int = 3
@export var slot_spacing_x: float = 0.72
@export var slot_spacing_z: float = 0.72
@export var surface_y: float = 0.55

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D
@onready var count_label: Label3D = $Label3D

var current_count: int = 0
var _material: StandardMaterial3D
var _placed_items: Array[CargoItem] = []


func _ready() -> void:
	_material = StandardMaterial3D.new()
	mesh_instance.material_override = _material
	if accepted_data:
		_material.albedo_color = accepted_data.color.darkened(0.45)
	_update_label()


## Пытается принять предмет. Возвращает true, если предмет подошёл и стеллаж не полон.
func try_accept_item(item: CargoItem) -> bool:
	if accepted_data == null or item == null or item.data == null:
		return false

	if item.data.cargo_id != accepted_data.cargo_id or is_full():
		item_rejected.emit(self, item)
		return false

	var slot_index := current_count
	current_count += 1
	_placed_items.append(item)
	_place_item_on_shelf(item, slot_index)
	_update_label()

	if is_full():
		_material.emission_enabled = true
		_material.emission = accepted_data.color
		_material.emission_energy_multiplier = 0.6
		shelf_completed.emit(self)

	return true


## Сбрасывает стеллаж при рестарте уровня.
func reset_shelf() -> void:
	for item in _placed_items:
		if is_instance_valid(item):
			item.queue_free()
	_placed_items.clear()
	current_count = 0
	if _material:
		_material.emission_enabled = false
		_material.emission_energy_multiplier = 0.0
	_update_label()


func is_full() -> bool:
	return accepted_data != null and current_count >= accepted_data.required_count


## Переносит предмет на полку, отключает ему ввод и анимирует посадку в ячейку.
func _place_item_on_shelf(item: CargoItem, slot_index: int) -> void:
	item.set_selected(false)
	# Отключаем реакцию на клики, чтобы уложенную бочку нельзя было снова выбрать
	item.input_ray_pickable = false
	item.reparent(self, true)

	var col := slot_index % columns
	var row := slot_index / columns
	var offset_x := (col - (columns - 1) * 0.5) * slot_spacing_x
	var offset_z := (row - 0.5) * slot_spacing_z
	var target_local_pos := Vector3(offset_x, surface_y, offset_z)

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(item, "position", target_local_pos, 0.2)


func _update_label() -> void:
	if accepted_data == null:
		count_label.text = "EMPTY"
		return
	count_label.text = "%s\n%d / %d" % [
		accepted_data.display_name,
		current_count,
		accepted_data.required_count
	]


func _input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(self)
