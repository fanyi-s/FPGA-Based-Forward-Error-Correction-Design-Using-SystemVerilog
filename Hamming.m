
clear; clc;


d = [1 1 1 0];  


p1 = xor(xor(d(1), d(2)), d(4));   
p2 = xor(xor(d(1), d(3)), d(4));  
p3 = xor(xor(d(2), d(3)), d(4));  


codeword = [p1 p2 d(1) p3 d(2) d(3) d(4)];
disp('Encoded codeword:');
disp(codeword);


rx = codeword;
error_pos = randi(7);
rx(error_pos) = xor(rx(error_pos), 1);
fprintf('Received word (error at bit %d):\n', error_pos);
disp(rx);


s1 = xor(xor(xor(rx(1), rx(3)), rx(5)), rx(7)); 
s2 = xor(xor(xor(rx(2), rx(3)), rx(6)), rx(7)); 
s3 = xor(xor(xor(rx(4), rx(5)), rx(6)), rx(7)); 

S = [s3 s2 s1];
disp('Syndrome bits:');
disp(S);


syndrome_decimal = S(1)*4 + S(2)*2 + S (3)*1;

if syndrome_decimal == 0
    disp('No error detected.');
    corrected = rx;
else
    fprintf('Error detected at bit %d\n', syndrome_decimal);
    corrected = rx;
    corrected(syndrome_decimal) = xor(corrected(syndrome_decimal), 1);
end

disp('Corrected codeword:');
disp(corrected);

decoded = [corrected(3) corrected(5) corrected(6) corrected(7)];
disp('Decoded message:');
disp(decoded);
