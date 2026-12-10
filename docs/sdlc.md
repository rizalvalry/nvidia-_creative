# SDLC: alur kerja per tool

Setiap tool di backlog (`task.md`) melewati tahap yang sama. Tujuannya: setiap install bisa diulang, setiap hasil bisa dicek, dan setiap angka berasal dari hasil ukur.

## Tahapan

```mermaid
flowchart LR
    A[1. Requirement] --> B[2. Design]
    B --> C[3. Install]
    C --> D[4. Test]
    D -->|lulus| E[5. Release]
    D -->|gagal| C
    E --> F[6. Maintain]
    F -->|update driver atau tool| D
```

| Tahap | Kegiatan | Gate keluar | Output |
|-------|----------|-------------|--------|
| 1. Requirement | Tentukan use case, model yang dipakai, budget VRAM, RAM, dan disk | DoR di `task.md` terpenuhi | Baris task di `task.md` |
| 2. Design | Pilih cara install (Stability Matrix, venv manual, installer vendor), versi Python, versi PyTorch CUDA | Versi sudah dikunci dan tidak bentrok dengan tool lain | Catatan di `reports/<ID>/design.md` |
| 3. Install | Ikuti langkah resmi repo; catat setiap langkah tambahan | Tool bisa dibuka tanpa error | `requirements.lock` atau versi installer |
| 4. Test | Jalankan smoke test dan functional test dari `docs/test-plan.md` | Semua test Must lulus | Log dan file output di `reports/<ID>/` |
| 5. Release | Update `readme.md` dan `task.md`, commit, push | DoD terpenuhi | Commit di `main` |
| 6. Maintain | Update bulanan, regression test (P6-01) | Regression lulus | `reports/P6-01/<tanggal>.md` |

## Konvensi folder

```
nvidia-_creative/
├── readme.md            daftar tool dan tabel hasil ukur
├── task.md              backlog dan status
├── docs/                sdlc, test plan, playground ROG Ally
├── scripts/             script cek environment
├── tools/<nama>/        catatan install per tool (bukan source code tool)
│   ├── install.md
│   └── requirements.lock
└── reports/<ID>/        bukti test: log, metrics.md, sample output kecil
```

Model, checkpoint, dan output besar tidak masuk Git. Simpan di drive data dari task `P0-03`. File `.gitignore` sudah memblokir ekstensi model umum.

## Konvensi environment

1. Satu venv per tool: `py -3.10 -m venv tools\<nama>\.venv`. Jangan install ke Python global.
2. Kunci versi setelah install berhasil: `pip freeze > tools\<nama>\requirements.lock`.
3. Install PyTorch dari index resmi sesuai versi CUDA, contoh `pip install torch --index-url https://download.pytorch.org/whl/cu124`.
4. Cek GPU terbaca sebelum lanjut: `python -c "import torch; print(torch.cuda.is_available(), torch.cuda.get_device_name(0))"`.
5. Satu variabel cache untuk semua tool: `HF_HOME=E:\ai-cache\huggingface` (sesuaikan drive).

## Branch dan commit

- `main` selalu berisi status terakhir yang sudah dicek.
- Format commit: `<ID>: <ringkasan>`, contoh `P2-02: record SDXL and SD3.5 metrics`.
- Satu task boleh beberapa commit; task baru `Done` setelah DoD terpenuhi.
