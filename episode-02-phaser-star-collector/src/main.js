import Phaser from "phaser";
import "./styles.css";
import { TOTAL_STARS, canFinish, collectStar, horizontalVelocity } from "./gameLogic.js";

const WIDTH = 960;
const HEIGHT = 540;

class StarCollectorScene extends Phaser.Scene {
  constructor() {
    super("star-collector");
    this.collected = 0;
    this.finished = false;
  }

  create() {
    this.createTextures();
    this.physics.world.setBounds(0, 0, 1500, HEIGHT);
    this.cameras.main.setBounds(0, 0, 1500, HEIGHT);
    this.cameras.main.setBackgroundColor("#dff4ee");

    this.add.rectangle(750, 270, 1500, 540, 0xdff4ee);
    this.drawBackdrop();
    this.platforms = this.physics.add.staticGroup();
    this.createLevel();

    this.player = this.physics.add.sprite(90, 385, "hero");
    this.player.setCollideWorldBounds(true).setBounce(0.05).setDragX(900);
    this.player.body.setSize(28, 44).setOffset(6, 4);
    this.physics.add.collider(this.player, this.platforms);

    this.stars = this.physics.add.staticGroup();
    [[230, 382], [465, 292], [710, 220], [980, 305], [1215, 175]].forEach(([x, y]) => {
      this.stars.create(x, y, "star");
    });
    this.physics.add.overlap(this.player, this.stars, this.onCollect, undefined, this);

    this.spikes = this.physics.add.staticGroup();
    [[570, 426], [600, 426], [1060, 426]].forEach(([x, y]) => this.spikes.create(x, y, "spike"));
    this.physics.add.overlap(this.player, this.spikes, this.onHazard, undefined, this);

    this.goal = this.physics.add.staticSprite(1390, 363, "goal");
    this.goal.body.setSize(44, 92).setOffset(12, 0);
    this.physics.add.overlap(this.player, this.goal, this.onGoal, undefined, this);

    this.cursors = this.input.keyboard.createCursorKeys();
    this.keys = this.input.keyboard.addKeys("A,D,W,R,SPACE");
    this.input.keyboard.on("keydown-R", () => this.scene.restart());
    this.cameras.main.startFollow(this.player, true, 0.08, 0.08, -170, 20);

    this.scoreText = this.add.text(24, 22, "★ 0 / 5", {
      fontFamily: "monospace", fontSize: "28px", color: "#164a43", fontStyle: "bold",
      backgroundColor: "#fffdf6dd", padding: { x: 14, y: 8 },
    }).setScrollFactor(0).setDepth(10);
    this.tipText = this.add.text(WIDTH - 24, 26, "收齐星星 → 到达终点", {
      fontFamily: "sans-serif", fontSize: "18px", color: "#43645e",
    }).setOrigin(1, 0).setScrollFactor(0).setDepth(10);
  }

  createTextures() {
    const graphics = this.make.graphics({ x: 0, y: 0, add: false });

    graphics.fillStyle(0x2f6f61).fillRoundedRect(0, 0, 128, 26, 5);
    graphics.fillStyle(0x74b95f).fillRoundedRect(0, 0, 128, 8, 4);
    graphics.generateTexture("platform", 128, 26).clear();

    graphics.fillStyle(0xf5c04f).fillPoints([
      new Phaser.Geom.Point(18, 0), new Phaser.Geom.Point(23, 12), new Phaser.Geom.Point(36, 13),
      new Phaser.Geom.Point(26, 21), new Phaser.Geom.Point(29, 35), new Phaser.Geom.Point(18, 27),
      new Phaser.Geom.Point(7, 35), new Phaser.Geom.Point(10, 21), new Phaser.Geom.Point(0, 13),
      new Phaser.Geom.Point(13, 12),
    ], true);
    graphics.lineStyle(3, 0xe69332).strokeCircle(18, 18, 17);
    graphics.generateTexture("star", 36, 36).clear();

    graphics.fillStyle(0xe96755).fillTriangle(0, 28, 15, 0, 30, 28);
    graphics.fillStyle(0xf38b73).fillTriangle(6, 28, 15, 7, 24, 28);
    graphics.generateTexture("spike", 30, 28).clear();

    graphics.fillStyle(0x9b5b2e).fillRect(10, 0, 9, 92);
    graphics.fillStyle(0xf27c54).fillTriangle(19, 6, 58, 22, 19, 38);
    graphics.generateTexture("goal", 68, 92).clear();

    graphics.fillStyle(0x28343d).fillRoundedRect(8, 8, 25, 38, 6);
    graphics.fillStyle(0xf04b3e).fillRoundedRect(4, 0, 34, 13, 4);
    graphics.fillStyle(0x2b7caf).fillRect(10, 24, 21, 16);
    graphics.fillStyle(0xf4c39a).fillRect(12, 13, 17, 12);
    graphics.fillStyle(0xffffff).fillRect(17, 16, 4, 4);
    graphics.generateTexture("hero", 42, 50).destroy();
  }

