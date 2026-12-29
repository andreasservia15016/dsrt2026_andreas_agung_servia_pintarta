# CMOS Active Peak Detector (SkyWater SKY130A)

Tugas Mata Kuliah Desain Sistem Rangkaian Terpadu (DSRT) 2026

- PDK / Tools: SkyWater SKY130A (130 nm), Xschem, Ngspice, Magic VLSI, Netgen

---

## Deskripsi Singkat

Repositori ini berisi desain rangkaian **CMOS Active Peak Detector** dengan catu daya `1.8 V` menggunakan teknologi `sky130A`. Rangkaian dipakai untuk menangkap dan menahan nilai puncak tegangan input analog (`VIN`) pada kapasitor penahan (`Chold`), lalu menyangganya ke output (`Vout`) tanpa membebani kapasitor tersebut.

Topologi yang dipakai menggunakan pMOS aktif di dalam *feedback loop* OTA, bukan dioda pasif. Alasannya sederhana: dioda PN biasa butuh tegangan maju sekitar `0.6 - 0.7 V` sehingga sinyal kecil tidak terbaca, selain itu di tegangan kerja `1.8 V` ruang tegangan (*headroom*) yang tersisa jadi sempit. Dengan pasangan input pMOS LVT dan transistor pengisi pMOS di dalam loop OTA, rangkaian tetap bisa membaca puncak sinyal kecil mulai `50 mV` sampai sekitar `1.2 V`.

Rangkaian terdiri dari tiga bagian utama (total 24 komponen):
1. **OTA 1 (Penguat Loop):** OTA dua tingkat dengan pasangan input pMOS LVT (`M10`, `M1`) dan kompensasi Miller (`R2`, `C1` 3 pF) untuk mengatur pengisian kapasitor puncak.
2. **Bagian Penahan & Reset (`Mp`, `Rs`, `Chold`, `Mrst`):** pMOS `M17` mengisi kapasitor MIM `C3` (`2 pF`) lewat resistor redaman `R9`. Saat pin `RST` diberi logika tinggi (`1.8 V`), nMOS `M18` membuang muatan `C3` ke `GND`.
3. **OTA 2 (Buffer Output):** OTA dua tingkat identik dengan kompensasi `R3` dan `C2` (`2 pF`) yang dirangkai sebagai *unity-gain buffer* dari `Vhold` ke `Vout`.

---

## Struktur Folder dan Branch

Repositori dibagi per bagian kerja (baik lewat folder di `main` maupun per *branch* Git):

- `skematik/` (branch `skematik`) — File skematik utama `peak_detektor.sch`, simbol `peak_detektor.sym`, dan netlist SPICE.
- `tb/` (branch `tb`) — Kumpulan 7 file testbench Xschem untuk uji sinyal PWL, sinus 1 Hz, multi-amplitudo, batas input minimum, batas maksimum, respons frekuensi, dan waktu reset.
- `layout/` (branch `layout`) — Layout fisik Magic VLSI versi compact (`peak_detektor_compact.mag`), file GDSII, gambar layout, dan skrip Tcl pembangun layout.
- `lvs/` (branch `lvs`) — Laporan hasil pengecekan DRC, aturan antena, dan LVS Netgen antara layout dengan skematik.
- `hasil_uji/` (branch `hasil-uji`) — Netlist ekstraksi parasitik layout (`PEX`), log simulasi Ngspice pasca-layout, serta grafik hasil pengujian.

---

## Tampilan Skematik & Testbench (Xschem)

**Skematik Utama (`peak_detektor.sch`)**
![Skematik Peak Detector Xschem](skematik/xschem_peak_detektor.png)

**Simbol Blok (`peak_detektor.sym`)**
![Simbol Peak Detector Xschem](skematik/xschem_peak_detektor_sym.png)

**Testbench & Gelombang di Xschem (`tb_peak_detektor.sch`)**
![Testbench Xschem](tb/xschem_tb_peak_detektor.png)

---

## Tampilan Layout Fisik (`111.40 x 46.60 um`)

**1. Tampilan Lengkap Seluruh Layer (Termasuk 3 Kapasitor MIM Over-the-Cell)**
![Layout Peak Detector Compact](layout/peak_detektor_compact.png)

**2. Tampilan Dalam Tanpa Penutup MIM (`met3`/`met4` disembunyikan agar N-Well & P-Well jelas)**
![Layout N-Well dan P-Well](layout/layout_nwell_pwell.png)

