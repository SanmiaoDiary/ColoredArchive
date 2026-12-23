extends Sprite2D

@export var icon_node:Polygon2D#武器的材质节点
@export var particle_launcher_node:GPUParticles2D#粒子发射器节点
@export var marker2d_node:Marker2D#枪口位置定位节点
@export var ammo_manager_node:Node#弹药管理器节点
@export var timer_node:Timer#计时器节点


var weapon_id:String#武器id
var use_ammo:String#使用的弹药
var weapon_speed:int#武器射速
var fire_mode:Array#发射模式
var now_fire_mode:AllFireMode#当前发射模式
var fire_counter:int#开火计数器 只在二连发和三连发模式下使用，每次发射后就+1，当计数器等于发射模式的长度时，就重置为0并停止开火
var max_fire_times:int#最大连续开火次数 只在二连发和三连发模式下生效

enum AllFireMode {#所有发射模式
	SEMI_AUTOMATIC,
	FULL_AUTOMATIC,
	TWO_SHOT,
	THREE_SHOT,
	SAFETY,
}

func _ready() -> void:
	#武器初始化
	weapon_id = "ColoredArchive.SIG556"#临时指定武器类型
	weapon_speed = DataManager.all_weapon[weapon_id]["speed"]#获取武器射速
	use_ammo=DataManager.all_weapon[weapon_id]["use_ammo"]#获取弹药类型
	marker2d_node.position = DataManager.all_weapon[weapon_id]["muzzle_position"]#设置武器枪口位置
	particle_launcher_node.position=marker2d_node.position#设置粒子发射器位置为枪口位置

	#计时器初始化
	init_timer()#初始化计时器函数
	timer_node.wait_time = 60.0/weapon_speed #设置每发子弹的间隔时间

	fire_mode = DataManager.all_weapon[weapon_id]["fire_mode"]#获取发射模式
	#自动设置射击模式
	if "full_automatic" in fire_mode:#如果发射模式包含全自动
		set_fire_mode(AllFireMode.FULL_AUTOMATIC)#设置当前发射模式为全自动
	elif "semi_automatic" in fire_mode:#如果发射模式包含半自动
		set_fire_mode(AllFireMode.SEMI_AUTOMATIC)#设置当前发射模式为半自动
	elif "three_shout" in fire_mode:#如果发射模式包含三连发
		set_fire_mode(AllFireMode.THREE_SHOT)#设置当前发射模式为三连发
	elif "two_shout" in fire_mode:#如果发射模式包含二连发
		set_fire_mode(AllFireMode.TWO_SHOT)#设置当前发射模式为二连发
	elif "safty" in fire_mode:#如果发射模式包含保险
		set_fire_mode(AllFireMode.SAFETY)#设置当前发射模式为保险
		push_warning("ColoredArchive.weapon.",weapon_id,"[WRAN]this weapon only have safty mode can use,so is weapon can't fire.")
	else:#如果没有支持的发射模式
		push_error("ColoredArchive.weapon.",weapon_id,"[ERROR]This weapon has no available firing mode!")
		return


func _physics_process(delta: float) -> void:#物理更新
	fire()#开火


func init_timer():#初始化计时器
	timer_node.wait_time = 60.0/weapon_speed #设置每发子弹的间隔时间

var is_fire:bool = false#是否要发射子弹

func start_fire():
	is_fire = true#开始发射子弹
	timer_node.start()#开始计时

func stop_fire():
	is_fire = false#停止发射子弹
	timer_node.stop()#停止计时

func set_fire_mode(mode:AllFireMode):#设置发射模式
	match mode:#匹配发射模式
		AllFireMode.SEMI_AUTOMATIC:#如果要切换的射击模式是半自动
			now_fire_mode = AllFireMode.SEMI_AUTOMATIC#设置当前发射模式为半自动
			timer_node.one_shot = true#设置计时器为一次性计时器
		AllFireMode.FULL_AUTOMATIC:#如果要切换的射击模式是全自动
			now_fire_mode = AllFireMode.FULL_AUTOMATIC#设置当前发射模式为全自动
			timer_node.one_shot = false#设置计时器为循环计时器
		AllFireMode.TWO_SHOT:#如果要切换的射击模式是二连发
			now_fire_mode = AllFireMode.TWO_SHOT#设置当前发射模式为二连发
			max_fire_times = 2#设置最大连续开火次数
			timer_node.one_shot = true#设置计时器为一次性计时器
		AllFireMode.THREE_SHOT:#如果要切换的射击模式是三连发
			now_fire_mode = AllFireMode.THREE_SHOT#设置当前发射模式为三连发
			max_fire_times = 3#设置最大连续开火次数
			timer_node.one_shot = true#设置计时器为一次性计时器
		AllFireMode.SAFETY:#如果要切换的射击模式是保险
			now_fire_mode = AllFireMode.SAFETY#设置当前发射模式为保险

func fire():
	if is_fire:#如果正在发射子弹
		match now_fire_mode:#匹配当前发射模式
			AllFireMode.SEMI_AUTOMATIC:#如果当前发射模式是半自动
				stop_fire()#停止发射子弹
			AllFireMode.FULL_AUTOMATIC:#如果当前发射模式是全自动
				pass#继续发射子弹
			AllFireMode.TWO_SHOT:#如果当前发射模式是二连发
				fire_counter += 1#发射次数+1
				if fire_counter >= max_fire_times:#如果发射次数等于最大连续开火次数
					stop_fire()#停止发射子弹
					fire_counter = 0#重置发射次数
					return
			AllFireMode.THREE_SHOT:#如果当前发射模式是三连发
				fire_counter += 1#发射次数+1
				if fire_counter >= max_fire_times:#如果发射次数等于最大连续开火次数
					stop_fire()#停止发射子弹
					fire_counter = 0#重置发射次数
					return
			AllFireMode.SAFETY:#如果当前发射模式是保险
				stop_fire()#停止发射子弹
				return
		#发射逻辑
		particle_launcher_node.emitting = true#使用粒子发射器显示开火特效
		var ammo_id = DataManager.all_weapon[weapon_id]["use_ammo"]#获取子弹id
		var ammo_position = marker2d_node.global_position#获取子弹位置
		var ammo_rotation = marker2d_node.global_rotation#获取子弹旋转
		ammo_manager_node.create_ammo(ammo_id,ammo_position,ammo_rotation)#向弹药管理器请求创建弹药
