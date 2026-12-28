# ==============================================================================
# build_compact.tcl
# Generator layout compact untuk peak_detektor (sky130A, Magic VLSI)
# Jalankan: magic -dnull -noconsole build_compact.tcl
# ==============================================================================

cellname rename "(UNNAMED)" peak_detektor_compact
units internal
snap internal

# Konversi mikron ke internal units Magic (1 um = 200 internal units = 5 nm/unit)
proc u {val} {
    return [expr {int(round($val * 200.0))}]
}

proc pbox {layer x1 y1 x2 y2} {
    if {$x2 < $x1} { set t $x1; set x1 $x2; set x2 $t }
    if {$y2 < $y1} { set t $y1; set y1 $y2; set y2 $t }
    box values [u $x1] [u $y1] [u $x2] [u $y2]
    paint $layer
}

# Via M1 <-> M2 (ukuran via1 0.28x0.28, pad M1 & M2 0.40x0.40 -> area 0.16 um^2 > 0.083)
proc via_m1_m2 {xc yc} {
    pbox metal1 [expr {$xc - 0.20}] [expr {$yc - 0.20}] [expr {$xc + 0.20}] [expr {$yc + 0.20}]
    pbox via1   [expr {$xc - 0.14}] [expr {$yc - 0.14}] [expr {$xc + 0.14}] [expr {$yc + 0.14}]
    pbox metal2 [expr {$xc - 0.20}] [expr {$yc - 0.20}] [expr {$xc + 0.20}] [expr {$yc + 0.20}]
}

# Kabel horizontal di metal1 dengan lebar w (default 0.36 um)
proc wire_m1_h {x1 x2 yc {w 0.36}} {
    set hw [expr {$w / 2.0}]
    pbox metal1 $x1 [expr {$yc - $hw}] $x2 [expr {$yc + $hw}]
}

# Kabel vertikal di metal2 dengan lebar w (default 0.36 um)
proc wire_m2_v {xc y1 y2 {w 0.36}} {
    set hw [expr {$w / 2.0}]
    pbox metal2 [expr {$xc - $hw}] $y1 [expr {$xc + $hw}] $y2
}

# Kabel horizontal pendek di metal2
proc wire_m2_h {x1 x2 yc {w 0.36}} {
    set hw [expr {$w / 2.0}]
    pbox metal2 $x1 [expr {$yc - $hw}] $x2 [expr {$yc + $hw}]
}

# Kabel vertikal pendek di metal1
proc wire_m1_v {xc y1 y2 {w 0.29}} {
    set hw [expr {$w / 2.0}]
    pbox metal1 [expr {$xc - $hw}] $y1 [expr {$xc + $hw}] $y2
}

# ------------------------------------------------------------------------------
# Helper: Multi-finger shared-diffusion MOSFET strip + optional poly dummies
#   type     : pmos | pmoslvt | nmos | nmoslvt
#   x0       : tepi kiri difusi aktif (um)
#   y_bot    : tepi bawah difusi aktif (um)
#   W        : lebar per finger (um)
#   L        : panjang kanal gate (um)
#   gate_pos : list panjang nf, tiap elemen "top" atau "bot" (posisi kontak gate)
#   dummy    : 1 = tambah poly dummy kiri & kanan di luar difusi
# Mengembalikan dict:
#   sd_x   -> list (nf+1) koordinat X pusat kontak S/D C0..C_nf
#   gate_x -> list nf koordinat X pusat gate F1..F_nf
#   x_end  -> tepi kanan difusi aktif
# ------------------------------------------------------------------------------
proc draw_mos_strip {type x0 y_bot W L gate_pos {dummy 1}} {
    set nf [llength $gate_pos]
    set sd_w 0.29
    set y_top [expr {$y_bot + $W}]
    set x_end [expr {$x0 + $nf * $L + ($nf + 1) * $sd_w}]

    if {$type eq "pmos" || $type eq "pmoslvt"} {
        set diff_layer pdiff
        set cont_layer pdiffc
    } else {
        set diff_layer ndiff
        set cont_layer ndiffc
    }

    # 1. Batang difusi aktif utuh (diffusion sharing)
    pbox $diff_layer $x0 $y_bot $x_end $y_top

    # 2. Kontak S/D C0 .. C_nf
    set sd_x [list]
    for {set i 0} {$i <= $nf} {incr i} {
        set xc [expr {$x0 + $sd_w / 2.0 + $i * ($L + $sd_w)}]
        lappend sd_x $xc
        # Kontak licon pada difusi (lebar 0.17, margin Y 0.12)
        pbox $cont_layer [expr {$xc - 0.085}] [expr {$y_bot + 0.12}] [expr {$xc + 0.085}] [expr {$y_top - 0.12}]
        pbox locali      [expr {$xc - 0.085}] [expr {$y_bot + 0.04}] [expr {$xc + 0.085}] [expr {$y_top - 0.04}]
        pbox viali       [expr {$xc - 0.085}] [expr {$y_bot + 0.16}] [expr {$xc + 0.085}] [expr {$y_top - 0.16}]
        pbox metal1      [expr {$xc - 0.145}] [expr {$y_bot + 0.10}] [expr {$xc + 0.145}] [expr {$y_top - 0.10}]
    }

    # 3. Finger gate poly F1 .. F_nf + kontak gate + LVT implant bila perlu
    set gate_x [list]
    for {set k 0} {$k < $nf} {incr k} {
        set xg1 [expr {$x0 + $sd_w + $k * ($L + $sd_w)}]
        set xg2 [expr {$xg1 + $L}]
        set xgc [expr {($xg1 + $xg2) / 2.0}]
        lappend gate_x $xgc

        set gpos [lindex $gate_pos $k]
        if {$gpos eq "top"} {
            # Ekstensi bawah 0.20 (>=0.13), kontak gate di atas (y_top + 0.28 .. y_top + 0.62)
            pbox poly $xg1 [expr {$y_bot - 0.20}] $xg2 [expr {$y_top + 0.68}]
            pbox polycont [expr {$xg1 + 0.08}] [expr {$y_top + 0.30}] [expr {$xg2 - 0.08}] [expr {$y_top + 0.50}]
            pbox locali   [expr {$xg1 + 0.05}] [expr {$y_top + 0.22}] [expr {$xg2 - 0.05}] [expr {$y_top + 0.58}]
            pbox viali    [expr {$xg1 + 0.12}] [expr {$y_top + 0.31}] [expr {$xg2 - 0.12}] [expr {$y_top + 0.49}]
            pbox metal1   [expr {$xg1 + 0.06}] [expr {$y_top + 0.25}] [expr {$xg2 - 0.06}] [expr {$y_top + 0.55}]
        } else {
            # Ekstensi atas 0.20 (>=0.13), kontak gate di bawah (y_bot - 0.62 .. y_bot - 0.28)
            pbox poly $xg1 [expr {$y_bot - 0.68}] $xg2 [expr {$y_top + 0.20}]
            pbox polycont [expr {$xg1 + 0.08}] [expr {$y_bot - 0.50}] [expr {$xg2 - 0.08}] [expr {$y_bot - 0.30}]
            pbox locali   [expr {$xg1 + 0.05}] [expr {$y_bot - 0.58}] [expr {$xg2 - 0.05}] [expr {$y_bot - 0.22}]
            pbox viali    [expr {$xg1 + 0.12}] [expr {$y_bot - 0.49}] [expr {$xg2 - 0.12}] [expr {$y_bot - 0.31}]
            pbox metal1   [expr {$xg1 + 0.06}] [expr {$y_bot - 0.55}] [expr {$xg2 - 0.06}] [expr {$y_bot - 0.25}]
        }

        if {$type eq "pmoslvt"} {
            pbox pmoslvt $xg1 $y_bot $xg2 $y_top
        } elseif {$type eq "nmoslvt"} {
            pbox nmoslvt $xg1 $y_bot $xg2 $y_top
        }
    }

    # 4. Poly dummy di kiri & kanan luar difusi (tanpa difusi -> 0 ekstra MOSFET)
    if {$dummy} {
        pbox poly [expr {$x0 - 0.68}]    [expr {$y_bot - 0.20}] [expr {$x0 - 0.38}]    [expr {$y_top + 0.20}]
        pbox poly [expr {$x_end + 0.38}] [expr {$y_bot - 0.20}] [expr {$x_end + 0.68}] [expr {$y_top + 0.20}]
    }

    return [dict create sd_x $sd_x gate_x $gate_x x_end $x_end y_bot $y_bot y_top $y_top]
}

