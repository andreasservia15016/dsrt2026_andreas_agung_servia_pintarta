# Bagian Skematik (`skematik/`)

Folder ini menyimpan skematik utama dan simbol blok peak detector:
- `peak_detektor.sch` — Skematik rangkaian utama (Xschem).
- `peak_detektor.sym` — Simbol subcircuit 8 pin (`VCC`, `GND`, `VIN`, `RST`, `ibias1`, `ibias2`, `Vhold`, `Vout`).
- `peak_detektor_sch.spice` — Netlist SPICE hasil ekspor dari Xschem untuk keperluan LVS.

![Skematik Xschem](skematik/xschem_peak_detektor.png)

![Simbol Xschem](skematik/xschem_peak_detektor_sym.png)

## Cara Kerja Rangkaian

Rangkaian dibangun dari 24 komponen (`18` MOSFET, `3` kapasitor MIM, dan `3` resistor *high-resistance poly*):

1. **OTA 1 (`M1`–`M6`, `M10`, `M11`, `R2`, `C1`):**
   Pasangan input memakai pMOS LVT (`M10` di sisi `VIN` dan `M1` di sisi umpan balik `Vhold`) supaya tegangan input mendekati `0 V` tetap bisa masuk ke daerah kerja penguat. Tingkat kedua (`M5`, `M6`) diberi kompensasi Miller `C1` (`39 x 39 um`, sekitar `3.07 pF`) dan *nulling resistor* `R2` (`4.93 kOhm`) agar loop tidak berosilasi saat menggerakkan gate `M17`.

2. **Pengisi Puncak, Penahan, dan Reset (`M17`, `R9`, `C3`, `M18`):**
   Ketika `VIN > Vhold`, output OTA 1 turun sehingga pMOS `M17` menghantar dan mengisi kapasitor `C3` (`32 x 32 um`, sekitar `2.07 pF`) sampai `Vhold` menyamai `VIN`. Saat `VIN` turun di bawah `Vhold`, output OTA 1 naik mendekati `VCC` dan `M17` mati, sehingga tegangan puncak tertahan di `C3`. Resistor `R9` dipasang seri dengan `C3` untuk meredam *ringing*. Untuk mengosongkan tegangan yang ditahan, pin `RST` dinaikkan ke `1.8 V` sehingga nMOS `M18` (`nfet_01v8` regular-Vt untuk menekan arus bocor) menarik `Vhold` ke `GND`.

3. **OTA 2 (`M7`–`M9`, `M12`–`M16`, `R3`, `C2`):**
   Struktur transistornya sama dengan OTA 1 dengan kapasitor kompensasi `C2` (`2.07 pF`). Blok ini dipasang sebagai *unity-gain buffer* agar pembacaan di pin `Vout` tidak menyedot muatan dari kapasitor `C3`.

## Daftar Ukuran Komponen

| Nama | Blok | Model `sky130_fd_pr__` | Ukuran | Keterangan |
|---|---|---|---|---|
| `M4`, `M11` | OTA 1 | `pfet_01v8` | `W=20, L=2, nf=4` | Cermin arus referensi & ekor tahap 1 (`ibias1`) |
| `M10`, `M1` | OTA 1 | `pfet_01v8_lvt` | `W=20, L=1, nf=4` | Pasangan diferensial input (`VIN`, `Vhold`) |
| `M2`, `M3` | OTA 1 | `nfet_01v8_lvt` | `W=10, L=2, nf=2` | Beban aktif cermin arus tahap 1 |
| `M5` | OTA 1 | `pfet_01v8` | `W=40, L=2, nf=8` | Sumber arus tahap 2 |
| `M6` | OTA 1 | `nfet_01v8_lvt` | `W=40, L=2, nf=8` | Penguat *common-source* tahap 2 |
| `M17` | Peak & Hold | `pfet_01v8` | `W=4, L=1, nf=1` | Pengisi puncak (`Mp`) |
| `M18` | Peak & Hold | `nfet_01v8` | `W=1, L=1, nf=1` | Saklar reset ke `GND` (`Mrst`) |
| `M14`, `M13` | OTA 2 | `pfet_01v8` | `W=20, L=2, nf=4` | Cermin arus referensi & ekor tahap 1 (`ibias2`) |
| `M7`, `M8` | OTA 2 | `pfet_01v8_lvt` | `W=20, L=1, nf=4` | Pasangan diferensial buffer (`Vout`, `Vhold`) |
| `M9`, `M12` | OTA 2 | `nfet_01v8_lvt` | `W=10, L=2, nf=2` | Beban aktif cermin arus tahap 1 |
| `M15` | OTA 2 | `pfet_01v8` | `W=40, L=2, nf=8` | Sumber arus tahap 2 |
| `M16` | OTA 2 | `nfet_01v8_lvt` | `W=40, L=2, nf=8` | Penguat *common-source* tahap 2 |
| `C1` | OTA 1 | `cap_mim_m3_1` | `W=39, L=39, MF=1` | Kompensasi Miller OTA 1 (~3.07 pF) |
| `C2` | OTA 2 | `cap_mim_m3_1` | `W=32, L=32, MF=1` | Kompensasi Miller OTA 2 (~2.07 pF) |
| `C3` | Peak & Hold | `cap_mim_m3_1` | `W=32, L=32, MF=1` | Kapasitor penahan puncak `Chold` (~2.07 pF) |
| `R2`, `R3`, `R9` | OTA 1/2 & PD | `res_xhigh_po_0p69` | `W=0.69, L=1.7` | Resistor kompensasi & redaman seri (~4.93 kOhm) |
