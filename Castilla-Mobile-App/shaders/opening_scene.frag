// Castilla's opening film (lib/screens/splash/opening_film.dart): Sorsogon Bay
// at sunset, procedural. A scattering sky with sunlit clouds, the mainland's
// wooded hill with a spring and its river, Malawmawan Island, and a sea that
// reflects all of it; uDusk then deepens it all into twilight. Coordinates are
// the film's 360 x 760 design space: uScale and uOffset map the screen onto
// it, as the film's cover fit does, and uZoom pulls the camera back.
#version 460 core

#include <flutter/runtime_effect.glsl>

uniform float uT;
uniform float uA;
uniform float uHor;
uniform float uSunY;
uniform float uSunR;
uniform float uZoom;
uniform float uShore;
uniform float uRiver;
uniform float uScale;
uniform vec2 uOffset;
uniform float uDawn;
uniform float uDusk;

out vec4 fragColor;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3. - 2. * f);
  return mix(mix(hash(i), hash(i + vec2(1., 0.)), f.x), mix(hash(i + vec2(0., 1.)), hash(i + vec2(1., 1.)), f.x), f.y);
}

float fbm(vec2 p) {
  float v = 0., a = .5;
  for (int i = 0; i < 5; i++) {
    v += a * noise(p);
    p = p * 2.03 + vec2(1.7, 9.2);
    a *= .5;
  }
  return v;
}

float fbm1(float x) { return fbm(vec2(x, 3.1)); }

const vec3 ZENITH = vec3(.55, .42, .57);
const vec3 MIST = vec3(.87, .56, .56);
const vec3 PEACH = vec3(.97, .63, .42);
const vec3 HORIZON = vec3(.98, .46, .23);
const vec3 SUNWARM = vec3(1., .56, .26);

vec3 skyBase(vec2 p) {
  float H = uHor;
  float e = (H - p.y) / H;
  vec3 c = e < .2 ? mix(HORIZON, PEACH, e / .2)
         : e < .5 ? mix(PEACH, MIST, (e - .2) / .3)
         : mix(MIST, ZENITH, clamp((e - .5) / .55, 0., 1.4));
  vec2 sun = vec2(180., uSunY);
  float d = length((p - sun) * vec2(1., 1.25));
  float up = clamp((H - uSunY) / 120., 0., 1.);
  c += SUNWARM * (exp(-d / 55.) * .55 + exp(-d / 210.) * .32) * (.6 + .4 * up);
  // Haze sitting on the horizon.
  c = mix(c, vec3(1., .64, .38), exp(-max(H - p.y, 0.) / 26.) * .45);
  return c;
}

vec3 clouds(vec2 p, vec3 c) {
  float H = uHor;
  float h = H - p.y;
  if (h < 8.) return c;
  // Flatter and denser toward the horizon, as a layer seen in perspective.
  float persp = 1. / (.35 + h / 260.);
  vec2 q = vec2(p.x * .0105 * persp + uT * .012, h * .028 * persp * 1.4);
  q += .6 * vec2(fbm(q * 1.3 + 4.), fbm(q * 1.3 + 9.));
  float den = fbm(q * 1.1);
  float band = smoothstep(14., 60., h) * smoothstep(430., 240., h);
  float a = smoothstep(.52, .78, den) * band;
  if (a <= 0.) return c;
  vec2 sun = vec2(180., uSunY);
  vec2 toSun = normalize(sun - p + vec2(0., .001));
  float lit = clamp((den - fbm(q * 1.1 + toSun * .18)) * 6. + .5, 0., 1.);
  float near = exp(-length(p - sun) / 180.);
  vec3 shadow = mix(vec3(.52, .38, .50), vec3(.70, .40, .42), smoothstep(160., 20., h));
  vec3 light = mix(vec3(1., .74, .58), vec3(1., .58, .32), near);
  vec3 cc = mix(shadow, light, lit);
  // Silver lining where thin cloud crosses the sun.
  cc += vec3(1., .72, .42) * near * (1. - smoothstep(.52, .66, den)) * 1.2;
  return mix(c, cc, a * .88);
}

// The mainland, left: a far ridge and a near wooded hill.
float farRidge(float x) {
  return uHor - (62. * smoothstep(260., -40., x) + (fbm1(x * .012) - .5) * 34. + fbm1(x * .05 + 7.) * 7.) - 2.;
}

float nearHill(float x) {
  return uHor - (40. * smoothstep(175., -10., x) + (fbm1(x * .028 + 3.) - .4) * 16. + fbm1(x * .14 + 1.) * 3.5);
}

