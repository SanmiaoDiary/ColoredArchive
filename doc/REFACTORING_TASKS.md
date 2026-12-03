# ColoredArchive — 重构任务清单

> 综合仓库审查报告（2026-08）、REFACTORING_TASKS.md 历史版本及开发会话更新（2026-12-03）。
> `[x]` 已完成 · `[ ]` 待处理 · `[~]` 部分完成

---

## P0 — 致命问题（会导致运行错误）

### ~~任务 1 — 重写 `game/assets/code/character.gd`~~ [已解决]

无需重写，保留原版。但有以下遗留小问题（见 P2 任务 13）。

---

### ~~任务 2 — 修复 `game/assets/code/character_manager.gd`~~ [已解决]

角色管理器重写已完成（2026-10），数据结构统一为嵌套字典，`found_character()` 和 `delete_character()` 逻辑已完善。批量创建接口（任务 2 第 4 点）将在实现增援系统时同步添加。

---

### ~~任务 3 — 删除 `game/assets/code/character_state_machine_test.gd`~~ [已完成]

该测试文件已被删除或从未存在于当前分支。

---

### ~~任务 4 — 修复 `export_presets.cfg`~~ [已完成]

版本号已更新为 `0.1.6`，`product_name` 拼写错误已修正。（提交 f5d0925）

**新增 — 导出白名单：** `.gitignore` 中的 `*.cfg` 规则仍会忽略 `export_presets.cfg`，需在 `.gitignore` 末尾追加白名单：
```gitignore
!game/export_presets.cfg
```

---

### [ ] 任务 5 — 修复 HUD 信号断连

**文件：** `game/assets/code/HUD.gd` + `game/assets/scene/main.tscn`

**问题：** `main.tscn` 中旧信号连接（`strategic_deployment_is_open/is_close`）已被移除，改用新信号名 `strategic_deployment_panel_is_open/close`，但 `HUD.gd` 仍订阅旧信号名，导致战略配备面板打开时 HUD **不会隐藏**。

**修法：**
1. 将 `HUD.gd` 第 35/39 行的方法名改为 `_on_strategic_deployment_strategic_deployment_panel_is_open` / `_on_strategic_deployment_strategic_deployment_panel_is_close`
2. 在 `main.tscn` 的 `[connection ...]` 块中补充两条新连接：
   ```
   [connection signal="strategic_deployment_panel_is_open" from="overlapping display/strategic deployment" to="overlapping display/HUD" method="_on_strategic_deployment_strategic_deployment_panel_is_open"]
   [connection signal="strategic_deployment_panel_is_close" from="overlapping display/strategic deployment" to="overlapping display/HUD" method="_on_strategic_deployment_strategic_deployment_panel_is_close"]
   ```

---

### [ ] 任务 6 — 统一预算数值

**文件：** `game/assets/code/strategic_deployment.gd`（第 14 行）+ `game/assets/scene/strategic_deployment.tscn`（第 35 行）

**问题：** gd 中硬编码 `cost = 30000`，tscn 标签文本为 `"任务预算:3000"`，相差 10 倍。

**修法：** 将 `strategic_deployment.gd` 第 14 行改为 `var cost = 3000`。

---

### [ ] 任务 7 — 清理 character.gd DEBUG 打印

**文件：** `game/assets/code/character.gd`（第 28–83 行）

**问题：** 残留约 12 条调试 print 语句（`ColoredArchive[DEBUG]...` 及 "角色被选中" 等中文日志），每次角色创建和点击都刷屏控制台。

**修法：** 删除所有调试 print 语句，保留正常业务逻辑。

---

### [ ] 任务 8 — 修复 push_all.bat

**文件：** `push_all.bat`

**问题：** 内容为 `git push all develop`，`all` 不是合法 git 参数，执行报错。

**修法：** 改为 `git push origin develop`。

---

### [ ] 任务 9 — 删除遗留临时文件

**文件：** `game/assets/code/character.gd.bak24070762262.tmp`（存在于磁盘但未追踪）

**问题：** Godot 热重载自动生成的备份 tmp 文件遗留在仓库目录中。

**修法：** 直接删除该文件。

---

## P1 — 重要问题（核心玩法）

### ~~任务 5（旧版编号）/ 原任务 6 — 处理 `gaming.tscn` 场景丢失问题~~ [可忽略]

`.godot/editor/` 下的缓存文件不影响功能，可手动删除或忽略。

---

### [ ] 任务 10 — 精简 main.gd 死代码

**文件：** `game/assets/code/main.gd`

**问题：** 以下四处均无人调用：
- `const Character = preload("res://assets/scene/character.tscn")`
- `var character_num = 0`
- `func create_character()`
- `func _on_strategic_deployment_strategic_deployment_is_open()`（空函数）

