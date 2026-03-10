final int PHASE_TITLE=0, PHASE_SPACE=1, PHASE_SURFACE=2, PHASE_TRENCH=3, PHASE_WIN=4, PHASE_GAMEOVER=5;
color C_BG, C_BLUE, C_CYAN, C_RED, C_YELLOW, C_GREEN, C_WHITE, C_DIM;
int W, H, CX, CY;
float FOCAL=420.0f;
int phase=0, score=0, lives=3, shields=3, wave=0, phaseTimer=0;
float crossX=0.0f, crossY=0.0f;
int shootCD=0; boolean muzzle=false; int muzzleT=0;
ArrayList<Laser> lasers, eLasers;
ArrayList<TieFighter> ties;
ArrayList<Tower> towers;
ArrayList<TrenchObj> trenchObjs;
ArrayList<Boom> booms;
float[] sX=new float[300], sY=new float[300], sZ=new float[300];
float surfZ=0.0f, trenchZ=0.0f, camX=0.0f, camY=0.0f;
final float TW=240.0f, TH=160.0f;

void setup() {
  size(800,600);
  W=width; H=height; CX=W/2; CY=H/2; crossX=CX; crossY=CY;
  C_BG=color(0); C_BLUE=color(0,140,255); C_CYAN=color(0,220,255);
  C_RED=color(255,50,50); C_YELLOW=color(255,220,0);
  C_GREEN=color(0,255,100); C_WHITE=color(255); C_DIM=color(0,80,160);
  lasers=new ArrayList<Laser>(); eLasers=new ArrayList<Laser>();
  ties=new ArrayList<TieFighter>(); towers=new ArrayList<Tower>();
  trenchObjs=new ArrayList<TrenchObj>(); booms=new ArrayList<Boom>();
  initStars();
}

void draw() {
  background(C_BG); crossX=mouseX; crossY=mouseY;
  if (phase==PHASE_TITLE) drawTitle();
  else if (phase==PHASE_SPACE) { updateSpace(); drawSpace(); }
  else if (phase==PHASE_SURFACE) { tickStar(); renderStar(); }
  else if (phase==PHASE_TRENCH) { tickTrench(); renderTrench(); }
  else if (phase==PHASE_WIN) { tickWin(); renderWin(); }
  else if (phase==PHASE_GAMEOVER) renderGameOver();
  if (phase!=PHASE_TITLE) drawHUD();
  drawCrosshair();
  if (shootCD>0) shootCD--;
  phaseTimer++;
}

