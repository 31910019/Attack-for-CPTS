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

Delnow = load('Delnow');
Delnow = Delnow.Delnow;
% D = D + Delnow.Delnow;

J = sdpvar(num_bus, 1);
J(find(D==0)) = 0;
% P = Gv - D + J;
% P = B * Va;
% PL = Bf * Va;
P = sdpvar(num_bus, 1);
Va = sdpvar(num_bus, 1);
Va(ref_bus) = 0;
PL = sdpvar(length(PLbus), 1);
Gmin = zeros(num_bus,1);
Gmax = zeros(num_bus,1);
Gmax(gbus) = gen(:,4);
Gmin(gbus) = 0;
PLmin = -10*abs(PLbus);
PLmax = 10*abs(PLbus);
cg = zeros(num_bus,1);
cg(gbus) = gencost(:,1);
cb = 5 * ones(num_bus,1);

Constraints_pg = [P == Gv - D + J - Delnow, P == B * Va, PL == Bf * Va, PL>=PLmin, PLmax>=PL, Gv>=Gmin, Gmax>=Gv, J>=0, D>=J];
% Constraints_pg = [P == Gv - D + J, PL == Bf*inv(B)*P, PL>=PLmin, PLmax>=PL, Gv>=Gmin, Gmax>=Gv, J>=0, D>=J];
objective_pg = cg' * Gv + cb' * J;

ops = sdpsettings('verbose', 2 , 'solver', 'gurobi');
result = optimize(Constraints_pg, objective_pg, ops);

result.info
