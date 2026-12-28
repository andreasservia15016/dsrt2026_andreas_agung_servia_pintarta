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
x2=230u
divx=10
subdivx=1
xlabmag=1.0
ylabmag=1.0
dataset=-1
unitx=1
logx=0
logy=0
sim_type=tran
rawfile=$netlist_dir/tb_peak_detektor_tri_max.raw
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
x2=230u
divx=10
subdivx=1
xlabmag=1.0
ylabmag=1.0
dataset=-1
unitx=1
logx=0
logy=0
sim_type=tran
rawfile=$netlist_dir/tb_peak_detektor_tri_max.raw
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
C {devices/vsource.sym} 100 0 0 0 {name=V2 value="PWL(0 0 10u 0 30u 0.5 50u 0 70u 0.7 90u 0 110u 0.9 130u 0 150u 1.2 170u 0 230u 0)"}
C {devices/lab_pin.sym} 100 -30 0 0 {name=l_vin sig_type=std_logic lab=VIN}
C {devices/gnd.sym} 100 30 0 0 {name=l_gnd2 lab=GND}
C {devices/vsource.sym} 200 0 0 0 {name=V3 value="PWL(0 1.8 5u 1.8 5.01u 0 190u 0 190.01u 1.8 200u 1.8 200.01u 0)"}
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
.option method=gear
.option gmin=1e-15
.tran 20n 230u
.save all
.control
run
write tb_peak_detektor_tri_max.raw
meas tran vhold_p1 MAX v(vhold) FROM=10u TO=50u
meas tran vhold_p2 MAX v(vhold) FROM=50u TO=90u
meas tran vhold_p3 MAX v(vhold) FROM=90u TO=130u
meas tran vhold_p4 MAX v(vhold) FROM=130u TO=185u
meas tran vout_p4 MAX v(vout) FROM=130u TO=185u
meas tran vhold_after_rst FIND v(vhold) AT=215u
.endc
"}
