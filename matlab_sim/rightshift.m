function out2 = rightshift(lw,x,p)
    out2 = logical([zeros(1,p) x(1:lw-p)]);
end
