v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
B 2 -450 -1000 650 -500 {flags=graph
y1=0
y2=1
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=3.2
divx=8
subdivx=1
xlabmag=1.0
ylabmag=1.0
dataset=-1
unitx=1
logx=0
logy=0
sim_type=tran
rawfile=$netlist_dir/tb_peak_detektor_3sin.raw
color="4 7 5"
node="vin
vhold
vout"}
B 2 -450 -480 650 -230 {flags=graph
y1=0
y2=2
ypos1=0
ypos2=2
divy=4
subdivy=1
unity=1
x1=0
x2=3.2
divx=8
subdivx=1
xlabmag=1.0
ylabmag=1.0
dataset=-1
unitx=1
logx=0
logy=0
sim_type=tran
rawfile=$netlist_dir/tb_peak_detektor_3sin.raw
color="6"
node="rst"}
C {../skematik/peak_detektor.sym} 600 0 0 0 {name=x1}
C {devices/lab_pin.sym} 450 -30 0 0 {name=p_ibias2 sig_type=std_logic lab=ibias2}
C {devices/lab_pin.sym} 450 -10 0 0 {name=p_ibias1 sig_type=std_logic lab=ibias1}
C {devices/lab_pin.sym} 450 10 0 0 {name=p_rst sig_type=std_logic lab=RST}
C {devices/lab_pin.sym} 450 30 0 0 {name=p_vin sig_type=std_logic lab=VIN}
C {devices/lab_pin.sym} 750 -30 0 1 {name=p_vcc sig_type=std_logic lab=VCC}
C {devices/lab_pin.sym} 750 -10 0 1 {name=p_vout sig_type=std_logic lab=Vout}
C {devices/lab_pin.sym} 750 10 0 1 {name=p_vhold sig_type=std_logic lab=Vhold}
C {devices/gnd.sym} 750 30 0 0 {name=l_gnd_x1 lab=GND}
C {devices/vsource.sym} 0 0 0 0 {name=V1 value=1.8}
C {devices/lab_pin.sym} 0 -30 0 0 {name=l_vcc sig_type=std_logic lab=VCC}
C {devices/gnd.sym} 0 30 0 0 {name=l_gnd1 lab=GND}
C {devices/vsource.sym} 200 0 0 0 {name=V3 value="PWL(0 1.8 5m 1.8 5.01m 0 3.0 0 3.001 1.8 3.01 1.8 3.011 0)"}
C {devices/lab_pin.sym} 200 -30 0 0 {name=l_rst sig_type=std_logic lab=RST}
C {devices/gnd.sym} 200 30 0 0 {name=l_gnd3 lab=GND}
C {devices/isource.sym} 300 0 0 0 {name=I1 value=10u}
C {devices/lab_pin.sym} 300 -30 0 0 {name=l_ibias1 sig_type=std_logic lab=ibias1}
C {devices/gnd.sym} 300 30 0 0 {name=l_gnd4 lab=GND}
C {devices/isource.sym} 400 0 0 0 {name=I2 value=10u}
C {devices/lab_pin.sym} 400 -30 0 0 {name=l_ibias2 sig_type=std_logic lab=ibias2}
C {devices/gnd.sym} 400 30 0 0 {name=l_gnd5 lab=GND}
C {sky130_fd_pr/corner.sym} 0 -120 0 0 {name=CORNER only_toplevel=false corner=tt}
C {devices/code_shown.sym} 0 -200 0 0 {name=s1 only_toplevel=false
value="
* 3 gelombang sinus 1 Hz berurutan dengan amplitudo berbeda:
* 0-1s: puncak 0.4 V | 1-2s: puncak 0.8 V | 2-3s: puncak 0.6 V
Bvin VIN 0 V = (time < 1) ? (0.2*(1 - cos(6.2831853*time))) : ((time < 2) ? (0.4*(1 - cos(6.2831853*(time-1)))) : ((time < 3) ? (0.3*(1 - cos(6.2831853*(time-2)))) : 0))
.option method=gear
.option gmin=1e-15
.tran 1m 3.2
.save all
.control
run
write tb_peak_detektor_3sin.raw
meas tran vhold_peak1 MAX v(vhold) FROM=0.1 TO=1.0
meas tran vhold_peak2 MAX v(vhold) FROM=1.0 TO=2.0
meas tran vhold_peak3 MAX v(vhold) FROM=2.0 TO=3.0
meas tran vhold_after_rst FIND v(vhold) AT=3.1
.endc
"}
