function swap_out = swap_endianess(x)
swap_out = '';
for i=length(x):-2:1
    swap_out = strcat(swap_out,x(i-1:i));
end
end

