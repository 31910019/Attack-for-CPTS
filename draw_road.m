function [Del_res, J_res, time_link_res, xa_res, Gv_res, PL_res, P_res, Va_res] = draw_road(index)

% index = 16;

%% Power grid part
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
Del = sdpvar(num_bus,1);
Del(find(D==0)) = 0;
% Del = Delnow;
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

%% Transportation part
% [KKT_ETN, f_ETN, Dev, Constraints_ETN] = ETN_topology_SOS2(J);
link_matrix = [0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0;
 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0;    
 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0;    
 1, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 0;    
 0, 1, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0;    
 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0;    
 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0;    
 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0;    
 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1;    
 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1;    
 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1;    
 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0; ];

num_node = 24;
link_matrix2 = zeros(num_node);
link_matrix2(1,2) = 1;
link_matrix2(1,3) = 1;
link_matrix2(2,6) = 1;
link_matrix2(3,4) = 1;
link_matrix2(3,12) = 1;
link_matrix2(4,5) = 1;
link_matrix2(4,11) = 1;
% link_matrix2(5,6) = 1;
link_matrix2(5,9) = 1;
link_matrix2(6,8) = 1;
link_matrix2(7,8) = 1;
link_matrix2(7,18) = 1;
link_matrix2(8,9) = 1;
link_matrix2(8,16) = 1;
link_matrix2(9,10) = 1;
% link_matrix2(10,11) = 1;
link_matrix2(10,15) = 1;
link_matrix2(10,16) = 1;
% link_matrix2(10,17) = 1;
link_matrix2(11,12) = 1;
link_matrix2(11,14) = 1;
link_matrix2(12,13) = 1;
link_matrix2(13,24) = 1;
link_matrix2(14,15) = 1;
link_matrix2(14,23) = 1;
link_matrix2(15,19) = 1;
link_matrix2(15,22) = 1;
link_matrix2(16,17) = 1;
% link_matrix2(16,18) = 1;
link_matrix2(17,19) = 1;
link_matrix2(18,20) = 1;
link_matrix2(19,20) = 1;
link_matrix2(20,21) = 1;
% link_matrix2(20,22) = 1;
link_matrix2(21,22) = 1;
link_matrix2(21,24) = 1;
% link_matrix2(22,23) = 1;
link_matrix2(23,24) = 1;

