# Bagian Layout Fisik (`layout/`)

Folder ini berisi desain layout fisik rangkaian pada Magic VLSI (`sky130A`):
- `peak_detektor_compact.mag` — File layout Magic utama.
- `peak_detektor_compact.gds` — File GDSII hasil ekspor dari Magic.
- `peak_detektor_compact.ext` — File hasil ekstraksi Magic.
- `build_compact.tcl` — Skrip Tcl Magic yang dipakai untuk membangun geometri dan jalur routing secara terukur.
- `peak_detektor_compact.png` — Gambar tampilan layout lengkap seluruh layer.
- `layout_nwell_pwell.png` — Gambar tampilan bagian bawah (tanpa penutup kapasitor MIM `met3`/`met4`) untuk memperlihatkan pembagian N-Well, P-Well, transistor, dan jalur routing.

**Tampilan Lengkap (Semua Layer + MIM Cap):**
![Layout Peak Detector Compact](layout/peak_detektor_compact.png)

**Tampilan Dalam (N-Well, P-Well, Transistor & Routing):**
![Layout N-Well dan P-Well](layout/layout_nwell_pwell.png)

## Teknik Layout yang Dipakai

Saat layout pertama kali dibuat dengan penempatan komponen melebar ke samping dan N-Well terpisah per transistor, ukurannya mencapai `306.0 x 59.9 um` (`18329.4 um^2`) dengan 11 kotak N-Well berbeda. Pada versi `peak_detektor_compact` ini dilakukan penataan ulang tanpa mengubah ukuran maupun jumlah komponen (tetap 24 komponen):

1. **Penggabungan N-Well (*Shared N-Well*):**
   Karena seluruh pMOS memiliki koneksi bulk yang sama (`VCC`), kesebelas pMOS digabung ke dalam satu kotak N-Well memanjang di sisi atas dengan satu jalur *n-tap* kontinu di bawah rel `VCC`. Jarak kosong antar-well bisa dihilangkan.

2. **Berbagi Difusi (*Diffusion Sharing*) dan *Common-Centroid*:**
   - Cermin arus bias dan penguat tahap 2 pMOS digabung dalam satu batang difusi 16 jari (`M5a - M4 - M11 - M5b` pada OTA 1 dan `M15a - M13 - M14 - M15b` pada OTA 2).
   - Pasangan input diferensial (`M10/M1` dan `M7/M8`) disusun *common-centroid* `A A B B B B A A` dan diletakkan bersebelahan di bagian tengah agar kabel `Vhold` pendek dan seimbang.
   - Cermin arus beban nMOS (`M2/M3` dan `M9/M12`) disusun dengan pola `A - B - B - A`.
   - Di ujung kiri dan kanan tiap kelompok difusi ditambahkan *poly dummy* di atas oksida (tanpa difusi di bawahnya, sehingga tidak menambah jumlah transistor saat diekstrak).

3. **Penempatan Kapasitor MIM di Atas Transistor (*Over-the-Cell*):**
   Tiga kapasitor MIM (`C1` 39x39 um, `C3` 32x32 um, `C2` 32x32 um) berada di lapisan `metal3`–`metal4`, sehingga ditempatkan langsung di atas baris transistor dan kanal routing bawah yang hanya memakai `li1`, `metal1` (horizontal), dan `metal2` (vertikal).

4. **Isolasi Simpul `Chold` (`C3`):**
   Saklar reset `M18` beserta jalur sinyal `RST` ditaruh di sisi bawah (`Y < 11.5 um`), di luar area proyeksi `C3` (`Y: 12.2 - 44.2 um`), serta dipisahkan dengan batang *p-tap* vertikal ke `GND` untuk mengurangi gangguan *coupling* ke kapasitor penahan.

## Hasil Akhir Ukuran

- Lebar x Tinggi: **`111.40 um x 46.60 um`**
- Luas: **`5191.24 um^2`** (lebih hemat `71.68%` dibanding layout awal `18329.40 um^2`)
- Rasio sisi: **`2.39 : 1`**
