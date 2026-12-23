class_name CargoData
extends Resource
## Описание типа груза. Вынесено в Resource, чтобы добавлять новые предметы
## простым созданием .tres файла в редакторе, без правки логики.

@export var cargo_id: StringName = &"energy_cell"
@export var display_name: String = "Energy Cell"
@export var color: Color = Color.CYAN
## Сколько штук такого типа нужно собрать на стеллаже для завершения
@export var required_count: int = 20
