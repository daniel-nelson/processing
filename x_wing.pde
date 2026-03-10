// ============================================================
//  STAR WARS  -  Arcade Recreation (Atari, 1983)
//  Vector wireframe style, first-person perspective
//  Mouse to aim, click to fire, SPACE to start
// ============================================================

// ---- PHASE CONSTANTS ----
final int PHASE_TITLE    = 0;
final int PHASE_SPACE    = 1;
final int PHASE_SURFACE  = 2;
final int PHASE_TRENCH   = 3;
final int PHASE_WIN      = 4;
final int PHASE_GAMEOVER = 5;

// ---- PALETTE ---- (initialized in setup)
color C_BG, C_BLUE, C_CYAN, C_RED, C_YELLOW, C_GREEN, C_WHITE, C_DIM;

// ---- SCREEN ----
int W, H, CX, CY;
float FOCAL = 420;

// ---- STATE ----
int phase       = PHASE_TITLE;
int score       = 0;
int lives       = 3;
int shields     = 3;
int wave        = 0;
int phaseTimer  = 0;

// ---- PLAYER AIM ----
float crossX, crossY;
int   shootCD   = 0;
boolean muzzle  = false;
int   muzzleT   = 0;

// ---- COLLECTIONS ----
ArrayList<Laser>       lasers      = new ArrayList<Laser>();
ArrayList<Laser>       eLasers     = new ArrayList<Laser>();
ArrayList<TieFighter>  ties        = new ArrayList<TieFighter>();
ArrayList<Tower>       towers      = new ArrayList<Tower>();
ArrayList<TrenchObj>   trenchObjs  = new ArrayList<TrenchObj>();
ArrayList<Boom>        booms       = new ArrayList<Boom>();

// ---- STARS ----
float[] sX = new float[300];
float[] sY = new float[300];
float[] sZ = new float[300];

// ---- SURFACE ----
float surfZ = 0;

// ---- TRENCH ----
float trenchZ = 0;
final float TW = 240;   // half-width
final float TH = 160;   // half-height

// ============================================================
void settings() {
  size(800, 600);
}

void setup() {
  W = width;  H = height;
  CX = W/2;   CY = H/2;
  crossX = CX; crossY = CY;

  C_BG     = color(0);
  C_BLUE   = color(0, 140, 255);
  C_CYAN   = color(0, 220, 255);
  C_RED    = color(255, 50, 50);
  C_YELLOW = color(255, 220, 0);
  C_GREEN  = color(0, 255, 100);
  C_WHITE  = color(255);
  C_DIM    = color(0, 80, 160);

  textFont(createFont("Monospaced", 16));
  noCursor();
  initStars();
}

void draw() {
  background(C_BG);
  crossX = mouseX;
  crossY = mouseY;

  if      (phase == PHASE_TITLE)    { drawTitle(); }
  else if (phase == PHASE_SPACE)    { updateSpace();   drawSpace(); }
  else if (phase == PHASE_SURFACE)  { updateSurface(); drawSurface(); }
  else if (phase == PHASE_TRENCH)   { updateTrench();  drawTrench(); }
  else if (phase == PHASE_WIN)      { updateWin();     drawWin(); }
  else if (phase == PHASE_GAMEOVER) { drawGameOver(); }

  if (phase != PHASE_TITLE && phase != PHASE_GAMEOVER)
    drawHUD();
  drawCrosshair();

  if (shootCD > 0) shootCD--;
  phaseTimer++;
}

// ============================================================
// PROJECTION
// ============================================================
PVector proj(float wx, float wy, float wz) {
  if (wz <= 1) return new PVector(-9999, -9999, -1);
  float sc = FOCAL / wz;
  return new PVector(CX + wx * sc, CY - wy * sc, sc);
}

void line3(float x1, float y1, float z1, float x2, float y2, float z2) {
  if (z1 <= 1 || z2 <= 1) return;
  PVector a = proj(x1, y1, z1);
  PVector b = proj(x2, y2, z2);
  line(a.x, a.y, b.x, b.y);
}

