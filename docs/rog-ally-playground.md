# NVIDIA playground untuk ROG Ally di rumah

Daftar fitur NVIDIA yang bisa dicoba untuk hiburan dan eksperimen, di luar stack kreatif utama. Task terkait ada di `task.md` phase P5.

## Syarat utama: eGPU NVIDIA

ROG Ally (Z1, Z1 Extreme) dan ROG Ally X memakai APU AMD dengan iGPU Radeon. Fitur di bawah ini hanya jalan kalau RTX 4060 tersambung sebagai eGPU:

| Opsi koneksi | Catatan |
|--------------|---------|
| ROG XG Mobile | Port khusus ROG Ally (Z1 dan Z1 Extreme), link PCIe lebih lebar dari USB4 |
| Enclosure USB4 / Thunderbolt | Bandwidth lebih kecil; performa game dan loading model lebih rendah dari XG Mobile |

Saat eGPU tidak terpasang, gunakan iGPU Radeon untuk game biasa saja. Pilihan AI tanpa NVIDIA (performa rendah): ComfyUI-Zluda, DirectML, atau Amuse (AMD).

## Daftar fitur

| # | Fitur | Kenapa seru | Syarat yang perlu dicek | Task |
|---|-------|-------------|-------------------------|------|
| 1 | NVIDIA App: DLSS override | Paksa model DLSS terbaru (transformer) di game lama yang belum update | RTX 20 series ke atas | P5-01 |
| 2 | DLSS 3 Frame Generation | FPS naik signifikan di game yang mendukung | RTX 40 series. DLSS 4 Multi Frame Generation hanya RTX 50, tidak berlaku untuk RTX 4060 | P5-02 |
| 3 | RTX HDR dan RTX Dynamic Vibrance | Game SDR jadi HDR dengan filter AI | Monitor HDR untuk RTX HDR | P5-01 |
| 4 | Instant Replay dan Highlights | Simpan momen game 30 detik terakhir dengan satu tombol | NVIDIA App overlay (Alt+Z) | P5-01 |
| 5 | NVIDIA Broadcast | Noise removal mic, virtual background, eye contact untuk meeting dan stream | RTX GPU, webcam | P5-03 |
| 6 | RTX Video Super Resolution dan RTX Video HDR | Video YouTube resolusi rendah jadi lebih tajam dan HDR | Chrome atau Edge, aktifkan di NVIDIA App | P5-04 |
| 7 | ChatRTX | Chatbot lokal yang membaca folder dokumen, foto, atau catatan sendiri, offline | RTX 30/40, VRAM 8 GB ke atas, disk besar | P5-05 |
| 8 | RTX Remix | Remaster game lama DirectX 8/9 (era 2000-an) dengan path tracing dan tekstur AI | RTX 40 disarankan; hanya game yang kompatibel | P5-06 |
| 9 | Sunshine + Moonlight | Main game dari setup eGPU di HP atau TV lain di rumah | Encoder NVENC; jaringan 5 GHz atau LAN | P5-07 |
| 10 | OBS + NVENC AV1 | Rekam dan stream dengan kualitas tinggi tanpa membebani CPU | Encoder AV1 tersedia di RTX 40 series | P5-08 |
| 11 | NVIDIA Warp | Simulasi kain, partikel, dan fluida di GPU dengan Python, output ke Blender | `pip install warp-lang` | P5-09 |
| 12 | Webcam AI toy | StreamDiffusion + Broadcast virtual camera: wajah berubah gaya anime atau lukisan secara real-time di OBS | P2-05 dan P5-03 selesai | P5-10 |

## Kandidat tambahan (Not verified untuk RTX 4060 8 GB)

Item di bawah ini menarik, tetapi kebutuhan hardware-nya belum saya cek terhadap RTX 4060 8 GB di eGPU. Cek halaman resmi sebelum dimasukkan ke backlog.

| Fitur | Yang perlu dicek |
|-------|------------------|
| Project G-Assist (asisten AI di overlay NVIDIA App) | Minimum VRAM dan dukungan GPU laptop atau eGPU |
| NVIDIA AI Blueprint 3D-guided generative AI (Blender + ComfyUI) | Minimum VRAM, kemungkinan di atas 8 GB |
| NVIDIA NIM di RTX AI PC | Model mana yang muat di 8 GB, butuh WSL2 |
| Audio2Face (animasi wajah dari suara) | Versi terbaru dan kebutuhan VRAM |
| Instant-NGP (NeRF cepat) | Status maintenance repo dan kompatibilitas CUDA 12 |
| NVIDIA Canvas (lukis pemandangan dengan AI) | Status ketersediaan aplikasi saat ini |

## Urutan coba yang disarankan

1. Pasang eGPU, update driver, buka NVIDIA App (P1-01).
2. Mulai dari yang instan: DLSS override, RTX HDR, Instant Replay, RTX Video (P5-01, P5-04).
3. Lanjut ke Broadcast dan OBS NVENC AV1 kalau ingin stream (P5-03, P5-08).
4. Coba Sunshine + Moonlight supaya bisa main dari sofa lewat HP (P5-07).
5. Akhir pekan: RTX Remix dan webcam AI toy (P5-06, P5-10).
