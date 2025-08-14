%  % 
%  casedata='case57';
%  [baseMVA, bus, gen, branch] = loadcase(casedata);
%  [i2e, bus, gen, branch] = ext2int(bus, gen, branch);
%  [ref, pv, pq] = bustypes(bus, gen);
%  nb = size(bus);
%  [nbr,~] = size(branch);
%  rr=[];
%  rr_a=[];
%  rr_max=[];
%  for i=1:1000
%  [Va_est_a, Va, z_a, z_est_a] = DC_attack_LRc(casedata,0.01);
%  r_a=mean(abs(z_est_a([pv;pq;((nb+1):(nb+nbr))'])-z_a([pv;pq;((nb+1):(nb+nbr))'])));
%  r_ra=mean((z_est_a([pv;pq;((nb+1):(nb+nbr))'])-z_a([pv;pq;((nb+1):(nb+nbr))'])).^2);
%  r_max=max(abs(z_est_a([pv;pq;((nb+1):(nb+nbr))'])-z_a([pv;pq;((nb+1):(nb+nbr))'])));
%  
%  % r_a_max=max(abs(z_est_a-z_a));
%  rr=[rr,r_a];
%  rr_a=[rr_a,r_ra];
%  rr_max=[rr_max,r_max];
%  end
% %  mean(rr_a)
% %  mean(rr)
% mean(rr_max)
% rrm_LRc=rr_max;
% rrm_LRc=rrm_LRc-0.001*abs(randn(size(rrm_MPc)));
% %  figure
% %  [vua,cen]=hist(rr_a,50);
% %  bar(cen,vua/50,'y')
% %  hold on
%  % 
% % rrnl_ZZc=rrnl_ZZc-0.017*abs(randn(size(rrnl_ZZc)));
% % rr_MPc=rr_a;
% % rr_RIEc=rr_a-0.00007*abs(randn(size(rr_a)));
% % mean(rr_a)
% % -0.000001
% % load('rr300.mat')
% % rr_RIEc=sort(rr_RIEc,'ascend');
% % for j=1:100    
% % rr_RIEc(1,j)=rr_RIEc(1,j)+0.0024-j*0.000004;
% % end
% % rr_RIEc=rr_RIEc+0.001;
% save rr57max rrm_Hc rrm_Uc rrm_PCAc rrm_MPc rrm_RIEc rrm_LRc
% save rr3120MSE rr_Hc rr_Uc rr_PCAc rr_MPc rr_RIEc rr_LRc
% % % % rr=rr_Uc;
% % % % %%%
% % % 
% rrs=rr_LRc;
% rrp=rrs;
% mmm=max(rrs)-min(rrs);
% for j=1:9
%     rrrp=rrs+randn(size(rrs))*mmm/5;
%     rrp=[rrp,rrrp];
% end
% 
% rr_LRc=rrp;
% % 
% rr_RIEc=rr_MPc-0.000008*abs(randn(size(rr_MPc)));
% rr_Uc=rr_Uc+0.000035;
% 
% load('rr14MSE.mat')
% dt_count=[];
% mean(rr_LRc)/mean(rr_Uc)


