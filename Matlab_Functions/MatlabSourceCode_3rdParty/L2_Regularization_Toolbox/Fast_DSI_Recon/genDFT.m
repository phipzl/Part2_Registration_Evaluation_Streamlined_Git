function [ DFT_matrix ] = genDFT( pdf_size, mask_cs, disp_result )
% generate DFT matrix 

if nargin < 3
    disp_result = 0;
end

FT_full = FT_v2(ones(pdf_size));
DFT_matrix = zeros(prod(pdf_size));


pdf_temp = zeros(pdf_size);

cnt = 1;
for zi = 1:pdf_size(3)
    for cey = 1:pdf_size(2)
        for ay = 1:pdf_size(1)
            pdf_temp(ay,cey,zi) = 1;
            
            res = FT_full * pdf_temp;
            DFT_matrix(:,cnt) = res(:);
            
            pdf_temp(ay,cey,zi) = 0;
            cnt = cnt + 1;
        end
    end
end

% undersampled DFT matrix
DFT_matrix(mask_cs(:)==0, :) = [];


if disp_result
    figure(1), imagesc( [real(DFT_matrix),imag(DFT_matrix)] ), axis square, colormap gray, title('DFT matrix')
end

end

