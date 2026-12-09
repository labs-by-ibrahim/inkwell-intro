precision highp float;

uniform sampler2D tMap;
uniform vec2 uImageSize;
uniform vec2 uPlaneSize;
uniform vec2 uPlanePixels;
uniform float uBorderRadius;
uniform float uOpacity;

varying vec2 vUv;

vec2 coverUv(vec2 uv, vec2 plane, vec2 image) {
  float planeRatio = plane.x / plane.y;
  float imageRatio = image.x / image.y;
  vec2 size = planeRatio < imageRatio
    ? vec2(image.x * plane.y / image.y, plane.y)
    : vec2(plane.x, image.y * plane.x / image.x);
  vec2 offset = (planeRatio < imageRatio
    ? vec2((size.x - plane.x) * 0.5, 0.0)
    : vec2(0.0, (size.y - plane.y) * 0.5)) / size;
  return uv * plane / size + offset;
}

float roundedBoxSdf(vec2 p, vec2 b, float r) {
  vec2 d = abs(p) - b + vec2(r);
  return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - r;
}

void main() {
  vec2 halfSize = uPlanePixels * 0.5;
  vec2 p = (vUv - 0.5) * uPlanePixels;
  float r = clamp(uBorderRadius, 0.0, min(halfSize.x, halfSize.y));
  float dist = roundedBoxSdf(p, halfSize, r);
  float cornerAlpha = 1.0 - smoothstep(-0.75, 0.75, dist);

  if (cornerAlpha <= 0.0) discard;

  vec2 uv = coverUv(vUv, uPlaneSize, uImageSize);
  vec4 tex = texture2D(tMap, uv);
  gl_FragColor = vec4(tex.rgb, tex.a * uOpacity * cornerAlpha);
}