// ============================================================
// HUD
// ============================================================
void drawHUD() {
  noStroke();
  fill(C_CYAN);
  textSize(14);
  textAlign(LEFT);
  text("SCORE " + nf(score, 6), 10, 22);
  textAlign(RIGHT);
  text("HI-SCORE " + nf(max(score, 15000), 6), W - 10, 22);

  // Lives
  textAlign(LEFT);
  fill(C_CYAN);
  textSize(12);
  text("LIVES", 10, H - 12);
  for (int i = 0; i < lives; i++) miniXWing(68 + i * 28, H - 18);

  // Shields
  textAlign(RIGHT);
  text("SHIELDS", W - 10, H - 12);
  for (int i = 0; i < shields; i++) {
    stroke(i < 2 ? C_GREEN : C_YELLOW);
    strokeWeight(1.5);
    noFill();
    rect(W - 26 - i * 20, H - 26, 16, 14);
  }
  strokeWeight(1);
}

void miniXWing(float x, float y) {
  stroke(C_CYAN);
  strokeWeight(1);
  line(x, y, x + 12, y);
  line(x + 4, y - 6, x + 8, y + 6);
  line(x + 4, y + 6, x + 8, y - 6);
}

// ============================================================
// CROSSHAIR
// ============================================================
void drawCrosshair() {
  stroke(C_GREEN);
  strokeWeight(1.5);
  int s = 22, g = 6;
  line(crossX-s, crossY-s, crossX-g, crossY-s);
  line(crossX-s, crossY-s, crossX-s, crossY-g);
  line(crossX+g, crossY-s, crossX+s, crossY-s);
  line(crossX+s, crossY-s, crossX+s, crossY-g);
  line(crossX-s, crossY+g, crossX-s, crossY+s);
  line(crossX-s, crossY+s, crossX-g, crossY+s);
  line(crossX+s, crossY+g, crossX+s, crossY+s);
  line(crossX+g, crossY+s, crossX+s, crossY+s);
  strokeWeight(2.5);
  point(crossX, crossY);
  strokeWeight(1);

  if (muzzle) {
    noFill();
    stroke(C_YELLOW);
    strokeWeight(2);
    ellipse(crossX, crossY, 28 + muzzleT * 4, 28 + muzzleT * 4);
    muzzleT--;
    if (muzzleT <= 0) muzzle = false;
    strokeWeight(1);
  }
}

// ============================================================
// STARS
// ============================================================
void initStars() {
  for (int i = 0; i < 300; i++) resetStar(i, true);
}

void resetStar(int i, boolean init) {
  sX[i] = random(-3000, 3000);
  sY[i] = random(-2000, 2000);
  sZ[i] = init ? random(50, 2500) : 2500;
}

void scrollStars(float spd) {
  for (int i = 0; i < 300; i++) {
    sZ[i] -= spd;
    if (sZ[i] <= 0) resetStar(i, false);
  }
}

void drawStars() {
  strokeWeight(1.5);
  for (int i = 0; i < 300; i++) {
    if (sZ[i] <= 0) continue;
    PVector p = proj(sX[i], sY[i], sZ[i]);
    if (p.z < 0) continue;
    float br = map(sZ[i], 0, 2500, 255, 40);
    stroke(br);
    point(p.x, p.y);
  }
}