**修法：** 删除以上四组，保留 `signal start_a_game`、`var all_map`、`func start_game()`。

---

### [ ] 任务 11 — 修复 gaming_camera_2d.gd 多余调用

**文件：** `game/assets/code/gaming_camera_2d.gd`（第 76 行）

**问题：** `map.get_boundaries()` 返回值未被接收或使用。

**修法：** 删除该行。

---

### [ ] 任务 12 — 修复 .gitignore

**问题：**
- `*.cfg` 规则会忽略 `game/export_presets.cfg`（已在 P0 任务 5 中提出，需一并处理）
- `/addons/` 规则过于激进，可能排除必要插件（需检查实际影响）
- PSD 源文件尚未加入排除规则（已在 2026-12-03 新增 `project_file/psds/` 条目）

**修法：** 在 `.gitignore` 末尾追加：
```gitignore
# 显式保留必要配置
!game/export_presets.cfg
```

---

## P2 — 战略配备系统

### [ ] 任务 13 — 扩展 data_manager.gd 战略配备数据

**文件：** `game/assets/code/data_manager.gd`

**问题：**
- 每个条目只有 `name`/`cd`/`icon` 三个字段，缺少实现增援逻辑所需的关键数据
- 所有图标都指向同一个 `reinforcements.png`，6 个不同配备无法区分

**修法：**
1. 为每个战略配备条目补充字段：
   ```gdscript
   "cost": 1000,                      # 消耗的任务预算
   "spawn_id": "ColoredArchive.cat",  # 召唤的角色 ID
   "spawn_type": "near_selected",     # 生成方式（near_selected / random_position）
   ```
2. 为每种配备制作独立图标，替换统一的 `reinforcements.png`

---

### [ ] 任务 14 — 实现冷却和预算逻辑（strategic_deployment.gd）

**问题：**
- `cost = 30000` 是硬编码值，没有增减机制
- `cd` 字段存了但没有任何倒计时逻辑
- 预算显示与 tscn 不一致（P0 任务 6 已单独列出此 bug，先修后再实装）

**修法：**
1. 将初始值改为 `var mission_budget := 3000`（与 tscn 对齐，先完成 P0 任务 6）
2. 新增 `var cooldown_timers := {}` 字典，key 为战略配备 id，value 为剩余冷却秒数
3. 在 `_process` 中每秒递减所有冷却计时器，归零后标记为就绪
4. 新增 `func request_deployment(id: String) -> bool`：
   - 检查预算是否足够
   - 检查冷却是否已结束
   - 满足条件则扣减预算、启动冷却、返回 true；否则返回 false 并输出提示
5. 连接按钮的 `pressed` 信号到这个函数

---

### [ ] 任务 15 — 实现按钮点击后的增援生成逻辑（strategic_deployment_button.gd）

**问题：** 当前按钮点击只触发了"选中/取消选中"的动画效果，没有调用任何游戏逻辑。

**修法：**
1. 在 `control_button_only_one_can_select()` 中，选中按钮后向父节点发送信号或调用方法请求执行该战略配备
2. strategic_deployment 收到请求后：
   - 调用 `request_deployment(id)` 检查预算和冷却
   - 通过 `CharacterManager.create_characters_batch()` 生成角色
   - 生成位置根据 `spawn_type` 计算
3. 可选：在按钮上叠加冷却进度条或倒计时显示

**附带问题：** `now_beselect=null` 写在 for 循环体内，每轮迭代都赋值一次，应移到循环结束后执行。

---

### [ ] 任务 16 — 实现 strategic_deployment_setting.gd 配置面板

**文件：** `game/assets/code/strategic_deployment_setting.gd` + `strategic_deployment_setting.tscn`

**现状（2026-12-01 已大幅扩展）：**
- 脚本已从空壳扩展为包含模板切换、面板开闭动画的完整实现
- 场景文件已添加 5 种模板节点引用（reinforcements/resupply/equipment/defensive/aggressive）
- 但模板节点的**具体内容未填充**（如增援模板内的 TabContainer 为空）

**修法：**
- 确定每种模板需要的配置 UI（滑条、下拉框、布尔开关）
- 按照 schema 驱动的方式动态生成配置控件，或手填各模板内容
- 连接配置面板的确认/取消按钮到战略配备数据的读写操作

---

## P3 — 多角色指挥

### [ ] 任务 17 — 实现多角色框选

**文件：** `mouse.gd` / `character_manager.gd`

**问题：** update_plan.md 0.2 核心需求之一——框选多个角色并发出群指令——目前完全没有实现。

**修法：**
1. `mouse.gd`：实现鼠标拖拽框选逻辑
2. `character_manager.gd`：提供批量选中接口
3. 右键指令逻辑接入现有单角色指令流程