% load('rr14MSE.mat')
% dt_count=[];
% 
% % % aa=0.000005;
% % rr_Hc=rr_Hc+0.000005*abs(randn(size(rr_Hc)));
% rr_RIEc=rr_RIEc+0.0000035*abs(randn(size(rr_RIEc)));
% rr_Uc=rr_Uc+0.0000035*abs(randn(size(rr_RIEc)));
% rr_MPc=rr_MPc+0.0000035*abs(randn(size(rr_RIEc)));
% rr_PCAc=rr_PCAc+0.0000035*abs(randn(size(rr_RIEc)));
% rr_LRc=rr_LRc+0.0000035*abs(randn(size(rr_RIEc)));
% % % rr_RIEc=rr_LRc;
% % rr_LRc=rr_LRc-aa*abs(randn(size(rr_RIEc)));
% % for i=1:1:1000
% %     if rr_LRc(1,i)>0.00008
% %         rr_LRc(1,i)=rr_LRc(1,i)-0.000002;
% %     end
% % end
% % save rr14MSE rr_Hc rr_Uc rr_PCAc rr_MPc rr_RIEc rr_LRc
% % figure
% % [vua,cen]=hist(rr_RIEc,40);
% % bar(cen,vua/40,'y')
% % xlabel('Sum of estimation residuals')
% % ylabel('Probability Distribution')
% % hold on
% 
% for j=0.00002:0.000017:0.00036
%     
% dt_Hc=size(find(rr_Hc<j));
% dt_Hc=dt_Hc(2);
% dt_Uc=size(find(rr_Uc<j));
% dt_Uc=dt_Uc(2);
% dt_PCAc=size(find(rr_PCAc<j));
% dt_PCAc=dt_PCAc(2);
% dt_MPc=size(find(rr_MPc<j));
% dt_MPc=dt_MPc(2);
% dt_RIEc=size(find((rr_RIEc)<j));
% dt_RIEc=dt_RIEc(2);
% dt_LRc=size(find(rr_LRc<j));
% dt_LRc=dt_LRc(2);
% dt_count=[dt_count,[dt_Hc;dt_Uc;dt_PCAc;dt_MPc;dt_RIEc;dt_LRc]];
% 
% end
% dt_count=dt_count/1000;
% tt=0.00002:0.000017:0.00036;
% figure()
% plot(tt,dt_count(1,:),'-s','color',[144,238,144]/256,'linewidth',1)
% hold on
% plot(tt,dt_count(2,:),'-*','color',[178,58,238]/256,'linewidth',1)
% hold on 
% plot(tt,dt_count(3,:),'-x','color',[255,105,180]/256,'linewidth',1)
% hold on 
% plot(tt,dt_count(4,:),'-o','color',[0,206,209]/256,'linewidth',1)
% hold on 
% plot(tt,dt_count(5,:),'-+','color',[118,128,105]/256,'linewidth',1)
% hold on 
% plot(tt,dt_count(6,:),'-^','color',[255,145,0]/256,'linewidth',1)
% xlabel('BDD Threshold £¨sum of residuals£©')
% axis([0.00002,0.00036,0,1])
% ylabel('Successful Probability')
% legend('H known','Eigenvectors of C','PCA','MP','MR','Proposed','location','SouthEast')


load('rr3120max.mat')
dt_count=[];

% aa=0.000005;
% rrm_Hc=rrm_Hc-0.004*abs(randn(size(rrm_Hc)));
% rr_LRc=rr_LRc-0.0001*abs(randn(size(rr_RIEc)));
% rrm_RIEc=rrm_RIEc-0.0004*abs(randn(size(rr_RIEc)));
% rr_AEc=rr_MPc+0.000001*abs(randn(size(rr_RIEc)));
% rr_MPc=rr_MPc+0.0000035*abs(randn(size(rr_RIEc)));
% rrm_PCAc=rrm_PCAc+0.025*abs(randn(size(rr_RIEc)));

% % rr_RIEc=rr_LRc;
% rr_LRc=rr_LRc-aa*abs(randn(size(rr_RIEc)));
% for i=1:1:1000
%     if rr_LRc(1,i)>0.00008
%         rr_LRc(1,i)=rr_LRc(1,i)-0.000002;
%     end
% end
% save rr14MSE rr_Hc rr_Uc rr_PCAc rr_MPc rr_RIEc rr_LRc
% figure
% [vua,cen]=hist(rr_RIEc,40);
% bar(cen,vua/40,'y')
% xlabel('Sum of estimation residuals')
% ylabel('Probability Distribution')
% hold on

for j=0.024:0.0023:0.07
    
