# NVIDIA RTX 4060 (Ada Lovelace) Creative & AI Stack

Kurasi repository, tool, dan platform kreatif untuk memaksimalkan **NVIDIA GeForce RTX 4060 (8GB VRAM, Ada Lovelace, native FP8)** di bidang *generative art*, *3D modeling*, *audio/music*, dan *real-time visual pipelines*.

> **Catatan hardware.** Target pemakaian adalah ROG Ally di rumah. ROG Ally memakai APU AMD, jadi semua tool di bawah ini membutuhkan RTX 4060 yang tersambung sebagai eGPU (ROG XG Mobile atau enclosure USB4/Thunderbolt). Cek dulu dengan task `P0-01` di `task.md`.

## Mulai dari sini

| Dokumen | Isi |
|---------|-----|
| [`task.md`](task.md) | Backlog per phase P0-P8: prioritas, story point, dependency, acceptance, output |
| [`docs/sdlc.md`](docs/sdlc.md) | Alur SDLC per tool, konvensi folder, environment, dan commit |
| [`docs/test-plan.md`](docs/test-plan.md) | Prasyarat install, budget VRAM, test case, format laporan |
| [`docs/rog-ally-playground.md`](docs/rog-ally-playground.md) | Fitur NVIDIA untuk hiburan dan eksperimen di ROG Ally |
| [`docs/local-llm-playground.md`](docs/local-llm-playground.md) | Qwen4-35B-A3B lokal di 8 GB VRAM, agent yang menulis game saat dimainkan |
| [`scripts/check-env.ps1`](scripts/check-env.ps1) | Cek baseline GPU, driver, Python, Git, RAM, disk |

## 1. Generative Art & Node-Based Visual Studio
- **ComfyUI** — `https://github.com/comfyanonymous/ComfyUI`
  Workflow berbasis *node graph* yang mendukung optimasi **FP8** di arsitektur Ada Lovelace agar model seperti FLUX.1 atau SD3.5 lebih hemat VRAM 8GB.
- **Krita AI Diffusion** — `https://github.com/Acly/krita-ai-diffusion`
  Integrasi ComfyUI di dalam Krita untuk *live painting* dan iterasi konsep visual secara *real-time*.
- **StreamDiffusion** — `https://github.com/cumulo-autumn/StreamDiffusion`
  Pipeline difusi berkecepatan tinggi berbasis **TensorRT** untuk pemrosesan video/webcam *real-time*.

## 2. AI 3D Modeling, Mesh & Texture Generation
- **TripoSR** — `https://github.com/VAST-AI-Research/TripoSR`
  Konversi gambar/sketsa 2D menjadi aset 3D (`.obj` / `.glb`) secara lokal dengan cepat di VRAM 8GB.
- **InstantMesh** — `https://github.com/TencentARC/InstantMesh`
  Generasi *mesh* 3D multi-view dari input gambar tunggal untuk kebutuhan *prototyping* aset 3D.
- **Nerfstudio** — `https://github.com/nerfstudio-project/nerfstudio`
  Framework rekonstruksi 3D (termasuk *3D Gaussian Splatting*) dari rekaman video/foto dengan akselerasi CUDA.
- **Blender** — `https://www.blender.org`
  *3D suite* dengan akselerasi **OptiX Ray Tracing** dan dukungan *add-on* tekstur/generatif AI.

## 3. Audio, Musik & Suara Generatif
- **AudioCraft (MusicGen)** — `https://github.com/facebookresearch/audiocraft`
  Generasi musik dan audio berbasis teks/melodi referensi.
- **Stable Audio Tools** — `https://github.com/Stability-AI/stable-audio-tools`
  Pembuatan sampel audio, *backing track*, dan *sound effect* (SFX).
- **Retrieval-based Voice Conversion (RVC)** — `https://github.com/RVC-Project/Retrieval-based-Voice-Conversion-WebUI`
  Eksperimen konversi vokal dan instrumen berbasis CUDA.

## 4. Hub, Launcher & Ekosistem Resmi
- **Stability Matrix** — `https://github.com/LykosAI/StabilityMatrix`
  *Package manager* terisolasi untuk mengelola ComfyUI, Kohya_ss, dan *tool* generatif tanpa bentrok *environment* Python.
- **Hugging Face Spaces** — `https://huggingface.co/spaces`
  Eksplorasi demo dan model kreatif terbaru sebelum dijalankan secara lokal.
- **NVIDIA Developer / NIM & TensorRT** — `https://build.nvidia.com`
  Portal resmi NVIDIA untuk pengujian model serta optimasi inferensi **TensorRT / FP8** pada arsitektur Ada Lovelace.

## 5. NVIDIA Playground (ROG Ally + eGPU)
DLSS override dan Frame Generation, RTX HDR, Instant Replay, NVIDIA Broadcast, RTX Video Super Resolution, ChatRTX, RTX Remix, Sunshine + Moonlight, OBS NVENC AV1, NVIDIA Warp, dan local LLM Qwen4-35B-A3B. Detail dan syarat ada di [`docs/rog-ally-playground.md`](docs/rog-ally-playground.md).

## Hasil ukur
Belum ada. Tabel VRAM, waktu proses, dan FPS diisi dari `reports/` setelah phase P6 selesai (task `P7-01`).
