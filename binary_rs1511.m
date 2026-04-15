
clear; clc;

n = 15;
k = 11;
fprintf('=== Binary RS(15,11) encoder (t=1) ===\n');


g = [1 0 0 1 1];  
fprintf('Generator g(x) coefficients = ');
disp(g);

rng('shuffle');              
m = randi([0 1], 1, k);        
fprintf('Random input message bits m = ');
disp(m);

fprintf('Input message bits m = ');
disp(m);

shifted = [m zeros(1, n-k)];
fprintf('Shifted polynomial (m(x)*x^4) = ');
disp(shifted);


remainder = shifted;              
Lg = length(g);

for i = 1 : (length(remainder) - Lg + 1)
    if remainder(i) == 1
        remainder(i : i+Lg-1) = mod(remainder(i : i+Lg-1) + g, 2);
    end
end


parity = remainder(end-(n-k)+1 : end);
fprintf('Parity bits (4 bits) = ');
disp(parity);

codeword = [m parity];
fprintf('\nFinal 15-bit codeword c = ');
disp(codeword);
fprintf('Binary string: %s\n', sprintf('%d', codeword));


check = codeword;
for i = 1 : (length(check) - Lg + 1)
    if check(i) == 1
        check(i : i+Lg-1) = mod(check(i : i+Lg-1) + g, 2);
    end
end
rem_check = check(end-(n-k)+1:end);
fprintf('\nCheck remainder (should be all zeros) = ');
disp(rem_check);

if all(rem_check == 0)
    fprintf('Codeword is a valid binary RS(15,11) codeword.\n');
else
    fprintf('Something is wrong.\n');
end
