// ============================================================
//  STAR WARS  -  Arcade Recreation (Atari, 1983)
//  Vector wireframe style, first-person perspective
//  Mouse to aim, click to fire, SPACE to start
// ============================================================

final int PHASE_TITLE    = 0;
final int PHASE_SPACE    = 1;
final int PHASE_SURFACE  = 2;
final int PHASE_TRENCH   = 3;
final int PHASE_WIN      = 4;
final int PHASE_GAMEOVER = 5;

color C_BG, C_BLUE, C_CYAN, C_RED, C_YELLOW, C_GREEN, C_WHITE, C_DIM;

int W, H, CX, CY;
float FOCAL = 420.0f;

int phase      = 0;
int score      = 0;
int lives      = 3;
int shields    = 3;
int wave       = 0;
int phaseTimer = 0;

float crossX = 0.0f;
float crossY = 0.0f;
int     shootCD = 0;
boolean muzzle  = false;
int     muzzleT = 0;

ArrayList<Laser>      lasers;
ArrayList<Laser>      eLasers;
ArrayList<TieFighter> ties;
ArrayList<Tower>      towers;
ArrayList<TrenchObj>  trenchObjs;
ArrayList<Boom>       booms;

float[] sX = new float[300];
float[] sY = new float[300];
float[] sZ = new float[300];

float surfZ   = 0.0f;
float trenchZ = 0.0f;
final float TW = 240.0f;
final float TH = 160.0f;

// ============================================================
void setup() {
  println("SETUP START");
  size(800, 600);
  println("SIZE DONE");

  W = width; H = height; CX = W/2; CY = H/2;
  crossX = CX; crossY = CY;

  C_BG     = color(0);
  C_BLUE   = color(0, 140, 255);
  C_CYAN   = color(0, 220, 255);
  C_RED    = color(255, 50, 50);
  C_YELLOW = color(255, 220, 0);
  C_GREEN  = color(0, 255, 100);
  C_WHITE  = color(255);
  C_DIM    = color(0, 80, 160);

  lasers     = new ArrayList<Laser>();
  eLasers    = new ArrayList<Laser>();
  ties       = new ArrayList<TieFighter>();
  towers     = new ArrayList<Tower>();
  trenchObjs = new ArrayList<TrenchObj>();
  booms      = new ArrayList<Boom>();

  initStars();
  println("SETUP DONE");
}

// ============================================================
void draw() {
  if (frameCount == 1) println("DRAW 1");
  background(C_BG);
  crossX = mouseX;
  crossY = mouseY;

  if      (phase == PHASE_TITLE)    drawTitle();
  else if (phase == PHASE_SPACE)    { updateSpace();   drawSpace(); }
  else if (phase == PHASE_SURFACE)  { updateSurface(); drawSurface(); }
  else if (phase == PHASE_TRENCH)   { updateTrench();  drawTrench(); }
  else if (phase == PHASE_WIN)      { updateWin();     drawWin(); }
  else if (phase == PHASE_GAMEOVER) drawGameOver();

  if (phase != PHASE_TITLE && phase != PHASE_GAMEOVER) drawHUD();
  drawCrosshair();

  if (shootCD > 0) shootCD--;
  phaseTimer++;
}

// ============================================================
// PROJECTION
// ============================================================
PVector proj(float wx, float wy, float wz) {
  if (wz <= 1.0f) return new PVector(-9999.0f, -9999.0f, -1.0f);
  float sc = FOCAL / wz;
  return new PVector(CX + wx * sc, CY - wy * sc, sc);
}

void line3(float x1, float y1, float z1, float x2, float y2, float z2) {
  if (z1 <= 1.0f || z2 <= 1.0f) return;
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
  text("HI " + nf(max(score, 15000), 6), W - 10, 22);

  textAlign(LEFT);
  textSize(12);
  text("LIVES", 10, H - 12);
  for (int i = 0; i < lives; i++) miniXWing(68 + i * 28, H - 18);

  textAlign(RIGHT);
  text("SHIELDS", W - 10, H - 12);
  for (int i = 0; i < shields; i++) {
    stroke(i < 2 ? C_GREEN : C_YELLOW);
    strokeWeight(1.5f);
    noFill();
    rect(W - 26 - i * 20, H - 26, 16, 14);
  }
  strokeWeight(1);
}

