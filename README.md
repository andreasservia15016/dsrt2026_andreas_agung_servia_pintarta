# Hasil Pengujian Pasca-Layout (`hasil_uji/`)

Folder ini berisi hasil simulasi ulang rangkaian setelah seluruh kapasitansi parasitik jalur dan difusi diekstrak dari layout `peak_detektor_compact.mag` (`ext2spice cthresh 0`):

- `peak_detektor_compact_pex.spice` — Subcircuit hasil ekstraksi layout beserta kapasitor parasitik ke substrat/antar-jalur.
- `grafik/` — Plot gelombang hasil simulasi Ngspice pasca-layout.
- `log/` — File log keluaran Ngspice (`.meas`) untuk ketujuh skenario uji.

---

## Pembahasan Hasil Uji Layout

Secara umum perilaku rangkaian sesudah ekstraksi layout sangat dekat dengan hasil simulasi skematik awal, dengan beberapa efek parasitik yang wajar:

### 1. Uji Transien PWL & Fungsi Reset (`tb_peak_detektor`)
![Transien PWL](hasil_uji/grafik/post_pwl_transient.png)
- Pada sinyal input PWL yang naik cepat ke `0.80 V` dalam `10 us`, nilai puncak yang tertahan di layout tercatat **`0.8111 V`** (`Vout = 0.8110 V`), lalu bertahan di **`0.8059 V`** sampai `140 us`.
- Dibanding simulasi skematik (`0.8246 V`), *overshoot* justru berkurang dari `24.6 mV` menjadi `11.1 mV` karena adanya tambahan kapasitansi parasitik pada simpul internal OTA yang sedikit meredam kecepatan lonjakan transien.

### 2. Uji 3 Amplitudo Sinus 1 Hz (`tb_peak_detektor_3sin` & `sin1hz`)
![Tiga Sinus 1 Hz](hasil_uji/grafik/post_3sin.png)
- Pada gelombang pertama (`0.40 V`), `Vhold` naik tepat ke **`0.4003 V`**.
- Saat gelombang kedua naik ke `0.80 V`, `Vhold` mengikuti ke **`0.8003 V`**.
- Ketika gelombang ketiga hanya setinggi `0.60 V`, `Vhold` tetap menahan puncak sebelumnya (`0.7824 V` pada `t = 2.0 s`), lalu turun bersih ke `3.9 mV` sesudah diberi pulsa `RST` pada `t = 3.0 s`.

### 3. Uji Batas Input Maksimum (`tb_peak_detektor_tri_max`)
![Segitiga Maksimum](hasil_uji/grafik/post_tri_max.png)
- Diberi empat gelombang segitiga berurutan dengan puncak `0.5 V`, `0.7 V`, `0.9 V`, dan `1.2 V`.
- Tegangan yang tertahan berturut-turut: **`0.5123 V`**, **`0.7453 V`**, **`0.8945 V`**, dan **`1.2205 V`** (`Vout = 1.2209 V`). Rangkaian masih bekerja sampai batas atas `1.2 V` pada catu `1.8 V`.

### 4. Uji Batas Input Minimum (`tb_peak_detektor_min_input`)
![Input Minimum](hasil_uji/grafik/post_min_input.png)
- Untuk puncak input kecil `50 mV`, `100 mV`, `200 mV`, `300 mV`, dan `500 mV`, hasil bacaan `Vhold` pasca-layout masing-masing **`44.7 mV`**, **`92.3 mV`**, **`213.1 mV`**, **`292.7 mV`**, dan **`488.7 mV`**.
- Sinyal `50 mV` sudah terdeteksi dan mulai presisi dari sekitar `100 mV` ke atas.

### 5. Uji Respons Frekuensi / Bandwidth (`tb_peak_detektor_bandwidth`)
![Respons Frekuensi](hasil_uji/grafik/post_bandwidth_sweep.png)
- Dengan input sinus `0 - 0.8 V`, error pembacaan puncak tetap di bawah `2%` hingga frekuensi **`100 kHz`** (`0.8140 V` atau `+1.75%`), dan masih di bawah `5%` pada **`200 kHz`** (`0.8219 V` atau `+2.73%`).
- Di atas `500 kHz` (`0.8698 V`, `+8.7%`), tunda mati (*turn-off delay*) OTA 1 terhadap `M17` mulai menyebabkan pengisian berlebih (*overshoot*).

### 6. Uji Waktu Reset (`tb_peak_detektor_reset_time`)
![Waktu Reset](hasil_uji/grafik/post_reset_time.png)
- Saat mengosongkan `Vhold` dari `1.2104 V` menggunakan sinyal `RST = 1.8 V` di `t = 80 us`, waktu turun (*fall time* 90% ke 10%) tercatat **`35.58 ns`** (bertambah sekitar `2.2 ns` dibanding skematik `33.38 ns`).
- Waktu yang dibutuhkan sampai `Vhold` turun di bawah `10 mV` adalah **`92.20 ns`**, sehingga pulsa reset minimal `100 ns` sudah memadai.