  drawBackdrop() {
    const g = this.add.graphics();
    g.fillStyle(0xc9e8df, 1);
    g.fillTriangle(40, 410, 250, 160, 470, 410);
    g.fillStyle(0xb6ddd2, 1);
    g.fillTriangle(350, 410, 650, 110, 940, 410);
    g.fillStyle(0xa9d3c7, 1);
    g.fillTriangle(830, 410, 1120, 150, 1450, 410);
    for (const x of [80, 330, 760, 1160, 1420]) {
      g.fillStyle(0xffffff, 0.72).fillEllipse(x, 92 + (x % 70), 110, 26);
    }
  }

  createLevel() {
    for (let x = 64; x < 1500; x += 128) this.platforms.create(x, 460, "platform");
    [[310, 390], [440, 335], [650, 275], [820, 330], [1000, 350], [1190, 235]].forEach(([x, y]) => {
      this.platforms.create(x, y, "platform");
    });
  }

  onCollect(_player, star) {
    star.disableBody(true, true);
    this.collected = collectStar(this.collected);
    this.scoreText.setText(`★ ${this.collected} / ${TOTAL_STARS}`);
    this.tweens.add({ targets: this.scoreText, scale: 1.12, duration: 90, yoyo: true });
    if (canFinish(this.collected)) this.tipText.setText("全部收齐！去右侧终点").setColor("#d05d35");
  }

  onHazard() {
    if (this.finished) return;
    this.cameras.main.shake(180, 0.012);
    this.player.setPosition(90, 385).setVelocity(0, 0);
  }

  onGoal() {
    if (this.finished) return;
    if (!canFinish(this.collected)) {
      this.tipText.setText(`还差 ${TOTAL_STARS - this.collected} 颗星星`).setColor("#d05d35");
      return;
    }
    this.finished = true;
    this.player.setVelocity(0, 0).setTint(0xffef9a);
    this.add.rectangle(WIDTH / 2, HEIGHT / 2, 520, 190, 0x164a43, 0.94)
      .setScrollFactor(0).setDepth(20).setStrokeStyle(5, 0xf5c04f);
    this.add.text(WIDTH / 2, HEIGHT / 2 - 38, "挑战完成！", {
      fontFamily: "sans-serif", fontSize: "46px", color: "#ffffff", fontStyle: "bold",
    }).setOrigin(0.5).setScrollFactor(0).setDepth(21);
    this.add.text(WIDTH / 2, HEIGHT / 2 + 34, "按 R 再玩一次", {
      fontFamily: "sans-serif", fontSize: "22px", color: "#f5c04f",
    }).setOrigin(0.5).setScrollFactor(0).setDepth(21);
  }

  update() {
    if (this.finished) return;
    const left = this.cursors.left.isDown || this.keys.A.isDown;
    const right = this.cursors.right.isDown || this.keys.D.isDown;
    this.player.setVelocityX(horizontalVelocity({ left, right }));
    if (left) this.player.setFlipX(true);
    if (right) this.player.setFlipX(false);
    const jump = Phaser.Input.Keyboard.JustDown(this.cursors.up)
      || Phaser.Input.Keyboard.JustDown(this.keys.W)
      || Phaser.Input.Keyboard.JustDown(this.keys.SPACE);
    if (jump && this.player.body.blocked.down) this.player.setVelocityY(-430);
    if (this.player.y > HEIGHT + 40) this.onHazard();
  }
}

new Phaser.Game({
  type: Phaser.AUTO,
  parent: "game",
  width: WIDTH,
  height: HEIGHT,
  pixelArt: true,
  physics: {
    default: "arcade",
    arcade: { gravity: { y: 980 }, debug: false },
  },
  scene: StarCollectorScene,
  scale: { mode: Phaser.Scale.FIT, autoCenter: Phaser.Scale.CENTER_BOTH },
});
