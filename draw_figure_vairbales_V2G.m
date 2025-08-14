load('target_V2G.mat')
load('normal_DC_OPF_V2G.mat')

xx = 6.5:0.5:18;

xx_double = [];
Slong_double_normal = [];
Slong_double_att = [];
Jlong_res_double = [];
Pch_res_double = [];
Pdc_res_double = [];
for tt=1:24
   xx_double = [xx_double, xx(tt)];
   xx_double = [xx_double, xx(tt)+0.5];
   Slong_double_normal = [Slong_double_normal, Slong_normal(:, tt)];
   Slong_double_normal = [Slong_double_normal, Slong_normal(:, tt)];
   Slong_double_att = [Slong_double_att, Slong_res(:, tt)];
   Slong_double_att = [Slong_double_att, Slong_res(:, tt)];
   Jlong_res_double = [Jlong_res_double, Jlong_res(:, tt)];
   Jlong_res_double = [Jlong_res_double, Jlong_res(:, tt)];
   Pch_res_double = [Pch_res_double, Pch_res(:, tt)];
   Pch_res_double = [Pch_res_double, Pch_res(:, tt)];
   Pdc_res_double = [Pdc_res_double, Pdc_res(:, tt)];
   Pdc_res_double = [Pdc_res_double, Pdc_res(:, tt)];
end
for i=1:6
figure()
plot(xx_double, Slong_double_att(i,:), 'linewidth', 2, 'Color',[218,165,32]/255)
hold on
plot(xx_double, Slong_double_normal(i,:), 'linewidth', 2, 'Color',[60,179,113]/255)
axis([6.5,18.5,-10,120])
h = fill([xx_double, fliplr(xx_double)], [Slong_double_att(i,:), fliplr(Slong_double_normal(i,:))], 'g');
set(h, 'edgealpha', 0, 'facealpha', 0.1)
legend('V2G Capacity Without Attack','V2G Capacity With Attack')
xlabel('Time Clock (Hour)')
ylabel('V2G Battery Capacity')
% savefig('')
end
figure()
plot(xx_double, Jlong_res_double(33,:)*1000,'linewidth', 2, 'Color',[218,165,32]/255)
axis([6.5,18.5,-0.1,4.6])
legend('Load Shedding')
xlabel('Time Clock (Hour)')
ylabel('Shed Load (kW)')

figure()
for ind = 1:33
scatter(ones(48,1)*ind,Jlong_res_double(ind,:),10)
hold on
end
xlabel('Scenario Index (Attacked Line)')
ylabel('Injection Data')

figure()
for i=1:33
for j=1:2:48
    scatter(6+0.25*j, i, 1500*log(Jlong_res_double(i,j)+1)+0.001, 'filled')
    hold on
end
end
axis([6,18,0,34])
xlabel('Time Clock (Hour)')
ylabel('Bus Number')
saveas('load_shedding_distribution_V2G.pdf')


figure()
plot(xx_double, Pch_res_double(6,:)*1000,'linewidth', 2, 'Color',[218,165,32]/255)
hold on
plot(xx_double, -Pdc_res_double(6,:)*1000,'linewidth', 2, 'Color',[60,179,113]/255)
axis([6.5,18.5,-0.15,0.28])
legend('Charging Power', 'Discharging power')
xlabel('Time Clock (Hour)')
ylabel('Charging/Discharging Power (kW)')