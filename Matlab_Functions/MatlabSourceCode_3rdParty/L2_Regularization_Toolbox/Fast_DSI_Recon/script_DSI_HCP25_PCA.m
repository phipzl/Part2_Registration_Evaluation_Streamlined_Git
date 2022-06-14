%% load single slice q-space data from subject HCP 25 

load qspace_slice40_HCP25
load msk_slice40_HCP25

figure(1), imagesc(qspace_slice40_HCP25(:,:,1)), colormap gray, axis image off

q = textread('qvecs_515.txt');  % table of q-values
q = 5*round(q*100)/100;         % round and scale to +/- 5 


%% load undersampling mask and training dataset

side_len = 12;          % zero padding in q-space
DC_offset = 7;          % location of DC in q-space
pdf_size = [side_len, side_len, side_len];

cart_mask = zeros(side_len,side_len,side_len);
cart_grid = round(q) + DC_offset;           % DC at (7,7)
ind = sub2ind(size(cart_mask),cart_grid(:,1),cart_grid(:,2),cart_grid(:,3)); 
cart_mask(ind) = 1;
DFT_all = FT_v2(cart_mask);                 % DFT operator corresponding to all sampled q-space points


% load sampling mask
load mask_cs_R3             % acceleration R = 3
% load mask_cs_R5             % acceleration R = 5
% load mask_cs_R9             % acceleration R = 9

DFT_cs = FT_v2(mask_cs);            % DFT operator corresponding to acquired samples
DFT_missing = FT_v2(1-mask_cs);     % DFT operator corresponding to missing samples

tile_pdf(mask_cs .* cart_mask, 3,4,2,['reduced mask, R = ',num2str(1/mean(mask_cs(cart_mask==1)))], [0,1])


% load pdfs from slice 30 of HCP28 (a different subject) -> for PCA training
load PDFs_slice30_HCP28


%% recon single slice with PCA-based method

SAVE_RECON = 0;         % set to 1 to save reconstructed pdfs (reduces recon speed)


% *************************************************************************
% PCA parameters
DFT_matrix = genDFT( pdf_size, mask_cs );

ColumnsToUse = 50;          % dimension of the PCA space

tic
    mean_pdf = mean(PDFs, 2);
    DATA = PDFs - repmat(mean_pdf, [1,size(PDFs,2)]);
    [V,D] = eig(DATA * DATA');

    VL = V(:, end-ColumnsToUse+1 : end);
    VPDFTV = VL * pinv(DFT_matrix * VL);
toc

DFTmu = DFT_matrix * mean_pdf;
% *************************************************************************


pdf_result_size = [12,12,12,96,96];

test_slice = qspace_slice40_HCP25;
mask_test_slice = msk_slice40_HCP25;

total_voxels = sum(mask_test_slice(:));

PCA_rmse = zeros(size(mask_test_slice));     
PDF_pca = zeros(pdf_result_size);


count = 1;

tic
for ay = 1:size(test_slice,1)
    for cey = 1:size(test_slice,2)       

        if mask_test_slice(ay,cey) 

            data_1d = squeeze(test_slice(ay,cey,:));
            q_space = zeros(side_len,side_len,side_len);
            q_space(ind) = data_1d;  

            pdf_true = DFT_all' * q_space; 
            q_space_reduced = DFT_cs * pdf_true;
            pdf_reduced = DFT_cs' * q_space_reduced;

                    
            % using pca
            pdf_pca = mean_pdf + VPDFTV * ( q_space_reduced(mask_cs==1) - DFTmu );

            % substitute acquired q-space data
            pdf_pca = DFT_all' * ((DFT_missing * reshape(pdf_pca, pdf_size)) + q_space_reduced);
            
            
            if SAVE_RECON
                PDF_pca(:,:,:,ay,cey) = reshape(pdf_pca, pdf_size);
            end
            PCA_rmse(ay,cey) = 100 * norm(pdf_pca(:) - pdf_true(:)) / norm(pdf_true(:));
        
            
            if mod(count,50) == 0
                disp(['Voxels: ', num2str(count),' / ', num2str(total_voxels)])
            end
            
            count = count + 1;
        end
    end
end
toc


rmse_figure = imrotate(PCA_rmse, -90);
rmse_title = ['PCA average RMSE: ',  num2str( mean(PCA_rmse(PCA_rmse>0)) )];

figure(1), imagesc(rmse_figure, [0,20]), axis image off, colormap jet, title(rmse_title)