PVector proj(float wx,float wy,float wz) {
  if (wz<=1.0f) return new PVector(-9999.0f,-9999.0f,-1.0f);
  float sc=FOCAL/wz; return new PVector(CX+wx*sc,CY-wy*sc,sc);
}
void initStars() {
  for (int i=0;i<300;i++){sX[i]=random(-2000.0f,2000.0f);sY[i]=random(-1500.0f,1500.0f);sZ[i]=random(50.0f,2000.0f);}
}
void scrollStars(float spd) {
  for (int i=0;i<300;i++){sZ[i]-=spd;if(sZ[i]<=0.0f){sX[i]=random(-2000.0f,2000.0f);sY[i]=random(-1500.0f,1500.0f);sZ[i]=2000.0f;}}
}
void drawStars() {
  strokeWeight(1.5f);
  for (int i=0;i<300;i++){
    if(sZ[i]<=0.0f)continue;
    PVector p=proj(sX[i],sY[i],sZ[i]);if(p.z<0.0f)continue;
    stroke(map(sZ[i],0.0f,2000.0f,255.0f,40.0f));point(p.x,p.y);
  }
}
void drawTitle() {
  scrollStars(1.5f);drawStars();
  fill(C_YELLOW);textSize(52);textAlign(CENTER);text("STAR WARS",CX,H/3+10);
  fill(C_CYAN);textSize(18);text("THE  ARCADE  GAME",CX,H/3+46);
  stroke(C_BLUE);strokeWeight(1.5f);line(CX-180,H/3+58,CX+180,H/3+58);strokeWeight(1);
  fill(C_WHITE);textSize(13);text("MOUSE TO AIM     CLICK TO FIRE",CX,H*2/3-10);
  if((frameCount/28)%2==0){fill(C_CYAN);textSize(16);text("PRESS  SPACE  TO  START",CX,H*2/3+26);}
  stroke(C_RED);strokeWeight(1.5f);tieIcon(CX-170,H/2+20,38.0f);tieIcon(CX+170,H/2+20,38.0f);strokeWeight(1);
  fill(C_DIM);textSize(10);text("INSPIRED BY ATARI 1983",CX,H-14);
}
void tieIcon(float x,float y,float s) {
  noFill();ellipse(x,y,s*0.45f,s*0.45f);
  hexPanel(x-s*0.78f,y,s*0.38f);hexPanel(x+s*0.78f,y,s*0.38f);
  line(x-s*0.22f,y,x-s*0.38f,y);line(x+s*0.22f,y,x+s*0.38f,y);
}
void hexPanel(float cx,float cy,float r) {
  beginShape();
  for (int i=0;i<6;i++){float a=TWO_PI/6.0f*i;vertex(cx+cos(a)*r,cy+sin(a)*r*1.25f);}
  endShape(CLOSE);
}
void drawCrosshair() {
  stroke(C_GREEN);strokeWeight(1.5f);float cs=22.0f,cg=6.0f;
  line(crossX-cs,crossY-cs,crossX-cg,crossY-cs);line(crossX-cs,crossY-cs,crossX-cs,crossY-cg);
  line(crossX+cg,crossY-cs,crossX+cs,crossY-cs);line(crossX+cs,crossY-cs,crossX+cs,crossY-cg);
  line(crossX-cs,crossY+cg,crossX-cs,crossY+cs);line(crossX-cs,crossY+cs,crossX-cg,crossY+cs);
  line(crossX+cs,crossY+cg,crossX+cs,crossY+cs);line(crossX+cg,crossY+cs,crossX+cs,crossY+cs);
  strokeWeight(2.5f);point(crossX,crossY);strokeWeight(1);
  if(muzzle){noFill();stroke(C_YELLOW);strokeWeight(2);float msz=28.0f+muzzleT*4.0f;ellipse(crossX,crossY,msz,msz);muzzleT--;if(muzzleT<=0)muzzle=false;strokeWeight(1);}
}
void drawHUD() {
  noStroke();fill(C_CYAN);textSize(14);textAlign(LEFT);
  text("SCORE "+nf(score,6),10,22);textAlign(RIGHT);text("HI "+nf(max(score,15000),6),W-10,22);
  textAlign(LEFT);textSize(12);text("LIVES",10,H-12);
  for (int i=0;i<lives;i++){stroke(C_CYAN);strokeWeight(1);float x=68+i*28,y=H-18;line(x,y,x+12,y);line(x+4,y-6,x+8,y+6);line(x+4,y+6,x+8,y-6);}
  textAlign(RIGHT);text("SHIELDS",W-10,H-12);
  for (int i=0;i<shields;i++){stroke(i<2?C_GREEN:C_YELLOW);strokeWeight(1.5f);noFill();rect(W-26-i*20,H-26,16,14);}
  strokeWeight(1);
}

void initSpace() {
  ties=new ArrayList<TieFighter>();lasers=new ArrayList<Laser>();
  eLasers=new ArrayList<Laser>();booms=new ArrayList<Boom>();
  wave=0;camX=0.0f;camY=0.0f;initStars();spawnTieWave();
}
void spawnTieWave() {
  wave++;
  for (int i=0;i<3+wave*2;i++)
    ties.add(new TieFighter(random(-700.0f,700.0f),random(-350.0f,350.0f),random(1600.0f,3200.0f+wave*300.0f),false));
}
void updateSpace() {
  applyFlight(5.0f,0.0f,0.0f);scrollStars(4.0f);
  for (int i=ties.size()-1;i>=0;i--){TieFighter t=ties.get(i);t.update(0.0f);if(t.tz<-60.0f){ties.remove(i);hitShield();}}
  updateLasers();updateBooms();
  if(ties.isEmpty()&&booms.isEmpty()){if(wave>=3){phase=PHASE_SURFACE;beginStar();}else spawnTieWave();}
}
void drawSpace() {
  drawStars();
  for (int i=0;i<ties.size();i++){TieFighter t=ties.get(i);t.draw(t.tx,t.ty,t.tz);}
  drawLasers();
  fill(C_CYAN);textSize(12);textAlign(CENTER);text("WAVE  "+wave+"  OF  3       FIGHTERS: "+ties.size(),CX,46);
}

