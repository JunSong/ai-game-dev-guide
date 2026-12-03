# 第 03–04 期：Godot 3D 浮岛与敌人 AI

这是第 03、04 期视频对应的累计 Godot 工程。它不是效果图：打开 `project.godot` 后即可直接运行。

- `episode_03.tscn`：第 03 期完成时的可运行检查点，只包含浮岛关卡、玩家、镜头与终点。
- `main.tscn`：第 04 期完成时的累计版本，在第 03 期基础上加入导航与敌人 AI。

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

## 运行

使用 Godot 4.3 或更高版本打开 `project.godot`：

- 学到第 03 期时，打开 `episode_03.tscn` 并按 `F6`。
- 学到第 04 期时，按 `F5` 运行默认的 `main.tscn`。

操作：

- `WASD / 方向键`：移动
- `Space`：跳跃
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

两条命令都会实际加载对应场景，不是只做静态语法检查。视频中的“通过”画面以这两条命令的真实输出为准。