void miniXWing(float x, float y) {
  stroke(C_CYAN); strokeWeight(1);
  line(x, y, x + 12, y);
  line(x + 4, y - 6, x + 8, y + 6);
  line(x + 4, y + 6, x + 8, y - 6);
}

// ============================================================
// CROSSHAIR
// ============================================================
void drawCrosshair() {
  stroke(C_GREEN); strokeWeight(1.5f);
  float s = 22.0f, g = 6.0f;
  line(crossX - s, crossY - s, crossX - g, crossY - s);
  line(crossX - s, crossY - s, crossX - s, crossY - g);
  line(crossX + g, crossY - s, crossX + s, crossY - s);
  line(crossX + s, crossY - s, crossX + s, crossY - g);
  line(crossX - s, crossY + g, crossX - s, crossY + s);
  line(crossX - s, crossY + s, crossX - g, crossY + s);
  line(crossX + s, crossY + g, crossX + s, crossY + s);
  line(crossX + g, crossY + s, crossX + s, crossY + s);
  strokeWeight(2.5f); point(crossX, crossY);
  strokeWeight(1);

  if (muzzle) {
    noFill(); stroke(C_YELLOW); strokeWeight(2);
    float sz = 28.0f + muzzleT * 4.0f;
    ellipse(crossX, crossY, sz, sz);
    muzzleT--;
    if (muzzleT <= 0) muzzle = false;
    strokeWeight(1);
  }
}

// ============================================================
// STARS
// ============================================================
void initStars() {
  for (int i = 0; i < 300; i++) {
    sX[i] = random(-2000.0f, 2000.0f);
    sY[i] = random(-1500.0f, 1500.0f);
    sZ[i] = random(50.0f, 2000.0f);
  }
}

void scrollStars(float spd) {
  for (int i = 0; i < 300; i++) {
    sZ[i] -= spd;
    if (sZ[i] <= 0.0f) {
      sX[i] = random(-2000.0f, 2000.0f);
      sY[i] = random(-1500.0f, 1500.0f);
      sZ[i] = 2000.0f;
    }
  }
}

void drawStars() {
  strokeWeight(1.5f);
  for (int i = 0; i < 300; i++) {
    if (sZ[i] <= 0.0f) continue;
    PVector p = proj(sX[i], sY[i], sZ[i]);
    if (p.z < 0.0f) continue;
    float br = map(sZ[i], 0.0f, 2000.0f, 255.0f, 40.0f);
    stroke(br);
    point(p.x, p.y);
  }
}

// ============================================================
// TITLE
// ============================================================
void drawTitle() {
  scrollStars(1.5f);
  drawStars();

  fill(C_YELLOW); textSize(52); textAlign(CENTER);
  text("STAR WARS", CX, H/3 + 10);

  fill(C_CYAN); textSize(18);
  text("THE  ARCADE  GAME", CX, H/3 + 46);

  stroke(C_BLUE); strokeWeight(1.5f);
  line(CX - 180, H/3 + 58, CX + 180, H/3 + 58);
  strokeWeight(1);

  fill(C_WHITE); textSize(13);
  text("MOUSE TO AIM     CLICK TO FIRE", CX, H*2/3 - 10);

  if ((frameCount / 28) % 2 == 0) {
    fill(C_CYAN); textSize(16);
    text("PRESS  SPACE  TO  START", CX, H*2/3 + 26);
  }

  stroke(C_RED); strokeWeight(1.5f);
  tieIcon(CX - 170, H/2 + 20, 38.0f);
  tieIcon(CX + 170, H/2 + 20, 38.0f);
  strokeWeight(1);

  fill(C_DIM); textSize(10);
  text("INSPIRED BY ATARI 1983", CX, H - 14);
}

void tieIcon(float x, float y, float s) {
  noFill();
  ellipse(x, y, s * 0.45f, s * 0.45f);
  hexPanel(x - s * 0.78f, y, s * 0.38f);
  hexPanel(x + s * 0.78f, y, s * 0.38f);
  line(x - s * 0.22f, y, x - s * 0.38f, y);
  line(x + s * 0.22f, y, x + s * 0.38f, y);
}

void hexPanel(float cx, float cy, float r) {
  beginShape();
  for (int i = 0; i < 6; i++) {
    float a = TWO_PI / 6.0f * i;
    vertex(cx + cos(a) * r, cy + sin(a) * r * 1.25f);
  }
  endShape(CLOSE);
}

