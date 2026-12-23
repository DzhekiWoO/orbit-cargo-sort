class_name CargoItem
extends Area3D
## Предмет на складе. Принцип "чёрного ящика": ничего не знает о стеллажах,
## только хранит свои данные, подсвечивается при выборе и кидает сигнал наверх.

signal clicked(item: CargoItem)

@export var data: CargoData

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var _material: StandardMaterial3D
var _is_selected: bool = false


func _ready() -> void:
	# Создаём уникальный экземпляр материала для каждого предмета,
	# чтобы подсветка одного не зажигала все остальные.
	_material = StandardMaterial3D.new()
	mesh_instance.material_override = _material
	apply_data(data)


func apply_data(new_data: CargoData) -> void:
	data = new_data
	if data == null or _material == null:
		return
	_material.albedo_color = data.color
	_material.emission_enabled = false
	_material.emission = data.color


func set_selected(selected: bool) -> void:
	_is_selected = selected
	if _material:
		_material.emission_enabled = selected
		_material.emission_energy_multiplier = 1.5 if selected else 0.0
	# Небольшой подъём при выборе даёт приятный визуальный отклик
	position.y = 0.8 if selected else 0.4


func _input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked.emit(self)
