clear all, close all, clc;

DoNothing = [0.0385	0.0662	0.0912	0.1639];
SeoKimKimTsourdos = [0.0342	0.0570	0.0876	0.1557];
SingleDrone	= [0.0020	0.0103	0.0186	0.0612];
MultiDrone = [0.0046	0.0110	0.0178	0.0705];
SpeedDrone = [0.0018	0.0077	0.0230	0.0770];

medias = [DoNothing' SeoKimKimTsourdos' SingleDrone' MultiDrone' SpeedDrone'];

figure
hBar = bar(medias,1);   
% compute bar centers
% xBar=cell2mat(get(hBar,'XData')).' + [hBar.XOffset];  % Note: ‘XOffset’ Is An Undocumented Feature; This Selects The ‘bar’ Centres
% hold on
% hEB=errorbar(xBar,medias,intervalos,'.k');

set(gca, 'XTickLabel',{'2','4','6','12'})
xlabel('Arrival rate (drones/min)');%, 'Fontsize', 30);
ylabel('Collision probability');
xaxis = axis;
axis([xaxis(1) xaxis(2) 0 xaxis(4)]);
legend('DoNothing', 'SeoKimKimTsourdos', 'SingleDrone', 'MultiDrone', 'SpeedDrone', 'Location', 'northwest'); %, 'FontSize', 30, 'Location', 'northwest');%, 'Orientation', 'horizontal');
set(gca,'fontname','times','Fontsize', 12)
set(gcf, 'Position',  [100, 100, 500, 318])