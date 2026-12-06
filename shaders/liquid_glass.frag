#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// One pane of glass, drawn over the picture behind it.
//
// For every pixel of the pane the shader asks one question: looking straight
// down through the glass here, which point of the picture behind do I see?
// In the flat middle it is the point directly underneath. In the rim the
// surface slopes, the ray bends, and it is a point further in.
//
// Every length is in pixels of the backdrop. The uniforms are written by
// lib/src/internal/glass_shader.dart, in this order.

// Set by the engine: the size of the picture behind.
uniform vec2 uSize;
// The pane: its centre (x, y) and half its width and height.
uniform vec4 uPane;
// Its outline and rim: corner radius, rim width, glass depth, rim curve.
uniform vec4 uRim;
// The lens: refractive index, zoom, dispersion, frost radius.
uniform vec4 uLens;
// The body: tint (r, g, b) and how much of it veils the picture.
uniform vec4 uBody;
// The finish: veil adapt, saturation, rim light, rim light width.
uniform vec4 uFinish;
// The light: the direction towards it (x, y) and the inner glow.
uniform vec4 uLight;
// A finger on the glass: where (x, y), how bright, how far the glow reaches.
uniform vec4 uTouch;
// A second shape that is one piece of glass with the pane (a button beside a
// bar): its centre (x, y) and half its width and height. All 0 without one.
uniform vec4 uPartner;
// The partner's corner radius; how many pixels of smoothing melt the two
// together; and 1 when the shader has to soften the edge of the glass itself,
// 0 when the clip round the pane does it.
uniform vec4 uMeld;
uniform sampler2D uBackdrop;

out vec4 fragColor;

vec3 backdropAt(vec2 point) {
  vec2 inside = clamp(point, vec2(0.5), uSize - vec2(0.5));
  return texture(uBackdrop, inside / uSize).rgb;
}

// The engine's sampler takes the nearest pixel, which shows as steps wherever
// the glass magnifies. This blends the four pixels round the point instead.
vec3 backdropSmoothAt(vec2 point) {
  vec2 corner = floor(point - vec2(0.5)) + vec2(0.5);
  vec2 share = point - corner;
  vec3 top = mix(backdropAt(corner), backdropAt(corner + vec2(1.0, 0.0)), share.x);
  vec3 bottom = mix(backdropAt(corner + vec2(0.0, 1.0)), backdropAt(corner + vec2(1.0, 1.0)), share.x);
  return mix(top, bottom, share.y);
}

float noiseAt(vec2 point) {
  return fract(sin(dot(point, vec2(12.9898, 78.233))) * 43758.5453);
}

// Frost: the average of sixteen points on a disc round `point`.
vec3 backdropFrostedAt(vec2 point, float radius, vec2 pixel) {
  // A small disc is covered well enough by the points as they are. A wide
  // one leaves rings, so its points are turned by a different angle on every
  // pixel, which trades the rings for a fine grain.
  float turn = noiseAt(pixel) * 6.2831853 * clamp((radius - 6.0) / 10.0, 0.0, 1.0);
  vec3 sum = backdropAt(point);
  for (int i = 1; i < 16; i++) {
    float nth = float(i);
    float angle = nth * 2.39996323 + turn;
    float fromMiddle = sqrt(nth / 16.0) * radius;
    sum += backdropAt(point + vec2(cos(angle), sin(angle)) * fromMiddle);
  }
  return sum / 16.0;
}

// How far inside a rounded rectangle a point is (negative outside it), and
// the way out of the rectangle from there: straight out of the nearest side,
// or out of the corner's round.
float depthInside(vec2 fromCentre, vec2 halfSize, float cornerRadius, out vec2 outward) {
  // How far the point is past the rectangle that the corners are rounded from.
  vec2 beyondCorner = abs(fromCentre) - (halfSize - vec2(cornerRadius));
  vec2 quadrant = vec2(fromCentre.x < 0.0 ? -1.0 : 1.0, fromCentre.y < 0.0 ? -1.0 : 1.0);
  if (beyondCorner.x > 0.0 && beyondCorner.y > 0.0) {
    outward = normalize(beyondCorner) * quadrant;
  } else if (beyondCorner.x > beyondCorner.y) {
    outward = vec2(quadrant.x, 0.0);
  } else {
    outward = vec2(0.0, quadrant.y);
  }
  return cornerRadius
      - length(max(beyondCorner, vec2(0.0)))
      - min(max(beyondCorner.x, beyondCorner.y), 0.0);
}

