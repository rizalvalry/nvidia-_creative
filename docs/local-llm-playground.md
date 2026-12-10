# Local LLM playground: Qwen4-35B-A3B di RTX 4060 8 GB

Ide dari tiga post X (2026-12-07 sampai 2026-12-10): Qwen4-35B-A3B dijalankan lokal di GPU consumer, lalu dipakai sebagai agent yang menulis dan hot-reload game kecil sambil game itu dimainkan. Task terkait ada di `task.md` phase P5 (P5-11 sampai P5-16).

## Fakta yang sudah dicek

| Item | Status | Sumber |
|------|--------|--------|
| Qwen4-35B-A3B rilis 4 Desember 2026, Apache 2.0, MoE 35B total dengan sekitar 3B aktif per token, context native 1M, input multimodal | Terkonfirmasi beberapa sumber | Unsloth docs, NVIDIA forum, artikel komunitas |
| GGUF 4-bit butuh sekitar 21-25 GB gabungan RAM + VRAM | Dari artikel komunitas, belum diukur di sini | computingforgeeks, alphasignal |
| llama.cpp punya `--cpu-moe` dan `--n-cpu-moe N` untuk menaruh expert di RAM dan layer lain di GPU | Terdokumentasi | Panduan llama.cpp MoE offload, guide Atomic Chat |

## Klaim dari post X (Not verified)

| Klaim | Catatan untuk setup ini |
|-------|-------------------------|
| Atomic.Chat: Qwen4 35B jalan sampai 3x lebih cepat di 8 GB VRAM; RTX 4060 Ti 74-80 tok/s vs llama.cpp 28 tok/s, RAM 9.9 GB | Klaim vendor. Tidak jelas varian 4060 Ti 8 GB atau 16 GB. Wajib diukur sendiri di P5-12 |
| Alexey Fateev: boot Qwen4 di RTX 3090 tanpa OS, tanpa driver NVIDIA, dengan kernel asm SM86 dan Tiny C compiler; agent menulis dan hot-reload game C sambil dimainkan, 145-150 tok/s | Butuh RTX 3090 24 GB (SM86). RTX 4060 adalah SM89 dengan 8 GB, jadi bare-metal ini tidak bisa diulang. Yang bisa ditiru adalah konsep agent + hot-reload (P5-15) |
| DanimanX: RX 9070 XT 16 GB, 128K context, sekitar 95-130 tok/s lewat RustingStrata | Hardware AMD, hanya sebagai pembanding |

## Budget memori di ROG Ally + eGPU

| Konfigurasi | RAM + VRAM | Perkiraan |
|-------------|------------|-----------|
| ROG Ally Z1 / Z1 Extreme (16 GB RAM) + RTX 4060 8 GB | 24 GB | Sangat ketat untuk Q4 21-25 GB karena Windows memakai 4-6 GB RAM. Coba quant 3-bit (IQ3) dulu, context kecil (8K-16K) |
| ROG Ally X (24 GB RAM) + RTX 4060 8 GB | 32 GB | Q4 (UD-IQ4_XS) realistis dengan `--n-cpu-moe` |
| Pembanding: model kecil yang muat penuh di 8 GB | - | Pakai sebagai baseline kalau 35B terlalu lambat |

Bandwidth link eGPU ikut menentukan kecepatan, karena expert yang ada di RAM tetap dibaca terus. Angka tok/s dari desktop tidak bisa langsung dipakai.

## Langkah coba

1. Install llama.cpp build CUDA (release Windows `llama-*-bin-win-cuda-*.zip`) atau LM Studio.
2. Download quant dari Unsloth, contoh `unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS` (atau quant 3-bit untuk RAM 16 GB).
3. Jalankan server, mulai dengan semua expert di RAM, lalu turunkan angka `--n-cpu-moe` sampai VRAM hampir penuh:
   ```powershell
   llama-server -hf unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS -ngl 99 --n-cpu-moe 40 -c 16384 --port 8080
   ```
4. Catat tok/s prompt processing dan generation, VRAM puncak, RAM puncak di `reports/P5-12/metrics.md`.
5. Ulangi dengan Atomic.Chat di prompt yang sama untuk membandingkan klaim 3x lebih cepat.

## Ide mainan

| Ide | Cara | Task |
|-----|------|------|
| Benchmark adu engine | llama.cpp vs Atomic.Chat vs LM Studio, prompt yang sama (contoh: "buat game Tetris HTML") | P5-13 |
| Asisten coding offline | Sambungkan `llama-server` (OpenAI-compatible API di port 8080) ke VS Code lewat Continue atau Cline | P5-14 |
| Game yang ditulis ulang saat dimainkan | Harness Python kecil: agent menulis `game.html`, browser reload otomatis saat file berubah; minta agent ganti warna, tambah musuh, ubah aturan sambil main | P5-15 |
| Mata untuk agent | Kirim screenshot game ke model (input multimodal) supaya agent bisa melihat bug visual | P5-16 |

## Sumber

- https://unsloth.ai/docs/models/qwen4
- https://forums.developer.nvidia.com/t/qwen4-35b-a3b-fp8-is-live/391093
- https://computingforgeeks.com/run-qwen4-35b-a3b-locally/
- https://alphasignal.ai/model/alibaba-s-qwen4-35b-a3b-runs-locally-on-24-gb-with-1m-token-context
- https://atomic.chat/blog/guides/how-to-run-qwen-4-35b-locally
- https://github.com/AtomicBot-ai/Atomic-Chat
- https://huggingface.co/blog/Doctor-Shotgun/llamacpp-moe-offload-guide
