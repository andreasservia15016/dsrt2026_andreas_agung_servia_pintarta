# Bagian Testbench (`tb/`)

Folder ini berisi 7 skematik testbench Xschem untuk menguji batas kerja rangkaian pada berbagai bentuk sinyal. Semua testbench memakai `VCC = 1.8 V`, arus bias `ibias1 = ibias2 = 10 uA`, dan model corner `tt`.

![Tampilan Testbench Xschem](tb/xschem_tb_peak_detektor.png)

## Daftar File Testbench

1. `tb_peak_detektor.sch`
   Pengujian dasar menggunakan sinyal PWL dengan puncak tertinggi `0.8 V` di `20 us`, diikuti puncak-puncak lebih rendah (`0.6 V`, `0.5 V`) untuk memastikan tegangan `Vhold` tidak ikut turun sebelum sinyal `RST` aktif di `150 us`.

2. `tb_peak_detektor_sin1hz.sch`
   Pengujian sinyal sangat lambat berupa sinus `1 Hz` (`0 - 0.8 V`) selama 2 detik untuk mengamati akurasi puncak frekuensi rendah dan penurunan tegangan (*droop*) selama kapasitor menahan muatan hampir 1 detik penuh.

3. `tb_peak_detektor_3sin.sch`
   Tiga siklus sinus `1 Hz` berurutan dengan tinggi puncak berbeda: `0.4 V` (detik ke-1), naik ke `0.8 V` (detik ke-2), lalu turun ke `0.6 V` (detik ke-3), diakhiri pulsa `RST` pada `3.0 s`.

4. `tb_peak_detektor_tri_max.sch`
   Sinyal segitiga bertahap (`0.5 V -> 0.7 V -> 0.9 V -> 1.2 V`) untuk menguji batas tegangan input maksimum yang masih sanggup diikuti pasangan input pMOS pada catu `1.8 V`.

5. `tb_peak_detektor_min_input.sch`
   Sinyal segitiga amplitudo kecil (`50 mV -> 100 mV -> 200 mV -> 300 mV -> 500 mV`) untuk melihat batas pembacaan sinyal terendah di dekat `0 V`.

6. `tb_peak_detektor_bandwidth.sch`
   Sapuan frekuensi otomatis (*frequency sweep*) gelombang sinus `0 - 0.8 V` dari `1 kHz` sampai `1 MHz` di dalam blok `.control` Ngspice untuk mencari batas frekuensi kerja sebelum terjadi *overshoot* berlebih.

7. `tb_peak_detektor_reset_time.sch`
   Mengukur kecepatan pengosongan `Vhold` dari tegangan puncak `1.2 V` menuju `0 V` saat `RST` diaktifkan (`fall time` 90%-10% dan waktu *settling* sampai di bawah `10 mV`).

## Cara Menjalankan Simulasi

Dari dalam folder `tb/`:
```bash
xschem --no_x --rcfile $PDK_ROOT/sky130A/libs.tech/xschem/xschemrc -n -s -q tb_peak_detektor.sch
ngspice -b -o tb_peak_detektor.log ~/.xschem/simulations/tb_peak_detektor.spice
```
