# 第 03–04 期：Godot 3D 浮岛与敌人 AI

这是第 03、04 期视频对应的累计 Godot 工程。它不是效果图：打开 `project.godot` 后即可直接运行。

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

使用 Godot 4.3 或更高版本打开 `project.godot`，按 `F6/F5`。

操作：

- `WASD / 方向键`：移动
- `Space`：跳跃
- `R`：重新开始

## 自动验证

```bash
godot --headless --path . --script res://tests/smoke_test.gd
```

测试会实际加载主场景，并验证玩家、导航网格、两个巡逻点及敌人的三种状态切换。
