#控制每个弹药的脚本
extends Area2D

var ammo_id:String#弹药id
var ammo_index:int#弹药索引
var distance_traveled:float#已经飞行了的距离

func _ready() -> void:
	distance_traveled=0#初始化飞行距离

signal hit(ammo_index:int,unit_class,unit_index)#击中目标
signal out_of_range(ammo_index:int)#超出射程

func _process(delta: float) -> void:
		global_position+=Vector2.RIGHT.rotated(global_rotation)*DataManager.all_ammo[ammo_id].speed*16.0*delta#往前飞
		distance_traveled+=DataManager.all_ammo[ammo_id].speed*delta#增加飞行距离
		if distance_traveled>DataManager.all_ammo[ammo_id].range:#如果飞行距离超过最大射程
			set_process(false)#停止每帧更新
			out_of_range.emit(ammo_index)#发射超出射程信号
			return
				
func _on_hit_unit()->void:
	pass
	# hit.emit(ammo_index,unit_class,unit_index)#发射击中目标信号
