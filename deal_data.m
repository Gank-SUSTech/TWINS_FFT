clear;
close all;
clc;
clf;

data_path = 'D:\Research\lab\data_base';
Ref_path='D:\Research\lab\res_code';
addpath(data_path);
addpath(Ref_path);

film_data1="MoS2-33.5nm-(0.190-1.700um).txt";
%MoS2-4L-(0.193-1.69um).txt
film_data2="Au-21nm-(0.3-2um).txt";
start_marker="data: |";
end_marker="CONDITIONS:";
%根据特殊字符段读取数据
%数据组成应为：光源波长/折射率n/吸光系数k (n~=n+ik)


%设置参数
sub1=read_data_markers(film_data1,start_marker,end_marker);
sub2=read_data_markers(film_data2,start_marker,end_marker);
air_nk=[300,1,0;500,1,0;700,1,0;1000,1,0];%
load('FFT_Twins_Ref_Done.mat');
FFT_Ref=flipud(fft_ref'); %转置后颠倒列（波长：短到长）
Wavelength=flipud(Wavelength_Eff'); 
film1=against_coordinates_extrap(Wavelength,sub1);
film2=against_coordinates_extrap(Wavelength,sub2);
air=against_coordinates_extrap(Wavelength,air_nk);

r01=reflection_cal(air,film1);
r12=reflection_cal(film1,film2);
thinkness=thinkness_cal(Wavelength,complex(film1(:,2),film1(:,3)),0,FFT_Ref,r01,r12);

figure(1);
plot(Wavelength,thinkness);
legend('1','2','3','4','5','6');
hold on;
plot([630,630],[-100,300]);
plot([530,530],[-100,300]);
ylim([0,50]);
xlim([400,800]);
hold off;
figure(2);
plot(Wavelength,imag(thinkness));
legend('1','2','3','4','5','6');
meanthinkness=[Wavelength,thinkness];
mean1=meanthinkness((meanthinkness(:,1)>530)&(meanthinkness(:,1)<630),:);
for i = 2:7
    a=mean(mean1(:,i));
    disp(a);
end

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