void beginStar() {
  surfZ=0.0f;camX=0.0f;camY=0.0f;towers=new ArrayList<Tower>();
  lasers=new ArrayList<Laser>();eLasers=new ArrayList<Laser>();booms=new ArrayList<Boom>();
  for(int i=0;i<22;i++) towers.add(new Tower(random(-420.0f,420.0f),600.0f+i*350.0f+random(-80.0f,80.0f)));
  initStars();
}
void tickStar() {
  applyFlight(3.5f,0.0f,0.0f);float spd=6.0f; surfZ+=spd; scrollStars(spd*0.4f);
  for(int i=towers.size()-1;i>=0;i--){
    Tower t=towers.get(i); float rz=t.wz-surfZ;
    if(rz<-200.0f){towers.remove(i);continue;}
    if(!t.dead&&rz>60.0f&&rz<900.0f){
      t.shootT--;
      if(t.shootT<=0){t.shootT=(int)random(70,160);
        float dx=(random(-30.0f,30.0f)-t.wx)/rz*5.0f,dy=(50.0f)/rz*5.0f;
        eLasers.add(new Laser(t.wx,-80.0f,rz,dx,dy,-14.0f,true));
      }
    }
  }
  updateLasers();updateBooms();
  if(surfZ>8000.0f){phase=PHASE_TRENCH;initTrench();}
}
void renderStar() {
  drawStars();
  float sy=-120.0f; stroke(C_DIM); strokeWeight(1.0f);
  for(int xi=-4;xi<=4;xi++){float wx2=xi*120.0f-camX;PVector n=proj(wx2,sy-camY,50.0f),f=proj(wx2,sy-camY,1400.0f);if(n.z>0.0f&&f.z>0.0f)line(n.x,n.y,f.x,f.y);}
  float gs=180.0f,so=gs-(surfZ%gs);
  for(int gi=0;gi<12;gi++){float gz=so+gi*gs;if(gz>20.0f&&gz<1400.0f){PVector l=proj(-480.0f,sy,gz),r=proj(480.0f,sy,gz);if(l.z>0.0f&&r.z>0.0f)line(l.x,l.y,r.x,r.y);}}
  for(int i=0;i<towers.size();i++){Tower t=towers.get(i);float rz=t.wz-surfZ;if(!t.dead&&rz>30.0f&&rz<1400.0f)t.draw(rz);}
  drawLasers();
  fill(C_CYAN);textSize(12);textAlign(CENTER);
  int dist=max(0,(int)(8000.0f-surfZ)/100);
  text("DEATH STAR SURFACE       TRENCH: "+dist+" km",CX,46);
}
void initTrench() {
  trenchZ=0.0f;camX=0.0f;camY=0.0f;ties=new ArrayList<TieFighter>();
  lasers=new ArrayList<Laser>();eLasers=new ArrayList<Laser>();booms=new ArrayList<Boom>();
  ties.add(new TieFighter(random(-80.0f,80.0f),random(-20.0f,20.0f),1200.0f,true));
  ties.add(new TieFighter(random(-80.0f,80.0f),random(-20.0f,20.0f),1800.0f,true));
}
void tickTrench() {
  applyFlight(2.5f,TW/2.0f-25.0f,TH/2.0f-20.0f);float spd=7.0f; trenchZ+=spd;
  for(int i=ties.size()-1;i>=0;i--){
    TieFighter t=ties.get(i);t.update(trenchZ);
    float rz=t.tz-trenchZ;if(rz<-60.0f){ties.remove(i);hitShield();}
  }
  if(frameCount%200==0&&ties.size()<3)
    ties.add(new TieFighter(random(-70.0f,70.0f),random(-30.0f,30.0f),trenchZ+random(800.0f,1400.0f),true));
  updateLasers();updateBooms();
}
void renderTrench() {
  float hw=TW/2.0f,hh=TH/2.0f;
  float ps=120.0f,so=ps-(trenchZ%ps);
  stroke(C_DIM);strokeWeight(1.0f);
  for(int gi=0;gi<12;gi++){
    float gz=so+gi*ps;if(gz<10.0f||gz>1200.0f)continue;
    PVector tl=proj(-hw-camX,hh-camY,gz),tr=proj(hw-camX,hh-camY,gz);
    PVector bl=proj(-hw-camX,-hh-camY,gz),br=proj(hw-camX,-hh-camY,gz);
    if(tl.z>0.0f&&tr.z>0.0f){line(tl.x,tl.y,tr.x,tr.y);line(bl.x,bl.y,br.x,br.y);line(tl.x,tl.y,bl.x,bl.y);line(tr.x,tr.y,br.x,br.y);}
  }
  stroke(C_BLUE);strokeWeight(1.5f);
  PVector tln=proj(-hw-camX,hh-camY,50.0f),tlf=proj(-hw-camX,hh-camY,1200.0f);
  PVector trn=proj(hw-camX,hh-camY,50.0f),trf=proj(hw-camX,hh-camY,1200.0f);
  PVector bln=proj(-hw-camX,-hh-camY,50.0f),blf=proj(-hw-camX,-hh-camY,1200.0f);
  PVector brn=proj(hw-camX,-hh-camY,50.0f),brf=proj(hw-camX,-hh-camY,1200.0f);
  line(tln.x,tln.y,tlf.x,tlf.y);line(trn.x,trn.y,trf.x,trf.y);
  line(bln.x,bln.y,blf.x,blf.y);line(brn.x,brn.y,brf.x,brf.y);
  float exhaustRZ=6000.0f-trenchZ;
  if(exhaustRZ>30.0f&&exhaustRZ<1200.0f){
    float sc=FOCAL/exhaustRZ,ex=CX+(-camX)*sc,ey=CY-(-hh-camY)*sc,ep=sc*22.0f;
    stroke(C_RED);strokeWeight(2.0f);noFill();ellipse(ex,ey,ep,ep);
    stroke(C_YELLOW);strokeWeight(1.0f);ellipse(ex,ey,ep*1.5f,ep*1.5f);
    stroke(C_RED);strokeWeight(1.0f);line(ex-ep,ey,ex+ep,ey);line(ex,ey-ep,ex,ey+ep);
  }
  for(int i=0;i<ties.size();i++){TieFighter t=ties.get(i);float rz=t.tz-trenchZ;if(rz>8.0f)t.draw(t.tx,t.ty,rz);}
  drawLasers();
  fill(C_CYAN);textSize(12);textAlign(CENTER);
  int dist2=max(0,(int)(6000.0f-trenchZ)/100);
  text("TRENCH RUN       TARGET: "+dist2+" km",CX,46);
}
void tickWin() { scrollStars(2.0f);updateBooms();if(phaseTimer>360){phase=PHASE_TITLE;} }
void renderWin() {
  drawStars();
  for(int i=0;i<booms.size();i++) booms.get(i).draw();
  fill(C_YELLOW);textSize(46);textAlign(CENTER);text("GREAT SHOT KID!",CX,H/3);
  fill(C_CYAN);textSize(20);text("DEATH STAR DESTROYED",CX,H/3+52);
  fill(C_WHITE);textSize(14);text("SCORE  "+nf(score,6),CX,H/2+20);
  if((frameCount/30)%2==0){fill(C_GREEN);textSize(14);text("PRESS SPACE TO PLAY AGAIN",CX,H*2/3+10);}
}
void renderGameOver() {
  scrollStars(0.5f);drawStars();
  fill(C_RED);textSize(52);textAlign(CENTER);text("GAME  OVER",CX,H/3+20);
  fill(C_CYAN);textSize(14);text("SCORE  "+nf(score,6),CX,H/2);
  if((frameCount/28)%2==0){fill(C_WHITE);textSize(16);text("PRESS SPACE TO TRY AGAIN",CX,H*2/3);}
}