// ============================================================
// TITLE
// ============================================================
void drawTitle() {
  scrollStars(1.5);
  drawStars();

  // Title crawl style
  fill(C_YELLOW);
  textSize(52);
  textAlign(CENTER);
  text("STAR WARS", CX, H / 3 + 10);

  fill(C_CYAN);
  textSize(18);
  text("THE  ARCADE  GAME", CX, H / 3 + 46);

  stroke(C_BLUE);
  strokeWeight(1.5);
  line(CX - 180, H / 3 + 58, CX + 180, H / 3 + 58);
  strokeWeight(1);

  fill(C_WHITE);
  textSize(13);
  text("MOUSE  TO  AIM     CLICK  TO  FIRE", CX, H * 2/3 - 10);

  fill(C_CYAN);
  if ((frameCount / 28) % 2 == 0) {
    textSize(16);
    text("PRESS  SPACE  TO  START", CX, H * 2/3 + 26);
  }

  // Decorative TIE fighters
  stroke(C_RED);
  strokeWeight(1.5);
  tieIcon(CX - 170, H / 2 + 20, 38);
  tieIcon(CX + 170, H / 2 + 20, 38);
  strokeWeight(1);

  fill(C_DIM);
  textSize(10);
  text("INSPIRED BY ATARI 1983", CX, H - 14);
}

void tieIcon(float x, float y, float s) {
  noFill();
  ellipse(x, y, s * 0.45, s * 0.45);
  hexPanel(x - s * 0.78, y, s * 0.38);
  hexPanel(x + s * 0.78, y, s * 0.38);
  line(x - s * 0.22, y, x - s * 0.38, y);
  line(x + s * 0.22, y, x + s * 0.38, y);
}

void hexPanel(float cx, float cy, float r) {
  beginShape();
  for (int i = 0; i < 6; i++) {
    float a = TWO_PI / 6 * i;
    vertex(cx + cos(a) * r, cy + sin(a) * r * 1.25);
  }
  endShape(CLOSE);
}

// ============================================================
// PHASE: SPACE
// ============================================================
void initSpace() {
  ties.clear(); lasers.clear(); eLasers.clear(); booms.clear();
  wave = 0;
  initStars();
  spawnTieWave();
}

void spawnTieWave() {
  wave++;
  int n = 3 + wave * 2;
  for (int i = 0; i < n; i++) {
    ties.add(new TieFighter(
      random(-700, 700),
      random(-350, 350),
      random(1600, 3200 + wave * 300),
      false));
  }
}

void updateSpace() {
  scrollStars(4);

  for (int i = ties.size() - 1; i >= 0; i--) {
    TieFighter t = ties.get(i);
    t.update(0);
    if (t.z < -60) {
      ties.remove(i);
      hitShield();
    }
  }

  updateLasers(lasers, ties);
  updateEnemyLasers();
  updateBooms();

  if (ties.isEmpty() && booms.isEmpty()) {
    if (wave >= 3) { phase = PHASE_SURFACE; startSurface(); }
    else            spawnTieWave();
  }
}

void drawSpace() {
  drawStars();
  for (TieFighter t : ties) t.draw(t.x, t.y, t.z);
  drawLasers();

  fill(C_CYAN);
  textSize(12);
  textAlign(CENTER);
  text("WAVE  " + wave + "  OF  3       FIGHTERS: " + ties.size(), CX, 46);
}

// ============================================================
// PHASE: DEATH STAR SURFACE
// ============================================================
void startSurface() {
  surfZ = 0;
  towers.clear(); lasers.clear(); eLasers.clear(); booms.clear();
  for (int i = 0; i < 22; i++) {
    towers.add(new Tower(
      random(-480, 480),
      random(600, 3000.0 + i * 350)));
  }
}

