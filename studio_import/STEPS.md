# Memasang sistem Keris R6

1. Masukkan `KerisPackMotion.lua` sebagai **ModuleScript** bernama `KerisPackMotion` di **ReplicatedStorage**. Masukkan juga `KerisCombatStyles.lua` sebagai **ModuleScript** bernama `KerisCombatStyles` di **ReplicatedStorage**.
2. Di **ServerScriptService**, pasang `KerisFactory.lua` sebagai **ModuleScript** dan `KerisCombatServer.lua` sebagai **Script**. Gunakan nama file tanpa ekstensi. Jika memakai pembuat arena yang lama, ganti isi **BuildVoxelAssets** dengan file terbaru.
3. Pasang `KerisCombatClient.lua` sebagai **LocalScript** di **StarterPlayer → StarterPlayerScripts**. Jika ada **KerisMovement** dan **KerisEffects** dari versi sebelumnya, ganti dengan file terbaru. Hapus Tool lama dari **StarterPack** dan folder pajangan lama **Workspace → KerisPreviews** jika masih ada.
4. Untuk place lokal, gunakan rig R6 bernama **StarterCharacter** di **StarterPlayer**. Untuk pengalaman yang sudah tersimpan di Roblox, pilih **R6 Only** di **Avatar → Settings**.
5. Tekan **Play**. Pilih salah satu dari tujuh keris dan dekati **Dummy Keris** di dekat spawn. Klik atau tekan **SERANG** untuk kombo 1 → 2 → 3. Tekan **JURUS** untuk gerakan spesial dengan jeda enam detik.

Versi ini memakai kembali detail geometri keenam keris, dengan material SmoothPlastic, aura versi awal, dan efek tebasan singkat dari pack.

Server membangun `ReplicatedStorage.KerisWeapons` dan dummy jika belum ada. Dummy muncul lagi dua detik setelah kalah. Data pose Ninja diadaptasi ke R6, dan Ancient Slash memakai pose dari `CoolerGuy.rbxm`. Tekstur efek dipilih dari pack yang disediakan.