// Malawmawan Island, right.
float islandTop(float x, float rise) {
  float u = (x - 304.) / 54.;
  if (abs(u) >= 1.) return 1e4;
  float shape = pow(1. - u * u, .55);
  // A soft, uneven canopy: rounded crowns of different sizes.
  float canopy = (fbm1(x * .32 + 4.) - .35) * 5.5 + (noise(vec2(x * .9, 2.)) - .5) * 1.4;
  return uHor - (18. * shape + fbm1(x * .09 + 11.) * 5. * shape + canopy * smoothstep(1., .55, abs(u))) + rise;
}

float segDist(vec2 p, vec2 a, vec2 b, out float t) {
  vec2 pa = p - a, ba = b - a;
  t = clamp(dot(pa, ba) / dot(ba, ba), 0., 1.);
  return length(pa - ba * t);
}

vec3 land(vec2 p, vec3 c, vec3 horizonCol) {
  float H = uHor;
  if (p.y > H + .5) return c;
  float shore = uShore;
  if (shore <= 0.) return c;
  vec3 res = c;

  float yf = farRidge(p.x);
  if (p.y > yf) {
    float g = clamp((p.y - yf) / 40., 0., 1.);
    vec3 ridge = mix(vec3(.44, .36, .42), vec3(.34, .29, .34), g);
    ridge = mix(ridge, horizonCol, .45);
    ridge += SUNWARM * smoothstep(3., 0., p.y - yf) * .12;
    res = mix(res, ridge, shore * smoothstep(0., 1.2, p.y - yf));
  }

  float yn = nearHill(p.x);
  if (p.y > yn) {
    float n = fbm(p * vec2(.16, .22));
    float n2 = noise(p * vec2(.55, .7));
    vec3 hill = mix(vec3(.15, .18, .11), vec3(.37, .38, .21), n * .9 + n2 * .25);
    // Warm light on the sunward crowns.
    hill += SUNWARM * smoothstep(5., 0., p.y - yn) * .22 * smoothstep(-20., 160., p.x);
    hill = mix(hill, horizonCol, .2 + .25 * smoothstep(60., 150., p.x));
    // The spring's river, winding down to the bay.
    float best = 1e4, along = 0.;
    vec2 pts[6];
    pts[0] = vec2(34., 404.); pts[1] = vec2(58., 413.); pts[2] = vec2(46., 421.);
    pts[3] = vec2(84., 428.); pts[4] = vec2(110., 434.); pts[5] = vec2(138., H);
    for (int i = 0; i < 5; i++) {
      float tt;
      float d = segDist(p, pts[i], pts[i + 1], tt);
      if (d < best) { best = d; along = (float(i) + tt) / 5.; }
    }
    if (along <= uRiver) {
      float w = .25 + (p.y - 400.) * .02;
      float r = smoothstep(w + .7, w - .2, best);
      // Trees close over it here and there.
      r *= smoothstep(.38, .55, fbm(p * vec2(.35, .5) + 2.));
      float sh = .8 + .2 * noise(vec2(along * 60. - uT * 6., 0.));
      vec3 water = mix(horizonCol, vec3(.98, .76, .56), .45) * sh;
      hill = mix(hill, water, r * .6);
    }
    res = mix(res, hill, shore * smoothstep(0., 1.2, p.y - yn));
  }

  float rise = 7. * (1. - shore);
  float yi = islandTop(p.x, rise);
  if (p.y > yi && p.y < H + 1.) {
    float n = fbm(p * vec2(.22, .3) + 5.);
    vec3 isl = mix(vec3(.14, .17, .11), vec3(.33, .34, .20), n);
    isl += SUNWARM * smoothstep(4., 0., p.y - yi) * .2 * smoothstep(320., 250., p.x);
    isl = mix(isl, horizonCol, .38);
    float beach = smoothstep(H - 2.2, H - 1.2, p.y) * smoothstep(52., 40., abs(p.x - 304.)) * (.45 + .4 * noise(vec2(p.x * .3, 0.)));
    isl = mix(isl, mix(vec3(.95, .80, .62), horizonCol, .35), beach);
    res = mix(res, isl, shore * smoothstep(0., 1., p.y - yi));
  }
  return res;
}

vec3 above(vec2 p) {
  vec3 c = skyBase(p);
  c = clouds(p, c);
  vec3 hc = skyBase(vec2(p.x, uHor - 2.));
  // The sun's disc, soft-edged, behind nothing but the land.
  float sd = length(p - vec2(180., uSunY)) - uSunR;
  c = mix(c, vec3(1., .98, .92), smoothstep(1.6, -1.6, sd));
  c = land(p, c, hc);
  return c;
}

