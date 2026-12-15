# Cara memasang di Roblox Studio

1. Di panel **Explorer**, klik kanan **ServerScriptService**, pilih **Insert Object → Folder**, lalu beri nama `VoxelAssets`.
2. Buka setiap file `.lua` di folder `ServerScriptService/VoxelAssets` pada paket ini. Di Roblox Studio, buat satu **ModuleScript** di dalam folder `VoxelAssets` untuk tiap file, total 10. Gunakan nama file tanpa `.lua`, misalnya `PaletteModule`. Ganti seluruh isi ModuleScript dengan isi file, lalu simpan.
3. Buat **Script** langsung di **ServerScriptService** dan beri nama `BuildVoxelAssets`. Ganti seluruh isinya dengan isi file `BuildVoxelAssets.lua`, lalu simpan.
4. Di **StarterPlayer → StarterPlayerScripts**, buat dua **LocalScript** bernama `KerisEffects` dan `KerisMovement`. Salin isi file `.lua` dengan nama yang sama ke masing-masing script, lalu simpan.
5. Untuk place lokal, gunakan **Avatar → Character** untuk membuat rig blok R6. Pindahkan rig ke **StarterPlayer**, beri nama `StarterCharacter`, dan pastikan semua bagian tubuhnya tidak di-Anchor. Jika sudah ada `StarterCharacter` R6, lewati langkah ini.
6. Setelah game tersimpan di Roblox, buka **Avatar → Settings → ⋯**, pilih **R6 Only**, lalu simpan pengaturan.
7. Buka panel **Output**, lalu tekan **Play**. Periksa apakah karakter memakai R6, keenam keris muncul di hotbar dan apakah ada pesan kesalahan berwarna merah di Output.