# ------------------------------------------------------------------------------
# Helper: Precision poly resistor sky130_fd_pr__res_xhigh_po_0p69 (W=0.69, L=1.70)
#   Body xpolyres: W = 0.69 um, L_drawn = 1.54 um (terekstrak L = 1.54 + 0.16 = 1.70 um)
#   Terminal xpc : panjang 2.16 um di bawah & atas
# ------------------------------------------------------------------------------
set URPM_HINTS [list]

proc draw_res_0p69 {xc y_body_bot} {
    global URPM_HINTS
    set x1 [expr {$xc - 0.345}]
    set x2 [expr {$xc + 0.345}]
    set yb1 $y_body_bot
    set yb2 [expr {$yb1 + 1.54}]
    set yt_bot [expr {$yb1 - 2.16}]
    set yt_top [expr {$yb2 + 2.16}]

    lappend URPM_HINTS [u [expr {$xc - 0.65}]] [u [expr {$yt_bot - 0.20}]] [u [expr {$xc + 0.65}]] [u [expr {$yt_top + 0.20}]]

    pbox xpolyres     $x1 $yb1    $x2 $yb2
    pbox xpolycontact $x1 $yt_bot $x2 $yb1
    pbox xpolycontact $x1 $yb2    $x2 $yt_top

    # Kontak ke metal1 pada terminal bawah & atas
    pbox viali  [expr {$x1 + 0.08}] [expr {$yt_bot + 0.09}] [expr {$x2 - 0.08}] [expr {$yb1 - 0.09}]
    pbox metal1 [expr {$x1 + 0.05}] [expr {$yt_bot + 0.03}] [expr {$x2 - 0.05}] [expr {$yb1 - 0.03}]

    pbox viali  [expr {$x1 + 0.08}] [expr {$yb2 + 0.09}] [expr {$x2 - 0.08}] [expr {$yt_top - 0.09}]
    pbox metal1 [expr {$x1 + 0.05}] [expr {$yb2 + 0.03}] [expr {$x2 - 0.05}] [expr {$yt_top - 0.03}]

    set yc_bot [expr {($yt_bot + $yb1) / 2.0}]
    set yc_top [expr {($yb2 + $yt_top) / 2.0}]
    return [dict create xc $xc yc_bot $yc_bot yc_top $yc_top]
}