void updateSurface() {
  surfZ += 4.5;

  for (int i = towers.size() - 1; i >= 0; i--) {
    Tower t = towers.get(i);
    float rz = t.wz - surfZ;
    if (rz < -60) { towers.remove(i); continue; }
    if (!t.dead && rz > 80 && rz < 700 && frameCount % 55 == i % 55) {
      float dx = (random(-60, 60) - t.wx) / rz;
      float dy = (random(-60, 60) - (-80)) / rz;
      eLasers.add(new Laser(t.wx, -80, rz + 40, dx * 6, dy * 6, -14, true));
    }
  }

  // player lasers vs towers
  for (int i = lasers.size() - 1; i >= 0; i--) {
    Laser l = lasers.get(i);
    l.step();
    if (l.done()) { lasers.remove(i); continue; }
    boolean hit = false;
    for (int j = towers.size() - 1; j >= 0; j--) {
      Tower t = towers.get(j);
      if (t.dead) continue;
      float rz = t.wz - surfZ;
      if (l.near(t.wx, -80, rz, 42)) {
        t.dead = true;
        booms.add(new Boom(t.wx, -80, rz));
        lasers.remove(i);
        score += 150;
        hit = true; break;
      }
    }
    if (hit) continue;
  }

  updateEnemyLasers();
  updateBooms();

  if (towers.isEmpty()) { phase = PHASE_TRENCH; initTrench(); }
}

void drawSurface() {
  // Receding grid (Death Star surface)
  stroke(C_BLUE);
  strokeWeight(1);
  float gs = 90;
  float off = surfZ % gs;

  for (float gz = off; gz < 2500; gz += gs) {
    float sc = FOCAL / (gz + 1);
    float floorY = CY + 100 * sc;
    if (floorY > H + 10) continue;
    float lx = CX + (-550) * sc, rx = CX + 550 * sc;
    stroke(map(gz, 0, 2500, 180, 20), map(gz, 0, 2500, 220, 60), 255, 200);
    line(max(0.0, lx), floorY, min((float)W, rx), floorY);
  }
  for (float gx = -550; gx <= 550; gx += gs) {
    float sc1 = FOCAL / 120, sc2 = FOCAL / 2400;
    float y1 = CY + 100 * sc1, y2 = CY + 100 * sc2;
    if (y2 >= H) y2 = H;
    stroke(C_DIM);
    line(CX + gx * sc1, min(y1, (float)H), CX + gx * sc2, max(y2, (float)CY));
  }

  // Horizon strip
  stroke(C_BLUE);
  line(0, CY, W, CY);

  for (Tower t : towers) {
    float rz = t.wz - surfZ;
    if (!t.dead && rz > 0 && rz < 2500) t.draw(rz);
  }

  drawLasers();

  fill(C_CYAN);
  textSize(12);
  textAlign(CENTER);
  text("DEATH  STAR  SURFACE", CX, 46);
}

// ============================================================
// PHASE: TRENCH RUN
// ============================================================
void initTrench() {
  trenchZ = 0;
  trenchObjs.clear(); lasers.clear(); eLasers.clear();
  ties.clear(); booms.clear();

  // Gun emplacements and barriers
  for (int i = 0; i < 28; i++) {
    int t = (int)random(3);
    float side = (random(1) > 0.5) ? -1 : 1;
    float ox = (t == 1) ? random(-TW * 0.5, TW * 0.5) : side * TW;
    float oy = (t == 1) ? random(-TH * 0.2, TH * 0.6) : random(-TH * 0.7, TH * 0.7);
    trenchObjs.add(new TrenchObj(ox, oy, 900 + i * 320, t));
  }

  // TIE fighters lurking in trench
  for (int i = 0; i < 6; i++) {
    ties.add(new TieFighter(
      random(-TW * 0.5, TW * 0.5),
      random(-TH * 0.4, TH * 0.4),
      1400 + i * 600,
      true));
  }

  // THE exhaust port
  trenchObjs.add(new TrenchObj(0, TH * 0.52, 9800, 99));
}

