# PVZ Fusion 4.2 (PC) — Reverse Engineering Report

## 1. Trạng thái công cụ REA (`reverse-engineer-anything`)
- Skill `reverse-engineer-anything` (`v64`) đã được nạp, nhưng **REA MCP server / `rea` CLI** chưa chạy được trên máy vì chưa cài **Node.js (`22.23.4+` / `24.22.1+` / `26.12.1+`)** và chưa có engine dịch ngược mã máy (**Ghidra / Hopper / IDA**).
- Các dữ liệu trong [docs/re/](re/) là kết quả **kiểm tra tĩnh cục bộ** bằng Python (`UnityPy` + parser IL2CPP metadata v31), **không phải** Evidence từ REA MCP và **chưa decompile mã máy x86_64** của `GameAssembly.dll`.

## 2. Thông tin nhị phân & Unity Runtime đã xác minh
Nguồn: `/Users/milanvu/Downloads/PC_PVZ-Fusion-4.2.zip` (`LanPiaoPiao` / `PlantsVsZombiesRH`)
- **Unity Version:** `2022.3.62f1c1` (`data.unity3d`), `2022.3.54f1` (`unity default resources`)
- **`GameAssembly.dll`:**
  - Kiến trúc: PE `0x8664` (`x86_64`, Windows)
  - SHA-256: `e28041c9de2a36f884bd28f7ea16cd8635f7e68dd7cfab8968c3893408871c21`
- **`PlantsVsZombiesRH_Data/il2cpp_data/Metadata/global-metadata.dat`:**
  - IL2CPP Metadata Version: `31`
  - `16,265` TypeDefinitions, `68,530` FieldDefinitions, `132,429` MethodDefinitions
  - SHA-256: `b98fc5e84b2ce9716773c1ab0a18621991cabbb9bfd23156248371b030ad2563`
- **Thành phần chính (`ScriptingAssemblies.json` & `MonoScript`):**
  - `Assembly-CSharp` (`2,208` scripts), `NewPVZ` (`122` scripts), `Core`
  - `URP 2D`, `spine-unity` / `spine-csharp`, `UniTask`, `Unity.Burst`, `0Harmony`, `Newtonsoft.Json`, `SimpleFileBrowser`

## 3. Tài nguyên & cấu trúc đã trích xuất (`docs/re/`)
- [il2cpp_enums.json](re/il2cpp_enums.json): Danh sách tên enum từ IL2CPP metadata:
  - `PlantType`: `784` mục (`Nothing`, `Peashooter`, `SunFlower`, `CherryBomb`, `WallNut`, ...)
  - `ZombieType`: `244` mục (`Nothing`, `NormalZombie`, `FlagZombie`, `ConeZombie`, ...)
  - `BulletType`: `266` mục (`Bullet_pea`, `Bullet_cherry`, `Bullet_nut`, ...)
- [il2cpp_core_types.json](re/il2cpp_core_types.json): Các trường của `BoardData`, `BoardSpawner`, `MixData` (`_recipes`, `_recipes_random`, `_parentNodes`, `BaseOfUltimatePlants`), `SaveBoardData`, `NewPVZ.PlantFusionRecipes`, `NewPVZ.BoardSpawner`.
- [LawnStrings.json](re/LawnStrings.json): `762` cây kèm mô tả chỉ số & công thức text.
- [ZombieStrings.json](re/ZombieStrings.json): `242` zombie kèm chỉ số máu, tốc độ, sát thương cắn.
- [PlantEvolutionData.json](re/PlantEvolutionData.json): Cấu hình lộ trình tiến hóa/nâng cấp cây.
- [DetailStrings.json](re/DetailStrings.json), [TalentData.json](re/TalentData.json), [Goods.json](re/Goods.json): Luật chơi, hệ thống talent và vật phẩm.
- Trong `data.unity3d` còn có `18,654` `Sprite`, `4,343` `Texture2D`, `185` `AudioClip`, `2,778` `AnimationClip`.

## 4. Phần chưa thể dịch ngược (cần REA + Ghidra/Hopper)
- Pseudocode logic trong `GameAssembly.dll` (cách `MixData._recipes` nạp bảng công thức fusion bằng code, logic AI/skill đặc biệt của từng cây fusion & zombie, hành vi va chạm đạn/khung hình).
- Để dùng REA MCP phân tích tiếp mã máy `GameAssembly.dll`:
  1. Cài **Node.js** (`22.23.4+` / `24.22.1+` / `26.12.1+`).
  2. Cài **Ghidra** hoặc **Hopper**.
  3. Chạy `npx rea-agents@latest setup --client antigravity` và khởi động lại Antigravity.