# ------------------------------------------------------------------------------
# Helper: Kapasitor MIM sky130_fd_pr__cap_mim_m3_1 (W x L um)
#   Pin 1 (top plate)    = mimcap -> mimcapcontact -> metal4 -> tower (x_top, ym1 - 2.00) -> metal2
#   Pin 2 (bottom plate) = metal3 -> tab bawah (x_bot, ym1 - 0.55) -> via2 -> metal2
# ------------------------------------------------------------------------------
proc draw_mim_cap {xm1 ym1 W L x_top x_bot} {
    set xm2 [expr {$xm1 + $W}]
    set ym2 [expr {$ym1 + $L}]

    # Pelat bawah metal3 (surround 0.20 >= 0.14)
    pbox metal3 [expr {$xm1 - 0.20}] [expr {$ym1 - 0.20}] [expr {$xm2 + 0.20}] [expr {$ym2 + 0.20}]
    # Lapisan dielektrik/pelat atas mimcap (tepat W x L)
    pbox mimcap $xm1 $ym1 $xm2 $ym2
    # Kontak mimcapcontact -> metal4 (inset 0.20 >= 0.08)
    pbox mimcapcontact [expr {$xm1 + 0.20}] [expr {$ym1 + 0.20}] [expr {$xm2 - 0.20}] [expr {$ym2 - 0.20}]
    pbox metal4        [expr {$xm1 + 0.12}] [expr {$ym1 + 0.12}] [expr {$xm2 - 0.12}] [expr {$ym2 - 0.12}]

    # Tab via2 untuk pelat bawah (metal3 -> metal2) di (x_bot, ym1 - 0.55)
    # Jarak tepi atas via2 ke mimcap = 0.55 - 0.16 = 0.39 um >= 0.10 um (capm.8)
    set y_bot_via [expr {$ym1 - 0.55}]
    pbox metal3 [expr {$x_bot - 0.32}] [expr {$y_bot_via - 0.32}] [expr {$x_bot + 0.32}] [expr {$ym1 - 0.20}]
    pbox via2   [expr {$x_bot - 0.16}] [expr {$y_bot_via - 0.16}] [expr {$x_bot + 0.16}] [expr {$y_bot_via + 0.16}]
    pbox metal2 [expr {$x_bot - 0.24}] [expr {$y_bot_via - 0.24}] [expr {$x_bot + 0.24}] [expr {$y_bot_via + 0.24}]

    # Jembatan metal4 & menara via3+via2 untuk pelat atas di (x_top, ym1 - 2.05)
    # Jarak tepi atas metal3 menara ke mimcap = 2.05 - 0.35 = 1.70 um >= 1.34 um (capm.11)
    set y_top_via [expr {$ym1 - 2.05}]
    pbox metal4 [expr {$x_top - 0.32}] [expr {$y_top_via - 0.35}] [expr {$x_top + 0.32}] [expr {$ym1 + 0.20}]
    pbox via3   [expr {$x_top - 0.18}] [expr {$y_top_via - 0.18}] [expr {$x_top + 0.18}] [expr {$y_top_via + 0.18}]
    pbox metal3 [expr {$x_top - 0.35}] [expr {$y_top_via - 0.35}] [expr {$x_top + 0.35}] [expr {$y_top_via + 0.35}]
    pbox via2   [expr {$x_top - 0.16}] [expr {$y_top_via - 0.16}] [expr {$x_top + 0.16}] [expr {$y_top_via + 0.16}]
    pbox metal2 [expr {$x_top - 0.24}] [expr {$y_top_via - 0.24}] [expr {$x_top + 0.24}] [expr {$y_top_via + 0.24}]

    return [dict create x_top $x_top y_top $y_top_via x_bot $x_bot y_bot $y_bot_via]
}

# ==============================================================================
# 1. SUBSTRAT PWELL, REL GND + P-TAP BAWAH, SATU N-WELL GABUNGAN + REL VCC ATAS
# ==============================================================================
set CHIP_W 111.40
set CHIP_H 46.60

# P-Well untuk seluruh area nMOS, resistor, dan kanal routing bawah
pbox pwell 0.00 0.00 $CHIP_W 27.60

# Rel GND bawah (y = 0.00 .. 1.60) + continuous P-Tap
pbox psubdiff     0.60 0.30 [expr {$CHIP_W - 0.60}] 1.30
pbox psubdiffcont 0.85 0.50 [expr {$CHIP_W - 0.85}] 1.10
pbox locali       0.75 0.40 [expr {$CHIP_W - 0.75}] 1.20
pbox viali        0.95 0.55 [expr {$CHIP_W - 0.95}] 1.05
pbox metal1       0.00 0.00 $CHIP_W 1.60

# SATU N-WELL GABUNGAN TUNGGAL untuk seluruh 11 pMOS (y = 28.20 .. 46.40)
pbox nwell        0.80 28.20 [expr {$CHIP_W - 0.80}] 46.40

# Rel VCC atas (y = 45.00 .. 46.60) + continuous N-Tap
pbox nsubdiff     1.20 45.00 [expr {$CHIP_W - 1.20}] 46.00
pbox nsubdiffcont 1.45 45.20 [expr {$CHIP_W - 1.45}] 45.80
pbox locali       1.35 45.10 [expr {$CHIP_W - 1.35}] 45.90
pbox viali        1.55 45.25 [expr {$CHIP_W - 1.55}] 45.75
pbox metal1       0.00 45.00 $CHIP_W 46.60

# Guard P-Tap vertikal pemisah OTA1 | R9/C3 | M18 (Mrst) | OTA2
foreach xg {42.80 55.00 65.00} {
    pbox psubdiff     [expr {$xg - 0.40}] 1.30 [expr {$xg + 0.40}] 10.20
    pbox psubdiffcont [expr {$xg - 0.20}] 1.55 [expr {$xg + 0.20}] 9.95
    pbox locali       [expr {$xg - 0.30}] 1.40 [expr {$xg + 0.30}] 10.10
    pbox viali        [expr {$xg - 0.15}] 1.65 [expr {$xg + 0.15}] 9.85
    pbox metal1       [expr {$xg - 0.25}] 1.30 [expr {$xg + 0.25}] 10.00
}

# ==============================================================================
# 2. BARIS PMOS (SEMUA DI DALAM SATU N-WELL GABUNGAN, y_pdiff = 33.00 .. 38.00)
# ==============================================================================

# P1: OTA1 Bias & Stage-2: M5a(4f) - M4(4f) - M11(4f) - M5b(4f) (16 finger shared pdiff)
set g16_top [lrepeat 16 "top"]
set P1 [draw_mos_strip pmos 2.20 33.00 5.00 2.00 $g16_top 1]
set P1_sd [dict get $P1 sd_x]
set P1_g  [dict get $P1 gate_x]

