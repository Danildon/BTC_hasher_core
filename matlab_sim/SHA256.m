function digest_hex = sha256(rawHex)
%% STEP 1 - Pre-Processing
%Convert “input” to binary    

len = length(rawHex)*4; % every character is an hex => 4 bit wide
rawHex_bin = hexToBinaryVector(rawHex,len);

iter = ceil(len/512);

if iter == 2
pad_len = 1024;
else
pad_len = 512;
end

%Append a single 1
%Pad with 0’s until data is a multiple of 512, less 64 bits:
%Append 64 bits to the end, where the 64 bits are a big-endian integer representing the length of the original input in binary. In our case, 88, or in binary, “1011000”.
%Now we have our input, which will always be evenly divisible by 512.

raw_in_vector = logical([rawHex_bin 1 hexToBinaryVector('0',pad_len-64-len-1) hexToBinaryVector(dec2hex(len),64)]);

if iter == 2
in_vector_chunks(1,:) = raw_in_vector(1:512);
in_vector_chunks(2,:) = raw_in_vector(512+1:1024);
else
in_vector_chunks(1,:) = raw_in_vector(1:512);
in_vector_chunks(2,:) = zeros(1,512);
end

%% STEP 2 – Initialize Hash Values (h)
%Now we create 8 hash values. These are hard-coded constants that represent the first 32 bits of the fractional parts of the square roots of the first 8 primes: 2, 3, 5, 7, 11, 13, 17, 19

hv(1,:) = hexToBinaryVector('6a09e667',32);
hv(2,:) = hexToBinaryVector('bb67ae85',32);
hv(3,:) = hexToBinaryVector('3c6ef372',32);
hv(4,:) = hexToBinaryVector('a54ff53a',32);
hv(5,:) = hexToBinaryVector('510e527f',32);
hv(6,:) = hexToBinaryVector('9b05688c',32);
hv(7,:) = hexToBinaryVector('1f83d9ab',32);
hv(8,:) = hexToBinaryVector('5be0cd19',32);

%% STEP 3 – Initialize Round Constants (k)
%Similar to step 2, we are creating some constants (Learn more about constants and when to use them here). This time, there are 64 of them. Each value (0-63) is the first 32 bits of the fractional parts of the cube roots of the first 64 primes (2 – 311).


k = hexToBinaryVector([
'428a2f98'; '71374491'; 'b5c0fbcf'; 'e9b5dba5'; 
'3956c25b'; '59f111f1'; '923f82a4'; 'ab1c5ed5';
'd807aa98'; '12835b01'; '243185be'; '550c7dc3'; 
'72be5d74'; '80deb1fe'; '9bdc06a7'; 'c19bf174';
'e49b69c1'; 'efbe4786'; '0fc19dc6'; '240ca1cc';
'2de92c6f'; '4a7484aa'; '5cb0a9dc'; '76f988da';
'983e5152'; 'a831c66d'; 'b00327c8'; 'bf597fc7';
'c6e00bf3'; 'd5a79147'; '06ca6351'; '14292967';
'27b70a85'; '2e1b2138'; '4d2c6dfc'; '53380d13'; 
'650a7354'; '766a0abb'; '81c2c92e'; '92722c85';
'a2bfe8a1'; 'a81a664b'; 'c24b8b70'; 'c76c51a3'; 
'd192e819'; 'd6990624'; 'f40e3585'; '106aa070';
'19a4c116'; '1e376c08'; '2748774c'; '34b0bcb5'; 
'391c0cb3'; '4ed8aa4a'; '5b9cca4f'; '682e6ff3';
'748f82ee'; '78a5636f'; '84c87814'; '8cc70208'; 
'90befffa'; 'a4506ceb'; 'bef9a3f7'; 'c67178f2'
],32);

%% STEP 4 – Chunk Loop
%The following steps will happen for each 512-bit “chunk” of data from our input. In our case, because “45” is so short, we only have one chunk. At each iteration of the loop, we will be mutating the hash values h0-h7, which will be the final output.