G = graph(link_matrix2+link_matrix2');
plot(G)

Ca = zeros(size(link_matrix2));
Ca(1,2) = 3;
Ca(1,3) = 4;
Ca(2,6) = 4;
Ca(3,4) = 3;
Ca(3,12) = 4;
Ca(4,5) = 3;
Ca(4,11) = 5;
% Ca(5,6) = 3;
Ca(5,9) = 4;
Ca(6,8) = 4;
Ca(7,8) = 2;
Ca(7,18) = 2;
Ca(8,9) = 2;
Ca(8,16) = 4;
Ca(9,10) = 4;
% Ca(10,11) = 4;
Ca(10,15) = 4;
Ca(10,16) = 3;
% Ca(10,17) = 2;
Ca(11,12) = 3;
Ca(11,14) = 5;
Ca(12,13) = 4;
Ca(13,24) = 3;
Ca(14,15) = 4;
Ca(14,23) = 4;
Ca(15,19) = 4;
Ca(15,22) = 4;
Ca(16,17) = 4;
% Ca(16,18) = 2;
Ca(17,19) = 3;
Ca(18,20) = 2;
Ca(19,20) = 3;
Ca(20,21) = 3;
% Ca(20,22) = 2;
Ca(21,22) = 3;
Ca(21,24) = 3;
% Ca(22,23) = 2;
Ca(23,24) = 3;
Ca = Ca + Ca';

Ta = zeros(size(link_matrix2));
Ta(1,2) = 300;
Ta(1,3) = 45;
Ta(2,6) = 45;
Ta(3,4) = 90;
Ta(3,12) = 120;
Ta(4,5) = 105;
Ta(4,11) = 120;
% Ca(5,6) = 105;
Ta(5,9) = 60;
Ta(6,8) = 60;
Ta(7,8) = 100;
Ta(7,18) = 60;
Ta(8,9) = 105;
Ta(8,16) = 60;
Ta(9,10) = 60;
% Ca(10,11) = 105;
Ta(10,15) = 120;
Ta(10,16) = 105;
% Ca(10,17) = 120.9339;
Ta(11,12) = 90;
Ta(11,14) = 120;
Ta(12,13) = 240;
Ta(13,24) = 90;
Ta(14,15) = 105;
Ta(14,23) = 50;
Ta(15,19) = 105;
Ta(15,22) = 50;
Ta(16,17) = 60;
% Ca(16,18) = 100;
Ta(17,19) = 60;
Ta(18,20) = 260;
Ta(19,20) = 120;
Ta(20,21) = 105;
% Ca(20,22) = 126.1943;
Ta(21,22) = 70;
Ta(21,24) = 105;
% Ca(22,23) = 105;
Ta(23,24) = 70;
Ta = Ta + Ta';

Ca = Ca .* Ta/10;
% 
% Pair = round(10*rand(size(link_matrix2)));
% lower_triangle = tril(Pair);
% lower_triangle_divided = round(lower_triangle / 3);
% lower_triangle_divided(:,:) = 0;
% Pair(tril(true(size(Pair)))) = lower_triangle_divided(tril(true(size(Pair))));
% A = zeros(size(Pair));
% random_indices = randsample(24*24, floor(24*24/4));
% A(random_indices) = 1;
% Pair_r = Pair .* A;
Pair = zeros(size(link_matrix2));
% CS  6, 11, 17, 18, 22, 23
CS = [6, 11, 17, 18, 22, 23];
% R:  1, 2, 5, 7, 9, 14
% S:  11, 13, 18, 20, 21, 24
Pair(1,11) = 15;
Pair(1,13) = 8;
Pair(1,18) = 15;
Pair(1,20) = 24;
Pair(1,21) = 18;
Pair(1,24) = 18;
Pair(2,11) = 8;
% Pair(2,13) = 5;
Pair(2,18) = 14;
Pair(2,20) = 22;
Pair(2,21) = 25;
Pair(2,24) = 30;
Pair(5,11) = 14;
% Pair(5,13) = 5;
% Pair(5,18) = 10;
Pair(5,20) = 10;
% Pair(5,21) = 14;
Pair(5,24) = 22;
% Pair(7,11) = 10;
% Pair(7,13) = 5;
Pair(7,18) = 15;
Pair(7,20) = 24;
Pair(7,21) = 26;
Pair(7,24) = 28;
Pair(9,11) = 6;
% Pair(9,13) = 5;
Pair(9,18) = 7;
Pair(9,20) = 5;
Pair(9,21) = 4;
% Pair(9,24) = 10;
% Pair(14,11) = 4;
Pair(14,13) = 6;
% Pair(14,18) = 5;
% Pair(14,20) = 16;
% Pair(14,21) = 14;
Pair(14,24) = 10;
% charging O-D pair
% CS  6, 11, 17, 18, 22, 23
% R:  1, 2, 5, 7, 9, 14
Pair_CS = zeros(size(Pair));
Pair_CS(1,6) = 5; 
Pair_CS(1,11) = 6; 
Pair_CS(1,17) = 3; 
Pair_CS(2,6) = 5; 
Pair_CS(2,11) = 6; 
Pair_CS(2,17) = 3;
Pair_CS(5,6) = 8; 
Pair_CS(5,11) = 8; 
Pair_CS(5,17) = 8;
Pair_CS(7,17) = 6; 
Pair_CS(7,18) = 4;
Pair_CS(9,6) = 8; 
Pair_CS(9,11) = 8; 
Pair_CS(9,17) = 8;
Pair_CS(14,11) = 3; 
Pair_CS(14,22) = 7; 
Pair_CS(14,23) = 7;
Pair_CS = 2 * Pair_CS;

num_bus = 33;
Sdev = zeros(num_bus, 6);
Sdev(10,1)=1; Sdev(17,2)=1; Sdev(21,3)=1;Sdev(24,4)=1;Sdev(28,5)=1;Sdev(33,6)=1;
Sevcs = zeros(num_node, 6);
Sevcs(6,1)=1; Sevcs(11,2)=1; Sevcs(17,3)=1; Sevcs(18,4)=1; Sevcs(22,5)=1; Sevcs(23,6)=1;
Scst = zeros(num_node, num_node);
Scst(6,17)=1; Scst(11,17)=1; Scst(17,6)=0.5; Scst(17,18)=0.5; Scst(18,17)=1; Scst(22,23)=1; Scst(23,22)=1;

Dev = ones(1, num_node) * Pair_CS * Sevcs * Sdev' / 700;
% 
ratio = [0];
for rr=2:33
   ratio = [ratio, J(rr)/(D(rr)+Dev(rr))];
end

update_Pair_CS = Pair_CS * diag(Sevcs * ((1-ratio) * Sdev)') + Pair_CS * diag(Sevcs * (ratio * Sdev)') * Scst;
% (J/D)
Pair_all = Pair + update_Pair_CS;
% Pair_all = Pair + Pair_CS;

Pair_is = value(Pair_all) ~= 0;
nodes = 24;
fcell = {};
numlist = [0];
pairlist = [];
% calculate the possible paths of each O-D pair
for i=1:nodes
    for j=1:nodes
        if Pair_is(i,j) ~= 0 || ismember(j, CS)
            pairlist = [pairlist, Pair_all(i,j)];
            allpaths = findAllPaths(link_matrix2+link_matrix2',i,j,10);
            allpaths_length = [];
            [sorted_lengths, sort_indices] = sort(cellfun(@numel, allpaths), 'ascend');
            sorted_cell = allpaths(sort_indices);
            min_length = cellfun(@numel, sorted_cell(1));
            selected_cell = sorted_cell(find((cellfun(@numel, sorted_cell) <= 1.5*min_length)==1));
            if length(selected_cell)>4
            selected_cell = selected_cell(1:4);
            end
            fcell = [fcell, selected_cell];
            [~, selected_num] = size(selected_cell);
            numlist = [numlist, numlist(end)+selected_num];
        end
    end
end

full_link_matrix = link_matrix2 + link_matrix2';
[row_idx, col_idx] = find(full_link_matrix==1);
link_pair = [row_idx, col_idx];
[linknum, ~] = size(link_pair);
[~, pathnum] = size(fcell);
% define xa for each path
delta = zeros(linknum, pathnum);
for i=1:linknum
    for j=1:pathnum
        temp = cell2mat(fcell(j));
        if any(temp==link_pair(i,1)) && any(temp==link_pair(i,2)) && find(temp==link_pair(i,1))+1 == find(temp==link_pair(i,2))
            delta(i,j) = 1;
        end
    end
end

xabase = 0:30:150;
xabase = xabase';
xabaseln = log(xabase);
xabaseln(1) = 0;
etaxa = sdpvar(linknum, length(xabase));
% Ixa = sdpvar(linknum, 1);
Ixa = etaxa * xabaseln;
 
kfabase = xabase.^4;
kfabaseln = log(kfabase);
kfabaseln(1) = 0;
xikfa = sdpvar(linknum, length(xabase));
% kfa = sdpvar(linknum, 1);
% Ikfa = sdpvar(linknum, 1);
kfa = xikfa * kfabase;
Ikfa = xikfa * kfabaseln;

kfabase5 = xabase.^5;
kfabaseln5 = log(kfabase5);
kfabaseln5(1) = 0;
xikfa5 = sdpvar(linknum, length(xabase));
% kfa = sdpvar(linknum, 1);
% Ikfa = sdpvar(linknum, 1);
kfa5 = xikfa5 * kfabase5;
Ikfa5 = xikfa5 * kfabaseln5;


f = sdpvar(pathnum, 1);
% xa = sdpvar(linknum, 1);
xa = delta * f;
Constraints_ETN = [];
for i=1:length(pairlist)
    Constraints_ETN = [Constraints_ETN, sum(f(numlist(i)+1:numlist(i+1))) == pairlist(i)];
end

% Constraints_ETN = [Constraints_ETN, f>=0, xa ==  etaxa * xabase, Ixa == etaxa * xabaseln, kfa == xikfa * kfabase, Ikfa == xikfa * kfabaseln, Ikfa == 4 * Ixa, sum(etaxa,2)==1, sum(xikfa,2)==1, etaxa>=0, xikfa>=0];
Constraints_ETN = [Constraints_ETN, f>=0, xa ==  etaxa * xabase, Ikfa == 4 * Ixa, sum(etaxa,2)==1, sum(xikfa,2)==1, etaxa>=0, xikfa>=0, Ikfa5 == 5 * Ixa, sum(xikfa5,2)==1, xikfa5>=0];
% Constraints_ETN = [Constraints_ETN, f>=0, xa == etaxa * xabase, Ikfa == 4 * Ixa, sum(etaxa,2)==1, sum(xikfa,2)==1, etaxa>=0, xikfa>=0];


target = [];
time_link = [];
for i=1:length(xa)
    target = [target, Ta(link_pair(i,1),link_pair(i,2)) * (xa(i) + 0.03 * (kfa5(i)) / (Ca(link_pair(i,1),link_pair(i,2))^4))];
    time_link = [time_link, Ta(link_pair(i,1),link_pair(i,2)) * (1 + 0.15 * (kfa(i)) / (Ca(link_pair(i,1),link_pair(i,2))^4))];
end
objective_down = sum(target);

time_f = time_link * delta;
% time_f
link_pair(index,:)
from_node = link_pair(index,1);
to_node = link_pair(index,2);
name = strcat('target_', num2str(from_node), '_', num2str(to_node), '.mat');

load(name)

Del = Del_res;
Gv = Gv_res;
J = J_res; 
PL = PL_res;
P = P_res;
Va = Va_res;
etaxa = etaxa_res;
f = f_res;
time_link = time_link_res;
xa = xa_res;
xikfa = xikfa_res;

%%%%% draw figures

x1 = 0; y1 = 405;
x2 = 300; y2 = 405;
x3 = 0; y3 = 360;
x4 = 90; y4 = 360;
x5 = 195; y5 = 360;
x6 = 300; y6 = 360;
x7 = 400; y7 = 300;
x8 = 300; y8 = 300;
x9 = 195; y9 = 300;
x10 = 195; y10 = 240;
x11 = 90; y11 = 240;
x12 = 0; y12 = 240;
x13 = 0; y13 = 0;
x14 = 90; y14 = 120;
x15 = 195; y15 = 120;
x16 = 300; y16 = 240;
x17 = 300; y17 = 180;
x18 = 400; y18 = 240;
x19 = 300; y19 = 120;
x20 = 300; y20 = 0;
x21 = 195; y21 = 0;
x22 = 195; y22 = 70;
x23 = 90; y23 = 70;
x24 = 90; y24 = 0;

X = [x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,x13,x14,x15,x16,x17,x18,x19,x20,x21,x22,x23,x24] ;
Y = [y1,y2,y3,y4,y5,y6,y7,y8,y9,y10,y11,y12,y13,y14,y15,y16,y17,y18,y19,y20,y21,y22,y23,y24] ;

Ca_list = [];
for k=1:64
    Ca_list = [Ca_list, Ca(link_pair(k,1),link_pair(k,2))];
end

d = 4;
ac = imagesc(value(time_link)/Ca_list);
cmap = colormap([linspace(0,0.8,64)' linspace(0.8,0,64)' linspace(0,0,64)']); % 从绿色到红色
rgbValues = zeros(64, 3); % 初始化一个三维数组来存储RGB值
data = value(time_link);
for i = 1:64
    index = round((data(i) - 45) / (6.0425*1e4 - 45) * (size(cmap,1)-1)) + 1;
    index = max(1, min(index, size(cmap,1))); % 确保索引在有效范围内
    rgbValues(i,:) = cmap(index, :); % 获取RGB值
end
[~, idx] = sort(value(time_link));
% bt = b(idx,:,:);
close all
width = 4;
figure()
line([x1-d,x3-d], [y1-d,y3+d], 'Color', rgbValues(find(link_pair(:,1) == 1 & link_pair(:,2) == 3), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x3+d,x1+d], [y3+d,y1-d], 'Color', rgbValues(find(link_pair(:,1) == 3 & link_pair(:,2) == 1), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x3-d,x12-d], [y3-d,y12+d], 'Color', rgbValues(find(link_pair(:,1) == 3 & link_pair(:,2) == 12), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x3+d,x12+d], [y3+d,y12-d], 'Color', rgbValues(find(link_pair(:,1) == 12 & link_pair(:,2) == 3), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x12-d,x13-d], [y12-d,y13+d], 'Color', rgbValues(find(link_pair(:,1) == 12 & link_pair(:,2) == 13), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x13+d,x12+d], [y13+d,y12-d], 'Color', rgbValues(find(link_pair(:,1) == 13 & link_pair(:,2) == 12), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x13+d,x24-d], [y13-d,y24-d], 'Color', rgbValues(find(link_pair(:,1) == 13 & link_pair(:,2) == 24), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x24-d,x13+d], [y24+d,y13+d], 'Color', rgbValues(find(link_pair(:,1) == 24 & link_pair(:,2) == 13), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x23-d,x24-d], [y23-d,y24+d], 'Color', rgbValues(find(link_pair(:,1) == 23 & link_pair(:,2) == 24), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x24+d,x23+d], [y24+d,y23-d], 'Color', rgbValues(find(link_pair(:,1) == 24 & link_pair(:,2) == 23), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x14-d,x23-d], [y14-d,y23+d], 'Color', rgbValues(find(link_pair(:,1) == 14 & link_pair(:,2) == 23), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x23+d,x14+d], [y23+d,y14-d], 'Color', rgbValues(find(link_pair(:,1) == 23 & link_pair(:,2) == 14), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x11-d,x14-d], [y11-d,y14-d], 'Color', rgbValues(find(link_pair(:,1) == 11 & link_pair(:,2) == 14), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x14+d,x11+d], [y14+d,y11-d], 'Color', rgbValues(find(link_pair(:,1) == 14 & link_pair(:,2) == 11), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x4-d,x11-d], [y4-d,y11-d], 'Color', rgbValues(find(link_pair(:,1) == 4 & link_pair(:,2) == 11), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x11+d,x4+d], [y11+d,y4-d], 'Color', rgbValues(find(link_pair(:,1) == 11 & link_pair(:,2) == 4), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x3+d,x4-d], [y3-d,y4-d], 'Color', rgbValues(find(link_pair(:,1) == 3 & link_pair(:,2) == 4), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x4-d,x3+d], [y4+d,y3+d], 'Color', rgbValues(find(link_pair(:,1) == 4 & link_pair(:,2) == 3), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x12+d,x11-d], [y12-d,y11-d], 'Color', rgbValues(find(link_pair(:,1) == 12 & link_pair(:,2) == 11), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x11-d,x12+d], [y11+d,y12+d], 'Color', rgbValues(find(link_pair(:,1) == 11 & link_pair(:,2) == 12), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x4+d,x5-d], [y4-d,y5-d], 'Color', rgbValues(find(link_pair(:,1) == 4 & link_pair(:,2) == 5), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x5-d,x4+d], [y5+d,y4+d], 'Color', rgbValues(find(link_pair(:,1) == 5 & link_pair(:,2) == 4), :, :), 'LineWidth', width, 'LineStyle', '-');
% line([x11,x10], [y11,y10], 'Color', [0 0 0], 'LineWidth', 3, 'LineStyle', '-');
line([x14+d,x15-d], [y14-d,y15-d], 'Color', rgbValues(find(link_pair(:,1) == 14 & link_pair(:,2) == 15), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x15-d,x14+d], [y15+d,y14+d], 'Color', rgbValues(find(link_pair(:,1) == 15 & link_pair(:,2) == 14), :, :), 'LineWidth', width, 'LineStyle', '-');
% line([x23,x22], [y23,y22], 'Color', [0 0 0], 'LineWidth', 3, 'LineStyle', '-');
line([x24+d,x21-d], [y24-d,y21-d], 'Color', rgbValues(find(link_pair(:,1) == 24 & link_pair(:,2) == 21), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x21-d,x24+d], [y21+d,y24+d], 'Color', rgbValues(find(link_pair(:,1) == 21 & link_pair(:,2) == 24), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x22-d,x21-d], [y22-d,y21+d], 'Color', rgbValues(find(link_pair(:,1) == 22 & link_pair(:,2) == 21), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x21+d,x22+d], [y21+d,y22-d], 'Color', rgbValues(find(link_pair(:,1) == 21 & link_pair(:,2) == 22), :, :), 'LineWidth', width, 'LineStyle', '-');

line([x15-d,x22-d], [y15-d,y22+d], 'Color', rgbValues(find(link_pair(:,1) == 15 & link_pair(:,2) == 22), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x22+d,x15+d], [y22+d,y15-d], 'Color', rgbValues(find(link_pair(:,1) == 22 & link_pair(:,2) == 15), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x10-d,x15-d], [y10-d,y15+d], 'Color', rgbValues(find(link_pair(:,1) == 10 & link_pair(:,2) == 15), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x15+d,x10+d], [y15+d,y10-d], 'Color', rgbValues(find(link_pair(:,1) == 15 & link_pair(:,2) == 10), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x9-d,x10-d], [y9-d,y10+d], 'Color', rgbValues(find(link_pair(:,1) == 9 & link_pair(:,2) == 10), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x10+d,x9+d], [y10+d,y9-d], 'Color', rgbValues(find(link_pair(:,1) == 10 & link_pair(:,2) == 9), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x5-d,x9-d], [y5-d,y9+d], 'Color', rgbValues(find(link_pair(:,1) == 5 & link_pair(:,2) == 9), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x9+d,x5+d], [y9+d,y5-d], 'Color', rgbValues(find(link_pair(:,1) == 9 & link_pair(:,2) == 5), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x1+d,x2-d], [y1-d,y2-d], 'Color', rgbValues(find(link_pair(:,1) == 1 & link_pair(:,2) == 2), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x2-d,x1+d], [y2+d,y1+d], 'Color', rgbValues(find(link_pair(:,1) == 2 & link_pair(:,2) == 1), :, :), 'LineWidth', width, 'LineStyle', '-');
% line([x5,x6], [y5,y6], 'Color', [0 0 0], 'LineWidth', 3, 'LineStyle', '-');
line([x9+d,x8-d], [y9-d,y8-d], 'Color', rgbValues(find(link_pair(:,1) == 9 & link_pair(:,2) == 8), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x8-d,x9+d], [y8+d,y9+d], 'Color', rgbValues(find(link_pair(:,1) == 8 & link_pair(:,2) == 9), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x10+d,x16-d], [y10-d,y16-d], 'Color', rgbValues(find(link_pair(:,1) == 10 & link_pair(:,2) == 16), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x16-d,x10+d], [y16+d,y10+d], 'Color', rgbValues(find(link_pair(:,1) == 16 & link_pair(:,2) == 10), :, :), 'LineWidth', width, 'LineStyle', '-');
% line([x10,x17], [y10,y17], 'Color', [0 0 0], 'LineWidth', 3, 'LineStyle', '-');
line([x15+d,x19-d], [y15-d,y19-d], 'Color', rgbValues(find(link_pair(:,1) == 15 & link_pair(:,2) == 19), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x19-d,x15+d], [y19+d,y15+d], 'Color', rgbValues(find(link_pair(:,1) == 19 & link_pair(:,2) == 15), :, :), 'LineWidth', width, 'LineStyle', '-');

line([x21+d,x20-d], [y21-d,y20-d], 'Color', rgbValues(find(link_pair(:,1) == 21 & link_pair(:,2) == 20), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x20-d,x21+d], [y20+d,y21+d], 'Color', rgbValues(find(link_pair(:,1) == 20 & link_pair(:,2) == 21), :, :), 'LineWidth', width, 'LineStyle', '-');
% line([x22,x20], [y22,y20], 'Color', [0 0 0], 'LineWidth', 3, 'LineStyle', '-');
line([x19-d,x20-d], [y19-d,y20+d], 'Color', rgbValues(find(link_pair(:,1) == 19 & link_pair(:,2) == 20), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x20+d,x19+d], [y20+d,y19-d], 'Color', rgbValues(find(link_pair(:,1) == 20 & link_pair(:,2) == 19), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x17-d,x19-d], [y17-d,y19+d], 'Color', rgbValues(find(link_pair(:,1) == 17 & link_pair(:,2) == 19), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x19+d,x17+d], [y19+d,y17-d], 'Color', rgbValues(find(link_pair(:,1) == 19 & link_pair(:,2) == 17), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x16-d,x17-d], [y16-d,y17+d], 'Color', rgbValues(find(link_pair(:,1) == 16 & link_pair(:,2) == 17), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x17+d,x16+d], [y17+d,y16-d], 'Color', rgbValues(find(link_pair(:,1) == 17 & link_pair(:,2) == 16), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x8-d,x16-d], [y8-d,y16+d], 'Color', rgbValues(find(link_pair(:,1) == 8 & link_pair(:,2) == 16), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x16+d,x8+d], [y16+d,y8-d], 'Color', rgbValues(find(link_pair(:,1) == 16 & link_pair(:,2) == 8), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x6-d,x8-d], [y6-d,y8+d], 'Color', rgbValues(find(link_pair(:,1) == 6 & link_pair(:,2) == 8), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x8+d,x6+d], [y8+d,y6-d], 'Color', rgbValues(find(link_pair(:,1) == 8 & link_pair(:,2) == 6), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x2-d,x6-d], [y2-d,y6+d], 'Color', rgbValues(find(link_pair(:,1) == 2 & link_pair(:,2) == 6), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x6+d,x2+d], [y6+d,y2-d], 'Color', rgbValues(find(link_pair(:,1) == 6 & link_pair(:,2) == 2), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x8+d,x7-d], [y8-d,y7-d], 'Color', rgbValues(find(link_pair(:,1) == 8 & link_pair(:,2) == 7), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x7-d,x8+d], [y7+d,y8+d], 'Color', rgbValues(find(link_pair(:,1) == 7 & link_pair(:,2) == 8), :, :), 'LineWidth', width, 'LineStyle', '-');
% line([x16,x18], [y16,y18], 'Color', [0 0 0], 'LineWidth', 3, 'LineStyle', '-');
line([x7-d,x18-d], [y7-d,y18+d], 'Color', rgbValues(find(link_pair(:,1) == 7 & link_pair(:,2) == 18), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x18+d,x7+d], [y18+d,y7-d], 'Color', rgbValues(find(link_pair(:,1) == 18 & link_pair(:,2) == 7), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x18-d,x20+d], [y18-d,y20+d], 'Color', rgbValues(find(link_pair(:,1) == 18 & link_pair(:,2) == 20), :, :), 'LineWidth', width, 'LineStyle', '-');
line([x20+d,x18+d], [y20-d,y18-d], 'Color', rgbValues(find(link_pair(:,1) == 20 & link_pair(:,2) == 18), :, :), 'LineWidth', width, 'LineStyle', '-');


for t=1:24
    viscircles([X(t),Y(t)], 5, 'Color', [0 0 0]/255); % 绘制圆形，'Color'表示颜色为蓝色
%     axis equal; % 保持纵横比
% line( X, Y, 'LineStyle', 'none', 'Color', [1 0 0], 'Marker', 'o', 'LineWidth', 1) ;
end
Name = {'1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15', '16', '17', '18', '19', '20', '21', '22', '23', '24'} ;
% colorbar
text( X+10, Y-15, Name) ;
set(gca,'xtick',[],'xticklabel',[])
set(gca,'ytick',[],'yticklabel',[])

text(250, 435, strcat('from node', {32}, num2str(from_node), {32}, 'to node', {32}, num2str(to_node)))

% name_fig = strcat('attacked_figure_', num2str(from_node), '_', num2str(to_node), '.fig');
% savefig(name_fig)
% name_pdf = strcat('attacked_figure_', num2str(from_node), '_', num2str(to_node), '.pdf');
% saveas(gcf,name_pdf)
% 
% load('target_base.mat')
% time_link_basic = time_link_res;
% 
% fig = figure();
% b = bar([data(index);time_link_basic(index)], 'BarWidth', 0.9);
% b.FaceColor = 'flat';
% set(b,'edgecolor','none');
% b.CData(1,:) = [255 192 203]/255;
% b.CData(2,:) = [189 252 201]/255;
% set(fig, 'Position', [100, 100, 100, 600])
% % set(gca,'xtick',[],'xticklabel',[])
% set(gca,'ytick',[],'yticklabel',[])
% xticks = {'Attacked', 'Base'};
% xticklabels(xticks);
% set(gca, 'XTickLabel', xticks, 'XTickLabelRotation', 45);
% text(0.25,data(index)+15,num2str(data(index), '%.2f'))
% text(1.25,time_link_basic(index)+15,num2str(time_link_basic(index), '%.2f'))
% name_fig = strcat('attacked_base_com_', num2str(from_node), '_', num2str(to_node), '.fig');
% savefig(name_fig)
% name_pdf = strcat('attacked_base_com_', num2str(from_node), '_', num2str(to_node), '.pdf');
% saveas(gcf,name_pdf)
