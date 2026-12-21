#多态选择按钮
extends Panel

var button_size:Vector2#按钮大小
var button_position:Vector2#按钮位置 
var button_quantity:int#按钮数量
@onready var font=preload("res://assets/fonts/Minecraft AE(支持中文).ttf")

@export var slider:Panel#滑动条
@export var button_container:HBoxContainer#按钮容器

var all_button:Dictionary#所有按钮
var button_group:ButtonGroup#按钮组

enum ButtonType{
		ButtonDown,
		ButtonUp,
		Moving
}

func _ready() -> void:
	button_group = ButtonGroup.new()#创建按钮组
	await get_tree().process_frame#等待按钮容器完成布局


func _process(delta: float) -> void:
	pass

signal button_selected(index: int)#声明按钮被选中的信号
func _on_button_pressed(index: int) -> void:#当按钮被选中
	var button = all_button[index]#获取被选中的按钮
	button_selected.emit(index)#发送信号
	var tween = create_tween()#创建tween动画
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	# 将滑块的 x 坐标移动到目标按钮的 x 坐标
	tween.tween_property(slider, "position:x", button.position.x, 0.2)
	# 同时将滑块的宽度变成目标按钮的宽度
	tween.parallel().tween_property(slider, "size:x", button.size.x, 0.2)

func create_button(button_quantity:int,show_text:Array=[1,2],width:int=300,height:int=30) -> void:#创建按钮
	#检测列表长度是否合法
	if len(show_text) < button_quantity:
		push_error("ColoredArchive.polymorphic_selection_button[ERROR]The length of the text list to be displayed is less than the number of buttons")
		return
	#检查宽度和高度是否合法
	if width <= 0 or height <= 0:
		push_error("ColoredArchive.polymorphic_selection_button[ERROR]The width and height must be greater than 0")
		return
	#检查按钮数量是否合法
	if button_quantity < 2:
		push_error("ColoredArchive.polymorphic_selection_button[ERROR]The number of buttons must be greater than 2")
		return

	# 初始化按钮容器，防止有之前的按钮残留
	for child in button_container.get_children():
		child.queue_free()
	all_button.clear()

	for button_index in range(button_quantity):
		var new_button = Button.new()#创建按钮节点

		if not (show_text[button_index] is String or show_text[button_index] is int or show_text[button_index] is float or show_text[button_index] is bool):#检测列表中是否有非法内容
			print("ColoredArchive.polymorphic_selection_button[ERROR]The provided text list contains illegal content")
			new_button.queue_free()#删除这个按钮节点
			return
		new_button.text = show_text[button_index]#设置按钮文本
		new_button.toggle_mode = true#设置为切换模式
		new_button.button_group = button_group#设置按钮组,保证同时只能选中一个
		# 强制让按钮的背景变透明，不然会挡住下面的滑块
		var empty_style = StyleBoxEmpty.new()
		new_button.add_theme_stylebox_override("normal", empty_style)
		new_button.add_theme_stylebox_override("hover", empty_style)
		new_button.add_theme_stylebox_override("pressed", empty_style)
		new_button.add_theme_stylebox_override("focus", empty_style)
		# 设置字体
		new_button.add_theme_font_override("font", font) 

		new_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL#自动在按钮容器里面均分宽度

		button_container.add_child(new_button)#添加到按钮容器中
		all_button[button_index]=new_button#添加到字典中

		new_button.pressed.connect(_on_button_pressed.bind(button_index))#连接信号到函数并传入索引方便管理

	if all_button.size()>0:
		all_button[0].button_pressed = true#默认选中第一个按钮
		_on_button_pressed(0)
	
		# 等待按钮容器完成布局
		await get_tree().process_frame
			
		# 选中第一个按钮
		_on_button_pressed(0)