hv_t(1,:) = hv(1,:);
hv_t(2,:) = hv(2,:);
hv_t(3,:) = hv(3,:);
hv_t(4,:) = hv(4,:);
hv_t(5,:) = hv(5,:);
hv_t(6,:) = hv(6,:);
hv_t(7,:) = hv(7,:);
hv_t(8,:) = hv(8,:);

for loop_idx=1:iter

in_vector = in_vector_chunks(loop_idx,:);

%% STEP 5 – Create Message Schedule (w)
%Copy the input data from step 1 into a new array where each entry is a 32-bit word:

in_vector_w32 = zeros(16,32);
for i=0:15
    in_vector_w32(i+1,:) = in_vector(i*32 + 1:i*32 + 32);
end

%Add 48 more words initialized to zero, such that we have an array w[0…63]

in_MS = in_vector_w32;
for i=1:48
    in_MS = logical([in_MS; hexToBinaryVector('00000000',32)]);
end

% Modify the zero-ed indexes at the end of the array using the following algorithm:
% For i from w[16…63]:
% s0 = (w[i-15] rightrotate 7) xor (w[i-15] rightrotate 18) xor (w[i-15] rightshift 3)
% s1 = (w[i- 2] rightrotate 17) xor (w[i- 2] rightrotate 19) xor (w[i- 2] rightshift 10)
% w[i] = w[i-16] + s0 + w[i-7] + s1

for i=17:64
     s0_1 = rightrotate( 32,in_MS(i-15,:),7 );
     s0_2 = rightrotate( 32,in_MS(i-15,:),18 );
     s0_3 = rightshift( 32,in_MS(i-15,:),3 );
     s0   = bitxor(bitxor(s0_1,s0_2),s0_3);
     
     s1_1 = rightrotate( 32,in_MS(i-2,:),17 );
     s1_2 = rightrotate( 32,in_MS(i-2,:),19 );
     s1_3 = rightshift( 32,in_MS(i-2,:),10 );
     s1   = bitxor(bitxor(s1_1,s1_2),s1_3);
     
     in_MS(i,:) = de2bi(mod(bi2de(in_MS(i-16,:),'left-msb') + bi2de(s0,'left-msb') + bi2de(in_MS(i-7,:),'left-msb') + bi2de(s1,'left-msb') , 2^32), 32, 'left-msb');
end

%% STEP 6 – Compression
% Initialize variables a, b, c, d, e, f, g, h and set them equal to the current hash values respectively. h0, h1, h2, h3, h4, h5, h6, h7
% Run the compression loop. The compression loop will mutate the values of a…h. The compression loop is as follows:
% for i from 0 to 63
% S1 = (e rightrotate 6) xor (e rightrotate 11) xor (e rightrotate 25)
% ch = (e and f) xor ((not e) and g)
% temp1 = h + S1 + ch + k[i] + w[i]
% S0 = (a rightrotate 2) xor (a rightrotate 13) xor (a rightrotate 22)
% maj = (a and b) xor (a and c) xor (b and c)
% temp2 := S0 + maj
% h = g
% g = f
% f = e
% e = d + temp1
% d = c
% c = b
% b = a
% a = temp1 + temp2

a = hv_t(1,:);
b = hv_t(2,:);
c = hv_t(3,:);
d = hv_t(4,:);
e = hv_t(5,:);
f = hv_t(6,:);
g = hv_t(7,:);
h = hv_t(8,:);

