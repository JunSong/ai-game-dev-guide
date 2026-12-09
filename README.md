# AI 游戏开发教程｜真实工程

这个仓库是抖音合集「AI 游戏开发教程」的可运行源码。每一期都遵循同一条规则：**先把工程跑通，再制作讲解视频**。

## 已收录

| 期数 | 项目 | 技术栈 | 可验证内容 |
| --- | --- | --- | --- |
| 02 | [Phaser 星星收集员](episode-02-phaser-star-collector/) | Phaser 3 + Vite | 移动、跳跃、星星、危险物、终点、胜利状态 |
| 03 | [Godot 3D 浮岛](episode-03-04-godot-floating-island/) | Godot 4 | 低多边形浮岛、角色控制、等距镜头、终点 |
| 04 | [Godot 敌人 AI](episode-03-04-godot-floating-island/) | Godot 4 | 导航网格、巡逻、发现、追击、返回 |
| 05 | [Godot 战斗系统](episode-03-04-godot-floating-island/) | Godot 4 | 攻击、生命、无敌时间、死亡与击败 |
| 06 | [Godot 收集闭环](episode-03-04-godot-floating-island/) | Godot 4 | 金币、钥匙、机关门与组合通关条件 |
| 07 | [Godot 存档与换关](episode-03-04-godot-floating-island/) | Godot 4 | 检查点、JSON 存档、重启读档与两关切换 |
| 08 | [Godot 第二座浮岛](episode-03-04-godot-floating-island/) | Godot 4 | 可复用岛屿模块、新路线、双检查点与难度曲线 |
| 09 | [Godot 导出与发布](episode-03-04-godot-floating-island/) | Godot 4 + GitHub Actions | Web、Linux 桌面导出、构建产物与 GitHub Pages 发布 |

第 03 至 09 期使用同一个累计工程，并为每一期保留可单独运行的场景检查点。

## 快速开始

### 第 02 期：Phaser

```bash
cd episode-02-phaser-star-collector
npm install
npm run dev
```

浏览器打开终端显示的地址。方向键或 `A/D` 移动，`W`、方向键上或空格跳跃，`R` 重新开始。

### 第 03–09 期：Godot

使用 Godot 4.3 或更高版本打开：

```text
episode-03-04-godot-floating-island/project.godot
```

按 `F6/F5` 运行。方向键或 `WASD` 移动，空格跳跃，`R` 重开。

## 验证

```bash
cd episode-02-phaser-star-collector
npm test
npm run build

cd ../episode-03-04-godot-floating-island
godot --headless --path . --script res://tests/smoke_test.gd
godot --headless --path . --script res://tests/episode_05_test.gd
godot --headless --path . --script res://tests/episode_06_test.gd
godot --headless --path . --script res://tests/episode_07_test.gd
godot --headless --path . --script res://tests/episode_08_test.gd
godot --headless --path . --script res://tests/episode_09_export_test.gd
```

### 第 09 期：导出与发布

```bash
cd episode-03-04-godot-floating-island
godot --headless --path . --export-release "Web" build/web/index.html
godot --headless --path . --export-release "Linux Desktop" build/desktop/ai-game-dev-guide-linux.x86_64
```

推送到 `main` 后，`Export and publish Godot game` 工作流会生成可下载的 Linux 构建，并把 Web 版本部署到 GitHub Pages。

## 素材与许可

工程不依赖外部美术包。角色、史莱姆、浮岛、树木、石块和 UI 都由代码与 Godot 基础网格生成，方便学习、修改与二次创作。源码采用 MIT License。