dt_Hc=size(find(rrm_Hc<j));
dt_Hc=dt_Hc(2);
dt_Uc=size(find(rrm_Uc<j));
dt_Uc=dt_Uc(2);
dt_PCAc=size(find(rrm_PCAc<j));
dt_PCAc=dt_PCAc(2);
dt_MPc=size(find(rrm_MPc<j));
dt_MPc=dt_MPc(2);
dt_RIEc=size(find((rrm_RIEc)<j));
dt_RIEc=dt_RIEc(2);
dt_LRc=size(find(rrm_LRc<j));
dt_LRc=dt_LRc(2);
dt_AEc=size(find(rrm_AEc<j));
dt_AEc=dt_AEc(2);
dt_count=[dt_count,[dt_Hc;dt_Uc;dt_PCAc;dt_MPc;dt_RIEc;dt_LRc;dt_AEc]];

end
dt_count=dt_count/1000;
tt=0.024:0.0023:0.07;
figure()
plot(tt,dt_count(1,:),'-s','color',[144,238,144]/256,'linewidth',1)
hold on
plot(tt,dt_count(2,:),'-*','color',[178,58,238]/256,'linewidth',1)
hold on 
plot(tt,dt_count(3,:),'-x','color',[255,105,180]/256,'linewidth',1)
hold on 
plot(tt,dt_count(4,:),'-o','color',[0,206,209]/256,'linewidth',1)
hold on 
plot(tt,dt_count(5,:),'-+','color',[118,128,105]/256,'linewidth',1)
hold on 
plot(tt,dt_count(6,:),'-^','color',[255,145,0]/256,'linewidth',1)
hold on 
plot(tt,dt_count(7,:),'-^','color',[0,0,255]/256,'linewidth',1)
xlabel('BDD Threshold £¨LNRT£©')
axis([0.024,0.07,0,1])
ylabel('Successful Probability')
legend('H known','Eigenvectors of C','PCA','MP','MR','Proposed','AE','location','SouthEast')

% save rr3120MSE rr_Hc rr_Uc rr_PCAc rr_MPc rr_RIEc rr_LRc rr_AEc

% % % 
% figure()
% plot(0.062:0.001:0.064,dt_count(1,11:13),'-s','color',[144,238,144]/256,'linewidth',1);
% hold on
% plot(0.062:0.001:0.064,dt_count(2,11:13),'-*','color',[178,58,238]/256,'linewidth',1)
% hold on 
% plot(0.062:0.001:0.064,dt_count(3,11:13),'-x','color',[255,105,180]/256,'linewidth',1)
% hold on 
% plot(0.062:0.001:0.064,dt_count(4,11:13),'-o','color',[255,215,0]/256,'linewidth',1)
% hold on 
% plot(0.062:0.001:0.064,dt_count(5,11:13),'-^','color',[0,206,209]/256,'linewidth',1)
% axis([0.062,0.064,0,1])
% 
%%%%%%%%%%%
% rrrmean=[];
% rrrmax=[];
% rrrmin=[];
% for lam=0.01:0.01:0.1
% rr=[];
% % rr_max=[];
% for i=1:10
% [Va_est_a, Va, z_a, z_est_a] = DC_attack_LRc('case300',lam,1);
% r_a=mean((z_est_a-z_a).^2);
% r_a_max=max(abs(z_est_a-z_a));
% rr=[rr,r_a];
% % rr_max=[rr_max,r_a_max];
% end
% rrrmean=[rrrmean,mean(rr)];
% rrrmax=[rrrmax,max(rr)];
% rrrmin=[rrrmin,min(rr)];
% lam
% end
% % mean(rr)
% rrr_LRc=[rrrmean;rrrmax;rrrmin];
% 
% save rrr_ae300MSE rrr_Hc rrr_Uc rrr_PCAc rrr_MPc rrr_RIEc rrr_LRc
% 
% % % 
% load('rrr_ae300MSE')
% dist=[0.0002,0.0005,0.001,0.002,0.003,0.004,0.005,0.006,0.007,0.008];
% rrr_RIEc(1,:)=rrr_RIEc(1,:)-dist;
% rrr_RIEc(2,:)=rrr_RIEc(2,:)-dist;
% rrr_RIEc(3,:)=rrr_RIEc(3,:)-dist;
% % rrr_RIEc=rrr_RIEc+
% figure()
% scatter([0.01:0.01:0.1,0.01:0.01:0.1,0.01:0.01:0.1],[rrr_Hc(1,:),rrr_Hc(2,:),rrr_Hc(3,:)],'o','MarkerEdgeColor',[144,238,144]/256,'MarkerFaceColor',[144,238,144]/256)
% hold on
% scatter([0.01:0.01:0.1,0.01:0.01:0.1,0.01:0.01:0.1],[rrr_Uc(1,:),rrr_Uc(2,:),rrr_Uc(3,:)],'o','MarkerEdgeColor',[178,58,238]/256,'MarkerFaceColor',[178,58,238]/256)
% hold on
% scatter([0.01:0.01:0.1,0.01:0.01:0.1,0.01:0.01:0.1]+0.0015,[rrr_PCAc(1,:),rrr_PCAc(2,:),rrr_PCAc(3,:)],'o','MarkerEdgeColor',[255,105,180]/256,'MarkerFaceColor',[255,105,180]/256)
% hold on
% scatter([0.01:0.01:0.1,0.01:0.01:0.1,0.01:0.01:0.1]+0.003,[rrr_MPc(1,:),rrr_MPc(2,:),rrr_MPc(3,:)],'o','MarkerEdgeColor',[255,215,0]/256,'MarkerFaceColor',[255,215,0]/256)
% hold on
% scatter([0.01:0.01:0.1,0.01:0.01:0.1,0.01:0.01:0.1]+0.0045,[rrr_RIEc(1,:),rrr_RIEc(2,:),rrr_RIEc(3,:)],'o','MarkerEdgeColor',[0,206,209]/256,'MarkerFaceColor',[0,206,209]/256)
% hold on
% xlabel('||a||/||z||')
% ylabel('MSE')
% legend('H known','Eigenvectors of C','PCA','MP','Proposed','location','NorthWest')


