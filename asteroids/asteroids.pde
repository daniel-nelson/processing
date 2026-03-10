// Classic Asteroids Clone

ArrayList<Asteroid> asteroids;
ArrayList<Bullet> bullets;
Ship ship;

int score = 0;
int lives = 3;
boolean gameOver = false;
boolean gameStarted = false;

int level = 1;
int asteroidCount = 4;

// Respawn protection
boolean shipInvincible = false;
int invincibleTimer = 0;
int INVINCIBLE_DURATION = 180; // 3 seconds at 60fps

void setup() {
  size(900, 700);
  initGame();
}

void initGame() {
  ship = new Ship(width / 2, height / 2);
  asteroids = new ArrayList<Asteroid>();
  bullets = new ArrayList<Bullet>();
  score = 0;
  lives = 3;
  level = 1;
  gameOver = false;
  shipInvincible = true;
  invincibleTimer = INVINCIBLE_DURATION;
  spawnAsteroids(asteroidCount);
}

void spawnAsteroids(int count) {
  for (int i = 0; i < count; i++) {
    // Spawn away from ship
    float x, y;
    do {
      x = random(width);
      y = random(height);
    } while (dist(x, y, ship.x, ship.y) < 150);
    asteroids.add(new Asteroid(x, y, 3));
  }
}

void draw() {
  background(0);

  if (!gameStarted) {
    drawTitleScreen();
    return;
  }

  if (gameOver) {
    drawGameOver();
    return;
  }

  // Update invincibility
  if (shipInvincible) {
    invincibleTimer--;
    if (invincibleTimer <= 0) shipInvincible = false;
  }

  // Update
  ship.update();
  for (int i = bullets.size() - 1; i >= 0; i--) {
    Bullet b = bullets.get(i);
    b.update();
    if (b.isDead()) bullets.remove(i);
  }
  for (Asteroid a : asteroids) a.update();

  // Bullet-asteroid collisions
  ArrayList<Asteroid> newAsteroids = new ArrayList<Asteroid>();
  for (int i = bullets.size() - 1; i >= 0; i--) {
    Bullet b = bullets.get(i);
    for (int j = asteroids.size() - 1; j >= 0; j--) {
      Asteroid a = asteroids.get(j);
      if (dist(b.x, b.y, a.x, a.y) < a.radius) {
        // Split asteroid
        if (a.size > 1) {
          newAsteroids.add(new Asteroid(a.x, a.y, a.size - 1));
          newAsteroids.add(new Asteroid(a.x, a.y, a.size - 1));
        }
        score += (4 - a.size) * 100; // 100, 200, 300 for sizes 3,2,1
        asteroids.remove(j);
        bullets.remove(i);
        break;
      }
    }
  }
  asteroids.addAll(newAsteroids);

  // Ship-asteroid collision
  if (!shipInvincible) {
    for (int i = asteroids.size() - 1; i >= 0; i--) {
      Asteroid a = asteroids.get(i);
      if (dist(ship.x, ship.y, a.x, a.y) < a.radius + 10) {
        lives--;
        if (lives <= 0) {
          gameOver = true;
        } else {
          ship = new Ship(width / 2, height / 2);
          shipInvincible = true;
          invincibleTimer = INVINCIBLE_DURATION;
        }
        break;
      }
    }
  }

  // Next level
  if (asteroids.isEmpty()) {
    level++;
    spawnAsteroids(asteroidCount + level - 1);
    shipInvincible = true;
    invincibleTimer = INVINCIBLE_DURATION;
  }

  // Draw
  for (Asteroid a : asteroids) a.draw();
  for (Bullet b : bullets) b.draw();
  ship.draw();

  drawHUD();
}

void drawHUD() {
  fill(255);
  noStroke();
  textAlign(LEFT, TOP);
  textSize(16);
  text("SCORE: " + score, 20, 20);
  text("LEVEL: " + level, 20, 42);

  // Lives as ship icons
  textAlign(RIGHT, TOP);
  text("LIVES:", width - 90, 20);
  for (int i = 0; i < lives; i++) {
    drawShipIcon(width - 25 - i * 22, 28);
  }
}

void drawShipIcon(float x, float y) {
  pushMatrix();
  translate(x, y);
  stroke(255);
  noFill();
  strokeWeight(1.5);
  beginShape();
  vertex(0, -8);
  vertex(6, 8);
  vertex(0, 4);
  vertex(-6, 8);
  endShape(CLOSE);
  popMatrix();
}

void drawTitleScreen() {
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(64);
  text("ASTEROIDS", width / 2, height / 2 - 60);
  textSize(22);
  text("ARROW KEYS to move  |  SPACE to fire", width / 2, height / 2 + 20);
  textSize(18);
  text("Press ENTER to start", width / 2, height / 2 + 70);
}

