# Backlog: NVIDIA RTX 4060 creative and AI stack

Owner: Rizal Valry. Last update: 2026-12-10.
Read this file first when continuing on another device. Detail per phase lives in `docs/`.

## Current status

- Phase: P0 Discovery (belum dimulai).
- Hardware target: ROG Ally di rumah + NVIDIA GeForce RTX 4060 8 GB (Ada Lovelace).
- Blocker pertama: ROG Ally memakai AMD Ryzen Z1 / Z1 Extreme dengan iGPU Radeon. Semua tool CUDA di repo ini hanya jalan kalau RTX 4060 terhubung sebagai eGPU (ROG XG Mobile atau enclosure USB4/Thunderbolt). Task `P0-01` wajib selesai sebelum task lain.

## Cara membaca backlog

| Kolom | Arti |
|-------|------|
| ID | `P<phase>-<nomor>`. Phase mengikuti SDLC di `docs/sdlc.md`. |
| Prioritas | MoSCoW: Must, Should, Could, Won't (untuk sekarang). |
| SP | Story point, skala Fibonacci 1-2-3-5-8. Estimasi, bukan hasil ukur. |
| Depends | ID task yang harus Done lebih dulu. |
| Acceptance | Kondisi yang dicek. Test case lengkap ada di `docs/test-plan.md`. |
| Output | Artefak yang harus ada setelah task Done. |

Status: `Todo`, `In progress`, `Blocked`, `Done`. Pindahkan task ke `Done` hanya kalau acceptance sudah dicek dan output sudah ada.

## Definition of Ready (DoR)

1. Tujuan task jelas dan bisa dicek dalam satu sesi.
2. Dependency sudah Done.
3. Kebutuhan VRAM, RAM, dan disk sudah diketahui (lihat `docs/test-plan.md` bagian budget).
4. Sumber install resmi (repo GitHub atau situs vendor) sudah ditentukan.

## Definition of Done (DoD)

1. Install berjalan dari langkah yang tertulis, tanpa langkah tambahan yang tidak dicatat.
2. Smoke test lulus dan hasilnya (log, screenshot, atau file output) tersimpan di `reports/<ID>/`.
3. Angka VRAM puncak dan waktu proses dicatat sebagai hasil ukur, bukan perkiraan.
4. `task.md` dan dokumen terkait sudah diperbarui, lalu commit dan push.

---

## P0 Discovery dan hardware baseline

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P0-01 | Konfirmasi topologi hardware: model ROG Ally (Z1, Z1 Extreme, Ally X), jenis koneksi RTX 4060 (XG Mobile, USB4, Thunderbolt), RAM, sisa disk | Must | 2 | - | `nvidia-smi` menampilkan RTX 4060 dengan 8 GB VRAM saat eGPU terpasang | `reports/P0-01/hardware.md` | Todo |
| P0-02 | Jalankan `scripts/check-env.ps1` untuk baseline driver, CUDA, Python, Git, disk, RAM | Must | 1 | P0-01 | Script selesai dengan status `PASS` atau daftar `FAIL` yang jelas | `reports/env-*.json` | Todo |
| P0-03 | Tetapkan lokasi data: drive untuk model (minimal 150 GB kosong), folder output, folder cache Hugging Face | Must | 1 | P0-01 | Variabel `HF_HOME` dan folder model sudah dibuat di drive non-sistem | `reports/P0-03/storage.md` | Todo |
| P0-04 | Ukur baseline performa eGPU: suhu, power limit, bandwidth link PCIe | Should | 2 | P0-02 | Satu run benchmark tercatat (contoh: Blender Benchmark atau `nvidia-smi -q -d PERFORMANCE`) | `reports/P0-04/baseline.md` | Todo |