// ============================================================
// PHASE: SPACE
// ============================================================
void initSpace() {
  ties       = new ArrayList<TieFighter>();
  lasers     = new ArrayList<Laser>();
  eLasers    = new ArrayList<Laser>();
  booms      = new ArrayList<Boom>();
  wave = 0;
  initStars();
  spawnTieWave();
}

void spawnTieWave() {
  wave++;
  int n = 3 + wave * 2;
  for (int i = 0; i < n; i++) {
    ties.add(new TieFighter(
      random(-700.0f, 700.0f),
      random(-350.0f, 350.0f),
      random(1600.0f, 3200.0f + wave * 300.0f),
      false));
  }
}

void updateSpace() {
  scrollStars(4.0f);
  for (int i = ties.size() - 1; i >= 0; i--) {
    TieFighter t = ties.get(i);
    t.update(0.0f);
    if (t.tz < -60.0f) { ties.remove(i); hitShield(); }
  }
  updatePlayerLasers();
  updateEnemyLasers();
  updateBooms();
  if (ties.isEmpty() && booms.isEmpty()) {
    if (wave >= 3) { phase = PHASE_SURFACE; startSurface(); }
    else            spawnTieWave();
  }
}

void drawSpace() {
  drawStars();
  for (int i = 0; i < ties.size(); i++) {
    TieFighter t = ties.get(i);
    t.draw(t.tx, t.ty, t.tz);
  }
  drawLasers();
  fill(C_CYAN); textSize(12); textAlign(CENTER);
  text("WAVE  " + wave + "  OF  3       FIGHTERS: " + ties.size(), CX, 46);
}

// ============================================================
// PHASE: SURFACE
// ============================================================
void startSurface() {
  surfZ   = 0.0f;
  towers  = new ArrayList<Tower>();
  lasers  = new ArrayList<Laser>();
  eLasers = new ArrayList<Laser>();
  booms   = new ArrayList<Boom>();
  for (int i = 0; i < 22; i++) {
    towers.add(new Tower(random(-480.0f, 480.0f), random(600.0f, 3000.0f + i * 350.0f)));
  }
}

void updateSurface() {
  surfZ += 4.5f;
  for (int i = towers.size() - 1; i >= 0; i--) {
    Tower t = towers.get(i);
    float rz = t.wz - surfZ;
    if (rz < -60.0f) { towers.remove(i); continue; }
    if (!t.dead && rz > 80.0f && rz < 700.0f && frameCount % 55 == i % 55) {
      eLasers.add(new Laser(t.wx, -80.0f, rz + 40.0f,
        (random(-60.0f, 60.0f) - t.wx) / rz * 6.0f,
        (random(-60.0f, 60.0f) + 80.0f) / rz * 6.0f, -14.0f, true));
    }
  }
  for (int i = lasers.size() - 1; i >= 0; i--) {
    Laser l = lasers.get(i);
    l.step();
    if (l.done()) { lasers.remove(i); continue; }
    for (int j = towers.size() - 1; j >= 0; j--) {
      Tower t = towers.get(j);
      if (t.dead) continue;
      float rz = t.wz - surfZ;
      if (l.near(t.wx, -80.0f, rz, 42.0f)) {
        t.dead = true;
        booms.add(new Boom(t.wx, -80.0f, rz));
        lasers.remove(i); score += 150; break;
      }
    }
  }
  updateEnemyLasers();
  updateBooms();
  if (towers.isEmpty()) { phase = PHASE_TRENCH; initTrench(); }
}

void drawSurface() {
  float gs = 90.0f, off = surfZ % gs;
  for (float gz = off; gz < 2500.0f; gz += gs) {
    float sc = FOCAL / (gz + 1.0f);
    float fy = CY + 100.0f * sc;
    if (fy > H + 10) continue;
    float lx = CX + (-550.0f) * sc;
    float rx = CX + 550.0f * sc;
    stroke(map(gz, 0.0f, 2500.0f, 0.0f, 0.0f),
           map(gz, 0.0f, 2500.0f, 160.0f, 20.0f),
           map(gz, 0.0f, 2500.0f, 255.0f, 60.0f));
    strokeWeight(1);
    line(max(0.0f, lx), fy, min((float)W, rx), fy);
  }
  for (float gx = -550.0f; gx <= 550.0f; gx += gs) {
    float sc1 = FOCAL / 120.0f, sc2 = FOCAL / 2400.0f;
    float y1 = CY + 100.0f * sc1, y2 = CY + 100.0f * sc2;
    stroke(C_DIM);
    line(CX + gx * sc1, min(y1, (float)H), CX + gx * sc2, max(y2, (float)CY));
  }
  stroke(C_BLUE); line(0, CY, W, CY);
  for (int i = 0; i < towers.size(); i++) {
    Tower t = towers.get(i);
    float rz = t.wz - surfZ;
    if (!t.dead && rz > 0.0f && rz < 2500.0f) t.draw(rz);
  }
  drawLasers();
  fill(C_CYAN); textSize(12); textAlign(CENTER);
  text("DEATH  STAR  SURFACE", CX, 46);
}