void applyFlight(float spd, float clampX, float clampY) {
  float mx=(crossX-CX)/(float)CX, my=(crossY-CY)/(float)CY;
  float dvx=mx*spd, dvy=-my*spd*0.6f;
  if(clampX>0.0f){float nx=constrain(camX+dvx,-clampX,clampX);dvx=nx-camX;}
  if(clampY>0.0f){float ny=constrain(camY+dvy,-clampY,clampY);dvy=ny-camY;}
  camX+=dvx; camY+=dvy;
  for(int i=0;i<ties.size();i++){TieFighter t=ties.get(i);t.tx-=dvx;t.ty-=dvy;}
  for(int i=0;i<lasers.size();i++){Laser l=lasers.get(i);l.lx-=dvx;l.ly-=dvy;}
  for(int i=0;i<eLasers.size();i++){Laser l=eLasers.get(i);l.lx-=dvx;l.ly-=dvy;}
  for(int i=0;i<booms.size();i++){Boom b=booms.get(i);b.bx-=dvx;b.by-=dvy;}
  for(int i=0;i<towers.size();i++){towers.get(i).wx-=dvx;}
  for(int i=0;i<300;i++){sX[i]-=dvx*0.2f;sY[i]-=dvy*0.2f;}
}

void updateLasers() {
  for (int i=lasers.size()-1;i>=0;i--){
    Laser l=lasers.get(i);l.step();
    if(l.done()){lasers.remove(i);continue;}
    boolean hit=false;
    for (int j=ties.size()-1;j>=0&&!hit;j--){
      TieFighter t=ties.get(j);
      float tz2=t.inTrench?(t.tz-trenchZ):t.tz;
      if(l.near(t.tx,t.ty,tz2,58.0f)){booms.add(new Boom(t.tx,t.ty,tz2));ties.remove(j);lasers.remove(i);score+=100;hit=true;}
    }
    if(!hit&&phase==PHASE_SURFACE){
      for(int j=towers.size()-1;j>=0&&!hit;j--){
        Tower t=towers.get(j);float rz=t.wz-surfZ;
        if(!t.dead&&rz>0.0f&&l.near(t.wx,-80.0f,rz,70.0f)){
          booms.add(new Boom(t.wx,-80.0f,rz));t.dead=true;lasers.remove(i);score+=150;hit=true;
        }
      }
    }
    if(!hit&&phase==PHASE_TRENCH){
      float exRZ=6000.0f-trenchZ;
      if(exRZ>0.0f&&l.near(0.0f,-TH/2.0f,exRZ,45.0f)){
        booms.add(new Boom(0.0f,-TH/2.0f,exRZ));lasers.remove(i);score+=1000;phase=PHASE_WIN;phaseTimer=0;hit=true;
      }
    }
  }
  for (int i=eLasers.size()-1;i>=0;i--){
    Laser l=eLasers.get(i);l.step();
    if(l.done()){eLasers.remove(i);continue;}
    float ddx=l.sx()-CX,ddy=l.sy()-CY;
    if(l.lz<110.0f&&sqrt(ddx*ddx+ddy*ddy)<72.0f){hitShield();eLasers.remove(i);}
  }
}
void updateBooms() {
  for (int i=booms.size()-1;i>=0;i--){Boom b=booms.get(i);b.tick();if(b.dead)booms.remove(i);}
}
void hitShield() {
  shields=max(0,shields-1);if(shields<=0){lives--;shields=3;if(lives<=0)phase=PHASE_GAMEOVER;}
}
void drawLasers() {
  for (int i=0;i<lasers.size();i++){stroke(C_YELLOW);strokeWeight(2.5f);lasers.get(i).draw();}
  for (int i=0;i<eLasers.size();i++){stroke(C_RED);strokeWeight(2);eLasers.get(i).draw();}
  for (int i=0;i<booms.size();i++) booms.get(i).draw();
  strokeWeight(1);
}
void keyPressed() {
  if(key==' '&&(phase==PHASE_TITLE||phase==PHASE_GAMEOVER||phase==PHASE_WIN)){score=0;lives=3;shields=3;phase=PHASE_SPACE;initSpace();}
}
void mousePressed() {
  if(phase==PHASE_TITLE||phase==PHASE_WIN||phase==PHASE_GAMEOVER||shootCD>0) return;
  shootCD=9;
  float wx=(crossX-CX)/FOCAL,wy=-(crossY-CY)/FOCAL,spd=38.0f;
  lasers.add(new Laser(-18.0f,-18.0f,110.0f,wx*spd,wy*spd,spd,false));
  lasers.add(new Laser(18.0f,-18.0f,110.0f,wx*spd,wy*spd,spd,false));
  muzzle=true;muzzleT=5;
}