for i=1:64
   S1 = bitxor(bitxor(rightrotate(32,e,6) , rightrotate(32,e,11)) ,  rightrotate(32,e,25));
   ch = bitxor(bitand(e, f),bitand(not(e),g));
   temp1 = logical(de2bi(mod(bi2de(h,'left-msb') + bi2de(S1,'left-msb') + bi2de(ch,'left-msb') + bi2de(k(i,:),'left-msb') + bi2de(in_MS(i,:),'left-msb'), 2^32), 32, 2, 'left-msb'));
   S0 = bitxor(bitxor(rightrotate(32,a,2) , rightrotate(32,a,13)) ,  rightrotate(32,a,22));
   maj = bitxor(bitxor(bitand(a,b),bitand(a,c)), bitand(b,c));
   temp2 = logical(de2bi(mod(bi2de(S0,'left-msb') + bi2de(maj,'left-msb') , 2^32), 32, 2, 'left-msb'));
   h = g;
   g = f;
   f = e;
   e = logical(de2bi(mod(bi2de(d,'left-msb') + bi2de(temp1,'left-msb') , 2^32), 32, 2, 'left-msb'));
   d = c;
   c = b;
   b = a;
   a = logical(de2bi(mod(bi2de(temp1,'left-msb') + bi2de(temp2,'left-msb') , 2^32), 32, 2, 'left-msb'));
end

%% Step 7 – Modify Final Values
%After the compression loop, but still, within the chunk loop, we modify the hash values by adding their respective variables to them, a-h. As usual, all addition is modulo 2^32.

if loop_idx == iter
hv_f(1,:) = logical(de2bi(mod(bi2de(hv_t(1,:),'left-msb') + bi2de(a,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(2,:) = logical(de2bi(mod(bi2de(hv_t(2,:),'left-msb') + bi2de(b,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(3,:) = logical(de2bi(mod(bi2de(hv_t(3,:),'left-msb') + bi2de(c,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(4,:) = logical(de2bi(mod(bi2de(hv_t(4,:),'left-msb') + bi2de(d,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(5,:) = logical(de2bi(mod(bi2de(hv_t(5,:),'left-msb') + bi2de(e,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(6,:) = logical(de2bi(mod(bi2de(hv_t(6,:),'left-msb') + bi2de(f,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(7,:) = logical(de2bi(mod(bi2de(hv_t(7,:),'left-msb') + bi2de(g,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_f(8,:) = logical(de2bi(mod(bi2de(hv_t(8,:),'left-msb') + bi2de(h,'left-msb') , 2^32), 32, 2, 'left-msb'));
else
hv_t(1,:) = logical(de2bi(mod(bi2de(hv_t(1,:),'left-msb') + bi2de(a,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(2,:) = logical(de2bi(mod(bi2de(hv_t(2,:),'left-msb') + bi2de(b,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(3,:) = logical(de2bi(mod(bi2de(hv_t(3,:),'left-msb') + bi2de(c,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(4,:) = logical(de2bi(mod(bi2de(hv_t(4,:),'left-msb') + bi2de(d,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(5,:) = logical(de2bi(mod(bi2de(hv_t(5,:),'left-msb') + bi2de(e,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(6,:) = logical(de2bi(mod(bi2de(hv_t(6,:),'left-msb') + bi2de(f,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(7,:) = logical(de2bi(mod(bi2de(hv_t(7,:),'left-msb') + bi2de(g,'left-msb') , 2^32), 32, 2, 'left-msb'));
hv_t(8,:) = logical(de2bi(mod(bi2de(hv_t(8,:),'left-msb') + bi2de(h,'left-msb') , 2^32), 32, 2, 'left-msb'));
end

end

%% STEP 8 – Concatenate Final Hash

digest_bin = logical([hv_f(1,:) hv_f(2,:) hv_f(3,:) hv_f(4,:) hv_f(5,:) hv_f(6,:) hv_f(7,:) hv_f(8,:)]);
digest_hex = binaryVectorToHex(digest_bin);



%% LINKS
%https://qvault.io/cryptography/how-sha-2-works-step-by-step-sha-256/
%https://dlt-repo.net/how-to-calculate-a-bitcoin-block-hash-manually/
%https://en.bitcoin.it/wiki/Difficulty


end