void updateTrench() {
  trenchZ += 3.8;

  // Trench objects
  for (int i = trenchObjs.size() - 1; i >= 0; i--) {
    TrenchObj o = trenchObjs.get(i);
    float rz = o.wz - trenchZ;
    if (rz < -60) { trenchObjs.remove(i); continue; }
    if (!o.dead && rz > 80 && rz < 550 && frameCount % 48 == i % 48) {
      eLasers.add(new Laser(o.wx, o.wy, rz + 30,
        (random(-50, 50) - o.wx) / rz * 4,
        (random(-50, 50) - o.wy) / rz * 4,
        -14, true));
    }
  }

  // TIE fighters
  for (int i = ties.size() - 1; i >= 0; i--) {
    TieFighter t = ties.get(i);
    t.update(trenchZ);
    float rz = t.z - trenchZ;
    if (rz < -80) ties.remove(i);
  }

  // Player lasers
  laserLoop:
  for (int i = lasers.size() - 1; i >= 0; i--) {
    Laser l = lasers.get(i);
    l.step();
    if (l.done()) { lasers.remove(i); continue; }

    // vs trench objects
    for (int j = trenchObjs.size() - 1; j >= 0; j--) {
      TrenchObj o = trenchObjs.get(j);
      float rz = o.wz - trenchZ;
      if (o.dead || rz <= 0) continue;
      if (l.near(o.wx, o.wy, rz, 38)) {
        if (o.type == 99) {
          booms.add(new Boom(o.wx, o.wy, rz));
          o.dead = true;
          score += 10000;
          phase = PHASE_WIN;
          phaseTimer = 0;
          lasers.remove(i);
          return;
        }
        o.dead = true;
        booms.add(new Boom(o.wx, o.wy, rz));
        score += 200;
        lasers.remove(i);
        continue laserLoop;
      }
    }

    // vs TIE fighters
    for (int j = ties.size() - 1; j >= 0; j--) {
      TieFighter t = ties.get(j);
      float rz = t.z - trenchZ;
      if (rz <= 0) continue;
      if (l.near(t.x, t.y, rz, 52)) {
        booms.add(new Boom(t.x, t.y, rz));
        ties.remove(j);
        score += 100;
        lasers.remove(i);
        continue laserLoop;
      }
    }
  }

  updateEnemyLasers();
  updateBooms();
}

void drawTrench() {
  // Trench tunnel walls drawn as receding quads / grid lines
  int slices = 32;
  float maxZ  = 2200;

  for (int s = slices; s >= 1; s--) {
    float z1 = maxZ * s / slices;
    float z2 = maxZ * (s-1) / slices;
    if (z1 <= 0 || z2 <= 0) continue;

    float alpha = map(z1, 0, maxZ, 255, 18);
    color wc = color(0, (int)(160 * alpha/255), (int)(255 * alpha/255));
    stroke(wc);
    strokeWeight(1);

    // floor  (bottom of trench)
    line3(-TW, -TH, z1,  TW, -TH, z1);
    line3(-TW, -TH, z1, -TW, -TH, z2);
    line3( TW, -TH, z1,  TW, -TH, z2);

    // left wall
    line3(-TW, -TH, z1, -TW, TH, z1);
    line3(-TW,  TH, z1, -TW, TH, z2);

    // right wall
    line3( TW, -TH, z1,  TW, TH, z1);
    line3( TW,  TH, z1,  TW, TH, z2);

    // ceiling (top rim)
    line3(-TW, TH, z1,  TW, TH, z1);
    line3(-TW, TH, z1, -TW, TH, z2);
    line3( TW, TH, z1,  TW, TH, z2);
  }

  // Trench objects
  for (TrenchObj o : trenchObjs) {
    float rz = o.wz - trenchZ;
    if (!o.dead && rz > 0 && rz < 2200) o.draw(rz);
  }

  // TIE fighters
  for (TieFighter t : ties) {
    float rz = t.z - trenchZ;
    if (rz > 0 && rz < 2200) t.draw(t.x, t.y, rz);
  }

  drawLasers();

  float dist = max(0, 9800 - trenchZ);
  fill(C_CYAN);
  textSize(12);
  textAlign(CENTER);
  text("TRENCH  RUN       TARGET  " + nf((int)dist, 4) + "m", CX, 46);

  if (dist < 600) {
    fill(C_YELLOW);
    textSize(15);
    text("USE  THE  FORCE,  LUKE!", CX, 68);
  }
}

