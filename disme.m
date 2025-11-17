clear;
close all;
clc;

set(0,'DefaultFigureColormap',jet);
set(0,'DefaultFigureWindowStyle','normal');
set(0,'DefaultAxesFontSize',18);
set(0,'DefaultLineLineWidth',1.5);
set(0,'DefaultAxesLineWidth',0.5);
set(0, 'DefaultTextFontSize', 14);
set(0, 'DefaultLegendFontSize',15);

Ref_path='D:\Research\lab\res_code\software';
addpath(Ref_path);
film1=load('deal_data_1L.mat');
film2=load('deal_data_4L.mat');
film3=load('deal_data_13L.mat');
film4=load('deal_data_33.5nm.mat');
film5=load('deal_data_MULflakes.mat');
film6=load('deal_data_bulk.mat');
disp(1)
x=[1:1:6];
figure(1);

   plot(x,film1.A); hold on;
   plot(x,film2.A); hold on;
   plot(x,film3.A); hold on;
   plot(x,film4.A); hold on;
   plot(x,film5.A); hold on;
   plot(x,film6.A); hold off;
   legend('1L','4L','13L','33.5nm','Mul-flakes','Bulk');
   xlabel('POINT');
   ylabel('Mean Thinkness(real) (nm)');
   
   figure(4);

   plot(x,imag(film1.A)); hold on;
   plot(x,imag(film2.A)); hold on;
   plot(x,imag(film3.A)); hold on;
   plot(x,imag(film4.A)); hold on;
   plot(x,imag(film5.A)); hold on;
   plot(x,imag(film6.A)); hold off;
   legend('1L','4L','13L','33.5nm','Mul-flakes','Bulk');
   xlabel('POINT');
   ylabel('Mean Thinkness(imag) (nm)');
 figure(2);

   plot(x,film1.B); hold on;
   plot(x,film2.B); hold on;
   plot(x,film3.B); hold on;
   plot(x,film4.B); hold on;
   plot(x,film5.B); hold on;
   plot(x,film6.B); hold off;
   legend('1L','4L','13L','33.5nm','Mul-flakes','Bulk');
  xlabel('POINT');
   ylabel('variance');
  A = readmatrix('C:\Users\HW\Desktop\transmittance.csv');
  figure(3)
  plot(A(:,1),A(:,2));
  xlim([0.5,1]);
