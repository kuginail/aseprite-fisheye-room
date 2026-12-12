# Fisheye Room Generator for Aseprite

魚眼風の部屋や俯瞰キャラクターの作画補助線を生成するAseprite用Luaスクリプトです。

寸法、カメラ位置、俯角、焦点距離、歪曲の強さ、グリッドなどを指定できます。
部屋用とキャラクター用の違いは初期設定値です。

## ダウンロード / Download

| 用途 / Purpose | 日本語UI | English UI |
| --- | --- | --- |
| 部屋 / Room | [fisheye_room.lua](https://raw.githubusercontent.com/kuginail/aseprite-fisheye-room/main/fisheye_room.lua) | [fisheye_room_en.lua](https://raw.githubusercontent.com/kuginail/aseprite-fisheye-room/main/fisheye_room_en.lua) |
| キャラクター / Character | [fisheye_character.lua](https://raw.githubusercontent.com/kuginail/aseprite-fisheye-room/main/fisheye_character.lua) | [fisheye_character_en.lua](https://raw.githubusercontent.com/kuginail/aseprite-fisheye-room/main/fisheye_character_en.lua) |

## 導入方法

1. Luaファイルをダウンロードします。
2. Asepriteの `File > Scripts > Open Scripts Folder` を開きます。
3. ダウンロードしたLuaファイルを配置します。
4. `File > Scripts > Rescan Scripts Folder` を実行します。
5. Scriptsメニューから実行できます。

## 注意事項

- RGBカラーモード専用です。
- LuaとAseprite APIの学習を兼ねて制作した個人用ツールです。
- 継続的な更新やサポートは予定していません。
- 動作の保証はありません。

---

## English

Lua scripts for Aseprite that generate drawing guides for fisheye-style rooms and high-angle character illustrations.

Dimensions, camera position, camera pitch, focal length, distortion, and grids are customizable.
The room and character versions differ in their default settings.

### Installation

1. Download the Lua file from the table above.
2. Open `File > Scripts > Open Scripts Folder` in Aseprite.
3. Place the Lua file in the folder.
4. Select `File > Scripts > Rescan Scripts Folder`.
5. Run the script from the Scripts menu.

### Notes

- RGB color mode only.
- This is a personal tool created while learning Lua and the Aseprite API.
- No further updates or support are planned.
- Provided as-is, without warranty.

---

## License / ライセンス

The Unlicense

利用・改変・再配布など、ご自由にお使いください。

Feel free to use, modify, and redistribute the code.

<img width="1507" height="1017" alt="Preview" src="https://github.com/user-attachments/assets/70c11d44-8be8-47e3-b1be-4df3c35d1ec6" />

<img width="1576" height="1078" alt="image" src="https://github.com/user-attachments/assets/ea0eb992-4f29-4ee4-9add-f5f0e17e02f8" />
