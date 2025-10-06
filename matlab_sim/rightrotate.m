function out1 = rightrotate(lw,x,p)
    out1 = logical([x(lw-p+1:lw) x(1:lw-p)]);
end