## P1 Environment foundation

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P1-01 | Install NVIDIA Studio Driver terbaru (atau Game Ready kalau fokus game) lewat NVIDIA App | Must | 1 | P0-02 | `nvidia-smi` jalan, versi driver tercatat | Versi driver di `reports/P1-01/` | Todo |
| P1-02 | Install Git, Python 3.10 dan 3.11 (lewat `py` launcher), Visual C++ Redistributable, 7-Zip | Must | 1 | P1-01 | `git --version`, `py -3.10 --version`, `py -3.11 --version` lulus | Log versi | Todo |
| P1-03 | Install Stability Matrix sebagai package manager utama, set shared model folder ke drive dari P0-03 | Must | 2 | P1-02 | Stability Matrix terbuka dan model folder menunjuk ke drive data | Screenshot setting | Todo |
| P1-04 | Install CUDA Toolkit 12.x hanya kalau ada tool yang compile extension (Nerfstudio, InstantMesh) | Should | 2 | P1-02 | `nvcc --version` cocok dengan versi PyTorch CUDA yang dipakai | Log versi | Todo |
| P1-05 | Buat konvensi environment: satu venv per tool, file `requirements.lock` per tool | Must | 1 | P1-02 | Template folder `tools/<nama>/` ada di repo | `docs/sdlc.md` bagian konvensi | Todo |

## P2 Generative art (Epic E1)

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P2-01 | Install ComfyUI lewat Stability Matrix | Must | 2 | P1-03 | UI terbuka di `http://127.0.0.1:8188`, workflow default menghasilkan gambar | `reports/P2-01/smoke.png` | Todo |
| P2-02 | Jalankan SDXL dan SD3.5 Medium; catat VRAM puncak dan detik per gambar 1024x1024 | Must | 3 | P2-01 | VRAM puncak di bawah 8 GB tanpa error OOM | `reports/P2-02/metrics.md` | Todo |
| P2-03 | Jalankan FLUX.1 schnell versi GGUF (Q4/Q5) atau FP8 dengan offload ke RAM | Should | 3 | P2-02 | Satu gambar 1024x1024 selesai; waktu dan VRAM dicatat | `reports/P2-03/` | Todo |
| P2-04 | Install Krita + Krita AI Diffusion, sambungkan ke ComfyUI lokal | Should | 2 | P2-01 | Live painting menghasilkan update gambar dari sketsa | Screen recording pendek | Todo |
| P2-05 | Install StreamDiffusion, build engine TensorRT, jalankan demo webcam | Could | 5 | P2-01, P1-04 | Webcam img2img berjalan; FPS dicatat | `reports/P2-05/fps.md` | Todo |

## P3 AI 3D (Epic E2)

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P3-01 | Install Blender, aktifkan OptiX di Preferences > System | Must | 1 | P1-01 | Render scene contoh memakai OptiX | Render PNG + waktu render | Todo |
| P3-02 | Install TripoSR, konversi satu gambar ke `.glb` | Must | 3 | P1-02 | File `.glb` terbuka di Blender tanpa error | `reports/P3-02/output.glb` | Todo |
| P3-03 | Install InstantMesh, bandingkan hasil dengan TripoSR untuk gambar yang sama | Could | 5 | P3-02, P1-04 | Dua mesh tersimpan, perbandingan kualitas dan waktu tertulis | `reports/P3-03/compare.md` | Todo |
| P3-04 | Install Nerfstudio, latih Gaussian Splatting (`splatfacto`) dari video 30 detik | Could | 8 | P1-04 | Viewer menampilkan scene; VRAM dan durasi training dicatat | `reports/P3-04/` | Todo |

## P4 Audio dan musik (Epic E3)

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P4-01 | Install AudioCraft, generate 15 detik musik dengan MusicGen small atau medium | Must | 3 | P1-02 | File `.wav` terdengar wajar; waktu generate dicatat | `reports/P4-01/sample.wav` | Todo |
| P4-02 | Install Stable Audio Tools, generate SFX pendek | Should | 3 | P1-02 | File audio tersimpan; VRAM dicatat | `reports/P4-02/` | Todo |
| P4-03 | Install RVC WebUI, eksperimen konversi suara sendiri (bukan suara orang lain tanpa izin) | Could | 5 | P1-02 | Inference dari model sendiri berjalan | `reports/P4-03/` | Todo |

## P5 NVIDIA playground untuk ROG Ally (Epic E4)

