# ColoredArchive
## 1.0 基本信息
[![三苗日记](https://img.shields.io/badge/bilibili-三苗日记-green?labelColor=blue&logo=bilibili&logoColor=white)](https://space.bilibili.com/670231840) [![三苗工作室](https://img.shields.io/badge/bilibili-三苗工作室-green?labelColor=blue&logo=bilibili&logoColor=white)](https://space.bilibili.com/3546811660765681) 
游戏中文名：彩色档案  
游戏英文名：ColoredArchive  
游戏缩写：CA  
***注意！注意！注意！***:项目正处于早期开发阶段，不代表最终品质
## 2.0 项目介绍
这是一个使用godot&GDscript进行开发的2d像素风RTT游戏
v0.1.3版本前使用python和pygame库进行开发（此版本已废弃，不再维护）
我们希望把它做成一个蔚蓝档案的同人游戏（当然如果可以的话）  
你可以免费下载并使用它的源代码（进行再次创作或者基于本项目制作属于您的项目）

## 3.0 仓库地址
1. GitHub[![GitHub 仓库](https://img.shields.io/badge/GitHub-Colored_Archive-181717?logo=github)](https://github.com/SanmiaoDiary/ColoredArchive) 主仓库，只在这个仓库开放issue、PR和讨论功能，更新最快但国内访问慢或者不稳定
2. GitCode[![GitCode 仓库](https://img.shields.io/badge/GitCode-Colored_Archive-F8362C?logo=gitcode)](https://gitcode.com/SanmiaoDiary/ColoredArchive) 国内镜像仓库，release（发行版）也会发布在这里，更新较慢，访问较快
3. Gitee[![Gitee 仓库](https://img.shields.io/badge/Gitee-Colored_Archive-C71D23?logo=gitee)](https://gitee.com/sanmiaodiary/colored_archive)  备份仓库，仅存放仓库里面的文件，更新较慢但访问快

## 4.0 部署项目
注意：从v0.1.3我们使用godot重构了项目，旧的python版本存放在python_older分支（已被废弃且不再维护）里（因为项目的目录结构进行了较大的改变，代码可能无法正常运行）
下面我们只提供godot版本的部署教程

注意：如果只想要导出后的版本可以去网上寻找或者是自己导出，我们会在项目可以完成一句简单的游戏后发布第一个Release

### 4.1 下载godot编辑器
首先你可以去[godot官网](https://godotengine.org/zh-cn/)下载4.7.2或者更高版本的godot编辑器
下载普通版本的即可，如果你下载了C#版本的可能会导致无法运行
### 4.2 下载项目
可以在上面3.0中提到的仓库地址下载ColoredArchive,点击对应的徽章即可跳转到对应的仓库
进入仓库后，你会发现有三个不同的分支，一般来说下载master（较新，相对稳定）分支里面的文件即可，develop（最新但不稳定）分支里面的文件是正在开发的内容，可能不如master里面的稳定
因为网络原因github仓库可能更新不及时，国内用户推荐使用gitee  
进入仓库的页面  
直接点击克隆/下载按钮  
然后点击下载zip即可  
等待下载完成用解压软件解压   
这里以7zip为例：
1. 找到下载的zip文件  
2. 在当前目录的空白处右键  
3. win10可以直接在弹出的菜单中选择7-zip>提取到[文件名]/下  
win11还要在弹出的菜单里面选择显示更多选项 然后再点击7-zip>提取到[文件名]/下这样就可以解压了
### 4.3 运行项目
解压完成之后打开godot
在弹出的窗口中点击导入按钮选择你刚刚解压好的文件夹里面进入\game文件夹里面就可以找到godot的项目文件了（像这样的：“project.godot”）选择它然后打开
这样项目就会显示在项目管理器里面了双击它打开项目
在弹出的窗口中直接按下F5或者点击右上角的三角形按钮来运行项目
### 4.4 导出项目
在左上方选择项目>导出...
之后选择预设旁边的添加...根据你需要的操作系统选择预设
注意：导出需要godot导出模板，没有导出模板无法导出
导出模板的名字大概长这样：
```
Godot_v4.7.1-stable_export_templates.tpz
```
可以去官网下载这里不再赘述
一般来说不需要额外设置直接点击“导出项目...”按钮即可

## 使用的第三方资产
如有侵权，请联系删除
| 资产名称          | 资产类型 | 资产作者    | 资产来源 |
|-------------------|----------|-------------|----------|
| Minecraft AE.ttf  | 字体     | 未知        | 网络     |
| Constant Moderato | 音乐     | TIHA Studio | 网络     |
## 常见问题回答
### 1. 手机可以玩吗？会有手机版吗？
>可以，一定要用手机的话可以用模拟器或者转译运行。以后可能会有手机版。现在主要是实现最基本的玩法，暂时不考虑兼容手机等移动端
### 2. 游戏会上架steam吗？
>不会，因为版权限制和其他各种各样的问题本游戏永远不会上架steam
## 声明
本项目开源免费，游戏内角色和世界观设定版权属于韩国NEXON公司和上海星啸网络科技有限公司所有，仅保留著作权