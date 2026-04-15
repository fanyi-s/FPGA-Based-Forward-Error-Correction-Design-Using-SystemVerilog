clc;
clear;
close all;

sv = readtable('ber_results_sv.csv');

p = sv.p;
ber = sv.ber;

figure;
semilogy(p, ber, '-o', 'LineWidth', 2, 'MarkerSize', 8);
grid on;

xlabel('Channel Bit-Flip Probability (p)');
ylabel('Bit Error Rate (BER)');
title('BER Performance of Binary RS(15,11) Decoder (SystemVerilog Simulation)');

set(gca,'FontSize',12);