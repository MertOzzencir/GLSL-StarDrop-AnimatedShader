# Procedural Star Shader (GLSL)

A fully procedural shader written in GLSL featuring a rotating hexagonal star with an animated face. Everything is **pure math** — no textures, no sprites, just fragment shader calculations.

![Star Shader](screenshots/star.gif)
*Procedurally generated rotating star with gradient shading and animated face*

## 🎯 What This Does

The shader draws:
1. **6-pointed hexagonal star** with dynamic brightness per face
2. **Smiley face** with eyes, mouth, and highlight
3. **Rotation animation** using trigonometric transforms
4. **Gradient coloring** across star faces

All generated in real-time using fragment shader math.

## 🔧 Core Techniques

### 1. Hexagon Generation

Creates 12 corner points (6 outer, 6 inner) using angle calculations:

```glsl
for(int i = 0; i < 6; i++) {
    float angle = radians(60.0 * i + 30.0);
    vec2 corner = vec2(cos(angle), sin(angle)) * radius;
    
    // Create inner midpoint for star shape
    vec2 midpoint = (corner + nextCorner) * 0.5;
    midpoint += normalize(vec2(0) - midpoint) * radius * 0.1;
}
```

The star shape comes from alternating between outer corners and inward-offset midpoints.

### 2. Per-Face Brightness

Each hexagon face has a different brightness value to create 3D appearance:

```glsl
float brightnessValues[6] = {1.15, 2.0, 1.15, 0.95, 0.65, 0.95};
```

This simulates lighting hitting different angles of the star.

### 3. Triangle Fill Detection

Checks if a pixel is inside each triangular face using **cross product** edge tests:

```glsl
vec2 edge = b - a;
if(dot(vec2(-edge.y, edge.x), uv - a) < 0.0) 
    inTriangle = false;
```

If pixel passes all 3 edge tests → it's inside the triangle.

### 4. Face Rendering

The smiley uses distance fields for circular features:

```glsl
float d = length(uv);                    // Distance from center
float eye1 = length(uv - vec2(0.088, 0.035));  // Left eye
float eye2 = length(uv - vec2(-0.088, 0.035)); // Right eye

// Smooth antialiased edges with smoothstep
col = mix(col, faceColor, smoothstep(0.2, 0.199, d));
col = mix(col, eyeColor, smoothstep(0.065, 0.06, eye1));
```

`smoothstep` creates smooth transitions instead of hard edges.

### 5. Rotation

Entire scene rotates using 2D rotation matrix:

```glsl
float angle = -iTime;
float c = cos(angle);
float s = sin(angle);
uv = vec2(uv.x * c - uv.y * s, 
          uv.x * s + uv.y * c);
```

This rotates UV coordinates before rendering.

## 💡 What I Learned

**Distance Fields**
- `length(uv - point)` gives distance to any point
- `smoothstep` creates antialiased edges
- Multiple distance checks build complex shapes

**Procedural Generation**
- Polar coordinates (angle + radius) generate symmetric shapes
- Cross product tests detect point-in-triangle
- Gradients created by mixing colors based on position

**GLSL Specifics**
- Fragment shaders run per-pixel
- No loops over pixels — math determines color
- Efficient use of `mix()` for layering

## 🛠️ Technical Stack

- **GLSL** (Fragment Shader)
- **ShaderToy** compatible
- Pure procedural rendering

## 🎨 Shader Breakdown

```
Star(uv)
├── Hexagon(uv)     # 6-pointed star geometry
│   ├── Corner generation (trigonometry)
│   ├── Triangle fill detection
│   └── Gradient brightness
└── Face(uv)        # Smiley overlay
    ├── Distance field circle
    ├── Eyes (2 circles)
    ├── Mouth (masked circle)
    └── Highlight
```

## 🔍 Challenges

**Antialiasing**
- Hard edges look pixelated
- Solution: `smoothstep()` for smooth transitions

**Triangle Detection**
- Point-in-polygon is tricky
- Solution: Cross product edge tests

**Performance**
- Nested loops are expensive in shaders
- Solution: Minimize iterations, precalculate when possible

## 🎯 Possible Improvements

- [ ] Add more facial expressions
- [ ] Procedural color variations
- [ ] Pulsing animation
- [ ] Normal maps for 3D lighting

---

**Developer**: Mert Özzencir  
**Learning Focus**: GLSL, procedural rendering, distance fields, fragment shaders