# Strap semua 16 gate P1 = ibias1 (y = 38.40)
wire_m1_h [expr {[lindex $P1_g 0] - 0.80}] [expr {[lindex $P1_g 15] + 0.80}] 38.40 0.40

# Kontak genap C0..C16 -> VCC (naik lewat met2 melompati gate bar ibias1 ke rel VCC y=45.80)
for {set i 0} {$i <= 16} {incr i 2} {
    set xc [lindex $P1_sd $i]
    via_m1_m2 $xc 37.50
    wire_m2_v $xc 37.50 45.80
    via_m1_m2 $xc 45.80
}

# P2: Core PD M17 (Mp: pfet_01v8, W=4, L=1, nf=1) di x = 40.85 (di kiri C3!)
set P2 [draw_mos_strip pmos 40.85 33.50 4.00 1.00 [list "bot"] 1]
set P2_sd [dict get $P2 sd_x]
set P2_g  [dict get $P2 gate_x]
# M17 Source C0 -> lurus ke atas via met1 ke rel VCC
wire_m1_v [lindex $P2_sd 0] 37.30 45.80

# P3: OTA1 Input Pair M10/M1 (pfet_01v8_lvt, W=20, L=1, nf=4+4, Common-Centroid A A B B B B A A)
# A = M10 (VIN, gate top), B = M1 (Vhold, gate bot)
set g_cc8 [list "top" "top" "bot" "bot" "bot" "bot" "top" "top"]
set P3 [draw_mos_strip pmoslvt 44.40 33.00 5.00 1.00 $g_cc8 1]
set P3_sd [dict get $P3 sd_x]
set P3_g  [dict get $P3 gate_x]

# Strap gate M10 (F1,F2,F7,F8) di atas (y = 38.40) = VIN (diperpanjang ke x=43.65 untuk met2 bebas konflik)
wire_m1_h 43.65 [expr {[lindex $P3_g 7] + 0.35}] 38.40 0.36
# Strap gate M1 (F3,F4,F5,F6) di bawah (y = 32.60) = Vhold
wire_m1_h [expr {[lindex $P3_g 2] - 0.35}] [expr {[lindex $P3_g 5] + 0.35}] 32.60 0.36

# Kontak genap P3 (C0,C2,C4,C6,C8) -> net1 (naik met2 ke bar met1 y = 39.70)
wire_m1_h [lindex $P3_sd 0] [lindex $P3_sd 8] 39.70 0.36
for {set i 0} {$i <= 8} {incr i 2} {
    set xc [lindex $P3_sd $i]
    via_m1_m2 $xc 37.50
    wire_m2_v $xc 37.50 39.70
    via_m1_m2 $xc 39.70
}

# P4: OTA2 Input Pair M7/M8 (pfet_01v8_lvt, W=20, L=1, nf=4+4, Common-Centroid A A B B B B A A)
# A = M7 (Vout, gate top), B = M8 (Vhold, gate bot)
set P4 [draw_mos_strip pmoslvt 57.80 33.00 5.00 1.00 $g_cc8 1]
set P4_sd [dict get $P4 sd_x]
set P4_g  [dict get $P4 gate_x]

# Strap gate M7 (F1,F2,F7,F8) di atas (y = 38.40) = Vout (diperpanjang ke x=69.15 untuk met2 bebas konflik)
wire_m1_h [expr {[lindex $P4_g 0] - 0.35}] 69.15 38.40 0.36
# Strap gate M8 (F3,F4,F5,F6) di bawah (y = 32.60) = Vhold
wire_m1_h [expr {[lindex $P4_g 2] - 0.35}] [expr {[lindex $P4_g 5] + 0.35}] 32.60 0.36

# Kontak genap P4 (C0,C2,C4,C6,C8) -> net5 (naik met2 ke bar met1 y = 39.70)
wire_m1_h [lindex $P4_sd 0] [lindex $P4_sd 8] 39.70 0.36
for {set i 0} {$i <= 8} {incr i 2} {
    set xc [lindex $P4_sd $i]
    via_m1_m2 $xc 37.50
    wire_m2_v $xc 37.50 39.70
    via_m1_m2 $xc 39.70
}

# P5: OTA2 Bias & Stage-2: M15a(4f) - M13(4f) - M14(4f) - M15b(4f) (16 finger shared pdiff)
set P5 [draw_mos_strip pmos 71.60 33.00 5.00 2.00 $g16_top 1]
set P5_sd [dict get $P5 sd_x]
set P5_g  [dict get $P5 gate_x]

# Strap semua 16 gate P5 = ibias2 (y = 38.40)
wire_m1_h [expr {[lindex $P5_g 0] - 0.80}] [expr {[lindex $P5_g 15] + 0.80}] 38.40 0.40

# Kontak genap C0..C16 -> VCC
for {set i 0} {$i <= 16} {incr i 2} {
    set xc [lindex $P5_sd $i]
    via_m1_m2 $xc 37.50
    wire_m2_v $xc 37.50 45.80
    via_m1_m2 $xc 45.80
}

# ==============================================================================
# 3. BARIS NMOS & RESISTOR (DI ATAS P-WELL GND, y_ndiff = 4.00 .. 9.00)
# ==============================================================================

# N1: OTA1 Stage-2 M6 (nfet_01v8_lvt, W=40, L=2, nf=8)
set g8_top [lrepeat 8 "top"]
set N1 [draw_mos_strip nmoslvt 2.80 4.00 5.00 2.00 $g8_top 1]
set N1_sd [dict get $N1 sd_x]
set N1_g  [dict get $N1 gate_x]

