#version 460 core

// Bends the backdrop near the edges of a rounded rectangle, like a thick lens.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;    // Backdrop size, set by the engine.
uniform vec4 uRect;    // Card left, top, width and height, in pixels.
uniform float uRadius; // Corner radius, in pixels.
uniform float uScale;  // Pixels per logical pixel.
uniform float uFrost;  // Blur radius, in logical pixels.
uniform float uTint;   // Amount of white mixed in, 0 to 1.

uniform sampler2D uBackdrop; // Set by the engine.

out vec4 fragColor;

const int kSamples = 8;
const float kGoldenAngle = 2.39996;
const float kEdgeWidth = 26.0;
const float kBend = 34.0;

// Premultiplied, so a transparent backdrop gives clear glass, not black.
vec4 backdrop(vec2 position) {
  vec2 uv = clamp(position / uSize, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uBackdrop, uv);
}

vec4 frosted(vec2 position) {
  vec4 sum = backdrop(position);
  for (int i = 1; i < kSamples; i++) {
    float t = float(i);
    float distance = sqrt(t / float(kSamples)) * uFrost * uScale;
    float angle = t * kGoldenAngle;
    sum += backdrop(position + distance * vec2(cos(angle), sin(angle)));
  }
  return sum / float(kSamples);
}

void main() {
  vec2 position = FlutterFragCoord().xy;
  vec2 halfSize = uRect.zw * 0.5;
  vec2 local = position - uRect.xy - halfSize;

  // Signed distance to the rounded rectangle (negative inside) and its normal.
  vec2 corner = abs(local) - halfSize + uRadius;
  float edgeDistance =
      length(max(corner, 0.0)) + min(max(corner.x, corner.y), 0.0) - uRadius;
  vec2 direction = corner.x > 0.0 && corner.y > 0.0
      ? normalize(corner)
      : (corner.x > corner.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
  vec2 normal = direction * vec2(local.x < 0.0 ? -1.0 : 1.0,
                                 local.y < 0.0 ? -1.0 : 1.0);

  // 0 on the flat middle, 1 on the rim, following the curve of a round edge.
  float width = min(kEdgeWidth * uScale, min(halfSize.x, halfSize.y));
  float rim = clamp(1.0 + edgeDistance / width, 0.0, 1.0);
  float curve = 1.0 - sqrt(1.0 - rim * rim * 0.98);
  vec2 bend = -normal * curve * kBend * uScale;

  vec4 color = frosted(position + bend);
  if (rim > 0.0) {
    // Slight colour split, as in real glass.
    color.r = mix(color.r, backdrop(position + bend * 1.25).r, rim * 0.5);
    color.b = mix(color.b, backdrop(position + bend * 0.75).b, rim * 0.5);
  }

  float grey = dot(color.rgb, vec3(0.299, 0.587, 0.114));
  color.rgb = clamp(mix(vec3(grey), color.rgb, 1.3), 0.0, color.a);
  color = mix(color, vec4(1.0), uTint * (1.0 - 0.45 * curve));

  // Light pooling inside the rim, strongest on two opposite corners.
  float glow = pow(rim, 7.0) * (0.3 + 0.6 * abs(normal.x + normal.y) * 0.7071);
  color = mix(color, vec4(1.0), glow);

  fragColor = color;
}
