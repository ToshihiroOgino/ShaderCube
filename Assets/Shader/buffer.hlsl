// https://trap.jp/post/1743/
// https://github.com/pema99/shader-knowledge/blob/main/camera-loops.md

// #define SIZE_SHIFT 6
// #define SIZE 64
#define SIZE_SHIFT 3
#define SIZE 8
#define SIZE_MASK (SIZE - 1)
#define INDEX_PREV_INPUT (SIZE * SIZE - 1)
#define INDEX_CORNER 0
#define INDEX_EDGE 8

uint convertColorToUint(float3 color) {
  uint r = uint(color.r * 255.0);
  uint g = uint(color.g * 255.0);
  uint b = uint(color.b * 255.0);
  return r << 16 | g << 8 | b;
}

float3 convertUintToColor(uint value) {
  uint r = (value >> 16) & 0xFF;
  uint g = (value >> 8) & 0xFF;
  uint b = value & 0xFF;
  return float3(r / 255.0, g / 255.0, b / 255.0);
}

uint convertUVToIndex(float2 uv) {
  uint2 xy = uint2(uv * float2(SIZE, SIZE));
  return uint(xy.y * SIZE + xy.x);
}

// Read buffer color.
float3 readBufferColor(sampler2D buffer, uint index) {
  uint x = index & SIZE_MASK;
  uint y = index >> SIZE_SHIFT;
  float2 uv = (float2(x, y) + float2(0.5, 0.5)) / float(SIZE);
  return tex2D(buffer, uv).rgb;
}

// Read buffer color and convert it to uint.
uint readBuffer(sampler2D buffer, uint index) {
  return convertColorToUint(readBufferColor(buffer, index).rgb);
}
