# Test plan: syarat install, proses, dan output

Dokumen ini berisi prasyarat install, budget resource, dan test case untuk setiap task di `task.md`. Semua angka di bagian budget adalah **target perkiraan**. Hasil ukur yang sebenarnya ditulis di `reports/<ID>/metrics.md`.

## 1. Prasyarat sistem

| Komponen | Minimum | Cara cek |
|----------|---------|----------|
| GPU | NVIDIA RTX 4060 8 GB terbaca oleh Windows | `nvidia-smi` |
| Driver | NVIDIA Studio atau Game Ready, rilis 2025 ke atas | `nvidia-smi --query-gpu=driver_version --format=csv` |
| OS | Windows 11 64-bit | `winver` |
| RAM | 16 GB (ROG Ally); disarankan 24 GB (Ally X) | `scripts/check-env.ps1` |
| Pagefile | Minimal 32 GB di drive data, untuk offload model | System Properties > Advanced > Performance |
| Disk | Minimal 150 GB kosong di SSD | `scripts/check-env.ps1` |
| Python | 3.10 dan 3.11 lewat `py` launcher | `py -0` |
| Git | 2.40 ke atas | `git --version` |
| CUDA Toolkit | 12.x, hanya untuk tool yang compile extension | `nvcc --version` |
| Daya | ROG Ally dan eGPU tersambung ke charger, mode Turbo di Armoury Crate | Armoury Crate SE |

## 2. Budget resource per tool (target, belum diukur)

| Tool | VRAM target | Disk | Catatan untuk 8 GB |
|------|-------------|------|--------------------|
| ComfyUI + SDXL | 6-8 GB | 7 GB per checkpoint | Aman di 1024x1024 |
| ComfyUI + SD3.5 Medium | 6-8 GB | 6 GB | Aman |
| ComfyUI + FLUX.1 schnell GGUF Q4 | 7-8 GB + offload RAM | 7 GB + text encoder | Wajib GGUF atau FP8; versi FP16 tidak muat |
| StreamDiffusion (SD-Turbo, TensorRT) | 4-6 GB | 5 GB | Build engine TensorRT perlu waktu sekali di awal |
| TripoSR | 6 GB | 2 GB | Resolusi marching cubes default |
| InstantMesh | 8 GB atau lebih | 10 GB | Bisa OOM; turunkan jumlah view atau resolusi |
| Nerfstudio splatfacto | 6-8 GB | Tergantung dataset | Batasi jumlah frame dan resolusi input |
| Blender OptiX | Tergantung scene | 1 GB | - |
| MusicGen small / medium | 3 GB / 6-8 GB | 2-6 GB | Large tidak disarankan di 8 GB |
| Stable Audio Open | 6-8 GB | 5 GB | - |
| RVC WebUI | 4 GB | 5 GB | - |

## 3. Tingkat test

| Tingkat | Tujuan | Kapan |
|---------|--------|-------|
| Smoke | Tool terbuka dan GPU terbaca | Setelah install |
| Functional | Use case utama menghasilkan output yang benar | Setelah smoke lulus |
| Performance | VRAM puncak, waktu proses, FPS tercatat | Setelah functional lulus |
| Stress | Tidak crash dan tidak throttling berat saat beban panjang | Sekali per tool berat (P6-02) |
| Regression | Smoke dan functional tetap lulus setelah update | Setiap update driver atau bulanan (P6-01) |

## 4. Cara mengukur

- VRAM puncak: jalankan `nvidia-smi --query-gpu=memory.used,temperature.gpu,power.draw,clocks.sm --format=csv -l 1 > reports\<ID>\gpu-log.csv` di terminal kedua selama test, lalu ambil nilai maksimum.
- Waktu proses: pakai angka dari log tool (contoh ComfyUI menulis `Prompt executed in X seconds`), atau `Measure-Command` di PowerShell.
- FPS game: overlay NVIDIA App (Alt+R) atau Frame View.

## 5. Test case

| TC | Task | Tingkat | Langkah | Hasil yang diharapkan |
|----|------|---------|---------|-----------------------|
| TC-00 | P0-02 | Smoke | `powershell -ExecutionPolicy Bypass -File scripts\check-env.ps1` | Status `PASS`, file `reports/env-*.json` terbentuk |
| TC-01 | P1-01 | Smoke | `nvidia-smi` | Nama GPU berisi `RTX 4060`, memori total sekitar 8188 MiB |
| TC-02 | P1-05 | Smoke | Di venv tool: `python -c "import torch; print(torch.cuda.is_available())"` | `True` |
| TC-10 | P2-01 | Smoke | Buka ComfyUI, jalankan workflow default | Gambar 512x512 tersimpan di folder output |
| TC-11 | P2-02 | Performance | SDXL 1024x1024, 30 step, sampler euler | Tidak OOM; VRAM puncak dan detik per gambar tercatat |
| TC-12 | P2-03 | Functional | FLUX.1 schnell GGUF, 4 step, 1024x1024 | Gambar sesuai prompt; waktu tercatat |
| TC-13 | P2-04 | Functional | Krita: sketsa sederhana, mode Live | Hasil gambar berubah mengikuti goresan |
| TC-14 | P2-05 | Performance | StreamDiffusion demo webcam | FPS tercatat; target di atas 10 FPS |
| TC-20 | P3-01 | Functional | Blender: render scene contoh dengan OptiX | Render selesai; waktu tercatat |
| TC-21 | P3-02 | Functional | TripoSR: satu gambar objek dengan background polos | File `.glb` terbuka di Blender |
| TC-22 | P3-04 | Performance | `ns-train splatfacto` dari 150 frame | Viewer menampilkan scene; durasi training tercatat |
| TC-30 | P4-01 | Functional | MusicGen: prompt "lofi hip hop, 90 bpm", durasi 15 detik | File `.wav` 15 detik |
| TC-31 | P4-02 | Functional | Stable Audio: prompt SFX "door creak" | File audio tersimpan |
| TC-40 | P5-01 | Functional | Aktifkan DLSS override di satu game | Overlay menunjukkan preset DLSS yang dipilih |
| TC-41 | P5-02 | Performance | Benchmark game dengan Frame Generation on dan off | FPS kedua mode tercatat |
| TC-42 | P5-07 | Performance | Moonlight dari HP ke Sunshine | Tersambung; latency di overlay Moonlight tercatat |
| TC-50 | P6-02 | Stress | ComfyUI batch 20 gambar SDXL | Tidak crash; suhu GPU maksimum tercatat |
| TC-51 | P6-03 | Functional | Pipeline end-to-end | File `showcase.mp4` 30 detik |

## 6. Format laporan per task

Simpan di `reports/<ID>/metrics.md`:

```markdown
# <ID> <nama tool>
Tanggal: YYYY-MM-DD
Driver: <versi>  |  Tool: <versi atau commit>  |  Model: <nama + kuantisasi>  |  Lisensi model: <lisensi>
| Metrik | Hasil ukur |
|--------|------------|
| VRAM puncak | ... MiB |
| Waktu proses | ... detik |
| FPS | ... |
| Suhu GPU maksimum | ... °C |
Hasil test: PASS / FAIL
Catatan: <langkah tambahan, error, workaround>
```