void drawGameOver() {
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(64);
  text("GAME OVER", width / 2, height / 2 - 50);
  textSize(24);
  text("SCORE: " + score, width / 2, height / 2 + 20);
  textSize(18);
  text("Press ENTER to play again", width / 2, height / 2 + 70);
}

void keyPressed() {
  if (key == ENTER || key == RETURN) {
    if (!gameStarted) {
      gameStarted = true;
    } else if (gameOver) {
      initGame();
      gameStarted = true;
    }
    return;
  }

  if (!gameStarted || gameOver) return;

  if (keyCode == LEFT)  ship.rotatingLeft = true;
  if (keyCode == RIGHT) ship.rotatingRight = true;
  if (keyCode == UP)    ship.thrusting = true;
  if (key == ' ')       ship.shooting = true;
}

void keyReleased() {
  if (keyCode == LEFT)  ship.rotatingLeft = false;
  if (keyCode == RIGHT) ship.rotatingRight = false;
  if (keyCode == UP)    ship.thrusting = false;
  if (key == ' ')       ship.shooting = false;
}


// ── Ship ──────────────────────────────────────────────────────────────────────

class Ship {
  float x, y;
  float vx, vy;
  float angle = -HALF_PI; // pointing up
  boolean rotatingLeft, rotatingRight, thrusting, shooting;
  int shootCooldown = 0;

  Ship(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void update() {
    if (rotatingLeft)  angle -= 0.07;
    if (rotatingRight) angle += 0.07;
    if (thrusting) {
      vx += cos(angle) * 0.25;
      vy += sin(angle) * 0.25;
    }

    // Speed cap
    float speed = sqrt(vx * vx + vy * vy);
    if (speed > 8) {
      vx = vx / speed * 8;
      vy = vy / speed * 8;
    }

    // Friction
    vx *= 0.99;
    vy *= 0.99;

    x += vx;
    y += vy;
    x = (x + width)  % width;
    y = (y + height) % height;

    if (shootCooldown > 0) shootCooldown--;
    if (shooting && shootCooldown == 0) {
      bullets.add(new Bullet(x, y, angle));
      shootCooldown = 10;
    }
  }

  void draw() {
    if (shipInvincible && frameCount % 6 < 3) return; // blink

    pushMatrix();
    translate(x, y);
    rotate(angle + HALF_PI);
    stroke(255);
    noFill();
    strokeWeight(2);
    beginShape();
    vertex(0, -14);
    vertex(10, 12);
    vertex(0, 6);
    vertex(-10, 12);
    endShape(CLOSE);

    if (thrusting && frameCount % 4 < 2) {
      // Flame
      stroke(255, 160, 0);
      beginShape();
      vertex(-5, 8);
      vertex(0, 22);
      vertex(5, 8);
      endShape();
    }
    popMatrix();
  }
}


// ── Bullet ────────────────────────────────────────────────────────────────────

class Bullet {
  float x, y, vx, vy;
  int life = 55;

  Bullet(float x, float y, float angle) {
    this.x = x;
    this.y = y;
    float speed = 12;
    vx = cos(angle) * speed;
    vy = sin(angle) * speed;
  }

  void update() {
    x += vx;
    y += vy;
    x = (x + width)  % width;
    y = (y + height) % height;
    life--;
  }

  boolean isDead() { return life <= 0; }

  void draw() {
    stroke(255);
    strokeWeight(3);
    point(x, y);
  }
}


// ── Asteroid ──────────────────────────────────────────────────────────────────

class Asteroid {
  float x, y, vx, vy;
  int size; // 3=large, 2=medium, 1=small
  float radius;
  float angle, rotSpeed;
  int numVertices = 10;
  float[] offsets;

  Asteroid(float x, float y, int size) {
    this.x = x;
    this.y = y;
    this.size = size;
    radius = size * 22;

    float speed = map(size, 1, 3, 2.5, 0.8);
    float dir = random(TWO_PI);
    vx = cos(dir) * speed * random(0.6, 1.4);
    vy = sin(dir) * speed * random(0.6, 1.4);

    angle = random(TWO_PI);
    rotSpeed = random(-0.03, 0.03);

    // Jagged shape
    offsets = new float[numVertices];
    for (int i = 0; i < numVertices; i++) {
      offsets[i] = random(0.65, 1.2);
    }
  }

  void update() {
    x += vx;
    y += vy;
    x = (x + width)  % width;
    y = (y + height) % height;
    angle += rotSpeed;
  }

  void draw() {
    pushMatrix();
    translate(x, y);
    rotate(angle);
    stroke(255);
    noFill();
    strokeWeight(2);
    beginShape();
    for (int i = 0; i < numVertices; i++) {
      float a = TWO_PI / numVertices * i;
      float r = radius * offsets[i];
      vertex(cos(a) * r, sin(a) * r);
    }
    endShape(CLOSE);
    popMatrix();
  }
}
