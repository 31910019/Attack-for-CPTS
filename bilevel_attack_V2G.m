casedata = 'case33bw';

[PQ, PV, REF, NONE, BUS_I, BUS_TYPE, PD, QD, GS, BS, BUS_AREA, VM, ...
    VA, BASE_KV, ZONE, VMAX, VMIN, LAM_P, LAM_Q, MU_VMAX, MU_VMIN] = idx_bus;
[F_BUS, T_BUS, BR_R, BR_X, BR_B, RATE_A, RATE_B, RATE_C, ...
    TAP, SHIFT, BR_STATUS, PF, QF, PT, QT, MU_SF, MU_ST, ...
    ANGMIN, ANGMAX, MU_ANGMIN, MU_ANGMAX] = idx_brch;
[GEN_BUS, PG, QG, QMAX, QMIN, VG, MBASE, GEN_STATUS, PMAX, PMIN, ...
    MU_PMAX, MU_PMIN, MU_QMAX, MU_QMIN, PC1, PC2, QC1MIN, QC1MAX, ...
    QC2MIN, QC2MAX, RAMP_AGC, RAMP_10, RAMP_30, RAMP_Q, APF] = idx_gen;

mpc = loadcase(casedata);
gencost = mpc.gencost;
if size(mpc.branch,2) < QT
  mpc.branch = [ mpc.branch zeros(size(mpc.branch, 1), QT-size(mpc.branch,2)) ];
end

mpc = ext2int(mpc);
[baseMVA, bus, gen, branch] = deal(mpc.baseMVA, mpc.bus, mpc.gen, mpc.branch);

[ref, pv, pq] = bustypes(bus, gen);

on = find(gen(:, GEN_STATUS) > 0);      %% which generators are on?
gbus = gen(on, GEN_BUS);                %% what buses are they at?

%%-----  run the power flow  -----
t0 = clock;

Va0 = bus(:, VA) * (pi/180);
    
[B, Bf, Pbusinj, Pfinj] = makeBdc(baseMVA, bus, branch);
Pbus = real(makeSbus(baseMVA, bus, gen)) - Pbusinj - bus(:, GS) / baseMVA;
[Va, success] = dcpf(B, Pbus, Va0, ref, pv, pq);
its = 1;
% PLbus = Bf*inv(B)*Pbus;
branch(:, [QF, QT]) = zeros(size(branch, 1), 2);
branch(:, PF) = (Bf * Va + Pfinj) * baseMVA;
branch(:, PT) = -branch(:, PF);
bus(:, VM) = ones(size(bus, 1), 1);
bus(:, VA) = Va * (180/pi);
PLbus = Bf * Va;
    
[num_bus, ~] = size(B);
Gv = sdpvar(num_bus,1);
temp = 1:num_bus;
temp_filtered = temp(~ismember(temp, gbus));
ref_bus = find(bus(:,2)==3);
index_exc_ref = temp(~ismember(temp, ref_bus));
Gv(temp_filtered) = 0;
% remove reference bus
% Gv = Gv(index_exc_ref);
% Pbus = Pbus(index_exc_ref);
% B = B(index_exc_ref,index_exc_ref);
% Bf = Bf(:,index_exc_ref);
% PLbus = Bf*inv(B)*Pbus;

D = bus(:,3)/baseMVA;
% D(33) = 0.6;

% Delnow = load('Delnow');
% Delnow = Delnow.Delnow;
% D = D + Delnow.Delnow;


Dlong = [];
hour = 12;
interval = 15;
step = interval * pi/2/hour/60;
Tlength = (60/interval) * hour;
for T=1:Tlength
    Dlong = [Dlong, D*sin(pi/4+T*step) + 0.2 * D * sin(pi+5*T*step) + 0.2 * D .* randn(size(D))];
end
Dlong(find(Dlong<0)) = 0;
Gvlong = sdpvar(num_bus, Tlength);
Gvlong(2:end,:) = 0;
Jlong = sdpvar(num_bus, Tlength);
Dellong = sdpvar(num_bus, Tlength);
Jlong(find(Dlong==0)) = 0;
% P = Gv - D + J;
% P = B * Va;
% PL = Bf * Va;
Plong = sdpvar(num_bus, Tlength);
Valong = sdpvar(num_bus, Tlength);
Va(ref_bus) = 0;
PLlong = sdpvar(length(PLbus), Tlength);
Gmin = zeros(num_bus,1);
Gmax = zeros(num_bus,1);
Gmax(gbus) = gen(:,4);
Gmin(gbus) = 0;
PLmin = -10*abs(PLbus);
PLmax = 10*abs(PLbus);
cg = zeros(num_bus,1);
cg(gbus) = gencost(:,1);
cb = 50 * ones(num_bus,1);

% load 10, 17, 21, 24, 28, 33
num_CS = 6;
Pdc = sdpvar(num_CS, Tlength);
Pch = sdpvar(num_CS, Tlength);
% Pdcmax = [0.0001, 0.0001, 0.0001, 0.0001, 0.0001, 0.0001];
% Pchmax = [0.0002, 0.0002, 0.0002, 0.0002, 0.0002, 0.0002];
Pdcmax = 0.0001;
Pchmax = 0.0002;
eff_ch = 16000;
eff_dc = 10000;

