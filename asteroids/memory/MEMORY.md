# Asteroids Project Memory

## Project
- Classic Asteroids clone in Processing (Java mode)
- Single file: `asteroids.pde`
- Canvas: 900x700

## Architecture
All code in one `.pde` file with these classes:
- `Ship` — player ship with velocity, rotation, thrust, shooting
- `Asteroid` — 3 sizes (size 3=large, 2=medium, 1=small), jagged polygon shape via random offsets
- `Bullet` — lives 55 frames, wraps screen

Global state:
- `ArrayList<Asteroid> asteroids`, `ArrayList<Bullet> bullets`, `Ship ship`
- `score`, `lives` (3), `level`, `gameOver`, `gameStarted`
- `shipInvincible` + `invincibleTimer` (180 frames = 3s blink on respawn)

## Game Mechanics
- Asteroid sizes: radius = size * 22. Large→2 medium, medium→2 small, small→destroyed
- Scoring: 100/200/300 pts for size 3/2/1
- Level up when all asteroids cleared; next level spawns `asteroidCount + level - 1` asteroids
- Initial spawn keeps asteroids 150px away from ship center
- Ship speed capped at 8, friction 0.99, thrust 0.25 per frame
- Shoot cooldown: 10 frames

## Controls
- Arrow keys: rotate left/right, thrust up
- Space: fire
- Enter: start / restart

## Details & Conventions
- `angle = -HALF_PI` means ship points up initially
- Asteroids wrap using `(x + width) % width` pattern
- Flame drawn only when thrusting, blinks every 4 frames
- Ship blinks during invincibility: skip draw when `frameCount % 6 < 3`

## User Preferences
- Wants classic arcade feel
- No noted style preferences yet
