# Hasil Pengujian Pasca-Layout (`hasil_uji/`)

Folder ini berisi hasil simulasi ulang rangkaian setelah seluruh kapasitansi parasitik jalur dan difusi diekstrak dari layout `peak_detektor_compact.mag` (`ext2spice cthresh 0`):

- `peak_detektor_compact_pex.spice` — Subcircuit hasil ekstraksi layout beserta kapasitor parasitik ke substrat/antar-jalur.
- `grafik/` — Plot gelombang hasil simulasi Ngspice pasca-layout.
- `log/` — File log keluaran Ngspice (`.meas`) untuk seluruh skenario uji.

---

## Pembahasan Hasil Uji Layout

### 1. Uji Transien PWL & Fungsi Reset (`tb_peak_detektor`)
![Transien PWL](hasil_uji/grafik/post_pwl_transient.png)
- Pada sinyal input PWL yang naik ke `0.80 V` dalam `10 us`, nilai puncak yang tertahan di layout tercatat **`0.8111 V`** (`Vout = 0.8110 V`), lalu bertahan di **`0.8059 V`** sampai `140 us` meskipun input sempat naik-turun ke `0.6 V` dan `0.5 V`.
- Dibanding simulasi skematik (`0.8246 V`), *overshoot* berkurang dari `24.6 mV` menjadi `11.1 mV` karena adanya tambahan kapasitansi parasitik pada simpul internal OTA yang meredam lonjakan transien.

### 2. Uji 3 Gelombang Sinus 1 Hz (`tb_peak_detektor_3sin`)
![Tiga Sinus 1 Hz](hasil_uji/grafik/post_3sin.png)
- Pada gelombang pertama (`0.40 V`), `Vhold` naik tepat ke **`0.4003 V`**.
- Saat gelombang kedua naik ke `0.80 V`, `Vhold` mengikuti ke **`0.8003 V`**.
- Ketika gelombang ketiga hanya setinggi `0.60 V`, `Vhold` tetap menahan puncak sebelumnya (`0.7824 V` pada `t = 2.0 s`), lalu turun bersih ke `3.9 mV` sesudah diberi pulsa `RST` pada `t = 3.0 s`.

### 3. Uji Batas Input Maksimum (`tb_peak_detektor_tri_max`)
![Segitiga Maksimum](hasil_uji/grafik/post_tri_max.png)
- Diberi empat gelombang segitiga berurutan dengan puncak `0.5 V`, `0.7 V`, `0.9 V`, dan `1.2 V`.
- Tegangan yang tertahan berturut-turut: **`0.5029 V`**, **`0.7043 V`**, **`0.9027 V`**, dan **`1.1983 V`**. Rangkaian masih mampu mengikuti dan menahan sinyal sampai batas atas `1.2 V` pada catu `1.8 V`.

### 4. Uji Batas Input Minimum (`tb_peak_detektor_min_input`)
![Input Minimum](hasil_uji/grafik/post_min_input.png)
- Untuk puncak input kecil `50 mV`, `100 mV`, `200 mV`, `300 mV`, dan `500 mV`, hasil bacaan `Vhold` pasca-layout masing-masing **`52.2 mV`**, **`104.9 mV`**, **`197.2 mV`**, **`303.5 mV`**, dan **`497.8 mV`**.
- Terlihat rangkaian masih sanggup menangkap sinyal kecil `50 mV` yang tidak mungkin dideteksi oleh penyearah dioda pasif (`> 0.6 V`).

### 5. Uji Respons Frekuensi / Bandwidth (`100 Hz` – `20 MHz`)
![Respons Frekuensi](hasil_uji/grafik/post_bandwidth_sweep.png)
- Panel atas memperlihatkan tegangan puncak yang berhasil ditangkap untuk satu siklus sinyal sinus (`Vin` puncak `0.80 V`) dari frekuensi `100 Hz` sampai `20 MHz`:
  1. **Daerah kerja datar (`100 Hz – 300 kHz`):** tegangan puncak terbaca stabil di sekitar `0.80 V` (`0.774 V – 0.826 V`).
  2. **Daerah *peaking* (`300 kHz – 1.4 MHz`):** tunda mati (*turn-off delay*) loop OTA 1 saat mematikan `M17` menyebabkan sedikit pengisian berlebih hingga sekitar `1.15 V` pada `500 kHz`.
  3. **Daerah *cut-off* (`> 1.36 MHz`):** sinyal berayun lebih cepat daripada *slew-rate* OTA 1 sehingga `M17` tidak sempat mengisi kapasitor `C3`. Tegangan turun melewati titik `-3 dB` (`0.566 V`) pada sekitar **`1.36 MHz`** dan jatuh mendekati `0 V` di atas `2 MHz`.
- Panel bawah menampilkan contoh penangkapan gelombang sinus pada frekuensi `100 kHz` di mana `Vhold` dan `Vout` langsung mengunci puncak `0.814 V`.

### 6. Uji Waktu Reset (`tb_peak_detektor_reset_time`)
![Waktu Reset](hasil_uji/grafik/post_reset_time.png)
- Panel kanan memperbesar momen ketika `RST` dinaikkan ke `1.8 V` pada `t = 80 us` dalam skala nanodetik:
  - Kapasitor `C3` (`Vhold`) langsung dikosongkan oleh nMOS `M18` dari `1.21 V` dengan *fall time* (90% ke 10%) sebesar **`35.6 ns`** dan turun di bawah `10 mV` dalam **`92.2 ns`**.
  - Keluaran penyangga `Vout` menyusul turun secara linier mengikuti batas *slew-rate* internal OTA 2 dan mencapai keadaan tunak dekat `0 V` pada sekitar **`428 ns`**.
