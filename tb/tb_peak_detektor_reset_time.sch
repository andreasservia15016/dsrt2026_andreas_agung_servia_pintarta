v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
B 2 -450 -1000 650 -500 {flags=graph
y1=0
y2=1.4
ypos1=0
ypos2=2
divy=7
subdivy=1
unity=1
x1=0
x2=110u
divx=11
subdivx=1
xlabmag=1.0
ylabmag=1.0
dataset=-1
unitx=1
logx=0
logy=0
sim_type=tran
rawfile=$netlist_dir/tb_peak_detektor_reset_time.raw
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
x2=110u
divx=11
subdivx=1
xlabmag=1.0
ylabmag=1.0
dataset=-1
unitx=1
logx=0
logy=0
sim_type=tran
rawfile=$netlist_dir/tb_peak_detektor_reset_time.raw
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
C {devices/vsource.sym} 100 0 0 0 {name=V2 value="PWL(0 0 10u 0 30u 1.2 50u 1.2 55u 0 110u 0)"}
C {devices/lab_pin.sym} 100 -30 0 0 {name=l_vin sig_type=std_logic lab=VIN}
C {devices/gnd.sym} 100 30 0 0 {name=l_gnd2 lab=GND}
C {devices/vsource.sym} 200 0 0 0 {name=V3 value="PWL(0 1.8 5u 1.8 5.01u 0 80u 0 80.01u 1.8 100u 1.8 100.01u 0)"}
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
* Uji Waktu Reset: discharge Vhold dari ~1.2 V menuju ~0 V saat RST aktif (t = 80 us)
.option method=gear
.option gmin=1e-15
.tran 5n 110u
.save all
.control
run
write tb_peak_detektor_reset_time.raw
meas tran vhold_before_rst FIND v(vhold) AT=79.9u
meas tran vout_before_rst  FIND v(vout)  AT=79.9u
let v90 = 0.9 * vhold_before_rst
let v10 = 0.1 * vhold_before_rst
let v1p = 0.01 * vhold_before_rst
meas tran t_90  WHEN v(vhold)=v90  TD=80u FALL=1
meas tran t_10  WHEN v(vhold)=v10  TD=80u FALL=1
meas tran t_1p  WHEN v(vhold)=v1p  TD=80u FALL=1
meas tran t_10m WHEN v(vhold)=0.01 TD=80u FALL=1
let t_fall_90_10 = t_10 - t_90
let t_rst_1pct   = t_1p - 80u
let t_rst_10mv   = t_10m - 80u
print t_fall_90_10 t_rst_1pct t_rst_10mv
meas tran vhold_end FIND v(vhold) AT=105u
.endc
"}
