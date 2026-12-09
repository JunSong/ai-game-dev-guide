# 第 03–09 期：Godot 3D 浮岛连续教程工程

这是第 03 至 09 期视频对应的累计 Godot 工程。它不是效果图：打开 `project.godot` 后即可直接运行。

- `episode_03.tscn`：第 03 期完成时的可运行检查点，只包含浮岛关卡、玩家、镜头与终点。
- `episode_04.tscn`：第 04 期完成时的检查点，在第 03 期基础上加入导航与敌人 AI。
- `episode_05.tscn`：第 05 期完成时的战斗系统检查点。
- `episode_06.tscn`：第 06 期完成时的收集闭环检查点。
- `episode_07.tscn`：第 07 期第一关，加入检查点和 JSON 进度保存。
- `episode_07_level_02.tscn`：第 07 期第二关，用于验证真实场景切换。
- `episode_08.tscn`：第 08 期完成后的第二座浮岛，包含独立路线与难度曲线。
- `main.tscn`：当前累计版本，在第 08 期玩法基础上加入与视频统一的 3D 卡通美术。

## 第 03 期包含

- 代码生成的低多边形浮岛、桥梁、岩石、松树和终点
- CharacterBody3D 红帽角色
- 八方向移动、跳跃、重力与掉落复位
- 正交等距镜头与跟随
- Area3D 终点检测

## 第 04 期包含

- NavigationRegion3D 与程序化 NavigationMesh
- NavigationAgent3D 寻路
- PatrolA / PatrolB 双点巡逻
- DetectionArea 玩家发现范围
- `PATROL → CHASE → RETURN` 三状态敌人 AI
- 导航结束时停止索取路径点，避免原地抖动

## 第 05 期包含

- 玩家近战攻击范围与攻击冷却
- 玩家 3 点生命、受伤击退与短暂无敌时间
- 生命归零后的死亡状态与起点重生
- 史莱姆 2 点生命、接触伤害和击败状态
- 战斗 HUD，以及击败敌人后解锁终点

## 第 06 期包含

- 三枚可旋转、悬浮并且只能收集一次的金币
- 金色钥匙与收集信号
- 默认阻挡桥面的机关门
- 获得钥匙后关闭门体碰撞并打开通路
- 金币、钥匙、门和敌人状态组成的通关条件
- 独立进度 HUD 与明确的缺失条件提示

## 第 07 期包含

- `Area3D` 检查点和发光信标
- `user://` 下的版本化 JSON 存档
- 检查点编号、复活坐标、当前关卡和已完成关卡记录
- 重新实例化场景后恢复玩家位置
- 第一关完成后保存进度并切换到真实第二关场景
- 自动测试覆盖“保存 → 退出 → 读档 → 下一关”完整链路

## 第 08 期包含

- `IslandChunk` 可复用场景模块，组合起点、山脊与终点三段浮岛
- 两段窄桥和不同障碍分布形成新路线
- 四枚金币、侧路钥匙和终点机关门重新安排探索顺序
- 山脊与终点前的两个检查点逐步缩短失败回退距离
- 更快、三点生命的史莱姆提升最终战斗难度
- 自动测试覆盖模块数量、路线、检查点、收集条件与难度参数

## 第 09 期包含

- Web 发布预设，输出稳定入口 `build/web/index.html`
- Linux 桌面预设，资源包嵌入可执行文件
- GitHub Actions 自动执行配置测试、Web 导出和桌面导出
- Web 产物上传到 GitHub Pages，桌面产物保留为可下载构建
- 内置 Noto Sans SC 开源字体，保证浏览器端中文 HUD 正常显示
- 自动测试覆盖导出预设、路径和最新累计场景

## 视频美术一致性修正

- 蓝色渐变天空、暖色阳光和压低曝光的电影色调，替换原来的偏白背景；
- 绿色草皮、暖棕土层和向下收束的低多边形岩石浮岛；
- 独立木板、桥柱和绳索组成的两座木桥；
- 红帽、红围巾、蓝衣和背包组成的圆润卡通主角；
- 带高光、腮红、表情和弹跳形变的紫色史莱姆；
- 视频中的风车、瀑布、松树、灌木、花朵、云和碎石地标；
- 更紧凑的等距镜头和半透明深色 HUD，减少界面对场景的遮挡；
- `visual_parity_test.gd` 自动检查天空、亮度、色彩、浮岛层次、桥梁和角色轮廓。

## 运行

使用 Godot 4.3 或更高版本打开 `project.godot`：

- 学到第 03 期时，打开 `episode_03.tscn` 并按 `F6`。
- 学到第 04 期时，打开 `episode_04.tscn` 并按 `F6`。
- 学到第 05 期时，打开 `episode_05.tscn` 并按 `F6`。
- 学到第 06 期时，打开 `episode_06.tscn` 并按 `F6`。
- 学到第 07 期时，打开 `episode_07.tscn` 并按 `F6`。
- 学到第 08 期时，按 `F5` 运行默认的 `main.tscn`。
- 学到第 09 期时，使用下方命令导出，或推送到 `main` 自动发布。

操作：

- `WASD / 方向键`：移动
- `Space`：跳跃
- `J / 鼠标左键`：攻击
- `R`：重新开始

## 分期验收

第 03 期先验收“关卡能跑”：浮岛碰撞、玩家、等距镜头、终点和掉落复位。

```bash
godot --headless --path . --script res://tests/episode_03_test.gd
```

第 04 期再验收“敌人会动”：导航网格、两个巡逻点，以及 `PATROL → CHASE → RETURN` 状态切换。

```bash
godot --headless --path . --script res://tests/smoke_test.gd
```

第 05 期验收“战斗能跑”：玩家和敌人生命、攻击、短暂无敌、死亡与击败状态。

```bash
godot --headless --path . --script res://tests/episode_05_test.gd
```

第 06 期验收“收集闭环能跑”：金币不可重复收集、钥匙打开机关门，且所有条件满足后终点才能完成。

```bash
godot --headless --path . --script res://tests/episode_06_test.gd
```

第 07 期验收“退出后还能继续”：触发检查点写入 JSON，重新创建场景恢复位置，完成第一关后载入第二关。

```bash
godot --headless --path . --script res://tests/episode_07_test.gd
```

第 08 期验收“第二关不是换皮”：验证三个复用模块、两段桥、两个检查点、四枚金币和更高战斗参数。

```bash
godot --headless --path . --script res://tests/episode_08_test.gd
```

第 09 期验收“交付物真的能生成”：检查 Web 与 Linux 桌面预设、导出路径和累计主场景。

```bash
godot --headless --path . --script res://tests/episode_09_export_test.gd
godot --headless --path . --script res://tests/visual_parity_test.gd
godot --headless --path . --export-release "Web" build/web/index.html
godot --headless --path . --export-release "Linux Desktop" build/desktop/ai-game-dev-guide-linux.x86_64
```

测试与导出命令都会在 CI 中真实执行。视频中的“通过”和“已发布”画面以 GitHub Actions 与线上地址为准。
