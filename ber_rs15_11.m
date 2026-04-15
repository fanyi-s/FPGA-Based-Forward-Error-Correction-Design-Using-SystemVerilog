clear; clc; close all;

n = 15;
k = 11;

p_list = [1e-4 2e-4 5e-4 1e-3 2e-3 5e-3 1e-2 2e-2 5e-2 1e-1];

Nblocks = 20000;

coded_BER   = zeros(size(p_list));
uncoded_BER = zeros(size(p_list));
BLER        = zeros(size(p_list));

rng('shuffle');

for ip = 1:length(p_list)
    p = p_list(ip);

    total_coded_bit_errors = 0;
    total_uncoded_bit_errors = 0;
    total_info_bits = 0;
    total_block_errors = 0;

    for blk = 1:Nblocks

        msg = randi([0 1], 1, k);

        cw = rs15_11_encode(msg);

        error_pattern = rand(1, n) < p;
        rx = xor(cw, error_pattern);

        [msg_hat, ~, ~, ~] = rs15_11_decode(rx);

        uncoded_rx_msg = xor(msg, rand(1, k) < p);
        total_uncoded_bit_errors = total_uncoded_bit_errors + sum(msg ~= uncoded_rx_msg);

        bit_err = sum(msg ~= msg_hat);
        total_coded_bit_errors = total_coded_bit_errors + bit_err;

        if bit_err > 0
            total_block_errors = total_block_errors + 1;
        end

        total_info_bits = total_info_bits + k;
    end

    coded_BER(ip)   = total_coded_bit_errors / total_info_bits;
    uncoded_BER(ip) = total_uncoded_bit_errors / total_info_bits;
    BLER(ip)        = total_block_errors / Nblocks;

    fprintf('p = %.4e | uncoded BER = %.4e | coded BER = %.4e | BLER = %.4e\n', ...
        p, uncoded_BER(ip), coded_BER(ip), BLER(ip));
end

figure;
semilogy(p_list, uncoded_BER, '-s', 'LineWidth', 1.5, 'MarkerSize', 7);
hold on;
semilogy(p_list, coded_BER, '-o', 'LineWidth', 1.5, 'MarkerSize', 7);
grid on;
xlabel('Channel bit-flip probability');
ylabel('BER');
title('BER Comparison of Uncoded and RS(15,11)-Coded Transmission');
legend('Uncoded BER', 'RS(15,11) coded BER', 'Location', 'northwest');

figure;
semilogy(p_list, BLER, '-d', 'LineWidth', 1.5, 'MarkerSize', 7);
grid on;
xlabel('Channel bit-flip probability');
ylabel('BLER');
title('Block Error Rate of Binary RS(15,11)');