Detail, prasyarat, dan alasan tiap item ada di `docs/rog-ally-playground.md`.

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P5-01 | NVIDIA App: DLSS override (model transformer), RTX HDR, RTX Dynamic Vibrance, Instant Replay | Must | 1 | P1-01 | Satu game memakai DLSS override; satu clip Instant Replay tersimpan | Clip + screenshot overlay | Todo |
| P5-02 | DLSS 3 Frame Generation di game yang mendukung (RTX 40 series) | Should | 1 | P5-01 | FPS dengan dan tanpa Frame Generation dicatat | `reports/P5-02/fps.md` | Todo |
| P5-03 | NVIDIA Broadcast: noise removal, virtual background, eye contact untuk meeting dan stream | Should | 1 | P1-01 | Mic dan kamera virtual Broadcast terbaca di Teams atau OBS | Screenshot | Todo |
| P5-04 | RTX Video Super Resolution dan RTX Video HDR di Chrome atau Edge | Should | 1 | P1-01 | Indikator aktif di NVIDIA App saat memutar video | Screenshot | Todo |
| P5-05 | ChatRTX: chatbot lokal untuk folder dokumen pribadi | Could | 2 | P1-01 | Jawaban mengutip file dari folder lokal | Screenshot | Todo |
| P5-06 | RTX Remix: remaster game lama DirectX 8/9 dengan path tracing | Could | 5 | P1-01 | Satu game lama jalan dengan Remix runtime | Screenshot sebelum dan sesudah | Todo |
| P5-07 | Stream game dari setup eGPU ke HP lewat Sunshine + Moonlight (encoder NVENC AV1) | Could | 2 | P1-01 | Moonlight di HP tersambung, latency dicatat | `reports/P5-07/` | Todo |
| P5-08 | OBS dengan encoder NVENC AV1 untuk rekam atau stream handheld gameplay | Could | 1 | P1-01 | Rekaman 1080p60 tanpa frame drop signifikan | Sample video | Todo |
| P5-09 | NVIDIA Warp: simulasi fisika Python di GPU (kain, partikel, fluida) | Could | 3 | P1-02 | Contoh `warp/examples` jalan dan output USD terbuka di Blender | `reports/P5-09/` | Todo |
| P5-10 | Webcam toy: StreamDiffusion + NVIDIA Broadcast virtual camera ke OBS | Could | 3 | P2-05, P5-03 | Efek AI real-time tampil di OBS | Screen recording | Todo |

### P5 lanjutan: local LLM Qwen4-35B-A3B (Epic E5)

Detail, budget memori, dan sumber ada di `docs/local-llm-playground.md`. Syarat: RAM + VRAM gabungan minimal sekitar 24 GB; ROG Ally X (24 GB RAM) jauh lebih nyaman daripada Ally 16 GB.

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P5-11 | Install llama.cpp build CUDA dan LM Studio; uji model kecil yang muat penuh di 8 GB sebagai baseline | Should | 2 | P1-01 | `llama-server` menjawab di `http://127.0.0.1:8080`; tok/s baseline tercatat | `reports/P5-11/metrics.md` | Todo |
| P5-12 | Jalankan Qwen4-35B-A3B GGUF (IQ3 untuk RAM 16 GB, UD-IQ4_XS untuk RAM 24 GB) dengan `--n-cpu-moe`, tuning sampai VRAM hampir penuh | Should | 3 | P5-11, P0-01 | Model menjawab tanpa OOM; tok/s, VRAM puncak, RAM puncak tercatat | `reports/P5-12/metrics.md` | Todo |
| P5-13 | Uji klaim Atomic.Chat (3x lebih cepat dari llama.cpp di 8 GB) dengan prompt yang sama | Could | 2 | P5-12 | Tabel tok/s Atomic.Chat vs llama.cpp vs LM Studio | `reports/P5-13/compare.md` | Todo |
| P5-14 | Asisten coding offline: sambungkan `llama-server` ke VS Code (Continue atau Cline) | Could | 2 | P5-12 | Satu tugas coding kecil selesai lewat model lokal | Screenshot | Todo |
| P5-15 | Game yang ditulis ulang saat dimainkan: harness agent menulis `game.html`, browser hot-reload saat file berubah | Could | 5 | P5-12 | Game berubah sesuai perintah chat tanpa restart manual | Screen recording | Todo |
| P5-16 | Kirim screenshot game ke model (input multimodal) supaya agent bisa memperbaiki bug visual | Could | 3 | P5-15 | Agent memperbaiki satu bug visual dari screenshot | `reports/P5-16/` | Todo |
| P5-17 | Boot LLM bare-metal tanpa OS dan driver (ide dari post Alexey Fateev) | Won't | - | - | Tidak berlaku: butuh RTX 3090 24 GB (SM86), sedangkan RTX 4060 adalah SM89 8 GB | - | Won't |

