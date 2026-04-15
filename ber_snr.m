clear; clc; close all;

n = 15;
k = 11;

SNR_dB = 0:1:8;  

Nblocks = 20000;

coded_BER = zeros(size(SNR_dB));
uncoded_BER = zeros(size(SNR_dB));

rng('shuffle');

for isnr = 1:length(SNR_dB)

    snr = SNR_dB(isnr);

    total_coded_errors = 0;
    total_uncoded_errors = 0;
    total_bits = 0;

    for blk = 1:Nblocks

        msg = randi([0 1],1,k);

        cw = rs15_11_encode(msg);

        tx = 1 - 2*cw;   

        rx = awgn(tx, snr, 'measured');

        rx_bits = rx < 0;

        [msg_hat,~,~,~] = rs15_11_decode(rx_bits);

        total_coded_errors = total_coded_errors + sum(msg ~= msg_hat);

        tx_uncoded = 1 - 2*msg;
        rx_uncoded = awgn(tx_uncoded, snr, 'measured');
        uncoded_bits = rx_uncoded < 0;

        total_uncoded_errors = total_uncoded_errors + sum(msg ~= uncoded_bits);

        total_bits = total_bits + k;

    end

    coded_BER(isnr) = total_coded_errors / total_bits;
    uncoded_BER(isnr) = total_uncoded_errors / total_bits;

    fprintf("SNR = %d dB | coded BER = %.3e | uncoded BER = %.3e\n", ...
        snr, coded_BER(isnr), uncoded_BER(isnr));

end

figure;

semilogy(SNR_dB, uncoded_BER,'-s','LineWidth',1.5);
hold on

semilogy(SNR_dB, coded_BER,'-o','LineWidth',1.5);

grid on

xlabel('SNR (dB)')
ylabel('BER')

title('BER vs SNR for RS(15,11) Code')

legend('Uncoded','RS(15,11) coded')