# Strap gate M6 = net3 (y = 9.40)
wire_m1_h [expr {[lindex $N1_g 0] - 0.80}] [expr {[lindex $N1_g 7] + 0.80}] 9.40 0.40
# Kontak genap M6 -> lurus turun via met1 ke rel GND
for {set i 0} {$i <= 8} {incr i 2} {
    wire_m1_v [lindex $N1_sd $i] 0.80 4.30
}
# Kontak ganjil M6 -> naik via met2 ke strap met1 net9 bawah (y = 10.60)
wire_m1_h [lindex $N1_sd 1] [lindex $N1_sd 7] 10.60 0.36
for {set i 1} {$i < 8} {incr i 2} {
    set xc [lindex $N1_sd $i]
    via_m1_m2 $xc 8.50
    wire_m2_v $xc 8.50 10.60
    via_m1_m2 $xc 10.60
}

# R2: Resistor kompensasi OTA1 (W=0.69, L=1.70) di xc = 26.20
#   bot = net4, top = net3
set R2 [draw_res_0p69 26.20 5.00]

# N2: OTA1 Current Mirror Load M2/M3 (nfet_01v8_lvt, W=10+10, L=2, nf=2+2, Common-Centroid A-B-B-A)
set g4_top [lrepeat 4 "top"]
set N2 [draw_mos_strip nmoslvt 29.80 4.00 5.00 2.00 $g4_top 1]
set N2_sd [dict get $N2 sd_x]
set N2_g  [dict get $N2 gate_x]

# Strap semua 4 gate N2 + C0 & C4 (drain M2) = net2 (y = 9.40)
wire_m1_h [expr {[lindex $N2_sd 0] - 0.20}] [expr {[lindex $N2_sd 4] + 0.20}] 9.40 0.40
# C1 & C3 -> lurus turun via met1 ke rel GND
wire_m1_v [lindex $N2_sd 1] 0.80 4.30
wire_m1_v [lindex $N2_sd 3] 0.80 4.30
# C0 & C4 (drain M2) -> naik ke gate bar net2 (y = 9.40, diode-connected!)
foreach idx {0 4} {
    set xc [lindex $N2_sd $idx]
    via_m1_m2 $xc 8.50
    wire_m2_v $xc 8.50 9.40
    via_m1_m2 $xc 9.40
}

# R9: Resistor seri Chold (W=0.69, L=1.70) di xc = 49.40
#   bot = net10, top = Vhold
set R9 [draw_res_0p69 49.40 5.00]

# N3: Core PD Reset Switch M18 (nfet_01v8 regular-Vt, W=1, L=1, nf=1) di x = 59.00, y = 4.50..5.50
#   Ditempatkan di bawah C3 (y < 6 um; C3 mulai di y = 12.20 um -> bebas kopling!)
set N3 [draw_mos_strip nmos 59.00 4.50 1.00 1.00 [list "bot"] 1]
set N3_sd [dict get $N3 sd_x]
set N3_g  [dict get $N3 gate_x]
# C0 M18 -> GND (turun lewat met2 melompati gate RST di bawah)
via_m1_m2 [lindex $N3_sd 0] 5.00
wire_m2_v [lindex $N3_sd 0] 0.80 5.00
via_m1_m2 [lindex $N3_sd 0] 0.80

# N4: OTA2 Current Mirror Load M9/M12 (nfet_01v8_lvt, W=10+10, L=2, nf=2+2, Common-Centroid A-B-B-A)
set N4 [draw_mos_strip nmoslvt 72.20 4.00 5.00 2.00 $g4_top 1]
set N4_sd [dict get $N4 sd_x]
set N4_g  [dict get $N4 gate_x]

# Strap semua 4 gate N4 + C0 & C4 (drain M9) = net6 (y = 9.40)
wire_m1_h [expr {[lindex $N4_sd 0] - 0.20}] [expr {[lindex $N4_sd 4] + 0.20}] 9.40 0.40
# C1 & C3 -> lurus turun via met1 ke rel GND
wire_m1_v [lindex $N4_sd 1] 0.80 4.30
wire_m1_v [lindex $N4_sd 3] 0.80 4.30
# C0 & C4 (drain M9) -> naik ke gate bar net6 (y = 9.40)
foreach idx {0 4} {
    set xc [lindex $N4_sd $idx]
    via_m1_m2 $xc 8.50
    wire_m2_v $xc 8.50 9.40
    via_m1_m2 $xc 9.40
}

# R3: Resistor kompensasi OTA2 (W=0.69, L=1.70) di xc = 85.20
#   bot = net8, top = net7
set R3 [draw_res_0p69 85.20 5.00]

# N5: OTA2 Stage-2 M16 (nfet_01v8_lvt, W=40, L=2, nf=8)
set N5 [draw_mos_strip nmoslvt 89.20 4.00 5.00 2.00 $g8_top 1]
set N5_sd [dict get $N5 sd_x]
set N5_g  [dict get $N5 gate_x]

# Strap gate M16 = net7 (y = 9.40)
wire_m1_h [expr {[lindex $N5_g 0] - 0.80}] [expr {[lindex $N5_g 7] + 0.80}] 9.40 0.40
# Kontak genap M16 -> lurus turun via met1 ke rel GND
for {set i 0} {$i <= 8} {incr i 2} {
    wire_m1_v [lindex $N5_sd $i] 0.80 4.30
}
# Kontak ganjil M16 -> naik via met2 ke strap met1 Vout bawah (y = 10.60)
wire_m1_h [lindex $N5_sd 1] [lindex $N5_sd 7] 10.60 0.36
for {set i 1} {$i < 8} {incr i 2} {
    set xc [lindex $N5_sd $i]
    via_m1_m2 $xc 8.50
    wire_m2_v $xc 8.50 10.60
    via_m1_m2 $xc 10.60
}

# ==============================================================================
# 4. KAPASITOR MIM OVER-THE-CELL (C1 39x39, C3 32x32, C2 32x32)
# ==============================================================================
# C1 (OTA1): xm1=1.60..40.60 (W=39), ym1=5.20..44.20 (L=39)
#   pin1 (top/met4) = net9 di x_top=23.20, y_top=3.15
#   pin2 (bot/met3) = net4 di x_bot=24.60, y_bot=4.65
set C1 [draw_mim_cap 1.60 5.20 39.00 39.00 23.20 24.60]

