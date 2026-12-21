extends Area2D

var ammo_id:String
var speed:float
var father_node:Sprite2D#父节点
var all_ammo={}#保存所有弹药的字典，方便管理
var distance_traveled:float#飞行距离

func _ready() -> void:
	visible = false#默认隐藏弹药
	distance_traveled=0#初始化飞行距离
	father_node = get_parent() as Sprite2D#设置父节点


func _process(delta: float) -> void:
	

var ammo_index:int#弹药索引,用来作为每个弹药的id
func fire(id,angle):
	var new_ammo = duplicate()#复制当前弹药节点
	father_node.add_child(new_ammo)#把刚刚创建的新弹药添加到父节点下
	all_ammo[id]=new_ammo#把刚刚创建的新弹药添加到字典中
	new_ammo.visible = true#显示刚刚创建的弹药
	new_ammo.global_rotation = angle#设置旋转角度
	new_ammo.ammo_id = id#设置弹药id


class Ammo:#弹药类
	func _init(manager_node,ammo_id):#初始化函数
		self.manager_node = manager_node#管理节点
		var speed = DataManager.all_ammo[ammo_id].speed#获取弹药速度
		var range = DataManager.all_ammo[ammo_id].range#获取弹药射程
		var damage = DataManager.all_ammo[ammo_id].damage#获取弹药伤害
	
	func _ready() -> void:
		visible = true#默认隐藏弹药
		distance_traveled=0#初始化飞行距离

	func _process(delta) -> void:
		if visible:#如果弹药可见
		global_position+=Vector2.RIGHT.rotated(global_rotation)*DataManager.all_ammo[ammo_id].speed/16*delta#往前飞
		distance_traveled+=DataManager.all_ammo[ammo_id].speed/16*delta#增加飞行距离
		if distance_traveled>DataManager.all_ammo[ammo_id].range:#如果飞行距离超过最大射程
			father_node.remove_child(self)#从父节点移除当前弹药
			all_ammo.erase(ammo_id)#从字典中移除当前弹药
			queue_free()#释放当前弹药节点