// ============================================================
// PHASE: WIN
// ============================================================
void updateWin() {
  if (phaseTimer % 8 == 0)
    booms.add(new Boom(random(-300, 300), random(-150, 150), random(60, 500)));
  updateBooms();
  if (phaseTimer > 320) { phase = PHASE_TITLE; score = 0; lives = 3; shields = 3; }
}

void drawWin() {
  for (Boom b : booms) b.draw();
  fill(C_YELLOW);
  textSize(38);
  textAlign(CENTER);
  text("GREAT SHOT, KID!", CX, CY - 60);
  fill(C_WHITE);
  textSize(20);
  text("THAT WAS ONE IN A MILLION!", CX, CY - 14);
  fill(C_CYAN);
  textSize(16);
  text("SCORE:  " + nf(score, 6), CX, CY + 36);
  fill(C_GREEN);
  textSize(12);
  text("YOU HAVE SAVED THE REBELLION!", CX, CY + 68);
}

// ============================================================
// GAME OVER
// ============================================================
void drawGameOver() {
  drawStars();
  fill(C_RED);
  textSize(50);
  textAlign(CENTER);
  text("GAME  OVER", CX, CY - 40);
  fill(C_WHITE);
  textSize(20);
  text("FINAL SCORE:  " + nf(score, 6), CX, CY + 20);
  fill(C_CYAN);
  textSize(14);
  if ((frameCount / 28) % 2 == 0)
    text("PRESS  SPACE  TO  PLAY  AGAIN", CX, CY + 68);
}

// ============================================================
// SHARED UPDATE HELPERS
// ============================================================
void updateLasers(ArrayList<Laser> ls, ArrayList<TieFighter> enemies) {
  for (int i = ls.size() - 1; i >= 0; i--) {
    Laser l = ls.get(i);
    l.step();
    if (l.done()) { ls.remove(i); continue; }
    if (enemies != null) {
      for (int j = enemies.size() - 1; j >= 0; j--) {
        TieFighter t = enemies.get(j);
        if (l.near(t.x, t.y, t.z, 58)) {
          booms.add(new Boom(t.x, t.y, t.z));
          enemies.remove(j);
          ls.remove(i);
          score += 100;
          break;
        }
      }
    }
  }
}

void updateEnemyLasers() {
  for (int i = eLasers.size() - 1; i >= 0; i--) {
    Laser l = eLasers.get(i);
    l.step();
    if (l.done()) { eLasers.remove(i); continue; }
    // hit player if laser reaches near camera
    if (l.z < 110 && dist(l.sx(), l.sy(), CX, CY) < 72) {
      hitShield();
      eLasers.remove(i);
    }
  }
}

void updateBooms() {
  for (int i = booms.size() - 1; i >= 0; i--) {
    Boom b = booms.get(i);
    b.tick();
    if (b.dead) booms.remove(i);
  }
}

void hitShield() {
  shields = max(0, shields - 1);
  if (shields <= 0) {
    lives--;
    shields = 3;
    if (lives <= 0) phase = PHASE_GAMEOVER;
  }
}

void drawLasers() {
  for (Laser l : lasers) {
    stroke(C_YELLOW); strokeWeight(2.5); l.draw();
  }
  for (Laser l : eLasers) {
    stroke(C_RED); strokeWeight(2); l.draw();
  }
  for (Boom b : booms) b.draw();
  strokeWeight(1);
}

// ============================================================
// INPUT
// ============================================================
void keyPressed() {
  if (key == ' ') {
    if (phase == PHASE_TITLE || phase == PHASE_GAMEOVER) {
      score = 0; lives = 3; shields = 3;
      phase = PHASE_SPACE;
      initSpace();
    }
  }
}