Slong = sdpvar(num_CS, Tlength);
Smax = 100;
Smin = 10;
Sdev = zeros(num_bus, 6);
Sdev(10,1)=1; Sdev(17,2)=1; Sdev(21,3)=1;Sdev(24,4)=1;Sdev(28,5)=1;Sdev(33,6)=1;
Pdclong = Sdev * Pdc;
Pchlong = Sdev * Pch;
S0 = [50, 50, 50, 50, 50, 50]';
cs = 0.000001 * ones(num_CS,1);
% Slong(:,1) = S0;
Dlong = 5*Dlong;
Constraints_pg = [Plong == Gvlong - Dlong - Dellong + Jlong + Pdclong - Pchlong, Plong == B * Valong, PLlong == Bf * Valong, PLlong>=repmat(PLmin,1,Tlength), repmat(PLmax,1,Tlength)>=PLlong, Gvlong>=repmat(Gmin,1,Tlength), repmat(Gmax,1,Tlength)>=Gvlong, Jlong>=0, Dlong>=Jlong, Pchlong>=0, Pchlong<=Pchmax, Pdclong>=0, Pdclong<=Pdcmax, Slong>=Smin; Slong<=Smax];
% Constraints_pg = [Constraints_pg, S(1) == S(0) + Pch(j) * interval * eff_ch - Pdc(j) * interval * eff_dc];
for j=1:Tlength-1
    Constraints_pg = [Constraints_pg, Slong(:,j+1) == Slong(:,j) + Pch(:,j+1) * interval * eff_ch - Pdc(:,j+1) * interval * eff_dc];
end
Constraints_pg = [Constraints_pg, Slong(:,1) == S0 + Pch(:,1) * interval * eff_ch - Pdc(:,1) * interval * eff_dc];

objective_pg = sum(cg' * Gvlong + cb' * Jlong + cs' * (100-Slong));

ops = sdpsettings('verbose', 2, 'solver', 'gurobi');
% result = optimize(Constraints_pg, objective_pg, ops);
% 
% % result.info
% u1 = sdpvar(num_bus, Tlength);
% u2 = (-1) * u1;
% u3 = sdpvar(length(PLbus), Tlength);
% u4 = sdpvar(length(PLbus), Tlength);
% u5 = u4 - u3;
% u6 = sdpvar(num_bus, Tlength);
% u7 = u1 + u6 - repmat(cg,1,Tlength);
% u8 = sdpvar(num_bus, Tlength);
% u9 = u1 + u8 - repmat(cb,1,Tlength);
% u16 = sdpvar(num_CS, Tlength);
% Ss = eye(Tlength, Tlength);
% for kkk=1:Tlength-1
%    Ss(kkk+1,kkk)=-1; 
% end
% u10 = sdpvar(num_CS, Tlength); 
% u11 = u10 + interval * eff_ch * u16 - Sdev' * u1;
% u12 = sdpvar(num_CS, Tlength);
% u13 = u12 - interval * eff_dc * u16 + Sdev' * u1;
% u14 = sdpvar(num_CS, Tlength);
% u15 = u14 + repmat(cs,1,Tlength) - u16 * Ss;
% KKT_pg = [Constraints_pg, B'*u2 == -Bf'*u3];
% % KKT_pg = [];
% KKT_pg = [KKT_pg, u4 >= 0, u5 >= 0, u6 >= 0, u7 >= 0, u8 >= 0, u9 >= 0, u10 >= 0, u11 >= 0, u12 >= 0, u13 >= 0, u14 >= 0, u15 >= 0];
% KKT_pg = [KKT_pg, u4 .* (repmat(PLmin,1,Tlength) - PLlong) == 0, u5 .* (PLlong - repmat(PLmax,1,Tlength)) == 0, u6 .* (repmat(Gmin,1,Tlength) - Gvlong) == 0, u7 .* (Gvlong - repmat(Gmax,1,Tlength)) == 0, u8 .* (-Jlong) == 0, u9 .* (Jlong - Dlong) == 0, u10 .* (-Pch) == 0, u11 .* (Pch - Pchmax) == 0, u12 .* (-Pdc) == 0, u13 .* (Pdc - Pdcmax) == 0, u14 .* (Smin - Slong) == 0, u15 .* (Slong - Smax) == 0];

[KKT_pg_g, details_pg] = kkt(Constraints_pg, objective_pg, Dellong);  % the last variable "Del" means excluding the KKT of "Del"

% 
Delmin = -Dlong;
Delmax = 10*Dlong;
Constraints_at = [Delmax >= Dellong, Dellong >= Delmin];
% Constraints_at = [Constraints_at, sum(Dellong) <= sum(Dlong)];
objective_at = sum(Slong);

ops = sdpsettings('verbose', 2 , 'solver', 'gurobi');
result_at = optimize([KKT_pg_g, Constraints_at, boundingbox([Constraints_at,Constraints_pg])], objective_at, ops);
% result_at = optimize([KKT_pg, Constraints_at], objective_at, ops);
result_at.info


Slong_res = value(Slong);
Plong_res = value(Plong);
Valong_res = value(Valong);
Jlong_res = value(Jlong);
Dellong_res = value(Dellong);
Gvlong_res = value(Gvlong);
Pdc_res = value(Pdc);
Pch_res = value(Pch);