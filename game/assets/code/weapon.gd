extends Sprite2D

@export var icon_node:Polygon2D#武器的材质节点
@export var particle_launcher_node:GPUParticles2D#粒子发射器节点
@export var ammo_node:Area2D#子弹节点

var weapon_id:String#武器id
var use_ammo:String#使用的弹药
var weapon_speed:int#武器射速

func _ready() -> void:
	#子弹初始化
	ammo_node.position = Vector2(13,4)#设置默认子弹位置
	ammo_node.visible = false#默认隐藏子弹
	#武器初始化
	weapon_id = "ColoredArchive.SIG556"#临时指定武器类型
	weapon_speed = DataManager.all_weapon[weapon_id]["speed"]#获取武器射速
	use_ammo=DataManager.all_weapon[weapon_id]["use_ammo"]#获取弹药类型

func _physics_process(delta: float) -> void:#物理更新
	fire(use_ammo,rotation)#发射子弹

func fire(ammo_id,ammo_angle):
	particle_launcher_node.emitting = true#使用粒子发射器显示开火特效
	ammo_node.fire(ammo_id,ammo_angle)#让子弹发射