void mousePressed() {
  if (phase == PHASE_TITLE || phase == PHASE_GAMEOVER || phase == PHASE_WIN) return;
  if (shootCD > 0) return;
  shootCD = 9;

  float wx = (crossX - CX) / FOCAL;
  float wy = -(crossY - CY) / FOCAL;
  float spd = 38;

  lasers.add(new Laser(-18, -18, 110, wx*spd, wy*spd, spd, false));
  lasers.add(new Laser( 18, -18, 110, wx*spd, wy*spd, spd, false));

  muzzle = true;
  muzzleT = 5;
}

// ============================================================
// CLASS: Laser
// ============================================================
class Laser {
  float x, y, z, vx, vy, vz;
  boolean enemy;
  int life = 55;

  Laser(float x, float y, float z, float vx, float vy, float vz, boolean enemy) {
    this.x=x; this.y=y; this.z=z;
    this.vx=vx; this.vy=vy; this.vz=vz;
    this.enemy=enemy;
  }

  void step() { x+=vx; y+=vy; z+=vz; life--; }
  boolean done() { return life<=0 || z>5000 || z<-100; }

  void draw() {
    if (z <= 1) return;
    PVector p  = proj(x, y, z);
    PVector p2 = proj(x - vx*3, y - vy*3, z - vz*3);
    if (p2.z > 0) line(p.x, p.y, p2.x, p2.y);
    else           point(p.x, p.y);
  }

  float sx() { return z>1 ? CX + x*FOCAL/z : -9999; }
  float sy() { return z>1 ? CY - y*FOCAL/z : -9999; }

  boolean near(float tx, float ty, float tz, float r) {
    return dist(x, y, z, tx, ty, tz) < r;
  }
}

// ============================================================
// CLASS: TieFighter
// ============================================================
class TieFighter {
  float x, y, z;
  float vx, vy;
  boolean inTrench;
  float shootT;

  TieFighter(float x, float y, float z, boolean inTrench) {
    this.x=x; this.y=y; this.z=z;
    this.inTrench=inTrench;
    vx = random(-0.6, 0.6);
    vy = random(-0.4, 0.4);
    shootT = random(80, 200);
  }

  void update(float camZ) {
    if (!inTrench) {
      z -= 4.5;
      x += (0 - x) * 0.004 + vx;
      y += (0 - y) * 0.004 + vy;
    }
    shootT--;
    if (shootT <= 0) {
      shootT = random(100, 220);
      float rz = inTrench ? (z - camZ) : z;
      if (rz > 80 && rz < 1600) {
        float dx = (random(-40, 40) - x) / rz * 5;
        float dy = (random(-40, 40) - y) / rz * 5;
        eLasers.add(new Laser(x, y, rz, dx, dy, -13, true));
      }
    }
  }

  void draw(float wx, float wy, float wz) {
    if (wz <= 8) return;
    float sc = FOCAL / wz;
    float sx = CX + wx * sc;
    float sy = CY - wy * sc;
    float s  = 32 * sc;

    stroke(C_RED);
    strokeWeight(max(1.0, sc * 1.8));
    noFill();

    ellipse(sx, sy, s * 0.4, s * 0.4);
    hexPanel(sx - s * 0.75, sy, s * 0.36);
    hexPanel(sx + s * 0.75, sy, s * 0.36);
    line(sx - s * 0.2, sy, sx - s * 0.38, sy);
    line(sx + s * 0.2, sy, sx + s * 0.38, sy);

    strokeWeight(1);
  }
}

// ============================================================
// CLASS: Tower (surface phase)
// ============================================================
class Tower {
  float wx, wz;
  boolean dead = false;

  Tower(float wx, float wz) { this.wx=wx; this.wz=wz; }

