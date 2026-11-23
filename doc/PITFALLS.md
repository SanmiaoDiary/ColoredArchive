# 踩坑记录（PITFALLS）

记录已排查过的坑：现象 → 根因 → 修法 → 如何避免。新坑按时间往下追加。



***

## 2026-11-23 角色无法被选中（鼠标点不中角色）

### 现象



* 游戏里无论怎么点角色都没有选中框，控制台里 `角色被选中` 从不打印。

* 控制台和调试器只有一堆无害警告（无效 UID、未使用参数等），**没有任何报错**，所以一直查不到原因。

* 角色本身的碰撞箱、`Area2D` 配置都正常，代码逻辑看起来也没问题。

### 排查过程（关键动作）



1. 运行工程副本，打印角色 `Area2D` 的关键属性：

   `monitoring / monitorable / input_pickable / collision_layer` —— 全部正常。

2. 用 `PhysicsDirectSpaceState2D.intersect_point` 在角色坐标做点查询：

   同时命中了 `character:<CharacterBody2D>` 和 `mouse:<Area2D>` —— **碰撞箱和位置都没问题**。

3. 真实鼠标点击角色位置，控制台输出：

* `global_mouse_position = (683, 502)`，与 `character global_position` **完全一致**；

* 但 `mouse_in_character = <null>`，`mouse_entered` 一次都没触发。

1. 打印点击时鼠标下方的 GUI 控件：

   `get_viewport().gui_get_hovered_control()` → `ScrollContainer`，矩形为

   `P:(3.5, 178.4) S:(1000, 1000)`。

2. 运行时把该控件 `mouse_filter` 改成 `IGNORE` 再点：立刻出现 `>>> mouse_entered` → `显示角色选中框` → `角色被选中`。

### 根因

`TerminalManager` 是**自动加载（Autoload）**，注册的是整个场景而不是脚本：



```
# project.godot
[autoload]
TerminalManager="*uid://btspk6g46kuye"
```



```
# assets/scene/terminal_manager.tscn
[gd_scene format=3 uid="uid://btspk6g46kuye"]
```

所以它被实例化到 `/root/TerminalManager`，和 `main` 是**兄弟节点**，每个场景、每次运行都自动存在，并且默认 `visible = true`（透明，看不见）。

它的 `ScrollContainer` 是一个 **1000×1000 的透明 Control**，靠锚点定位到窗口左下半区（1920×1200 窗口下约 x 3.5\~1003.5、y 178\~1178），正好盖住角色所在位置。

链路断在这里：



```
鼠标压在 Control 上 → GUI 先消费鼠标事件（2D 拾取被跳过）
→ Area2D.mouse_entered 永不触发
→ mouse_in_character 一直是 null
→ 点击虽进入 _input，但 if mouse_in_character: 恒为假
→ 永远走不到 be_selection()
```

**注意：**`MOUSE_FILTER_PASS`**&#x20;也会挡住拾取，只有&#x20;**`IGNORE`**&#x20;才是彻底不参与。**

（之前把 HUD 全改成 PASS 无效，就是这个原因。）

### 修复

`assets/scene/terminal_manager.tscn` 中把这些节点 `Mouse Filter` 设为 **Ignore**（`mouse_filter = 2`）：



* 根节点 `Control`

* `ScrollContainer`（关键，就是它盖住了游戏画面）

* `ScrollContainer/MarginContainer`

* `ScrollContainer/MarginContainer/VBoxContainer`

* `information_line`（Label）

`LineEdit` 保持 `Stop`（控制台输入框需要接收输入，且位于屏幕最底部，不会挡角色）。

顺带建议：HUD 里纯显示的 `Label` / `TextureRect` 也可以统一设成 `Ignore`，它们本来不需要鼠标。

### 验证方式

改前：角色处在屏幕 x <1003、y> 178 的区域时**永远点不中**；把镜头往右推（角色屏幕 x > 1003）就能选中。

改后：鼠标移到角色上光标会变成 "可点击" 样式（说明 `mouse_can_click()` 被调用 = `mouse_entered` 已通），点击出现选中框。

### 以后怎么避免



1. **Autoload 别直接挂 Control 场景。** 看不见的 UI 最容易吃鼠标；真要全局 UI，用 `CanvasLayer` + 装饰性节点 `IGNORE`，只在需要输入时局部 `STOP`。

2. **任何覆盖游戏画面的 Control，默认应该是&#x20;**`IGNORE`，只在需要交互的按钮 / 输入框上设 `STOP`。

3. 排查 "点不中" 的标准顺序：


   1. `intersect_point` 是否命中？（判定碰撞箱 / 位置）

   2. `mouse_entered` 是否触发？（判定 2D 拾取有没有被执行）

   3. `get_viewport().gui_get_hovered_control()` 返回谁？（判定是不是被 GUI 吃了）

   4. 那层 Control 的 `mouse_filter` 是不是 `STOP`/`PASS`？

4. `mouse_in_character` 这类 "悬停标志位" 依赖拾取事件，对帧序敏感（`_input` 比物理拾取先执行，点击当帧读到的是上一次拾取的状态）。更稳的写法是用 `_unhandled_input` + 点击点几何判定：



```
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var tex := $"character texture".texture
		var half := tex.get_size() * 0.5
		var local_point := to_local(get_global_mouse_position())
		if Rect2(-half, tex.get_size()).has_point(local_point):
			# 选中 / 取消选中
			...
```

`_unhandled_input` 天然是 "UI 优先"，点在面板、按钮上不会误选角色。

### 附：与控制台 / 调试无关的警告

`Unrecognized UID: uid://...`、`ext_resource, invalid UID ... using text path instead` 属于 **UID 缓存失效**（工程复制 / 同步后常见），只是回退成按路径加载，不影响功能。

消除方法：关掉编辑器 → 删除 `game/.godot/uid_cache.bin` → 重新打开工程让它重扫。