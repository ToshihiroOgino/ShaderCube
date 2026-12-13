#include "buffer.hlsl"

/*
  1: U
  2: D
  3: L
  4: R
  5: F
  6: B
  7: U'
  8: D'
  9: L'
  10: R'
  11: F'
  12: B'
  13: INIT
*/

#define INIT_CUBE 13

// Corner: float4(cornerIndex / 255.0, permutation / 255.0, 0, 1)
// Edge: float4(0, cornerIndex / 255.0, permutation / 255.0, 1)
static const uint cornerMove[24][8] = {
    // U
    {3, 0, 1, 2, 4, 5, 6, 7},
    {0, 0, 0, 0, 0, 0, 0, 0},
    // D
    {0, 1, 2, 3, 5, 6, 7, 4},
    {0, 0, 0, 0, 0, 0, 0, 0},
    // L
    {4, 1, 2, 0, 7, 5, 6, 3},
    {2, 0, 0, 1, 1, 0, 0, 2},
    // R
    {0, 2, 6, 3, 4, 1, 5, 7},
    {0, 1, 2, 0, 0, 2, 1, 0},
    // F
    {0, 1, 3, 7, 4, 5, 2, 6},
    {0, 0, 1, 2, 0, 0, 2, 1},
    // B
    {1, 5, 2, 3, 0, 4, 6, 7},
    {1, 2, 0, 0, 2, 1, 0, 0},

    // U'
    {1, 2, 3, 0, 4, 5, 6, 7},
    {0, 0, 0, 0, 0, 0, 0, 0},
    // D'
    {0, 1, 2, 3, 7, 4, 5, 6},
    {0, 0, 0, 0, 0, 0, 0, 0},
    // L'
    {3, 1, 2, 7, 0, 5, 6, 4},
    {2, 0, 0, 1, 1, 0, 0, 2},
    // R'
    {0, 5, 1, 3, 4, 6, 2, 7},
    {0, 1, 2, 0, 0, 2, 1, 0},
    // F'
    {0, 1, 6, 2, 4, 5, 7, 3},
    {0, 0, 1, 2, 0, 0, 2, 1},
    // B'
    {4, 0, 2, 3, 5, 1, 6, 7},
    {1, 2, 0, 0, 2, 1, 0, 0},
};
static const uint edgeMove[24][12] = {
    // U
    {0, 1, 2, 3, 7, 4, 5, 6, 8, 9, 10, 11},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // D
    {0, 1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 8},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // L
    {11, 1, 2, 7, 4, 5, 6, 0, 8, 9, 10, 3},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // R
    {0, 5, 9, 3, 4, 2, 6, 7, 8, 1, 10, 11},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // F
    {0, 1, 6, 10, 4, 5, 3, 7, 8, 9, 2, 11},
    {0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 1, 0},
    // B
    {4, 8, 2, 3, 1, 5, 6, 7, 0, 9, 10, 11},
    {1, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0},

    // U'
    {0, 1, 2, 3, 5, 6, 7, 4, 8, 9, 10, 11},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // D'
    {0, 1, 2, 3, 4, 5, 6, 7, 11, 8, 9, 10},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // L'
    {7, 1, 2, 11, 4, 5, 6, 3, 8, 9, 10, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // R'
    {0, 9, 5, 3, 4, 1, 6, 7, 8, 2, 10, 11},
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
    // F'
    {0, 1, 10, 6, 4, 5, 2, 7, 8, 9, 3, 11},
    {0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 1, 0},
    // B'
    {8, 4, 2, 3, 0, 5, 6, 7, 1, 9, 10, 11},
    {1, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0},
};

float4 applyMove(uint index, sampler2D buffer, int input) {
  if (INDEX_CORNER <= index && index < INDEX_CORNER + 8) {
    // corner
    uint cornerIndex = index - INDEX_CORNER;
    uint selectedMove = input - 1;
    // 動作適用対象の場所に移動してくるコーナーの状態を取得
    float3 newCorner = readBufferColor(
        buffer, INDEX_CORNER + cornerMove[selectedMove * 2][cornerIndex]);
    // 回転の状態をuintに変換
    uint currentPermutate = uint(newCorner.g * 255.0);
    // 回転を適用
    uint newPermutate =
        (currentPermutate + cornerMove[selectedMove * 2 + 1][cornerIndex]) % 3;
    return float4(newCorner.r, newPermutate / 255.0, 0, 1);
  } else {
    // edge
    uint edgeIndex = index - INDEX_EDGE;
    uint selectedMove = input - 1;
    float3 newEdge = readBufferColor(
        buffer, INDEX_EDGE + edgeMove[selectedMove * 2][edgeIndex]);
    uint currentPermutate = uint(newEdge.b * 255.0);
    uint newPermutate =
        (currentPermutate + edgeMove[selectedMove * 2 + 1][edgeIndex]) & 1;
    return float4(0, newEdge.g, newPermutate / 255.0, 1);
  }
  return float4(0, 0, 0, 1);
}

float4 fragHLSL(sampler2D buffer, float2 uv, int input) : SV_Target {
  float4 col = tex2D(buffer, uv);
  uint index = convertUVToIndex(uv);

  // Store input for the next frame.
  if (index == INDEX_PREV_INPUT) {
    return float4(convertUintToColor(input), 1);
  }

  // Compare input of current frame with input of previous frame. If they are
  // the same, ignore input.
  int prevInput = readBuffer(buffer, INDEX_PREV_INPUT);
  if (input == prevInput && input != INIT_CUBE) {
    return col;
  }

  if (input == INIT_CUBE) {
    // Init buffer
    uint i = 0;
    // corner
    for (i = 0; i < 8; i++)
      if (index == INDEX_CORNER + i)
        return float4(i / 255.0, 0, 0, 1);
    // edge
    for (i = 0; i < 12; i++)
      if (index == INDEX_EDGE + i)
        return float4(0, i / 255.0, 0, 1);
    // other
    return float4(0, 0, 0, 1);
  } else if (1 <= input && input <= 12) {
    // Mask for corner and edge.
    if (index < INDEX_CORNER || INDEX_EDGE + 12 <= index) {
      return col;
    } else {
      return applyMove(index, buffer, input);
    }
  }

  return col;
}
