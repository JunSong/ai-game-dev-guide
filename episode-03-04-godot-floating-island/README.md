# 第 03–06 期：Godot 3D 浮岛连续教程工程

这是第 03、04、05、06 期视频对应的累计 Godot 工程。它不是效果图：打开 `project.godot` 后即可直接运行。

- `episode_03.tscn`：第 03 期完成时的可运行检查点，只包含浮岛关卡、玩家、镜头与终点。
- `episode_04.tscn`：第 04 期完成时的检查点，在第 03 期基础上加入导航与敌人 AI。
- `episode_05.tscn`：第 05 期完成时的战斗系统检查点。
- `main.tscn`：第 06 期累计版本，加入金币、钥匙、机关门与组合通关条件。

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

## 运行

使用 Godot 4.3 或更高版本打开 `project.godot`：

- 学到第 03 期时，打开 `episode_03.tscn` 并按 `F6`。
- 学到第 04 期时，打开 `episode_04.tscn` 并按 `F6`。
- 学到第 05 期时，打开 `episode_05.tscn` 并按 `F6`。
- 学到第 06 期时，按 `F5` 运行默认的 `main.tscn`。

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

四条命令都会实际加载对应场景，不是只做静态语法检查。视频中的“通过”画面以真实测试输出为准。
