# Bagian Verifikasi DRC dan LVS (`lvs/`)

Folder ini berisi bukti verifikasi aturan desain fisik (DRC & Antenna) dari Magic serta perbandingan netlist layout terhadap skematik (LVS) menggunakan Netgen:

- `drc_antenna_report.log` — Log pengecekan `drc(full)` dan `antennacheck` di Magic.
- `lvs_compact.out` — Laporan lengkap hasil pencocokan LVS dari Netgen.
- `peak_detektor_compact_layout.spice` — Netlist SPICE hasil ekstraksi dari `peak_detektor_compact.mag`.
- `peak_detektor_sch_lvs.spice` — Netlist SPICE acuan dari skematik `peak_detektor.sch`.

## Ringkasan Hasil

1. **DRC (`drc style drc(full)`):** `Total DRC errors found: 0`
2. **Antenna Check (`antennacheck`):** `0` pelanggaran antena
3. **LVS (`netgen`):** `Final result: Circuits match uniquely.`
   - Jumlah komponen cocok: `24` device di layout vs `24` device di skematik (setelah penggabungan jari paralel oleh Netgen).
   - Jumlah simpul (net) cocok: `18` net.
   - Seluruh `8` port cocok: `VCC`, `GND`, `VIN`, `RST`, `ibias1`, `ibias2`, `Vhold`, `Vout`.

## Kutipan Ringkasan `lvs_compact.out`

```text
Subcircuit summary:
Circuit 1: peak_detektor_compact           |Circuit 2: peak_detektor                   
-------------------------------------------|-------------------------------------------
sky130_fd_pr__pfet_01v8 (33->7)            |sky130_fd_pr__pfet_01v8 (7)                
sky130_fd_pr__pfet_01v8_lvt (16->4)        |sky130_fd_pr__pfet_01v8_lvt (4)            
sky130_fd_pr__nfet_01v8_lvt (24->6)        |sky130_fd_pr__nfet_01v8_lvt (6)            
sky130_fd_pr__cap_mim_m3_1 (3)             |sky130_fd_pr__cap_mim_m3_1 (3)             
sky130_fd_pr__res_xhigh_po_0p69 (3)        |sky130_fd_pr__res_xhigh_po_0p69 (3)        
sky130_fd_pr__nfet_01v8 (1)                |sky130_fd_pr__nfet_01v8 (1)                
Number of devices: 24                      |Number of devices: 24                      
Number of nets: 18                         |Number of nets: 18                         
---------------------------------------------------------------------------------------
Netlists match uniquely.
...
Final result: Circuits match uniquely.
```