void main() {
  vec2 pixel = FlutterFragCoord().xy;
#ifdef IMPELLER_TARGET_OPENGLES
  pixel.y = uSize.y - pixel.y;
#endif

  // ---- Where is this pixel on the pane? -----------------------------------

  vec2 fromCentre = pixel - uPane.xy;
  vec2 outward;
  float distanceFromEdge = depthInside(fromCentre, uPane.zw, uRim.x, outward);

  // With a partner, the glass is both shapes together. Where their edges
  // come within `meld` pixels of each other, the join is rounded off instead
  // of meeting in a crease: a little is added to the depth there, most where
  // the two are equally near, which fills the gap between them with a neck.
  bool hasPartner = uPartner.z > 0.0;
  if (hasPartner) {
    vec2 partnerOutward;
    float depthInPartner = depthInside(pixel - uPartner.xy, uPartner.zw, uMeld.x, partnerOutward);
    float meld = uMeld.y;
    float shareOfPane = distanceFromEdge >= depthInPartner ? 1.0 : 0.0;
    float joined = max(distanceFromEdge, depthInPartner);
    if (meld > 0.0) {
      float nearBoth = max(meld - abs(distanceFromEdge - depthInPartner), 0.0) / meld;
      joined += nearBoth * nearBoth * meld * 0.25;
      shareOfPane = clamp(0.5 + 0.5 * (distanceFromEdge - depthInPartner) / meld, 0.0, 1.0);
    }
    outward = normalize(mix(partnerOutward, outward, shareOfPane));
    distanceFromEdge = joined;
  }

  // A pixel well outside the glass is left as it was.
  if (distanceFromEdge <= -1.5) {
    fragColor = vec4(backdropAt(pixel), 1.0);
    return;
  }

  // ---- How far does the rim bend the ray? ---------------------------------
  // The same arithmetic as RimOptics.shiftAt in lib/src/internal/rim_optics.dart.

  float rimWidth = uRim.y;
  float depth = uRim.z;
  float curve = uRim.w;
  float towardsEdge = 0.0; // 1 at the edge, 0 where the rim meets the flat middle
  float shift = 0.0;
  if (distanceFromEdge < rimWidth && rimWidth > 0.0) {
    towardsEdge = 1.0 - max(distanceFromEdge, 0.0) / rimWidth;
    float drop = depth * 0.5;
    float thickness = depth - drop * pow(towardsEdge, curve);
    float slope = drop / rimWidth * curve * pow(towardsEdge, curve - 1.0);
    float incident = atan(slope);
    float refracted = asin(sin(incident) / uLens.x);
    shift = thickness * tan(incident - refracted);
  }

  // ---- What does the glass show here? -------------------------------------

  vec2 bend = outward * shift;
  vec2 seen = uPane.xy + fromCentre / uLens.y - bend;

  float frost = uLens.w;
  vec3 color = frost > 0.0
      ? backdropFrostedAt(seen, frost, pixel)
      : backdropSmoothAt(seen);

  // Red bends a little less than blue, so at the rim they come from slightly
  // different places.
  float dispersion = uLens.z;
  if (dispersion > 0.0 && shift > 0.0) {
    color.r = backdropSmoothAt(seen - bend * dispersion).r;
    color.b = backdropSmoothAt(seen + bend * dispersion).b;
  }

  // ---- The glass itself ---------------------------------------------------

  float brightness = dot(color, vec3(0.2126, 0.7152, 0.0722));
  color = max(mix(vec3(brightness), color, uFinish.y), vec3(0.0));

  // The veil is the body colour of the glass. It thickens over content that
  // would otherwise swallow what sits on the glass.
  float veilAdapt = uFinish.x;
  float extraVeil = veilAdapt >= 0.0
      ? veilAdapt * (1.0 - brightness)
      : -veilAdapt * brightness;
  color = mix(color, uBody.rgb, clamp(uBody.a + extraVeil, 0.0, 1.0));

  // ---- Light --------------------------------------------------------------

  // The rim catches the light: brightest where it faces the light, with a
  // weaker answer on the far side, where the light leaves the glass.
  float facingLight = dot(outward, uLight.xy);
  float caught = facingLight > 0.0 ? facingLight : -0.55 * facingLight;
  float onRimLine = 1.0 - smoothstep(0.0, max(uFinish.w, 0.001), distanceFromEdge);
  color += vec3(uFinish.z * onRimLine * (0.22 + 0.78 * caught * caught));
  color += vec3(uLight.z * towardsEdge * towardsEdge * towardsEdge);

  // Under a finger the glass lights up, brightest at the touch.
  if (uTouch.z > 0.0) {
    float nearFinger = 1.0 - smoothstep(0.0, uTouch.w, distance(pixel, uTouch.xy));
    color += vec3(uTouch.z * nearFinger);
  }

  color = clamp(color, 0.0, 1.0);

  // A single pane is clipped to its outline, and the clip keeps its edge
  // smooth. A neck between two shapes has no such clip, so there the shader
  // fades the glass out over the last pixel itself.
  bool softensOwnEdge = uMeld.z > 0.0;
  float coverage = softensOwnEdge ? clamp(distanceFromEdge + 0.5, 0.0, 1.0) : 1.0;
  fragColor = vec4(mix(backdropAt(pixel), color, coverage), 1.0);
}
