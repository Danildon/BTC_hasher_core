clear all;
clc;
%% Pre-Processing
%Convert “input” to binary


% string = 'ciao';
% 
% fid = fopen('data.bin','w');
% fwrite(fid, string);
% fclose(fid);
% 
% fid = fopen('data.bin','r');
% data_rd = fread(fid, length(string), 'uint8=>dec');
% data_rd_hex = dec2hex(data_rd);

% to skip the entry...
%rawHex = '68656C6C6F20776F726C64'; % "hello world"
%rawHex = '0000002045569767d88d3962a3fbb9a0776f1f97c636f327d8ec0300000000000000000026ed8403a595b6e5fd172050db42eabfe76700aedd17e6b2ce416b92a1c4b7660553aa5d5ca31517a7ad933f';
%rawHex = 'DBEF7E89E32CC45719FAF452FAFDE765DC694C02EA740C8B3163B0DD46010DC5';

version = '3fffe000';
prevHash = '00000000000000000007f5af1aeb1312627d2bbd6d8cc27c5e525f303b23b73c';
merkleHash = '09ba9ac5c070283330e41f639d98f076389921600dbebe4a38197c739d992470';
timestamp = '60844B2A';
difficulty = '170bef93';
nonce = 'ae732311';

% swap to little endian values

version_sw = swap_endianess(version);
prevHash_sw = swap_endianess(prevHash);
merkleHash_sw = swap_endianess(merkleHash);
timestamp_sw = swap_endianess(timestamp);
difficulty_sw = swap_endianess(difficulty);
nonce_sw = swap_endianess(nonce);

rawHex = strcat(version_sw,prevHash_sw,merkleHash_sw,timestamp_sw,difficulty_sw,nonce_sw);

hash_out = SHA256(SHA256(rawHex));

% swap hash to little endian values

hash_out_sw = swap_endianess(hash_out);

%% LINKS
%https://qvault.io/cryptography/how-sha-2-works-step-by-step-sha-256/
%https://dlt-repo.net/how-to-calculate-a-bitcoin-block-hash-manually/
%https://en.bitcoin.it/wiki/Difficulty