Pada revisi layout compact ini:
- Semua 11 transistor pMOS digabung ke dalam **satu N-Well** yang sama karena seluruh terminal bulk pMOS terhubung ke `VCC`.
- Pasangan diferensial input (`M10/M1` dan `M7/M8`) serta cermin arus beban (`M2/M3` dan `M9/M12`) disusun dengan pola *common-centroid* (`AABBBBAA` dan `ABBA`) ditambah *poly dummy* di bagian tepi luar difusi.
- Tiga kapasitor MIM (`C1`, `C2`, `C3`) ditaruh di lapisan `metal3`–`metal4` tepat di atas jalur transistor (*over-the-cell*). Ukuran total turun dari `306.0 x 59.9 um` (`18329.4 um^2`) pada layout awal menjadi `111.4 x 46.6 um` (`5191.24 um^2`), atau berkurang sekitar `71.7%`.
- Pemeriksaan fisik menghasilkan **DRC = 0 error**, **Antenna = 0 pelanggaran**, dan **LVS = Circuits match uniquely**.

---

## Ringkasan Hasil Uji dari Ekstraksi Layout (Post-Layout)

Pengujian dilakukan memakai netlist hasil ekstraksi parasitik kapasitansi dari layout (`peak_detektor_compact_pex.spice`) pada kondisi `VCC = 1.8 V`, `ibias1 = ibias2 = 10 uA`, suhu `27 C`, corner `tt`:

| Parameter | Hasil Pra-Layout (Skematik) | Hasil Pasca-Layout (Ekstraksi Layout) | Catatan Uji |
|---|---|---|---|
| Tegangan Catu (`VCC`) | 1.8 V | 1.8 V | `ibias1 = ibias2 = 10 uA` |
| Arus Statis (`I_DD`) | 80.05 uA | 80.12 uA | Daya statis sekitar 144 uW |
| Deteksi Puncak PWL (target 0.80 V) | 0.8246 V | 0.8111 V | Overshoot turun dari 24.6 mV ke 11.1 mV |
| Selisih Buffer `\|Vhold - Vout\|` | 0.045 mV | 0.037 mV | Saat menahan puncak 0.8 V |
| Deteksi Sinus 1 Hz (target 0.80 V) | 0.8002 V | 0.8003 V | Error DC < 0.3 mV |
| Rentang Input Minimum Teruji | 50 mV | 50 mV (terbaca 52.2 mV) | Segitiga 50 mV - 500 mV |
| Rentang Input Maksimum Teruji | 1.20 V | 1.20 V (terbaca 1.1983 V) | Segitiga 0.5 V - 1.2 V |
| Daerah Frekuensi Datar (Flat) | 100 Hz - 200 kHz | 100 Hz - 300 kHz | Respon rata di sekitar 0.80 V |
| Frekuensi Cut-off (-3 dB) | ~1.42 MHz | ~1.36 MHz | Turun melewati 0.566 V (0.80 / sqrt(2)) |
| Waktu Reset `Vhold` (ke < 10 mV) | 86.57 ns (fall 33.4 ns) | 92.20 ns (fall 35.6 ns) | Buffer `Vout` ikut selesai di ~428 ns |
| Luas Layout | - | 111.40 x 46.60 um (5191.24 um^2) | DRC = 0, LVS = Match |

### Contoh Grafik Simulasi Pasca-Layout

**1. Transien PWL & Fungsi Reset**
![Transien PWL Post-Layout](hasil_uji/grafik/post_pwl_transient.png)

**2. Uji Segitiga Bertahap sampai Batas Atas 1.2 V**
![Segitiga Maksimum Post-Layout](hasil_uji/grafik/post_tri_max.png)

**3. Respons Frekuensi (100 Hz – 20 MHz) & Gelombang pada 100 kHz**
![Bandwidth Post-Layout](hasil_uji/grafik/post_bandwidth_sweep.png)

**4. Detail Waktu Pengosongan Reset (Skala Nanodetik)**
![Waktu Reset Post-Layout](hasil_uji/grafik/post_reset_time.png)

Grafik lengkap untuk uji sinyal kecil (`50 mV - 500 mV`) dan 3 gelombang sinus `1 Hz` ada di folder [`hasil_uji/`](hasil_uji/).

---

## Cara Membuka Desain

Pastikan `xschem`, `ngspice`, `magic`, `netgen`, dan PDK `sky130A` sudah terpasang.

1. **Buka skematik atau testbench di Xschem:**
   ```bash
   cd tb
   xschem --rcfile $PDK_ROOT/sky130A/libs.tech/xschem/xschemrc tb_peak_detektor.sch
   ```

2. **Buka layout di Magic:**
   ```bash
   cd layout
   magic -rcfile $PDK_ROOT/sky130A/libs.tech/magic/sky130A.magicrc peak_detektor_compact.mag
   ```
