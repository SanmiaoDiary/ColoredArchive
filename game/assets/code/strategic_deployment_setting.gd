extends Panel

@export var strategic_deployment_panel_node:Panel #战略配备面板节点
@export var polymorphic_selection_button_node:Panel #多态选择按钮节点

@onready var tween:Tween = null#初始化tween

var window_hight #窗口的高
var panel_width = 400 #定义面板的宽
var init_position:Vector2 #初始化面板位置
var showed_position:Vector2 #显示面板位置
var init_size:Vector2 #初始化面板大小

enum PanelType{#枚举面板的状态
	open,
	closed,
	opening,
	closing,
}
var panel_type = PanelType.closed #面板的状态

@export var reinforcements_template_node:Panel #增援模板节点
@export var resupply_template_node:Panel #补给模板节点
@export var equipment_template_node:Panel #装备模板节点
@export var defensive_template_node:Panel #防御性战略配备模板节点
@export var aggressive_template_node:Panel #进攻性战略配备模板节点

# var strategic_deployment_panel_node_is_open = false #战略配备面板是否打开

enum PanelTamplate{#枚举面板模板
	reinforcements_template,#增援模板
	resupply_template,#补给模板
	equipment_template,#装备模板
	defensive_template,#防御性战略配备模板
	aggressive_template,#进攻性战略配备模板
}

func _ready():
	#初始化信号连接状态
	# strategic_deployment_panel_node.strategic_deployment_panel_is_open.connect(allow_open_panel)#战略配备面板被打开
	# strategic_deployment_panel_node.strategic_deployment_panel_is_close.connect(prevent_open_panel)#战略配备面板被关闭
	strategic_deployment_panel_node.strategic_deployment_button_down.connect(show_panel)#战略配备按钮被按下
	strategic_deployment_panel_node.strategic_deployment_button_cancel_down.connect(hide_panel)#战略配备按钮被取消按下
	#初始化配置面板
	visible=false#隐藏面板
	window_hight = get_viewport().get_visible_rect().size.y#获取窗口的高
	init_position=Vector2(1920.0,0)#设置面板初始位置
	showed_position=Vector2(init_position.x-panel_width,0)#设置面板显示位置
	position=Vector2(1920.0,0)#初始化面板位置
	size=Vector2(panel_width,window_hight)#初始化面板大小

func _process(delta):
	#如果战略配备面板没有打开而且面板仍然显示就隐藏面板
	if not strategic_deployment_panel_node.is_all_strategic_deployment_show:
		if panel_type == PanelType.open or panel_type == PanelType.opening:
			hide_panel()

func _on_window_size_changed():#窗口大小改变时重新设置面板的大小
	if tween and tween.is_running():#如果有正在运行的动画就终止它避免重复
		tween.kill()
	var window_size = get_viewport().get_visible_rect().size#获取窗口的大小
	window_hight = window_size.y#获取窗口的高
	size = Vector2(panel_width, window_hight)#设置面板大小
	
	# 重新计算位置
	init_position = Vector2(window_size.x, 0)#设置面板初始位置
	showed_position = Vector2(window_size.x - panel_width, 0)#设置面板显示位置
	
	# 如果在打开状态，保持在右侧；如果在关闭状态，保持在屏幕外
	if panel_type == PanelType.open or panel_type == PanelType.opening:#如果面板是打开状态
		position = showed_position#设置面板位置为显示位置
	else:#如果面板是关闭状态
		position = init_position#设置面板位置为初始位置


# func allow_open_panel():#允许打开面板
# 	strategic_deployment_panel_node_is_open = true#设置战略配备面板为打开状态

# func prevent_open_panel():#禁止打开面板
# 	strategic_deployment_panel_node_is_open = false#设置战略配备面板为关闭状态

func show_panel(button_id:String,panel_class:String):#显示面板
	if not strategic_deployment_panel_node.is_all_strategic_deployment_show:#如果战略配备面板没有打开就返回
		push_error("ColoredArchive.strategic_deployment_setting_panel[ERROR]You cannot open the strategic equipment setting panel when the strategic equipment panel is not open!")#你不能在战略配备面板没有打开的情况下打开战略配备设置面板
		return
	else:
		if panel_type == PanelType.open or panel_type == PanelType.opening:#如果面板已经打开就返回
			push_warning("ColoredArchive.strategic_deployment_setting_panel[WARN]You cannot open a panel that has already been opened.")#你不能打开一个已经打开了的面板
			return
		else:
			if tween and tween.is_running():#如果有正在运行的动画就终止它避免重复
				tween.kill()

			polymorphic_selection_button_node.visible = true#显示多态选择按钮
			await get_tree().process_frame   # 等布局完成
			await get_tree().process_frame
			polymorphic_selection_button_node.create_button(2,["行进","空投"])#创建多态选择按钮

			panel_type=PanelType.opening#设置面板状态为打开中
			visible = true#显示面板
			tween = create_tween()#创建动画
			tween.tween_property(self,"position",showed_position,0.1)\
				.set_trans(Tween.TRANS_QUAD)\
				.set_ease(Tween.EASE_OUT)#设置面板位置为显示位置
			tween.tween_callback(func(): panel_type=PanelType.open)# 在动画链最后执行设置状态为打开


func hide_panel():#隐藏面板
	if panel_type == PanelType.open or panel_type == PanelType.opening:#如果面板已经被打开
		if tween and tween.is_running():#如果有正在运行的动画就终止它避免重复
			tween.kill()
		panel_type=PanelType.closing#设置面板状态为关闭中
		tween = create_tween()#创建动画
		tween.tween_property(self,"position",init_position,0.1)\
				.set_trans(Tween.TRANS_QUAD)\
				.set_ease(Tween.EASE_OUT)#设置面板位置为初始位置
		tween.tween_callback(func(): visible = false;panel_type=PanelType.closed)# 在动画链最后执行隐藏面板和设置状态为关闭
	else:
		push_error("ColoredArchive.strategic_deployment_setting_panel[ERROR]You cannot close a panel that has not been opened.")#你不能关闭一个没有打开的面板
