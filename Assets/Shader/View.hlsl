#include "buffer.hlsl"

#define U 1
#define D 2
#define L 3
#define R 4
#define F 5
#define B 6

#define WHITE float4(1, 1, 1, 1)
#define YELLOW float4(1, 1, 0, 1)
#define ORANGE float4(1, 0.4, 0, 1)
#define RED float4(1, 0, 0, 1)
#define GREEN float4(0, 1, 0, 1)
#define BLUE float4(0, 0, 1, 1)

#define MAX_RADIUS (1.0 / 6.0)
#define RADIUS (MAX_RADIUS * 0.95)

static const float2 centers[9] = {
    float2(MAX_RADIUS, MAX_RADIUS),
    float2(.5, MAX_RADIUS),
    float2(1.0 - MAX_RADIUS, MAX_RADIUS),

    float2(MAX_RADIUS, .5),
    float2(1.0 - MAX_RADIUS, .5),

    float2(MAX_RADIUS, 1.0 - MAX_RADIUS),
    float2(.5, 1.0 - MAX_RADIUS),
    float2(1.0 - MAX_RADIUS, 1.0 - MAX_RADIUS),

    float2(.5, .5),
};
static const uint partIndex[6][8] = {
    // U
    {3, 6, 2, 7, 5, 0, 4, 1},
    // D
    {4, 8, 5, 11, 9, 7, 10, 6},
    // L
    {4, 11, 7, 0, 3, 0, 7, 3},
    // R
    {6, 9, 5, 2, 1, 2, 5, 1},
    // F
    {7, 10, 6, 3, 2, 3, 6, 2},
    // B
    {5, 8, 4, 1, 0, 1, 4, 0},
};

// 時計回り
static const float4 corners[8][3] = {
    // U
    {WHITE, ORANGE, BLUE},
    {WHITE, BLUE, RED},
    {WHITE, RED, GREEN},
    {WHITE, GREEN, ORANGE},
    // D
    {YELLOW, BLUE, ORANGE},
    {YELLOW, RED, BLUE},
    {YELLOW, GREEN, RED},
    {YELLOW, ORANGE, GREEN},
};
static const float4 edges[12][2] = {
    // BL, BR, FL, FRはFBが基準
    {BLUE, ORANGE},
    {BLUE, RED},
    {GREEN, RED},
    {GREEN, ORANGE},
    // UDにあるエッジはUDが基準
    {WHITE, BLUE},
    {WHITE, RED},
    {WHITE, GREEN},
    {WHITE, ORANGE},

    {YELLOW, BLUE},
    {YELLOW, RED},
    {YELLOW, GREEN},
    {YELLOW, ORANGE},
};

float4 fragHLSL(sampler2D _Buffer, float2 uv, int _Face) : SV_Target {
  if (_Face == 0) {
    return float4(
        readBufferColor(_Buffer, convertUVToIndex(uv)).rgb * 10, 1);
  }

  int partNum = -1;
  float4 col = float4(0, 0, 0, 1);

  for (int i = 0; i < 8; i++) {
    if (length(uv - centers[i]) < RADIUS) {
      partNum = i;
      break;
    }
  }

  // Cetnter color
  if (length(uv - centers[8]) < RADIUS) {
    [branch] switch (_Face) {
    case U:
      col = WHITE;
      break;
    case D:
      col = YELLOW;
      break;
    case L:
      col = ORANGE;
      break;
    case R:
      col = RED;
      break;
    case F:
      col = GREEN;
      break;
    case B:
      col = BLUE;
      break;
    }
  } else if (partNum == -1) {
    col = float4(0, 0, 0, 1);
  } else if (partNum == 0 || partNum == 2 || partNum == 5 || partNum == 7) {
    // corner
    float3 cornerInfo =
        readBufferColor(_Buffer, INDEX_CORNER + partIndex[_Face - 1][partNum]);
    uint permutation = cornerInfo.r * 255.0;
    uint orientation = cornerInfo.g * 255.0;
    if (_Face == U || _Face == D) {
      col = corners[permutation][(3 - orientation) % 3];
    } else {
      // 側面
      if (partNum == 2 || partNum == 5) {
        // 左上と右下は時計回り
        col = corners[permutation][(3 - orientation + 1) % 3];
      } else {
        // 右上と左下は反時計回り
        col = corners[permutation][(3 - orientation + 2) % 3];
      }
    }
  } else {
    // edge
    float3 edgeInfo =
        readBufferColor(_Buffer, INDEX_EDGE + partIndex[_Face - 1][partNum]);
    uint permutation = edgeInfo.g * 255.0;
    uint oriantation = edgeInfo.b * 255.0;
    if (_Face == U || _Face == D) {
      col = edges[permutation][oriantation];
    } else if (_Face == L || _Face == R) {
      col = edges[permutation][(oriantation + 1) & 1];
    } else {
      int p = (partNum == 1 || partNum == 6) ? 1 : 0;
      col = edges[permutation][(oriantation + p) & 1];
    }
  }

  return float4(col.rgb * 0.75, 1);
}
