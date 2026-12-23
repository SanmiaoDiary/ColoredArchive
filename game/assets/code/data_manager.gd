extends Node

var language = "zh_CN"#默认语言为中文

@onready var language_json#存储有对应翻译文本的字典

var exe_dir = OS.get_executable_path().get_base_dir()#获取exe文件所在目录
var language_dir = exe_dir.path_join("languages")#语言文件目录

var zh_CN = {
	"ColoredArchive.cat":{
		"name":"小猫",
	},
	"ColoredArchive.Sunaookami Shiroko":{
		"name":"砂狼白子",
	},
	"ColoredArchive.reinforcements":{
		"name":"增援",
	},
	"ColoredArchive.resupply":{
		"name":"补给",
	},
	"ColoredArchive.saturation bombardment":{
		"name":"地毯式炮击",
	}
}

var all_characters = {#储存所有角色信息的字典
	"ColoredArchive.cat":{#角色的id，
		"name":"cat",
		"school":"",
		"speed":150,
		"hp":200,
		"duplicate_creation":true,#是否可以重复创建该角色
		"icon":"res://assets/images/cat.png",#角色图标/头像（在角色列表中显示的角色缩略图）
		"texture":"res://assets/images/cat.png",#角色贴图（在游戏中显示的角色主体形象）
		},#嵌套字典保存单个角色的数据
	"ColoredArchive.Sunaookami Shiroko":{
		"name":"Sunaookami Shiroko",
		"school":"ABYDOS",
		"speed":160,
		"hp":260,
		"duplicate_creation":false,
		"icon":"",
		"texture":"",
		},
	}

var all_weapon = {#储存所有武器信息的字典
	"ColoredArchive.SIG556":{
		"name":"SIG556",#武器名称
		"type":"assault_rifle",#武器类型 assault_rifle 突击步枪 sniper_rifle 狙击步枪 pistol 手枪
		"use_ammo":"ColoredArchive.5.56*35mm",#使用的弹药
		"speed":750,#射速
		"fire_mode":["semi_automatic","full_automatic","safty"],#射击模式 semi_automatic 半自动 full_automatic 全自动 two_shot 二连发 three_shot 三连发 safty 保险
		"reload_time":1.5,#装弹时间
		"magazine_size":30,#弹夹容量
		"muzzle_position":Vector2(30,4),#枪口位置
		"icon":"",
		"texture":"",
	},
}

var all_ammo = {#储存所有弹药信息的字典
	"ColoredArchive.5.56*35mm":{
		"class":"live_ammunition",#弹药类型 live_ammunition 实弹 plasma 等离子
		"damage":30,#伤害
		"speed":200,#出膛速度
		"range":300,#射程
		"texture":"",
	}
}

var all_strategic_deployment = {#保存所有的战略配备的字典
	"ColoredArchive.reinforcements":{#键格式：这个战略配备的拥有者（原版ColoredArchive或者其他mod的名称）.战略配备名称
		"name":"reinforcements",#呼叫增援
		"class":"reinforcements",#战略配备的类别 reinforcements 增援  resupply 补给 defensive 防御性 aggressive 攻击性 equipment 装备
		"cd":160,
		"icon":"res://assets/images/reinforcements.png"
	},
	"ColoredArchive.resupply":{
		"name":"resupply",#呼叫补给
		"class":"resupply",
		"cd":160,
		"icon":"res://assets/images/reinforcements.png"
	},
	"ColoredArchive.mg-43":{
		"name":"mg-43",#机枪
		"class":"equipment",
		"cd":160,
		"icon":"res://assets/images/reinforcements.png"
	},
	"ColoredArchive.fast_resupply":{
		"name":"fast_resupply",
		"class":"resupply",
		"cd":90,
		"icon":"res://assets/images/reinforcements.png"
	},#快速补给
	"ColoredArchive.mk-2":{
		"name":"mk-2",
		"class":"defensive",
		"cd":90,
		"icon":"res://assets/images/reinforcements.png"
	},
	"ColoredArchive.L118":{
		"name":"L118",
		"class":"aggressive",
		"cd":90,
		"icon":"res://assets/images/reinforcements.png"
	},#
	"ColoredArchive.saturation_bombardment":{#地毯式炮击
		"name":"saturation bombardment",
		"class":"aggressive",
		"cd":560,
		"icon":"res://assets/images/reinforcements.png"
	}
}

func _ready():
	#检查语言文件目录是否存在
	var dir = DirAccess.dir_exists_absolute(language_dir)#打开语言文件目录
	if dir != null:#如果语言文件目录存在
		pass
	else:
		push_warning("ColoredArchive.datamanager[WARN]language dir not exist,create it")
		var err = dir.make_dir_recursive_absolute(language_dir)#创建语言文件目录
		if err != OK and err != ERR_ALREADY_EXISTS:#如果创建失败
			push_error("ColoredArchive.datamanager[ERROR]failed to create language dir: %d" % err)