  void draw(float rz) {
    if (dead) return;
    float sc = FOCAL / rz;
    float sx = CX + wx * sc;
    float base = CY + 100 * sc;  // sits on surface
    float tw = 14 * sc;
    float th = 38 * sc;

    stroke(C_CYAN);
    strokeWeight(max(1.0, sc));
    noFill();
    rect(sx - tw/2, base - th, tw, th);
    ellipse(sx, base - th, tw * 1.6, tw * 0.5);
    line(sx, base - th, sx + tw * 1.2, base - th - 10 * sc);

    strokeWeight(1);
  }
}

// ============================================================
// CLASS: TrenchObj
// ============================================================
class TrenchObj {
  float wx, wy, wz;
  int type;   // 0=gun, 1=barrier, 2=gate, 99=exhaust
  boolean dead = false;

  TrenchObj(float wx, float wy, float wz, int type) {
    this.wx=wx; this.wy=wy; this.wz=wz; this.type=type;
  }

  void draw(float rz) {
    if (dead) return;
    float sc = FOCAL / rz;
    float sx = CX + wx * sc;
    float sy = CY - wy * sc;
    float s  = 18 * sc;

    strokeWeight(max(1.0, sc));
    noFill();

    if (type == 99) {
      // Exhaust port – blinking target square on floor
      stroke(C_YELLOW);
      strokeWeight(2.5);
      rect(sx - s, sy - s * 0.5, s * 2, s);
      rect(sx - s * 0.5, sy - s * 0.25, s, s * 0.5);
      if ((frameCount / 12) % 2 == 0) {
        fill(C_YELLOW);
        ellipse(sx, sy, s * 0.28, s * 0.28);
        noFill();
      }
      fill(C_YELLOW);
      textSize(max(8.0, 11 * sc));
      textAlign(CENTER);
      text("TARGET", sx, sy - s - 4);
      noFill();
    } else if (type == 0) {
      stroke(C_CYAN);
      line(sx, sy, sx, sy - s * 1.4);
      ellipse(sx, sy - s * 1.4, s, s * 0.4);
      line(sx, sy - s * 1.4, sx + s * 0.9, sy - s * 2.0);
    } else if (type == 1) {
      stroke(C_BLUE);
      rect(sx - s, sy - s * 0.5, s * 2, s);
    } else if (type == 2) {
      stroke(C_RED);
      strokeWeight(2);
      PVector L = proj(-TW + 8, wy, rz);
      PVector R = proj( TW - 8, wy, rz);
      line(L.x, L.y, R.x, R.y);
    }

    strokeWeight(1);
  }
}

// ============================================================
// CLASS: Boom (explosion)
// ============================================================
class Boom {
  float x, y, z;
  int life = 38;
  boolean dead = false;
  float[] px = new float[24];
  float[] py = new float[24];
  float[] pvx = new float[24];
  float[] pvy = new float[24];

  Boom(float x, float y, float z) {
    this.x=x; this.y=y; this.z=z;
    for (int i = 0; i < 24; i++) {
      float a = random(TWO_PI);
      float v = random(2, 9);
      pvx[i] = cos(a) * v;
      pvy[i] = sin(a) * v;
    }
  }

  void tick() {
    life--;
    if (life <= 0) dead = true;
    for (int i = 0; i < 24; i++) { px[i]+=pvx[i]; py[i]+=pvy[i]; }
  }

  void draw() {
    if (z <= 1) return;
    float sc = FOCAL / z;
    float sx = CX + x * sc;
    float sy = CY - y * sc;
    float alpha = map(life, 0, 38, 0, 255);

    for (int i = 0; i < 24; i++) {
      float br = (i % 3 == 0) ? 255 : 180;
      stroke(br, br * 0.65, 0, alpha);
      strokeWeight(max(1.0, sc * 1.8));
      point(sx + px[i] * sc * 4.5, sy + py[i] * sc * 4.5);
    }
    noFill();
    stroke(255, 180, 0, alpha * 0.45);
    strokeWeight(1.5);
    float r = map(life, 38, 0, 0, 90) * sc;
    ellipse(sx, sy, r, r);
    strokeWeight(1);
  }
}
