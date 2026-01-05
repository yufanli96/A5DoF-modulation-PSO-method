clc;
clear;
Irms_PSO_DOF5_AS=load('Irms_PSO_DOF5_AS.mat');
Irms_PSO_TPS=load('Irms_PSO_TPS.mat');
Irms_MCT=load('Irms_MCT.mat');
Irms_SPS=load('Irms_SPS.mat');
Irms_PSO_DPS=load('Irms_PSO_DPS.mat');
Irms_PSO_EPS=load('Irms_PSO_EPS.mat');



Irms_PSO_DOF5_AS=Irms_PSO_DOF5_AS.Irms_PSO_5DOF_AS;
Irms_PSO_TPS=Irms_PSO_TPS.IrmsMin;
Irms_SPS=Irms_SPS.IrmsMin;
Irms_PSO_DPS=Irms_PSO_DPS.IrmsMin;
Irms_PSO_EPS=Irms_PSO_EPS.IrmsMin;
Irms_MCT=Irms_MCT.IrmsMCT_full;




% ===================== Plot1 =====================

figW = 4;   % cm 
figH = 4;   % cm  

fig = figure('Color','w','Units','centimeters','Position',[2 2 figW figH]);


C = [ ...
    0.00 0.45 0.70;  % blue
    0.90 0.62 0.00;  % orange
    0.00 0.62 0.45;  % green
    0.84 0.37 0.00;  % vermillion
    0.80 0.47 0.65;  % purple
    0.30 0.30 0.30]; % dark gray

labels = {'A5DoF','TPS','MCT','EPS','DPS','SPS'};
LS = {'-','--','-.',':','-','--'};
MK = {'o','none','s','d','^','none'};

t = tiledlayout(1,1,'TileSpacing','compact','Padding','compact');

P_end  = 20;
x      = linspace(0.025,20,P_end);     % 关键：让xticks(0:10:30)真正对齐
% G_list = [5, 10, 20, 30];
G_list = [16];
getY = { ...
    @(G) Irms_PSO_DOF5_AS(G,1:P_end), ...
    @(G) Irms_PSO_TPS(G,1:P_end), ...
    @(G) Irms_MCT(G,1:P_end), ...
    @(G) Irms_PSO_EPS(G,1:P_end), ...
    @(G) Irms_PSO_DPS(G,1:P_end), ...
    @(G) Irms_SPS(G,1:P_end)};

hLegend = gobjects(1,6);

for i = 1:1
    ax = nexttile(t);
    G_g = G_list(i);

    hold(ax,'on');
    for k = 1:6
        h = plot(ax, x, getY{k}(G_g), ...
                 'LineWidth',0.5, 'Color',C(k,:), ...
                 'LineStyle',LS{k}, 'Marker',MK{k}, 'MarkerSize',4, ...
                 'MarkerIndices',1:5:P_end);   % 每隔个点画一个marker

        if i == 1
            hLegend(k) = h;  
        end
    end
    hold(ax,'off');

    grid(ax,'on'); box(ax,'on');
    set(ax,'FontName','Times New Roman','FontSize',8);

    xlabel(ax,'$P_{pu}$ ', ...
        'Interpreter','latex','FontSize',8,'FontAngle','normal');
    ylabel(ax,'$I_{rms,pu}$', ...
        'Interpreter','latex','FontSize',8,'FontAngle','normal');
    title(ax, sprintf('Slice at $G$ = %.2f', G_g/20), ...
        'Interpreter','latex','FontSize',8,'FontAngle','normal');



        xticks(ax,0:10:20);
        yticks(ax,0:0.25:2);
        xticklabels(ax,{'0','0.25','0.5'});
        xlim(ax,[0 20]);
        % ylim(ax,[0 30]);
end



%% ===================== Plot2 =====================


figW = 4;   % cm  
figH = 4;   % cm  

fig = figure('Color','w','Units','centimeters','Position',[2 2 figW figH]);


C = [ ...
    0.00 0.45 0.70;  % blue
    0.90 0.62 0.00;  % orange
    0.00 0.62 0.45;  % green
    0.84 0.37 0.00;  % vermillion
    0.80 0.47 0.65;  % purple
    0.30 0.30 0.30]; % dark gray

labels = {'A5DoF','TPS','MCT','EPS','DPS','SPS'};
LS = {'-','--','-.',':','-','--'};
MK = {'o','none','s','d','^','none'};

t = tiledlayout(1,1,'TileSpacing','compact','Padding','compact');

P_list = [ 10];                 % 
G_end  = size(Irms_PSO_DOF5_AS, 1);        
xG     = linspace(0.05, 2, G_end);          


getY = { ...
    @(P) Irms_PSO_DOF5_AS(:,P), ...
    @(P) Irms_PSO_TPS(:,P), ...
    @(P) Irms_MCT(:,P), ...
    @(P) Irms_PSO_EPS(:,P), ...
    @(P) Irms_PSO_DPS(:,P), ...
    @(P) Irms_SPS(:,P)};

hLegend = gobjects(1,6);

for i = 1:1
    ax = nexttile(t);
    P_p = P_list(i);

    hold(ax,'on');
    for k = 1:6
        y = getY{k}(P_p);

        h = plot(ax, xG, y, ...
                 'LineWidth',0.5, 'Color',C(k,:), ...
                 'LineStyle',LS{k}, 'Marker',MK{k}, 'MarkerSize',4, ...
                 'MarkerIndices',1:5:G_end);    

        if i == 1
            hLegend(k) = h;
        end
    end
    hold(ax,'off');

    grid(ax,'on'); box(ax,'on');
    set(ax,'FontName','Times New Roman','FontSize',8);

    xlabel(ax,'$G$', 'Interpreter','latex','FontSize',8,'FontAngle','normal');
    ylabel(ax,'$I_{rms,pu}$', 'Interpreter','latex','FontSize',8,'FontAngle','normal');
    title(ax, sprintf('Slice at $P_{pu}$ = %.2f', P_p/40), ...
        'Interpreter','latex','FontSize',8,'FontAngle','normal');

    
    xticks(ax,[0 1 2]);
    xlim(ax,[0 2]);

end

