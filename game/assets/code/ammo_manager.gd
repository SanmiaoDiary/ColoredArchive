#管理所有弹药的脚本
extends Node

var father_node:Sprite2D#父节点
var all_ammo={}#保存所有弹药的字典，方便管理
var ammo_index:int#弹药索引,用来作为每个弹药的id

enum unit_class{
	friendly,#友军
	enemy,#敌人
	obstacle,#障碍物
}#单位类型
var unit_index:int#单位索引

@export var ammo_scene: PackedScene#弹药场景

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func create_ammo(id,target_position,angle):#创建弹药节点 id:弹药id,angle:武器旋转角度
	var new_ammo = ammo_scene.instantiate()#实例化弹药场景
	all_ammo[ammo_index]=new_ammo#把刚刚创建的新弹药添加到字典中

	new_ammo.visible = true#显示刚刚创建的弹药

	new_ammo.global_rotation = angle#设置旋转角度
	new_ammo.global_position = target_position#设置弹药位置
	new_ammo.ammo_id = id#设置弹药id
	new_ammo.ammo_index = ammo_index#设置弹药索引

	ammo_index += 1#弹药索引加1

	new_ammo.out_of_range.connect(delete_ammo)#连接超出射程的信号和删除弹药函数
	new_ammo.hit.connect(hit_unit)#连接击中单位的信号和击中单位函数

	self.add_child(new_ammo)#把刚刚创建的新弹药添加到自己下

func delete_ammo(target_index:int):#删除弹药 ammo_index : 弹药在字典里面的key（索引）
		var now_ammo = all_ammo[target_index]#取出当前弹药
		all_ammo.erase(target_index)#从字典中移除当前弹药
		now_ammo.queue_free()#释放当前弹药节点

func hit_unit(target_index:int,unit_class,unit_index):#击中单位
	delete_ammo(target_index)#删除弹药
	
