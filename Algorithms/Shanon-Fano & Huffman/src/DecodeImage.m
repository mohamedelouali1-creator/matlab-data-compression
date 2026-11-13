function decodedImg = DecodeImage(matFile)

% --- Chargement des données ---
data = load(matFile);

required = {'encodedData','code','originalSize','method'};
if ~all(isfield(data,required))
    error('Le fichier MAT ne contient pas tous les champs requis.');
end

encodedData  = data.encodedData;
code         = data.code;
originalSize = data.originalSize;
method       = data.method;

if iscell(encodedData) 
    decodedImg = zeros(originalSize, 'uint8');  
    for c = 1:3
        vec = EntropyDecoder(encodedData{c}, code{c}); 
        switch lower(method)
            case 'horizontal'
                decodedImg(:,:,c) = inv_hor(vec, originalSize);
            case 'vertical'
                decodedImg(:,:,c) = inv_vert(vec, originalSize);
            case 'zigzag'
                decodedImg(:,:,c) = inv_zigzag(vec, originalSize(1)); 
            otherwise
                error('Méthode inconnue dans le fichier MAT : %s', method);
        end
    end
else
    % image niveaux de gris
    decodedVector = EntropyDecoder(encodedData, code);
    switch lower(method)
        case 'horizontal'
            decodedImg = inv_hor(decodedVector, originalSize);
        case 'vertical'
            decodedImg = inv_vert(decodedVector, originalSize);
        case 'zigzag'
            decodedImg = inv_zigzag(decodedVector, originalSize(1));
        otherwise
            error('Méthode inconnue dans le fichier MAT : %s', method);
    end
end

% --- Conversion en uint8 ---
decodedImg = uint8(decodedImg);

% --- Sauvegarde de l'image ----
[path, name] = fileparts(matFile);
outName = fullfile(path, [name '_decoded.png']);
imwrite(decodedImg, outName);

fprintf("Image décodée sauvegardée : %s\n", outName);

end


% ========================== Utilities ==============================
function M = inv_hor(vec, sz)
    n = sz(1);
    M = reshape(vec, n, n)'; 
end


function M = inv_vert(vec, sz)
    n = sz(1);
    M = reshape(vec, n, n);   
end


function M = inv_zigzag(vec, sz)

    n = sz(1);
    M = zeros(n);

    idx = 1;

    for s = 1 : 2*n-1

        if mod(s,2)==0
            % diagonal bas
            for i = max(1,s-n+1) : min(n,s)
                j = s - i + 1;
                M(i,j) = vec(idx);
                idx = idx + 1;
            end
        else
            % diagonal haut
            for i = min(n,s) : -1 : max(1,s-n+1)
                j = s - i + 1;
                M(i,j) = vec(idx);
                idx = idx + 1;
            end
        end

    end

end