# C3 (Chold): xm1=43.40..75.40 (W=32), ym1=12.20..44.20 (L=32)
#   pin1 (top/met4) = GND   di x_top=67.60, y_top=10.15
#   pin2 (bot/met3) = net10 di x_bot=47.80, y_bot=11.65
set C3 [draw_mim_cap 43.40 12.20 32.00 32.00 67.60 47.80]

# C2 (OTA2): xm1=78.00..110.00 (W=32), ym1=12.20..44.20 (L=32)
#   pin1 (top/met4) = Vout di x_top=87.60, y_top=10.15
#   pin2 (bot/met3) = net8 di x_bot=83.60, y_bot=11.65
set C2 [draw_mim_cap 78.00 12.20 32.00 32.00 87.60 83.60]

# ==============================================================================
# 5. ROUTING KANAL UTAMA (met1 HORIZONTAL, met2 VERTIKAL — BEBAS KONFLIK!)
# ==============================================================================

# --- (A) C3 top plate -> GND ---
wire_m2_v [dict get $C3 x_top] 0.80 [dict get $C3 y_top]
via_m1_m2 [dict get $C3 x_top] 0.80

# --- (B) net4 (R2 bot <-> C1 bot plate) di y = 13.00 ---
set x_c1_bot [dict get $C1 x_bot]
set y_c1_bot [dict get $C1 y_bot]
set x_r2     [dict get $R2 xc]
set y_r2_bot [dict get $R2 yc_bot]
wire_m2_v $x_c1_bot $y_c1_bot 13.00
via_m1_m2 $x_c1_bot 13.00
via_m1_m2 $x_r2     $y_r2_bot
wire_m2_v $x_r2     $y_r2_bot 13.00
via_m1_m2 $x_r2     13.00
wire_m1_h $x_c1_bot $x_r2 13.00

# --- (C) net10 (R9 bot <-> C3 bot plate) di y = 13.00 ---
set x_c3_bot [dict get $C3 x_bot]
set y_c3_bot [dict get $C3 y_bot]
set x_r9     [dict get $R9 xc]
set y_r9_bot [dict get $R9 yc_bot]
wire_m2_v $x_c3_bot $y_c3_bot 13.00
via_m1_m2 $x_c3_bot 13.00
via_m1_m2 $x_r9     $y_r9_bot
wire_m2_v $x_r9     $y_r9_bot 13.00
via_m1_m2 $x_r9     13.00
wire_m1_h $x_c3_bot $x_r9 13.00

# --- (D) net8 (R3 bot <-> C2 bot plate) di y = 13.00 ---
set x_c2_bot [dict get $C2 x_bot]
set y_c2_bot [dict get $C2 y_bot]
set x_r3     [dict get $R3 xc]
set y_r3_bot [dict get $R3 yc_bot]
wire_m2_v $x_c2_bot $y_c2_bot 13.00
via_m1_m2 $x_c2_bot 13.00
via_m1_m2 $x_r3     $y_r3_bot
wire_m2_v $x_r3     $y_r3_bot 13.00
via_m1_m2 $x_r3     13.00
wire_m1_h $x_c2_bot $x_r3 13.00

# --- (E) RST: Pin kiri (x=0, y=11.40) -> M18 gate (di bawah C3, tidak melintas C3!) ---
set x_m18_g [lindex $N3_g 0]
wire_m1_h 0.00 $x_m18_g 11.40
via_m1_m2 $x_m18_g 11.40
wire_m2_v $x_m18_g 4.10 11.40
via_m1_m2 $x_m18_g 4.10

# --- (F) net3 (OTA1 stage-1 out: M1 C3,C5 + M3 C2 + R2 top + M6 gate) di y = 15.00 ---
set x_m6_g_tap [expr {[lindex $N1_g 7] + 0.55}]
set x_r2_top   $x_r2
set y_r2_top   [dict get $R2 yc_top]
set x_m3_d     [lindex $N2_sd 2]
set x_m1_d1    [lindex $P3_sd 3]
set x_m1_d2    [lindex $P3_sd 5]

wire_m1_h $x_m6_g_tap $x_m1_d2 15.00
# M6 gate bar (y=9.40) -> y=15.00
via_m1_m2 $x_m6_g_tap 9.40
wire_m2_v $x_m6_g_tap 9.40 15.00
via_m1_m2 $x_m6_g_tap 15.00
# R2 top -> y=15.00 (geser X sedikit ke x_r2 + 0.85 agar tidak tabrakan met2 net4 di x_r2!)
wire_m1_h $x_r2 [expr {$x_r2 + 0.85}] $y_r2_top
via_m1_m2 [expr {$x_r2 + 0.85}] $y_r2_top
wire_m2_v [expr {$x_r2 + 0.85}] $y_r2_top 15.00
via_m1_m2 [expr {$x_r2 + 0.85}] 15.00
# M3 drain C2 -> y=15.00
via_m1_m2 $x_m3_d 8.50
wire_m2_v $x_m3_d 8.50 15.00
via_m1_m2 $x_m3_d 15.00
# M1 drains C3, C5 -> y=15.00 (melompati Vhold gate bar y=32.60)
foreach xc [list $x_m1_d1 $x_m1_d2] {
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 15.00 33.50
    via_m1_m2 $xc 15.00
}

# --- (G) net7 (OTA2 stage-1 out: M8 C3,C5 + M12 C2 + R3 top + M16 gate) di y = 15.00 ---
set x_m8_d1     [lindex $P4_sd 3]
set x_m8_d2     [lindex $P4_sd 5]
set x_m12_d     [lindex $N4_sd 2]
set y_r3_top    [dict get $R3 yc_top]
set x_m16_g_tap [expr {[lindex $N5_g 0] - 0.55}]

