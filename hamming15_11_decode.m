function data_hat = hamming15_11_decode(rx)
% Hamming(15,11) decoder
% Corrects at most one bit error

    if length(rx) ~= 15
        error('Input must be a 1x15 binary vector.');
    end

    rx = reshape(rx,1,[]);
    if any(rx ~= 0 & rx ~= 1)
        error('Input must contain only 0 or 1.');
    end

    % Compute syndrome bits
    s1 = mod(sum(rx([1 3 5 7 9 11 13 15])),2);
    s2 = mod(sum(rx([2 3 6 7 10 11 14 15])),2);
    s4 = mod(sum(rx([4 5 6 7 12 13 14 15])),2);
    s8 = mod(sum(rx([8 9 10 11 12 13 14 15])),2);

    % Syndrome gives error position
    err_pos = s1 + 2*s2 + 4*s4 + 8*s8;

    corrected = rx;
    if err_pos >= 1 && err_pos <= 15
        corrected(err_pos) = xor(corrected(err_pos),1);
    end

    % Extract data bits
    data_pos = [3 5 6 7 9 10 11 12 13 14 15];
    data_hat = corrected(data_pos);
end