## P6 Integrasi dan pengujian

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P6-01 | Regression test: setelah update driver, ulangi smoke test P2-01, P3-01, P4-01 | Must | 2 | P2, P3, P4 | Semua smoke test lulus lagi | `reports/P6-01/<tanggal>.md` | Todo |
| P6-02 | Stress test: ComfyUI batch 20 gambar sambil memantau suhu dan throttling eGPU | Should | 2 | P2-02 | Tidak ada crash; suhu maksimum dicatat | `reports/P6-02/` | Todo |
| P6-03 | Pipeline end-to-end: gambar ComfyUI → TripoSR `.glb` → render Blender → musik MusicGen → video OBS | Should | 5 | P2-02, P3-02, P4-01 | Satu video showcase 30 detik jadi | `reports/P6-03/showcase.mp4` | Todo |

## P7 Release dan dokumentasi

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P7-01 | Tulis tabel hasil ukur (VRAM, waktu, FPS) di `readme.md` | Must | 2 | P6-01 | Semua angka berasal dari `reports/` | Tabel di `readme.md` | Todo |
| P7-02 | Tag release `v1.0` setelah P6 lulus | Should | 1 | P7-01 | Tag ada di GitHub | Git tag | Todo |

## P8 Maintenance

| ID | Task | Prioritas | SP | Depends | Acceptance | Output | Status |
|----|------|-----------|----|---------|------------|--------|--------|
| P8-01 | Cek bulanan: update driver, ComfyUI, custom node; jalankan P6-01 | Should | 1 | P7-02 | Laporan regression bulanan ada | `reports/P6-01/` | Todo |
| P8-02 | Bersihkan cache model yang tidak dipakai (target sisa disk minimal 50 GB) | Could | 1 | - | Sisa disk tercatat | Log | Todo |

## Risiko utama

| Risiko | Dampak | Mitigasi |
|--------|--------|----------|
| ROG Ally tanpa eGPU NVIDIA | Semua tool CUDA tidak jalan | P0-01 dulu. Alternatif tanpa eGPU: ComfyUI-Zluda atau DirectML di iGPU Radeon, dengan performa jauh lebih rendah |
| VRAM 8 GB tidak cukup untuk model besar | Error OOM | Pakai FP8, GGUF Q4/Q5, NF4, `--lowvram`, dan offload ke RAM |
| RAM ROG Ally 16 GB (Ally X 24 GB) dipakai bersama sistem | Offload lambat atau crash | Tutup aplikasi lain, set pagefile minimal 32 GB di drive data |
| Bandwidth link eGPU terbatas | Loading model lebih lambat dari desktop | Ukur di P0-04, simpan model di SSD internal |
| Konflik versi PyTorch dan CUDA antar tool | Tool rusak setelah install tool lain | Satu venv per tool (P1-05), Stability Matrix untuk tool yang didukung |
| RAM ROG Ally 16 GB terlalu kecil untuk Qwen4-35B-A3B Q4 (21-25 GB gabungan) | Swap ke disk, sangat lambat | Pakai quant 3-bit dan context kecil, atau pakai ROG Ally X 24 GB |
| Lisensi model (contoh FLUX.1 dev non-commercial) | Masalah hukum kalau dipakai komersial | Catat lisensi tiap model di `reports/<ID>/` |
