#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uRadius;
uniform float uBevel;
uniform float uRefraction;
uniform float uChromatic;
uniform vec2 uTexSize;
uniform vec2 uTexOffset;
uniform float uIsDark;
uniform vec2 uPointer;
uniform sampler2D uTexture;

out vec4 fragColor;

float sdRoundedBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec2 roundedBoxNormal(vec2 p, vec2 b, float r) {
  float eps = 0.75;
  float dx = sdRoundedBox(p + vec2(eps, 0.0), b, r) - sdRoundedBox(p - vec2(eps, 0.0), b, r);
  float dy = sdRoundedBox(p + vec2(0.0, eps), b, r) - sdRoundedBox(p - vec2(0.0, eps), b, r);
  vec2 g = vec2(dx, dy);
  float len = length(g);
  return len > 0.0001 ? g / len : vec2(0.0, -1.0);
}

vec3 sampleBackdrop(vec2 sampleLocal) {
  vec2 clamped = clamp(sampleLocal, vec2(0.5), uTexSize - vec2(0.5));
  return texture(uTexture, clamped / uTexSize).rgb;
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 halfSize = 0.5 * uSize;
  float r = min(uRadius, min(halfSize.x, halfSize.y));
  vec2 p = pos - halfSize;
  vec2 b = halfSize - vec2(r);

  float sdf = sdRoundedBox(p, b, r);
  if (sdf > 0.5) {
    fragColor = vec4(0.0);
    return;
  }

  float dist = max(-sdf, 0.0);
  vec2 n = roundedBoxNormal(p, b, r);

  // Smooth continuous iOS 26 dome curve from perimeter (t=0) to flat crystal core (t=1)
  float t = clamp(dist / max(uBevel, 1.0), 0.0, 1.0);
  float domeSlope = pow(1.0 - t, 2.3);

  // Subtle center lens lift (~1.02x) + smooth curved edge refraction along outward normal
  vec2 centerPull = -p * 0.02 * smoothstep(0.0, uBevel, dist);
  vec2 baseSample = pos + uTexOffset + centerPull + n * (domeSlope * uRefraction);

  // Chromatic prism dispersion strictly inside the curved bevel
  float prism = domeSlope * uChromatic;
  float cr = sampleBackdrop(baseSample + n * prism).r;
  float cg = sampleBackdrop(baseSample).g;
  float cb = sampleBackdrop(baseSample - n * prism).b;
  vec3 color = vec3(cr, cg, cb);

  // Subtle crystal glass readability tint (zero blur)
  if (uIsDark > 0.5) {
    color = mix(color, vec3(0.04, 0.06, 0.12), 0.18);
  } else {
    color = mix(color, vec3(0.95, 0.97, 1.0), 0.24);
  }

  // Glossy Fresnel bevel reflection & top liquid meniscus highlight
  float rimGlow = exp(-dist * 0.42);
  float topMeniscus = clamp(-n.y, 0.0, 1.0) * smoothstep(uBevel, 0.0, dist);
  float bottomBounce = clamp(n.y, 0.0, 1.0) * smoothstep(uBevel * 0.75, 0.0, dist);

  color += vec3(1.0) * (topMeniscus * (uIsDark > 0.5 ? 0.20 : 0.38));
  color += vec3(0.55, 0.85, 1.0) * (bottomBounce * (uIsDark > 0.5 ? 0.11 : 0.18));
  color += vec3(1.0) * (rimGlow * (uIsDark > 0.5 ? 0.16 : 0.28));

  // Interactive cursor-tracking caustic sheen
  vec2 ptrLocal = uPointer * uSize;
  float ptrDist = length(pos - ptrLocal) / max(uSize.x * 0.28, 80.0);
  float ptrSpot = exp(-ptrDist * ptrDist * 2.2);
  color += vec3(0.82, 0.95, 1.0) * (ptrSpot * (uIsDark > 0.5 ? 0.10 : 0.20));

  // Anti-aliased capsule edge alpha
  float alpha = 1.0 - smoothstep(-0.8, 0.5, sdf);
  fragColor = vec4(color * alpha, alpha);
}