wire_m1_h $x_m8_d1 $x_m16_g_tap 15.00
foreach xc [list $x_m8_d1 $x_m8_d2] {
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 15.00 33.50
    via_m1_m2 $xc 15.00
}
via_m1_m2 $x_m12_d 8.50
wire_m2_v $x_m12_d 8.50 15.00
via_m1_m2 $x_m12_d 15.00
# R3 top -> y=15.00 (geser X ke x_r3 + 0.85 agar bebas dari met2 net8 di x_r3)
wire_m1_h $x_r3 [expr {$x_r3 + 0.85}] $y_r3_top
via_m1_m2 [expr {$x_r3 + 0.85}] $y_r3_top
wire_m2_v [expr {$x_r3 + 0.85}] $y_r3_top 15.00
via_m1_m2 [expr {$x_r3 + 0.85}] 15.00
# M16 gate bar (y=9.40) -> y=15.00
via_m1_m2 $x_m16_g_tap 9.40
wire_m2_v $x_m16_g_tap 9.40 15.00
via_m1_m2 $x_m16_g_tap 15.00

# --- (H) net2 (OTA1 diode branch: M10 C1,C7 + M2/M3 gate bar y=9.40) di y = 17.00 ---
set x_n2_tap [lindex $N2_sd 0]
set x_m10_d1 [lindex $P3_sd 1]
set x_m10_d2 [lindex $P3_sd 7]
wire_m1_h $x_n2_tap $x_m10_d2 17.00
wire_m2_v $x_n2_tap 9.40 17.00
via_m1_m2 $x_n2_tap 17.00
foreach xc [list $x_m10_d1 $x_m10_d2] {
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 17.00 33.50
    via_m1_m2 $xc 17.00
}

# --- (I) net6 (OTA2 diode branch: M7 C1,C7 + M9/M12 gate bar y=9.40) di y = 17.00 ---
set x_m7_d1  [lindex $P4_sd 1]
set x_m7_d2  [lindex $P4_sd 7]
set x_n4_tap [lindex $N4_sd 4]
wire_m1_h $x_m7_d1 $x_n4_tap 17.00
wire_m2_v $x_n4_tap 9.40 17.00
via_m1_m2 $x_n4_tap 17.00
foreach xc [list $x_m7_d1 $x_m7_d2] {
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 17.00 33.50
    via_m1_m2 $xc 17.00
}

# --- (J) net9 (OTA1 stage-2 out: M5 C1,C3,C13,C15 + M6 drains + C1 top + M17 gate) di y = 19.00 ---
# Seluruh net9 berada di X <= 41.39 um -> TIDAK MELINTAS di bawah C3 (X: 43.4..75.4)!
set x_m5_d1  [lindex $P1_sd 1]
set x_m17_g  [lindex $P2_g 0]
set x_c1_top [dict get $C1 x_top]
set y_c1_top [dict get $C1 y_top]

wire_m1_h $x_m5_d1 $x_m17_g 19.00
# M5 drains (C1, C3, C13, C15) turun via met2 ke y=19.00
foreach idx {1 3 13 15} {
    set xc [lindex $P1_sd $idx]
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 19.00 33.50
    via_m1_m2 $xc 19.00
}
# M6 drain strap (y=10.60) naik di X = [lindex $N1_sd 5] ke y=19.00
set x_m6_up [lindex $N1_sd 5]
wire_m2_v $x_m6_up 10.60 19.00
via_m1_m2 $x_m6_up 19.00
# C1 top plate tower (x_c1_top, y_c1_top) naik via met2 ke y=19.00
wire_m2_v $x_c1_top $y_c1_top 19.00
via_m1_m2 $x_c1_top 19.00
# M17 gate (bot gate di y=33.10) turun via met2 ke y=19.00
via_m1_m2 $x_m17_g 33.10
wire_m2_v $x_m17_g 19.00 33.10
via_m1_m2 $x_m17_g 19.00

# --- (K) VIN: Pin kiri (x=0, y=21.00) -> M10 top gate bar (y=38.40) ---
# Lompat ke met2 dekat gate di luar P3 (x = 43.65) untuk memecah antena & bebas konflik met2
set x_vin_up 43.65
wire_m1_h 0.00 $x_vin_up 21.00
via_m1_m2 $x_vin_up 21.00
wire_m2_v $x_vin_up 21.00 38.40
via_m1_m2 $x_vin_up 38.40

# --- (L) Vout: M7 top gate bar + M15 drains + M16 drains + C2 top -> Pin kanan (x=CHIP_W, y=21.00) ---
set x_vout_g 69.15
wire_m1_h $x_vout_g $CHIP_W 21.00
# M7 gate bar (y=38.40) turun di x_vout_g ke y=21.00
via_m1_m2 $x_vout_g 38.40
wire_m2_v $x_vout_g 21.00 38.40
via_m1_m2 $x_vout_g 21.00
# M15 drains (C1, C3, C13, C15) turun via met2 ke y=21.00
foreach idx {1 3 13 15} {
    set xc [lindex $P5_sd $idx]
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 21.00 33.50
    via_m1_m2 $xc 21.00
}
# M16 drain strap (y=10.60) naik di X = [lindex $N5_sd 3] ke y=21.00
set x_m16_up [lindex $N5_sd 3]
wire_m2_v $x_m16_up 10.60 21.00
via_m1_m2 $x_m16_up 21.00
# C2 top plate tower naik via met2 ke y=21.00
set x_c2_top [dict get $C2 x_top]
set y_c2_top [dict get $C2 y_top]
wire_m2_v $x_c2_top $y_c2_top 21.00
via_m1_m2 $x_c2_top 21.00

# --- (M) ibias2: Pin kiri (x=0, y=10.60 -> y=23.00? Pakai y=23.00 DC murni, dengan jumper met2 dekat gate untuk cegah antena!) ---
set x_m14_d1 [lindex $P5_sd 9]
set x_m14_d2 [lindex $P5_sd 11]
wire_m1_h 0.00 $x_m14_d2 23.00
foreach xc [list $x_m14_d1 $x_m14_d2] {
    via_m1_m2 $xc 23.00
    wire_m2_v $xc 23.00 38.40
    via_m1_m2 $xc 33.50
    via_m1_m2 $xc 38.40
}