// ============================================================
// PHASE: TRENCH
// ============================================================
void initTrench() {
  trenchZ    = 0.0f;
  trenchObjs = new ArrayList<TrenchObj>();
  lasers     = new ArrayList<Laser>();
  eLasers    = new ArrayList<Laser>();
  ties       = new ArrayList<TieFighter>();
  booms      = new ArrayList<Boom>();
  for (int i = 0; i < 28; i++) {
    int tp = (int)random(3);
    float side = (random(1.0f) > 0.5f) ? -1.0f : 1.0f;
    float ox = (tp == 1) ? random(-TW * 0.5f, TW * 0.5f) : side * TW;
    float oy = (tp == 1) ? random(-TH * 0.2f, TH * 0.6f) : random(-TH * 0.7f, TH * 0.7f);
    trenchObjs.add(new TrenchObj(ox, oy, 900.0f + i * 320.0f, tp));
  }
  for (int i = 0; i < 6; i++) {
    ties.add(new TieFighter(
      random(-TW * 0.5f, TW * 0.5f),
      random(-TH * 0.4f, TH * 0.4f),
      1400.0f + i * 600.0f, true));
  }
  trenchObjs.add(new TrenchObj(0.0f, TH * 0.52f, 9800.0f, 99));
}

void updateTrench() {
  trenchZ += 3.8f;
  for (int i = trenchObjs.size() - 1; i >= 0; i--) {
    TrenchObj o = trenchObjs.get(i);
    float rz = o.wz - trenchZ;
    if (rz < -60.0f) { trenchObjs.remove(i); continue; }
    if (!o.dead && rz > 80.0f && rz < 550.0f && frameCount % 48 == i % 48) {
      eLasers.add(new Laser(o.wx, o.wy, rz + 30.0f,
        (random(-50.0f, 50.0f) - o.wx) / rz * 4.0f,
        (random(-50.0f, 50.0f) - o.wy) / rz * 4.0f, -14.0f, true));
    }
  }
  for (int i = ties.size() - 1; i >= 0; i--) {
    TieFighter t = ties.get(i);
    t.update(trenchZ);
    if (t.tz - trenchZ < -80.0f) ties.remove(i);
  }
  laserLoop:
  for (int i = lasers.size() - 1; i >= 0; i--) {
    Laser l = lasers.get(i);
    l.step();
    if (l.done()) { lasers.remove(i); continue; }
    for (int j = trenchObjs.size() - 1; j >= 0; j--) {
      TrenchObj o = trenchObjs.get(j);
      float rz = o.wz - trenchZ;
      if (o.dead || rz <= 0.0f) continue;
      if (l.near(o.wx, o.wy, rz, 38.0f)) {
        if (o.type == 99) {
          booms.add(new Boom(o.wx, o.wy, rz));
          o.dead = true; score += 10000;
          phase = PHASE_WIN; phaseTimer = 0;
          lasers.remove(i); return;
        }
        o.dead = true;
        booms.add(new Boom(o.wx, o.wy, rz));
        score += 200; lasers.remove(i);
        continue laserLoop;
      }
    }
    for (int j = ties.size() - 1; j >= 0; j--) {
      TieFighter t = ties.get(j);
      float rz = t.tz - trenchZ;
      if (rz <= 0.0f) continue;
      if (l.near(t.tx, t.ty, rz, 52.0f)) {
        booms.add(new Boom(t.tx, t.ty, rz));
        ties.remove(j); score += 100; lasers.remove(i);
        continue laserLoop;
      }
    }
  }
  updateEnemyLasers();
  updateBooms();
}

