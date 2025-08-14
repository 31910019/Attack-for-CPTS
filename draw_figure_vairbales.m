
Del_all = [];
J_all = [];
time_link_all = [];
xa_all = [];
Gv_all = [];
PL_all = [];
P_all = [];
Va_all = [];
for index = 1:64
    [Del_res, J_res, time_link_res, xa_res, Gv_res, PL_res, P_res, Va_res] = draw_road(index);
    Del_all = [Del_all, Del_res];
    J_all = [J_all, J_res];
    time_link_all = [time_link_all, time_link_res'];
    xa_all = [xa_all, xa_res];
    Gv_all = [Gv_all, Gv_res];
    PL_all = [PL_all, PL_res];
    P_all = [P_all, P_res];
    Va_all = [Va_all, Va_res];
    close all
end

figure()
colorList=[0,144,189;217,83,25;237,177,32;126,47,142;119,172,48;77,190,238;162,20,47]./255;

boxplot(Del_all,'Symbol','o','OutlierSize',0.0001,'Colors',[0,0,0],'width',0.7);
% lineObj=findobj(gca,'Type','Line');
% for i=1:length(lineObj)
%     lineObj(i).LineWidth=1;
%     lineObj(i).MarkerFaceColor=[1,1,1].*.3;
%     lineObj(i).MarkerEdgeColor=[1,1,1].*.3;
% end
boxObj=findobj(gca,'Tag','Box');
for i=1:length(boxObj)
    ain = rem(length(boxObj)+1-i,7);
    ain(ain == 0) = 7;
        
    patch(boxObj(i).XData,boxObj(i).YData,colorList(ain,:),'FaceAlpha',0.5,...
        'LineWidth',1.1);
end
hold on
for ind = 1:64
scatter(ones(33,1)*ind,Del_all(:,ind),10)
hold on
end
xlabel('Scenario Index (Attacked Line)')
ylabel('Injection Data')

figure()
for ind = 1:64
scatter(ones(33,1)*ind,J_all(:,ind))
hold on
end
casedata = 'case33bw';

load target_base.mat
xa_base = xa_res;
time_link_base = time_link_res;
xikfa_base = xikfa_res;
f_base = f_res;
etaxa_base = etaxa_res;

figure()
time_link_ratio = [];
for t=1:64
    time_link_ratio = [time_link_ratio; [time_link_all(t,t),time_link_base(t)]];
end
b = bar([log(time_link_ratio(:,2)),log(time_link_ratio(:,1)-time_link_ratio(:,2))],"stacked");
% b.FaceColor = 'flat';
set(b(1),'edgecolor','none');
set(b(2),'edgecolor','none');
b(1).FaceColor = [227 207 87]/255;
b(2).FaceColor = [135 206 235]/255;
legend('Base','Attacked')
xlabel('Scenario Index (Attacked Line)')
ylabel('Link Pass Time after Log Operation')
axis([0.5 64.5 0 25])

for t=1:64
fig = figure();
from_node = link_pair(t,1);
to_node = link_pair(t,2);
b = bar([time_link_ratio(t,1);time_link_ratio(t,2)], 'BarWidth', 0.9);
b.FaceColor = 'flat';
set(b,'edgecolor','none');
b.CData(1,:) = [255 192 203]/255;
b.CData(2,:) = [189 252 201]/255;
set(fig, 'Position', [100, 100, 100, 600])
% set(gca,'xtick',[],'xticklabel',[])
set(gca,'ytick',[],'yticklabel',[])
xticks = {'Attacked', 'Base'};
xticklabels(xticks);
set(gca, 'XTickLabel', xticks, 'XTickLabelRotation', 45, 'FontSize',15);
if time_link_ratio(t,1) == time_link_ratio(t,2)
text(0.35,time_link_ratio(t,1)*1.02,num2str(time_link_ratio(t,1), '%.2f'))
text(1.35,time_link_ratio(t,2)*0.98,num2str(time_link_ratio(t,2), '%.2f'))
else
text(0.35,time_link_ratio(t,1)*1.02,num2str(time_link_ratio(t,1), '%.2f'))
text(1.35,time_link_ratio(t,2)+time_link_ratio(t,1)*0.02,num2str(time_link_ratio(t,2), '%.2f'))
end
axis([0,3,0,time_link_ratio(t,1)*1.1])
% name_fig = strcat('attacked_base_com_', num2str(from_node), '_', num2str(to_node), '.fig');
% savefig(name_fig)
% name_pdf = strcat('attacked_base_com_', num2str(from_node), '_', num2str(to_node), '.pdf');
% saveas(gcf,name_pdf)
end
% figure()
% cmap = colormap([linspace(255,0,64)'/255 linspace(215,201,64)'/255 linspace(0,87,64)'/255]); 
% rgbValues = zeros(33, 64, 3); % 初始化一个三维数组来存储RGB值
% data = J_all;
% for i = 1:33
%     for j = 1:64
%     index = round((data(i,j)) / max(max(data)) * (size(cmap,1)-1)) + 1;
%     index = max(1, min(index, size(cmap,1))); % 确保索引在有效范围内
%     rgbValues(i,j,:) = cmap(index, :); % 获取RGB值
%     end
% end

% J_all_7 = J_all([10,17,21,24,25,28,33],:);
figure()
for i=1:33
for j=1:64
    scatter(j, i, 1500*log(J_all(i,j)+1)+0.001, 'filled')
    hold on
end
end
xlabel('Scenario Index (Attacked Line)')
ylabel('Load Shedding Ratio after Log Operation')
axis([0 65 0 34])
% savefig('attacked_load_shedding_distribution.fig')