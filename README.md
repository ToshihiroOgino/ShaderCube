# ShaderCube

シェーダーで状態を保持・計算する、VRChatアバター用のルービックキューブです。

![ShaderCube](figure/shader_cube_overview.png)

## 必要なもの

- Unity 2022.3.22f1
- VRChat SDK (Avatars)
- [Modular Avatar](https://modular-avatar.nadena.dev/)

## 導入

1. `Assets/ShaderCube.prefab` をアバター直下に置きます。
2. Prefab のConstraintに、アバターの両手のボーンを指定します。

## キューブの操作

`Assets/Materials/AMaterial.mat` の `Input` でキューブを操作できます。

- 0: 何もしない
- 1: U
- 2: D
- 3: L
- 4: R
- 5: F
- 6: B
- 7: U'
- 8: D'
- 9: L'
- 10: R'
- 11: F'
- 12: B'
- 13: リセット

同じ回転を続けて実行するには、間に0を挟みます。

## 注意事項

- カメラとカスタムシェーダーを使うため、正しく表示されるのはアバターのシェーダーとカメラを有効にしているフレンドなどに限られます。
- キューブの状態は各プレイヤーの環境で計算・保存しています。キューブを出した後にインスタンスに入った人とは状態がずれることがあるので、その場合はリセットしてください。
- Quest単体版（Android版）のVRChatでは動作しません。

## 参考

- https://qiita.com/7y2n/items/a840e44dba77b1859352
- https://trap.jp/post/1743/
- https://github.com/pema99/shader-knowledge/blob/main/camera-loops.md