void drawTrench() {
  int slices = 32;
  float maxZ = 2200.0f;
  for (int s = slices; s >= 1; s--) {
    float z1 = maxZ * s / slices;
    float z2 = maxZ * (s - 1) / slices;
    if (z1 <= 0.0f || z2 <= 0.0f) continue;
    float alpha = map(z1, 0.0f, maxZ, 255.0f, 18.0f);
    stroke(0.0f, 160.0f * alpha / 255.0f, 255.0f * alpha / 255.0f);
    strokeWeight(1);
    line3(-TW, -TH, z1,  TW, -TH, z1);
    line3(-TW, -TH, z1, -TW, -TH, z2);
    line3( TW, -TH, z1,  TW, -TH, z2);
    line3(-TW, -TH, z1, -TW,  TH, z1);
    line3(-TW,  TH, z1, -TW,  TH, z2);
    line3( TW, -TH, z1,  TW,  TH, z1);
    line3( TW,  TH, z1,  TW,  TH, z2);
    line3(-TW,  TH, z1,  TW,  TH, z1);
    line3(-TW,  TH, z1, -TW,  TH, z2);
    line3( TW,  TH, z1,  TW,  TH, z2);
  }
  for (int i = 0; i < trenchObjs.size(); i++) {
    TrenchObj o = trenchObjs.get(i);
    float rz = o.wz - trenchZ;
    if (!o.dead && rz > 0.0f && rz < 2200.0f) o.draw(rz);
  }
  for (int i = 0; i < ties.size(); i++) {
    TieFighter t = ties.get(i);
    float rz = t.tz - trenchZ;
    if (rz > 0.0f && rz < 2200.0f) t.draw(t.tx, t.ty, rz);
  }
  drawLasers();
  float distToTarget = max(0.0f, 9800.0f - trenchZ);
  fill(C_CYAN); textSize(12); textAlign(CENTER);
  text("TRENCH RUN       TARGET " + nf((int)distToTarget, 4) + "m", CX, 46);
  if (distToTarget < 600.0f) { fill(C_YELLOW); textSize(15); text("USE THE FORCE, LUKE!", CX, 68); }
}

// ============================================================
// PHASE: WIN
// ============================================================
void updateWin() {
  if (phaseTimer % 8 == 0)
    booms.add(new Boom(random(-300.0f, 300.0f), random(-150.0f, 150.0f), random(60.0f, 500.0f)));
  updateBooms();
  if (phaseTimer > 320) { phase = PHASE_TITLE; score = 0; lives = 3; shields = 3; }
}

void drawWin() {
  for (int i = 0; i < booms.size(); i++) booms.get(i).draw();
  fill(C_YELLOW); textSize(38); textAlign(CENTER);
  text("GREAT SHOT, KID!", CX, CY - 60);
  fill(C_WHITE); textSize(20);
  text("THAT WAS ONE IN A MILLION!", CX, CY - 14);
  fill(C_CYAN); textSize(16);
  text("SCORE:  " + nf(score, 6), CX, CY + 36);
  fill(C_GREEN); textSize(12);
  text("YOU HAVE SAVED THE REBELLION!", CX, CY + 68);
}

// ============================================================
// GAME OVER
// ============================================================
void drawGameOver() {
  drawStars();
  fill(C_RED); textSize(50); textAlign(CENTER);
  text("GAME  OVER", CX, CY - 40);
  fill(C_WHITE); textSize(20);
  text("FINAL SCORE:  " + nf(score, 6), CX, CY + 20);
  fill(C_CYAN); textSize(14);
  if ((frameCount / 28) % 2 == 0)
    text("PRESS  SPACE  TO  PLAY  AGAIN", CX, CY + 68);
}

// ============================================================
// SHARED HELPERS
// ============================================================
void updatePlayerLasers() {
  for (int i = lasers.size() - 1; i >= 0; i--) {
    Laser l = lasers.get(i);
    l.step();
    if (l.done()) { lasers.remove(i); continue; }
    for (int j = ties.size() - 1; j >= 0; j--) {
      TieFighter t = ties.get(j);
      if (l.near(t.tx, t.ty, t.tz, 58.0f)) {
        booms.add(new Boom(t.tx, t.ty, t.tz));
        ties.remove(j); lasers.remove(i); score += 100; break;
      }
    }
  }
}

