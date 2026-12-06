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

vec3 sampleChromatic(vec2 sampleLocal, vec2 normalDir, float prismOffset) {
  float r = sampleBackdrop(sampleLocal + normalDir * prismOffset).r;
  float g = sampleBackdrop(sampleLocal).g;
  float b = sampleBackdrop(sampleLocal - normalDir * prismOffset).b;
  return vec3(r, g, b);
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
  vec2 tangent = vec2(-n.y, n.x);

  // Smooth bevel zone only: center core stays 1:1 sharp and steady (zero rolling),
  // while both top & bottom curved rims fold nearby content into a silky Liquid Glass shed.
  float t = clamp(dist / max(uBevel, 1.0), 0.0, 1.0);
  float rimWeight = pow(1.0 - t, 2.1);

  vec2 centerCoord = pos + uTexOffset;
  vec3 color;

  if (rimWeight > 0.002) {
    vec2 foldSample = centerCoord - n * (rimWeight * uRefraction);
    vec2 outerSample = centerCoord + n * (rimWeight * (uRefraction * 0.35));
    float outerMix = smoothstep(0.42, 0.0, t) * 0.24;
    vec2 rimBase = mix(foldSample, outerSample, outerMix);

    // 5-tap micro-softened rim smoothing along tangent & normal for buttery curved shed
    float blurSpan = rimWeight * 2.2;
    float prism = rimWeight * uChromatic;

    vec3 c0 = sampleChromatic(rimBase, n, prism);
    vec3 c1 = sampleChromatic(rimBase + tangent * blurSpan, n, prism);
    vec3 c2 = sampleChromatic(rimBase - tangent * blurSpan, n, prism);
    vec3 c3 = sampleChromatic(rimBase + n * (blurSpan * 0.7), n, prism);
    vec3 c4 = sampleChromatic(rimBase - n * (blurSpan * 0.7), n, prism);

    vec3 rimShed = c0 * 0.32 + (c1 + c2) * 0.20 + (c3 + c4) * 0.14;
    color = mix(sampleBackdrop(centerCoord), rimShed, smoothstep(1.0, 0.08, t));
  } else {
    color = sampleBackdrop(centerCoord);
  }

  // Subtle crystal glass legibility tint (zero center blur)
  if (uIsDark > 0.5) {
    color = mix(color, vec3(0.04, 0.06, 0.12), 0.16);
  } else {
    color = mix(color, vec3(0.95, 0.97, 1.0), 0.22);
  }

  // Glossy Fresnel bevel reflection & symmetric top/bottom liquid meniscus highlights
  float rimGlow = exp(-dist * 0.40);
  float topMeniscus = clamp(-n.y, 0.0, 1.0) * smoothstep(uBevel, 0.0, dist);
  float bottomMeniscus = clamp(n.y, 0.0, 1.0) * smoothstep(uBevel, 0.0, dist);

  color += vec3(1.0) * (topMeniscus * (uIsDark > 0.5 ? 0.18 : 0.30));
  color += vec3(0.84, 0.95, 1.0) * (bottomMeniscus * (uIsDark > 0.5 ? 0.16 : 0.26));
  color += vec3(1.0) * (rimGlow * (uIsDark > 0.5 ? 0.14 : 0.24));

  // Interactive cursor-tracking caustic sheen
  vec2 ptrLocal = uPointer * uSize;
  float ptrDist = length(pos - ptrLocal) / max(uSize.x * 0.28, 80.0);
  float ptrSpot = exp(-ptrDist * ptrDist * 2.2);
  color += vec3(0.82, 0.95, 1.0) * (ptrSpot * (uIsDark > 0.5 ? 0.09 : 0.18));

  // Anti-aliased capsule edge alpha
  float alpha = 1.0 - smoothstep(-0.8, 0.5, sdf);
  fragColor = vec4(color * alpha, alpha);
}
