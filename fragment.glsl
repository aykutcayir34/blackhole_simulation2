uniform float uTime;
uniform vec2 uResolution;
uniform vec2 uMouse;
uniform float uSpin;
uniform float uTilt;

varying vec2 vUv;

#define MAX_STEPS 300
#define STEP_SIZE 0.05
#define MAX_DIST 50.0

// Utilities
float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i + vec2(0.0, 0.0)), hash(i + vec2(1.0, 0.0)), f.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p *= 2.0;
        a *= 0.5;
    }
    return v;
}

// Improved Starfield
// Uses a simple procedural approach: grid-based jittered points
vec3 getStarfield(vec3 dir) {
    // Map direction to 2D coords (spherical to plane approx for background)
    vec2 uv = vec2(atan(dir.z, dir.x), dir.y * 2.0);
    uv *= 20.0; // Tiling frequency
    
    vec2 id = floor(uv);
    vec2 f = fract(uv);
    
    float n = hash(id);
    vec3 col = vec3(0.0);
    
    // Very simple stars: if random value > threshold, place a star
    if (n > 0.95) {
        // Star position within cell
        vec2 p = vec2(hash(id * 1.1), hash(id * 2.2)); 
        float d = length(f - p);
        // Star size and brightness
        float brightness = pow(max(0.0, 1.0 - d * 15.0), 3.0);
        col += vec3(brightness);
    }
    
    // Add some nebula/galaxy noise
    float nebula = fbm(dir.xy * 2.0 + vec2(0.1, 0.2));
    col += vec3(0.05, 0.02, 0.1) * nebula;
    
    return col;
}


vec3 getPlanetTexture(vec3 currPos, vec3 planetCenter) {
    // Simple procedural planet texture based on local coordinates
    vec3 localPos = normalize(currPos - planetCenter);
    float n = fbm(vec2(atan(localPos.z, localPos.x), localPos.y) * 4.0);
    // Earth-ish/Blue planet
    return mix(vec3(0.0, 0.2, 0.8), vec3(0.1, 0.6, 0.3), n) * (0.5 + 0.5 * n);
}

// Accretion disk
vec3 getDiskColor(vec2 uv, float r) {
    float n = fbm(vec2(r * 10.0 - uTime * 2.0, atan(uv.y, uv.x) * 5.0 + uTime));
    float doppler = 1.0 + 0.5 * sin(atan(uv.y, uv.x) - 1.0); 
    vec3 col = mix(vec3(1.0, 0.1, 0.05), vec3(1.0, 0.8, 0.5), n);
    return col * n * 2.0 * doppler;
}

void main() {
    vec2 uv = (vUv - 0.5) * 2.0;
    uv.x *= uResolution.x / uResolution.y;

    // Camera
    vec3 camPos = vec3(0.0, 2.0, -10.0);
    float yaw = uMouse.x * 6.28;
    camPos = vec3(10.0 * sin(uTime * 0.1 + yaw), 3.0 + 5.0 * uMouse.y, 10.0 * cos(uTime * 0.1 + yaw));
    
    vec3 target = vec3(0.0, 0.0, 0.0);
    vec3 fwd = normalize(target - camPos);
    vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), fwd));
    vec3 up = cross(fwd, right);
    vec3 rd = normalize(fwd * 1.5 + right * uv.x + up * uv.y);

    vec3 pos = camPos;
    vec3 vel = rd; 
    
    vec3 col = vec3(0.0);
    float glow = 0.0;
    
    // Planet Setup
    // Planet 1: Orbiting in XZ plane
    float p1Angle = uTime * 0.5;
    vec3 planet1Pos = vec3(8.0 * cos(p1Angle), 0.0, 8.0 * sin(p1Angle));
    float planet1Radius = 0.5;

    // Planet 2: Vertical orbit
    float p2Angle = uTime * 0.3 + 1.5;
    vec3 planet2Pos = vec3(0.0, 7.0 * sin(p2Angle), 7.0 * cos(p2Angle));
    float planet2Radius = 0.4;
    
    bool hitObj = false;

    // Ray marching loop with gravity bending
    for(int i = 0; i < MAX_STEPS; i++) {
        float r = length(pos);
        
        // Event Horizon
        float rh = 1.0 + sqrt(1.0 - uSpin * uSpin);
        if (r < rh) {
            col = vec3(0.0); // Black hole
            hitObj = true;
            break;
        }

        // Check Planet Intersections
        if (distance(pos, planet1Pos) < planet1Radius) {
            col = getPlanetTexture(pos, planet1Pos);
            // Simple lighting
            vec3 lightDir = normalize(pos - vec3(0.0)); // Light from center (accretion disk)
            vec3 normal = normalize(pos - planet1Pos);
            float diffuse = max(dot(normal, lightDir), 0.1);
            col *= diffuse;
            hitObj = true;
            break;
        }
        
         if (distance(pos, planet2Pos) < planet2Radius) {
             // Red planet
            col = vec3(0.8, 0.2, 0.1) * fbm(pos.xy * 10.0); 
            hitObj = true;
            break;
        }

        if (r > MAX_DIST) {
            col = getStarfield(normalize(vel));
            hitObj = true;
            break;
        }

        // Accretion Disk
        float diskDist = abs(pos.y);
        if (diskDist < 0.1 && r > rh * 1.5 && r < 7.0) {
            float alpha = 0.15;
            vec3 dCol = getDiskColor(pos.xz, r);
            col += dCol * alpha;
            glow += 1.0; // Add to glow
            // If disk is very dense, we might stop, but let's allow transparency
            // if(col.r > 1.0) break;
        }

        // Gravity Bending
        vec3 acc = -1.5 * pos / (r * r * r); 
        vec3 crossSpin = cross(vec3(0.0, 1.0, 0.0), pos);
        acc += uSpin * crossSpin / (r * r * r * r) * 2.0; 

        vel += acc * STEP_SIZE;
        pos += vel * STEP_SIZE;
    }
    
    // Add global glow from accretion disk interaction
    col += vec3(1.0, 0.6, 0.3) * glow * 0.02;

    // Tone mapping
    col = col / (col + vec3(1.0));
    col = pow(col, vec3(0.4545)); 

    gl_FragColor = vec4(col, 1.0);
}
