# Debugging Processing Sketches — Lessons Learned

## The Silent Compile Failure

The hardest bug in Processing is one that produces **no output at all**: blank/grey window, completely empty console (not even a `println` at the top of `setup()` appears).

This is a silent Java compile error caused by the Processing preprocessor. There is no error message. The only symptoms are:
- Window opens grey or blank
- Console is completely empty
- Even `println("SETUP START")` at line 1 of `setup()` never runs

## Cause: PApplet Method Name Conflicts

Processing sketches extend `PApplet`. If you define a method with the same name as a `PApplet` method but an **incompatible return type**, the sketch silently fails to compile.

Known dangerous names — **never use these for your own `void` methods**:

| Name | Why it fails |
|------|-------------|
| `initSurface()` | PApplet returns `PSurface` |
| `updateSurface()` | PApplet owns this lifecycle method |
| `startSurface()` | PApplet owns this lifecycle method |
| Any `*Surface()` | PApplet owns all Surface lifecycle methods |

Safe alternatives: rename using the domain — e.g. `beginStar()`, `tickStar()`, `renderStar()`.

Occasionally Processing will show the error explicitly: `"The return type is incompatible with PApplet.initSurface()"`. But more often it just silently fails.

## Binary Search Debugging Strategy

When you have a silent failure, the only reliable strategy is **binary search over the code**:

1. Start with the smallest possible sketch that is confirmed working (e.g. a red circle).
2. Add back code in halves.
3. After each addition, run the sketch.
4. If it breaks, the problem is in the half you just added. Bisect again.
5. Repeat until you isolate the single offending construct.

This is tedious but it works. Keep a "known good" mental checkpoint at each step.

## Other Silent / Hard-to-Debug Issues

### Double literals
In Processing's Java mode, `0.4` is a `double`. Passing it to a `float` parameter is a **compile error** — but sometimes also silent.

**Fix**: always use the `f` suffix on decimal literals in method calls and float expressions:
```java
strokeWeight(1.5f);
scrollStars(1.5f);
random(0.4f, 1.2f);
```
Compound assignments are fine: `float x; x += 0.4;`

### `color()` at global scope
`color()` is a method, not a literal — it cannot be called at global scope (outside any method). Declare color variables globally, initialise them in `setup()`.

```java
// Global:
color C_BG, C_CYAN;

// In setup():
C_BG = color(0);
C_CYAN = color(0, 220, 255);
```

### `new ArrayList<>()` at global scope
ArrayList initialisers with `new` must go in `setup()`, not at global scope.

```java
// Global (declaration only — fine):
ArrayList<Thing> things;

// In setup() (initialisation):
things = new ArrayList<Thing>();
```

### Float for-loop variables
`for (float f = 0; f < 100.0f; f += 2.5f)` can trigger Processing preprocessor bugs. Use an integer loop variable instead:

```java
for (int i = 0; i < 40; i++) {
  float f = i * 2.5f;
  // ...
}
```

### 6-argument `dist()`
`dist(x1,y1,z1,x2,y2,z2)` can cause overload resolution ambiguity. Use manual distance instead:
```java
float dx=ax-bx, dy=ay-by, dz=az-bz;
float d = sqrt(dx*dx + dy*dy + dz*dz);
```

## Confirming Processing Works At All

If you're unsure whether Processing itself is broken vs. your sketch, use this minimal test:

```java
void setup() {
  size(400, 300);
  println("SETUP START");
}
void draw() {
  background(0);
  fill(255, 0, 0);
  ellipse(200, 150, 100, 100);
  if (frameCount == 1) println("DRAW 1");
}
```

If you see the red circle and console output, Processing is fine and the bug is in your code.