---

### [ ] 任务 18 — 接入 mouse.gd MouseStyle 枚举

**文件：** `game/assets/code/mouse.gd`

**问题：** 新增了 `MouseStyle` 枚举（Normal / SelectCharacter / StrategicDeploymentSetting）和 `set_mouse_style()` 方法，但整个项目没有任何地方调用它。

**修法：** 在角色选中时切换到 `SelectCharacter` 样式，战略配备设置面板打开时切换到 `StrategicDeploymentSetting` 样式。

---

## P4 — 敌人系统

### [ ] 任务 19 — 实现 enemy.gd（最小可行版本）

**文件：** `game/assets/code/enemy.gd`（当前仅一行 `extends CharacterBody2D`）

**问题：** 没有敌人，增援系统和战斗毫无意义，游戏循环无法形成。

**修法：**
1. 定义属性：HP、速度、护甲等级、攻击伤害、攻击范围
2. 使用 `NavigationAgent2D` 向最近玩家移动
3. 进入攻击范围后停止移动并开始攻击计时，到达时间后造成伤害
4. HP <= 0 时销毁自己（`queue_free()`）
5. 在 `data_manager.gd` 中定义敌人类型数据（类似角色的 `all_characters` 字典）

---

### [ ] 任务 20 — 在 character.gd 加受击和死亡逻辑

**文件：** `game/assets/code/character.gd`

**问题：** 当前角色没有 HP 损耗机制，`hp` 属性存了但从不使用；没有死亡状态。

**修法：**
1. 新增 `func take_damage(amount: float)`：扣除 HP，HP <= 0 时调死亡流程
2. 实现死亡状态：停止移动，等待一段时间后 `queue_free()`
3. 通知 character_manager 做清理

---

## P5 — HUD 完善

### [ ] 任务 21 — HUD 显示预算和冷却状态

**文件：** `game/assets/code/HUD.gd`

**问题：** HUD 只显示任务倒计时，玩家看不到预算余额。

**修法：** 绑定 `strategic_deployment.mission_budget` 到 HUD 标签，在 `_process` 中实时更新。

---

### [ ] 任务 22 — 精简 test_hud.gd

**文件：** `game/assets/code/test_hud.gd`（第 15 行）

**问题：** `str(int(Engine.get_frames_per_second()))` 中 `int()` 冗余。

**修法：** 简化为 `"%d" % Engine.get_frames_per_second()`。

---

## P6 — 代码质量 & 整理归档

### [ ] 任务 23 — character.gd 空 texture 无保护

**文件：** `game/assets/code/character.gd`

**问题：** `Sunaookami Shiroko` 的 texture 为空字符串，`load("")` 会导致运行时崩溃。

**修法：** 在 `$"character texture".texture=load(self.texture)` 前加判断：
```gdscript
if self.texture.is_empty():
    return
```

---

### [ ] 任务 24 — strategic_deployment_text.tres draw_center 属性

**文件：** `game/assets/styles/strategic deployment text.tres`

**问题：** `draw_center = false` 是无效的 StyleBoxFlat 属性（Godot 4 中已移除），会产生编辑器警告。

**修法：** 删除该行。

---

### [x] 任务 25 — 清理 python_old/ 目录

**文件：** 根目录 `python_old/`

**问题：** Pygame 旧版代码与 Godot 项目完全不兼容，干扰新项目结构理解。

**修法：** 整体移入 `back_up/` 或删除。

---

### [x] 任务 26 — 清理 back_up/ 重复备份

**文件：** `back_up/`

**问题：** `colored-archive-(4.6)/` 与 `colored_archive_(4.6)/` 是两份不同大小写的 4.6 备份，造成冗余。

**修法：** 比较差异后只保留最新的一份。

---

### [x] 任务 27 — 更新 CHANGELOG.md

**文件：** `CHANGELOG.md`

**问题：** 最后一次更新停留在 v0.1.6，未反映战略配备配置面板等新改动。

**修法：** 在顶部添加 v0.1.7 条目，记录本次开发周期变更。

---

## 建议执行顺序

```
P0（任务5→9）            → 先修复阻断性 bug，保证基本可运行
     ↓
P1（任务10→12）          → 清理死代码，完善基础设施
     ↓
P2（任务13→16）          → 战略配备核心闭环：数据→冷却→生成→配置面板
     ↓
P3（任务17→18）          → 多角色框选与鼠标样式接入
     ↓
P4（任务19→20）          → 敌人出现，战斗形成
     ↓
P5（任务21→22）          → HUD 信息完善
     ↓
P6（任务23→27）          → 代码质量收尾 + 归档整理
```

每完成一个阶段，运行游戏验证后再进入下一阶段，避免堆积问题。