void updateEnemyLasers() {
  for (int i = eLasers.size() - 1; i >= 0; i--) {
    Laser l = eLasers.get(i);
    l.step();
    if (l.done()) { eLasers.remove(i); continue; }
    if (l.lz < 110.0f && dist(l.sx(), l.sy(), (float)CX, (float)CY) < 72.0f) {
      hitShield(); eLasers.remove(i);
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
    lives--; shields = 3;
    if (lives <= 0) phase = PHASE_GAMEOVER;
  }
}

void drawLasers() {
  for (int i = 0; i < lasers.size(); i++) {
    stroke(C_YELLOW); strokeWeight(2.5f); lasers.get(i).draw();
  }
  for (int i = 0; i < eLasers.size(); i++) {
    stroke(C_RED); strokeWeight(2); eLasers.get(i).draw();
  }
  for (int i = 0; i < booms.size(); i++) booms.get(i).draw();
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
  float spd = 38.0f;
  lasers.add(new Laser(-18.0f, -18.0f, 110.0f, wx * spd, wy * spd, spd, false));
  lasers.add(new Laser( 18.0f, -18.0f, 110.0f, wx * spd, wy * spd, spd, false));
  muzzle = true; muzzleT = 5;
}

// ============================================================
// CLASS: Laser
// ============================================================
class Laser {
  float lx, ly, lz, vx, vy, vz;
  boolean enemy;
  int life = 55;

  Laser(float x, float y, float z, float vx, float vy, float vz, boolean enemy) {
    this.lx = x; this.ly = y; this.lz = z;
    this.vx = vx; this.vy = vy; this.vz = vz;
    this.enemy = enemy;
  }
  void step() { lx += vx; ly += vy; lz += vz; life--; }
  boolean done() { return life <= 0 || lz > 5000.0f || lz < -100.0f; }
  void draw() {
    if (lz <= 1.0f) return;
    PVector p  = proj(lx, ly, lz);
    PVector p2 = proj(lx - vx * 3.0f, ly - vy * 3.0f, lz - vz * 3.0f);
    if (p2.z > 0.0f) line(p.x, p.y, p2.x, p2.y);
    else              point(p.x, p.y);
  }
  float sx() { return lz > 1.0f ? CX + lx * FOCAL / lz : -9999.0f; }
  float sy() { return lz > 1.0f ? CY - ly * FOCAL / lz : -9999.0f; }
  boolean near(float tx, float ty, float tz, float r) {
    float dx = lx - tx, dy = ly - ty, dz = lz - tz;
    return sqrt(dx*dx + dy*dy + dz*dz) < r;
  }
}

// ============================================================
// CLASS: TieFighter
// ============================================================
class TieFighter {
  float tx, ty, tz, vx, vy;
  boolean inTrench;
  float shootT;

  TieFighter(float x, float y, float z, boolean inTrench) {
    this.tx = x; this.ty = y; this.tz = z;
    this.inTrench = inTrench;
    vx = random(-0.6f, 0.6f); vy = random(-0.4f, 0.4f);
    shootT = random(80.0f, 200.0f);
  }
  void update(float camZ) {
    if (!inTrench) {
      tz -= 4.5f;
      tx += (0.0f - tx) * 0.004f + vx;
      ty += (0.0f - ty) * 0.004f + vy;
    }
    shootT--;
    if (shootT <= 0.0f) {
      shootT = random(100.0f, 220.0f);
      float rz = inTrench ? (tz - camZ) : tz;
      if (rz > 80.0f && rz < 1600.0f) {
        float dx = (random(-40.0f, 40.0f) - tx) / rz * 5.0f;
        float dy = (random(-40.0f, 40.0f) - ty) / rz * 5.0f;
        eLasers.add(new Laser(tx, ty, rz, dx, dy, -13.0f, true));
      }
    }
  }
  void draw(float wx, float wy, float wz) {
    if (wz <= 8.0f) return;
    float sc = FOCAL / wz;
    float sx = CX + wx * sc, sy = CY - wy * sc, s = 32.0f * sc;
    stroke(C_RED); strokeWeight(max(1.0f, sc * 1.8f)); noFill();
    ellipse(sx, sy, s * 0.4f, s * 0.4f);
    hexPanel(sx - s * 0.75f, sy, s * 0.36f);
    hexPanel(sx + s * 0.75f, sy, s * 0.36f);
    line(sx - s * 0.2f, sy, sx - s * 0.38f, sy);
    line(sx + s * 0.2f, sy, sx + s * 0.38f, sy);
    strokeWeight(1);
  }
}

// ============================================================
// CLASS: Tower
// ============================================================
class Tower {
  float wx, wz;
  boolean dead = false;
  Tower(float wx, float wz) { this.wx = wx; this.wz = wz; }
  void draw(float rz) {
    if (dead) return;
    float sc = FOCAL / rz;
    float sx = CX + wx * sc;
    float base = CY + 100.0f * sc;
    float tw = 14.0f * sc, th = 38.0f * sc;
    stroke(C_CYAN); strokeWeight(max(1.0f, sc)); noFill();
    rect(sx - tw / 2.0f, base - th, tw, th);
    ellipse(sx, base - th, tw * 1.6f, tw * 0.5f);
    line(sx, base - th, sx + tw * 1.2f, base - th - 10.0f * sc);
    strokeWeight(1);
  }
}

// ============================================================
// CLASS: TrenchObj
// ============================================================
class TrenchObj {
  float wx, wy, wz;
  int type;
  boolean dead = false;
  TrenchObj(float wx, float wy, float wz, int type) {
    this.wx = wx; this.wy = wy; this.wz = wz; this.type = type;
  }
  void draw(float rz) {
    if (dead) return;
    float sc = FOCAL / rz;
    float sx = CX + wx * sc, sy = CY - wy * sc, s = 18.0f * sc;
    strokeWeight(max(1.0f, sc)); noFill();
    if (type == 99) {
      stroke(C_YELLOW); strokeWeight(2.5f);
      rect(sx - s, sy - s * 0.5f, s * 2.0f, s);
      rect(sx - s * 0.5f, sy - s * 0.25f, s, s * 0.5f);
      if ((frameCount / 12) % 2 == 0) {
        fill(C_YELLOW); ellipse(sx, sy, s * 0.28f, s * 0.28f); noFill();
      }
      fill(C_YELLOW); textSize(max(8.0f, 11.0f * sc)); textAlign(CENTER);
      text("TARGET", sx, sy - s - 4.0f); noFill();
    } else if (type == 0) {
      stroke(C_CYAN);
      line(sx, sy, sx, sy - s * 1.4f);
      ellipse(sx, sy - s * 1.4f, s, s * 0.4f);
      line(sx, sy - s * 1.4f, sx + s * 0.9f, sy - s * 2.0f);
    } else if (type == 1) {
      stroke(C_BLUE); rect(sx - s, sy - s * 0.5f, s * 2.0f, s);
    } else if (type == 2) {
      stroke(C_RED); strokeWeight(2);
      PVector L = proj(-TW + 8.0f, wy, rz);
      PVector R = proj( TW - 8.0f, wy, rz);
      line(L.x, L.y, R.x, R.y);
    }
    strokeWeight(1);
  }
}

// ============================================================
// CLASS: Boom
// ============================================================
class Boom {
  float bx, by, bz;
  int life = 38;
  boolean dead = false;
  float[] px = new float[24];
  float[] py = new float[24];
  float[] pvx = new float[24];
  float[] pvy = new float[24];

  Boom(float x, float y, float z) {
    this.bx = x; this.by = y; this.bz = z;
    for (int i = 0; i < 24; i++) {
      float a = random(TWO_PI);
      float v = random(2.0f, 9.0f);
      pvx[i] = cos(a) * v;
      pvy[i] = sin(a) * v;
    }
  }
  void tick() {
    life--;
    if (life <= 0) dead = true;
    for (int i = 0; i < 24; i++) { px[i] += pvx[i]; py[i] += pvy[i]; }
  }
  void draw() {
    if (bz <= 1.0f) return;
    float sc = FOCAL / bz;
    float sx = CX + bx * sc, sy = CY - by * sc;
    float alpha = map(life, 0, 38, 0.0f, 255.0f);
    for (int i = 0; i < 24; i++) {
      float br = (i % 3 == 0) ? 255.0f : 180.0f;
      stroke(br, br * 0.65f, 0.0f, alpha);
      strokeWeight(max(1.0f, sc * 1.8f));
      point(sx + px[i] * sc * 4.5f, sy + py[i] * sc * 4.5f);
    }
    noFill();
    stroke(255.0f, 180.0f, 0.0f, alpha * 0.45f);
    strokeWeight(1.5f);
    float er = map(life, 38, 0, 0.0f, 90.0f) * sc;
    ellipse(sx, sy, er, er);
    strokeWeight(1);
  }
}