# --- (N) Vhold: M17 drain + R9 top + M1 bot gate + M18 drain + M8 bot gate -> Pin kanan (x=CHIP_W, y=25.00) ---
set x_m17_d  [lindex $P2_sd 1]
set y_r9_top [dict get $R9 yc_top]
set x_m1_g_tap [expr {[lindex $P3_g 3] + 0.00}]
set x_m18_d  [lindex $N3_sd 1]
set x_m8_g_tap [expr {[lindex $P4_g 3] + 0.00}]

wire_m1_h $x_m17_d $CHIP_W 25.00
# M17 drain C1 turun ke y=25.00
via_m1_m2 $x_m17_d 34.00
wire_m2_v $x_m17_d 25.00 34.00
via_m1_m2 $x_m17_d 25.00
# R9 top naik di x_r9 + 0.85 ke y=25.00
wire_m1_h $x_r9 [expr {$x_r9 + 0.85}] $y_r9_top
via_m1_m2 [expr {$x_r9 + 0.85}] $y_r9_top
wire_m2_v [expr {$x_r9 + 0.85}] $y_r9_top 25.00
via_m1_m2 [expr {$x_r9 + 0.85}] 25.00
# M1 bot gate bar (y=32.60) turun di x_m1_g_tap ke y=25.00
via_m1_m2 $x_m1_g_tap 32.60
wire_m2_v $x_m1_g_tap 25.00 32.60
via_m1_m2 $x_m1_g_tap 25.00
# M18 drain C1 naik ke y=25.00
via_m1_m2 $x_m18_d 5.00
wire_m2_v $x_m18_d 5.00 25.00
via_m1_m2 $x_m18_d 25.00
# M8 bot gate bar (y=32.60) turun di x_m8_g_tap ke y=25.00
via_m1_m2 $x_m8_g_tap 32.60
wire_m2_v $x_m8_g_tap 25.00 32.60
via_m1_m2 $x_m8_g_tap 25.00

# --- (O) ibias1: Pin kiri (x=0, y=26.60) -> M4 drains (C5, C7) & P1 gate bar (y=38.40) ---
set x_m4_d1 [lindex $P1_sd 5]
set x_m4_d2 [lindex $P1_sd 7]
wire_m1_h 0.00 $x_m4_d2 26.60
foreach xc [list $x_m4_d1 $x_m4_d2] {
    via_m1_m2 $xc 26.60
    wire_m2_v $xc 26.60 38.40
    via_m1_m2 $xc 33.50
    via_m1_m2 $xc 38.40
}

# --- (P) net1: M11 drains (C9, C11) <-> P3 tail bar (y=39.70) lewat track met1 y = 29.80 ---
set x_m11_d1 [lindex $P1_sd 9]
set x_m11_d2 [lindex $P1_sd 11]
set x_p3_t0  [lindex $P3_sd 0]
wire_m1_h $x_m11_d1 $x_p3_t0 29.80
foreach xc [list $x_m11_d1 $x_m11_d2] {
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 29.80 33.50
    via_m1_m2 $xc 29.80
}
wire_m2_v $x_p3_t0 29.80 37.50
via_m1_m2 $x_p3_t0 29.80

# --- (Q) net5: M13 drains (C5, C7) <-> P4 tail bar (y=39.70) lewat track met1 y = 29.80 ---
set x_p4_t8  [lindex $P4_sd 8]
set x_m13_d1 [lindex $P5_sd 5]
set x_m13_d2 [lindex $P5_sd 7]
wire_m1_h $x_p4_t8 $x_m13_d2 29.80
wire_m2_v $x_p4_t8 29.80 37.50
via_m1_m2 $x_p4_t8 29.80
foreach xc [list $x_m13_d1 $x_m13_d2] {
    via_m1_m2 $xc 33.50
    wire_m2_v $xc 29.80 33.50
    via_m1_m2 $xc 29.80
}

# ==============================================================================
# 6. PIN & PORT LABELS (TEPAT 8 PIN DI TEPI LAYOUT)
# ==============================================================================
proc make_pin {name layer xc yc pnum} {
    pbox $layer [expr {$xc - 0.30}] [expr {$yc - 0.30}] [expr {$xc + 0.30}] [expr {$yc + 0.30}]
    box values [u [expr {$xc - 0.15}]] [u [expr {$yc - 0.15}]] [u [expr {$xc + 0.15}]] [u [expr {$yc + 0.15}]]
    label $name FreeSans 100 0 0 0 c $layer
    port make $pnum
}

# Atas & Bawah: VCC, GND
make_pin VCC    metal1 [expr {$CHIP_W / 2.0}] 45.80 1
make_pin GND    metal1 [expr {$CHIP_W / 2.0}] 0.80  8

# Tepi Kiri (Input): ibias1, ibias2, VIN, RST
make_pin ibias1 metal1 0.35 26.60 3
make_pin ibias2 metal1 0.35 23.00 2
make_pin VIN    metal1 0.35 21.00 5
make_pin RST    metal1 0.35 11.40 4

# Tepi Kanan (Output): Vhold, Vout
make_pin Vhold  metal1 [expr {$CHIP_W - 0.35}] 25.00 7
make_pin Vout   metal1 [expr {$CHIP_W - 0.35}] 21.00 6

# Set URPM mask hints agar lebar URPM >= 1.27 um pada drc(full)
property MASKHINTS_URPM [join $URPM_HINTS " "]

# Simpan & Cek Ukuran + DRC
save peak_detektor_compact
select top cell
box
drc check
drc catchup
puts "=== DRC TOTAL ==="
drc count total
drc listall why
quit -noprompt
