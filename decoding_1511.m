
clear; clc;


rx = [0 0 0 0 0 0 1 0 0 0 0 1 1 1 1];  
n = 15;


m = 4;
prim_poly = 19;               
alpha = gf(2, m, prim_poly);   

S1 = gf(0,m,prim_poly);
S2 = gf(0,m,prim_poly);
a2 = alpha^2;                   

for i = 1:n
    if rx(i) == 1
        deg = n - i;          
        S1 = S1 + alpha^deg;
        S2 = S2 + a2^deg;
    end
end

fprintf('S1 = %d , S2 = %d (GF int)\n', S1.x, S2.x);

corr = rx;


if S1.x == 0
    fprintf('No error detected.\n');
else

    log_table = -1 * ones(1, 16);
    for e = 0:14
        tmp = alpha^e;          
        v = tmp.x;
        log_table(v + 1) = e;
    end

    ell = log_table(S1.x + 1);
    fprintf('Error at polynomial degree ell = %d\n', ell);

    err_pos = n - ell;        
    fprintf('Flip bit position = %d\n', err_pos);

    corr(err_pos) = xor(corr(err_pos), 1);
end

fprintf('\nCorrected codeword:\n');
disp(corr);

S1c = gf(0,m,prim_poly);
S2c = gf(0,m,prim_poly);

for i = 1:n
    if corr(i) == 1
        deg = n - i;
        S1c = S1c + alpha^deg;
        S2c = S2c + a2^deg;
    end
end

fprintf('After correction: S1 = %d , S2 = %d\n', S1c.x, S2c.x);

if S1c.x == 0 && S2c.x == 0
    fprintf('Decoding successful.\n');
else
    fprintf('Still error(s) exist.\n');
end