class Laser {
  float lx,ly,lz,vx,vy,vz;boolean enemy;int life=55;
  Laser(float x,float y,float z,float vx,float vy,float vz,boolean enemy){lx=x;ly=y;lz=z;this.vx=vx;this.vy=vy;this.vz=vz;this.enemy=enemy;}
  void step(){lx+=vx;ly+=vy;lz+=vz;life--;}
  boolean done(){return life<=0||lz>5000.0f||lz<-100.0f;}
  void draw(){
    if(lz<=1.0f)return;
    PVector p=proj(lx,ly,lz),p2=proj(lx-vx*3.0f,ly-vy*3.0f,lz-vz*3.0f);
    if(p2.z>0.0f)line(p.x,p.y,p2.x,p2.y);else point(p.x,p.y);
  }
  float sx(){return lz>1.0f?CX+lx*FOCAL/lz:-9999.0f;}
  float sy(){return lz>1.0f?CY-ly*FOCAL/lz:-9999.0f;}
  boolean near(float tx,float ty,float tz,float r){float dx=lx-tx,dy=ly-ty,dz=lz-tz;return sqrt(dx*dx+dy*dy+dz*dz)<r;}
}
class TieFighter {
  float tx,ty,tz,vx,vy;boolean inTrench;float shootT;
  TieFighter(float x,float y,float z,boolean it){
    tx=x;ty=y;tz=z;inTrench=it;
    vx=random(-0.6f,0.6f);vy=random(-0.4f,0.4f);shootT=random(80.0f,200.0f);
  }
  void update(float camZ){
    if(!inTrench){tz-=4.5f;tx+=(0.0f-tx)*0.004f+vx;ty+=(0.0f-ty)*0.004f+vy;}
    shootT--;
    if(shootT<=0.0f){
      shootT=random(100.0f,220.0f);
      float rz=inTrench?(tz-camZ):tz;
      if(rz>80.0f&&rz<1600.0f){
        float dx=(random(-40.0f,40.0f)-tx)/rz*5.0f,dy=(random(-40.0f,40.0f)-ty)/rz*5.0f;
        eLasers.add(new Laser(tx,ty,rz,dx,dy,-13.0f,true));
      }
    }
  }
  void draw(float wx,float wy,float wz){
    if(wz<=8.0f)return;
    float sc=FOCAL/wz,sx=CX+wx*sc,sy=CY-wy*sc,s=32.0f*sc;
    stroke(C_RED);strokeWeight(max(1.0f,sc*1.8f));noFill();
    ellipse(sx,sy,s*0.4f,s*0.4f);
    hexPanel(sx-s*0.75f,sy,s*0.36f);hexPanel(sx+s*0.75f,sy,s*0.36f);
    line(sx-s*0.2f,sy,sx-s*0.38f,sy);line(sx+s*0.2f,sy,sx+s*0.38f,sy);
    strokeWeight(1);
  }
}
class Tower {
  float wx,wz;boolean dead=false;int shootT;
  Tower(float x,float z){wx=x;wz=z;shootT=(int)random(60,150);}
  void draw(float rz){
    float sc=FOCAL/rz,sx=CX+wx*sc;
    float topY=CY-(-80.0f)*sc,baseY=CY-(-120.0f)*sc;
    float tw=sc*18.0f;
    stroke(C_BLUE);strokeWeight(max(1.0f,sc*1.2f));noFill();
    line(sx-tw,baseY,sx-tw,topY);line(sx+tw,baseY,sx+tw,topY);
    line(sx-tw,topY,sx+tw,topY);line(sx-tw,baseY,sx+tw,baseY);
    stroke(C_CYAN);strokeWeight(max(1.0f,sc*0.8f));
    line(sx,topY,sx,topY-tw*1.2f);
    ellipse(sx,topY-tw*1.2f,tw*0.7f,tw*0.7f);
    strokeWeight(1.0f);
  }
}
class TrenchObj {
  float wx,wy,wz;int type;boolean dead=false;
  TrenchObj(float x,float y,float z,int t){wx=x;wy=y;wz=z;type=t;}
  void draw(float rz){}
}
class Boom {
  float bx,by,bz;boolean dead=false;int life=38;
  float[] px=new float[24],py=new float[24],pvx=new float[24],pvy=new float[24];
  Boom(float x,float y,float z){
    bx=x;by=y;bz=z;
    for(int i=0;i<24;i++){float a=random(TWO_PI),v=random(2.0f,9.0f);pvx[i]=cos(a)*v;pvy[i]=sin(a)*v;}
  }
  void tick(){life--;if(life<=0)dead=true;for(int i=0;i<24;i++){px[i]+=pvx[i];py[i]+=pvy[i];}}
  void draw(){
    if(bz<=1.0f)return;
    float sc=FOCAL/bz,sx=CX+bx*sc,sy=CY-by*sc,alpha=map(life,0,38,0.0f,255.0f);
    for(int i=0;i<24;i++){
      float br=(i%3==0)?255.0f:180.0f;
      stroke(br,br*0.65f,0.0f,alpha);strokeWeight(max(1.0f,sc*1.8f));
      point(sx+px[i]*sc*4.5f,sy+py[i]*sc*4.5f);
    }
    noFill();stroke(255.0f,180.0f,0.0f,alpha*0.45f);strokeWeight(1.5f);
    float er=map(life,38,0,0.0f,90.0f)*sc;ellipse(sx,sy,er,er);strokeWeight(1);
  }
}