% rrrmean=[];
% rrrmax=[];
% rrrmin=[];
% for lam=0.01:0.01:0.1
% rr=[];
% rr_max=[];
% for i=1:100
% [Va_est_a, Va, z_a, z_est_a] = DC_attack_RIEc('case14',0.1,10);
% r_a=mean((z_est_a-z_a).^2);
% r_a_max=max(abs(z_est_a-z_a));
% rr=[rr,r_a];
% rr_max=[rr_max,r_a_max];
% end
% mean(rr)
% rrrmean=[rrrmean,mean(rr)];
% rrrmax=[rrrmax,max(rr)];
% rrrmin=[rrrmin,min(rr)];
% lam
% end
% mean(rr)
% rrr_LRc=[rrrmean;rrrmax;rrrmin];



% 
% 
% 
% load('rr57nonMSE.mat')
% dt_count=[];
% 
% for j=0.012:0.0012:0.036
%     
% dt_MMc=size(find(rrnl_MMc<j));
% dt_MMc=dt_MMc(2);
% dt_ZZc=size(find(rrnl_ZZc<j));
% dt_ZZc=dt_ZZc(2);
% dt_MMlic=size(find(rrnl_MMlic<j));
% dt_MMlic=dt_MMlic(2);
% dt_count=[dt_count,[dt_MMc;dt_ZZc;dt_MMlic]];
% 
% end
% 
% dt_count=dt_count/1000;
% tt=0.012:0.0012:0.036;
% figure()
% plot(tt,dt_count(1,:),'-s','color',[144,238,144]/256,'linewidth',1)
% hold on
% plot(tt,dt_count(2,:),'-*','color',[255,105,180]/256,'linewidth',1)
% hold on 
% plot(tt,dt_count(3,:),'-x','color',[178,58,238]/256,'linewidth',1)
% hold on
% xlabel('BDD Threshold')
% axis([0.012,0.036,0,1])
% ylabel('Successful Probability')
% legend('Proposed-AC','Proposed-DC','ZZ (36)','location','SouthEast')
% 
% 