float hgt(vec2 g, float fade) {
  float t = uT, h = 0.;
  h += sin(dot(g, vec2(.92, .38)) * 2.6 + t * 1.1) * .05;
  h += sin(dot(g, vec2(-.55, .83)) * 3.7 + t * 1.45) * .03;
  h += sin(dot(g, vec2(.2, .98)) * 6.2 - t * 1.9) * .012;
  h += sin(dot(g, vec2(.7, -.71)) * 11. + t * 2.6) * .006;
  h += (noise(g * 1.6 + vec2(t * .3, t * .18)) - .5) * .05;
  h *= fade;
  float age = t - .5;
  if (age > 0. && age < 3.6) {
    float r = length(g - vec2(0., 18.75)), x = r - 7.5 * age;
    h += sin(7. * x) * exp(-pow(x / (1.1 + 1.4 * age), 2.)) * exp(-age * .85) * .1 * smoothstep(0., .4, r);
  }
  return h;
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uOffset) / uScale;
  vec2 C = vec2(180., 380.);
  p = C + (p - C) * uZoom;
  float H = uHor, dy = p.y - H;
  vec3 col;
  if (dy <= 0.) {
    col = above(p);
  } else {
    vec3 hc = skyBase(vec2(p.x, H - 2.));
    vec3 deepStill = mix(mix(hc, vec3(.36, .19, .20), .6), vec3(.15, .07, .09), smoothstep(0., 200., dy));
    col = deepStill;
    if (uA > 0.) {
      float z = 900. / max(dy, .8);
      vec2 g = vec2((p.x - 180.) * z / 300., z);
      float fade = exp(-z * .012), e = .03;
      float h0 = hgt(g, fade);
      vec3 n = normalize(vec3(-(hgt(g + vec2(e, 0.), fade) - h0) / e, 1., -(hgt(g + vec2(0., e), fade) - h0) / e));
      vec3 v = normalize(vec3(g.x, -1., g.y));
      vec3 r = reflect(v, n);
      float fr = .03 + .97 * pow(1. - max(dot(-v, n), 0.), 5.);
      // The scene above, mirrored and broken up by the waves.
      vec2 pm = vec2(p.x + n.x * dy * .9, H - dy * .95 - n.z * dy * 1.6);
      vec3 refl = above(pm);
      vec3 deep = mix(vec3(.11, .05, .07), vec3(.30, .15, .16), clamp(h0 * 5. + .35, 0., 1.));
      vec3 w = mix(deep, refl, clamp(fr * 1.15 + .08, 0., 1.));
      // The sun's glitter path.
      float elev = clamp((H - uSunY) / 700., .004, .4);
      vec3 L = normalize(vec3(0., elev, 1.));
      float sdot = max(dot(r, L), 0.);
      float spec = pow(sdot, 520.) * 2.2 + pow(sdot, 60.) * .16;
      w += vec3(1., .80, .52) * spec * smoothstep(H + 25., H - 10., uSunY + uSunR);
      // Distance haze into the horizon.
      w = mix(w, hc, exp(-dy / 10.) * .55);
      col = mix(deepStill, w, uA * smoothstep(0., 3., dy));
    }
  }
  // Before the dawn: a soft dusk, never dark.
  col *= mix(vec3(.74, .62, .66), vec3(1.), uDawn);
  // Twilight (option D): after the sun has climbed into the seal the scene
  // deepens to plum and wine, keeping a warm halo where the sun is.
  if (uDusk > 0.) {
    float lum = dot(col, vec3(.3, .55, .15));
    vec3 dusk = mix(vec3(.16, .06, .10), vec3(.62, .26, .30), smoothstep(.15, .95, lum));
    float halo = exp(-length(p - vec2(180., uSunY)) / 120.);
    dusk += vec3(1., .55, .28) * halo * .35;
    // The horizon keeps a thin, dim ember line.
    dusk += vec3(.55, .20, .12) * exp(-abs(p.y - uHor) / 7.) * .5;
    col = mix(col, dusk, uDusk * .88);
  }
  // A lens's light falloff and a little film grain.
  vec2 sp = FlutterFragCoord().xy / (vec2(360., 760.) * uScale + 2. * abs(uOffset));
  float vig = 1. - .14 * pow(length((sp - .5) * vec2(1., 1.1)) * 1.3, 2.4);
  col *= vig;
  col += (hash(FlutterFragCoord().xy + fract(uT * 7.13)) - .5) * .022;
  fragColor = vec4(clamp(col, 0., 1.), 1.);
}
