clear;
close all;
clc;
clf;
set(gca,'Fontname','Monospaced');
set(0,'DefaultFigureColormap',jet);
set(0,'DefaultFigureWindowStyle','normal');
set(0,'DefaultAxesFontSize',18);
set(0,'DefaultLineLineWidth',1.5);
set(0,'DefaultAxesLineWidth',0.5);
set(0, 'DefaultTextFontSize', 14);
set(0, 'DefaultLegendFontSize',15);

data_path = 'D:\Research\lab\data_base';
Ref_path='D:\Research\lab\res_code';
addpath(data_path);
addpath(Ref_path);
data_R = readmatrix('C:\Users\HW\Desktop\1.csv');
film_data1="C-HOPG.txt";
%"C-1L.txt";
%"C-71.8nm.txt";
%"C-HOPG.txt";
%MoS2-33.5nm-(0.190-1.700um).txt
%MoS2-4L-(0.193-1.69um).txt
%MoS2-13L-(0.193-1.69um).txt
%MoS2-Bulk-(0.193-1.69um).txt
%MoS2-MULflakes-(0.300-1.700um).txt
%MoS2-1L-(0.190-1.700um).txt
film_data2="Au-117nm.txt";
start_marker="data: |";
end_marker="CONDITIONS:";
%根据特殊字符段读取数据
%数据组成应为：光源波长/折射率n/吸光系数k (n~=n+ik)


%设置参数
sub1=read_data_markers(film_data1,start_marker,end_marker);
sub2=read_data_markers(film_data2,start_marker,end_marker);
air_nk=[300,1,0;500,1,0;700,1,0;1000,1,0];%
load('FFT_Twins_Ref_Done.mat');

FFT_Ref=flip(fft_ref,3); %转置后颠倒列（波长：短到长）
Wavelength=flipud(Wavelength_Eff'); 
film1=against_coordinates_extrap(Wavelength,sub1);
film2=against_coordinates_extrap(Wavelength,sub2);
air=against_coordinates_extrap(Wavelength,air_nk);

r01=reflection_cal(air,film1);
r12=reflection_cal(film1,film2);
thinkness_xy=zeros(766,621);
for x = 1:766
    for y = 1:621
        gj=squeeze( FFT_Ref(x,y,:));
        thinkness=thinkness_cal(Wavelength,complex(film1(:,2),film1(:,3)),0,gj,r01,r12);
        thinkness_xy(x,y)=mean(real(thinkness));
    end
end
figure ;

% --- 绘制二维热力图 ---
Z = thinkness_xy;          % 确保变量名正确（thickness_xy 应为已定义的二维矩阵）
imagesc(Z, [0, 50]);
colormap(jet);
A = colorbar;
A.Label.String = '厚度 (nm)';
A.Label.FontName = 'SimHei';       % 若字体不显示，改用 'Arial' 或系统支持的中文字体
A.Label.FontSize = 18;
hold on;

% --- 添加伪三维效果（投影到 z=0 平面）---
[X, Y] = meshgrid(1:size(Z, 2), 1:size(Z, 1)); % 使用 Z 的尺寸
surf(X, Y, zeros(size(Z)), Z, 'FaceColor', 'texturemap', 'EdgeColor', 'none');
%view(10, 45); % 调整视角

% --- 标签与标题 ---
xlabel('X 轴');
ylabel('Y 轴');
zlabel('厚度 (nm)');
title('石墨烯厚度空间映射');

% --- 设置图形尺寸（单位：厘米）---
set(gcf, 'Units', 'centimeters', 'Position', [0, 0, 18, 16]); % 宽度20cm，高度9cm
exportgraphics(gcf, 'thickness.jpg', 'Resolution', 300);

% thinkness=thinkness_cal(Wavelength,complex(film1(:,2),film1(:,3)),0,FFT_Ref,r01,r12);
% DISPLAY 

% figure(1);
% plot(Wavelength,thinkness);
% legend('g','h','Location','SouthEast');
% xlabel('波长（nm）','FontName', 'SimHei');
% ylabel('厚度（实部）（nm）','FontName', 'SimHei');
% hold off;
% grid on;
% %plot([630,630],[-100,300]);
% %plot([530,530],[-100,300]);
% %ylim([0,50]);
% xlim([300,1000]);
% 
% set(gcf, 'Units', 'centimeters');
% figureWidth = 20;       % 论文单栏常用宽度
% figureHeight = 9;      % 高度根据需求调整
% set(gcf, 'Position', [10 10 figureWidth figureHeight]);
% 
% % 导出矢量图（推荐PDF格式）
% exportgraphics(gcf, '1.jpg');
% 
% figure(2);
% plot(Wavelength,imag(thinkness));
% legend('g','h');
% xlabel('波长 (nm)');
% ylabel('Thinkness(imag) (nm)');
% xlim([300,1000]);
% meanthinkness=[Wavelength,thinkness];
% 
% mean1=meanthinkness((meanthinkness(:,1)>530)&(meanthinkness(:,1)<760),:);
% 
% 
% A=[];
% B=[];
% for i = 2:3
%     a=mean(mean1(:,i));
%     A=[A;a];
%     b=var(real(mean1(:,i)),1);
%     B=[B;b];
%     disp(a);
%     disp(b);
% end
%save("D:\Research\lab\res_code\software\deal_data_1L.mat",'A','B');


% 函数------------------------------------------------------------
function thinkness=thinkness_cal(wavelength,N1,theta,R,r01,r12)
thinkness=wavelength./(4*pi*N1*cos(theta)).*acos((R.*(1+r01.^2.*r12.^2))./(2*r01.*r12.*(1-R)));
end


function film = against_coordinates_extrap(Wavelength, DATA_nk)
% Against_COORDINATES_EXTRAP 对齐横坐标，超出范围时外推
% 提取nk
wavelength = DATA_nk(:,1);
n= DATA_nk(:,2);
k= DATA_nk(:,3);

% 构建输出
X_wavelength = Wavelength;
Y_n = interp1(1000*wavelength, n, Wavelength, "makima",'extrap');
Y_k = interp1(1000*wavelength, k, Wavelength, "makima",'extrap');
film = [X_wavelength,Y_n,Y_k];
end

function ref = reflection_cal(film_0,film_1)
N0=complex(film_0(:,2),film_0(:,3));
N1=complex(film_1(:,2),film_1(:,3));
ref=(N0-N1)./(N0+N1);
end

function data = read_data_markers(filename, start_marker, end_marker)
    % 输入参数:
    %   filename: 文件名（字符串）
    %   start_marker: 起始标记
    %   end_marker: 结束标记（
    % 输出:
    %   data: 提取的数值数据矩阵

    % 初始化变量
    data = [];
    isDataSection = false;
    
    % 打开文件
    fid = fopen(filename, 'r');
    if fid == -1
        error('无法打开文件：%s', filename);
    end
    
    % 逐行读取文件
    while ~feof(fid)
        line = strtrim(fgetl(fid));  % 去除首尾空白
        
        % 起始标记
        if strcmp(line, start_marker)
            isDataSection = true;
            continue;
        end
        
        % 结束标记
        if strcmp(line, end_marker)
            isDataSection = false;
            break;  % 找到第一个匹配的结束标记后退出
        end
        
        % 记录数据行
        if isDataSection && ~isempty(line)
            % 将行内容转换为数值数组
            row_data = str2num(line);  % 使用 str2num 自动处理分隔符
            if ~isempty(row_data)
                data = [data; row_data];  % 添加到数据矩阵
            end
        end
    end
    fclose(fid);
end
%% complex refractive index/thinkness