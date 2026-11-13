function result = EncodeFile_2(filename)
% EncodeFile - Lit un fichier .txt et encode son contenu avec EncodeText_2


    % Vérifier que le fichier existe
    if ~isfile(filename)
        error('Le fichier "%s" n''existe pas.', filename);
    end

    % Lire le contenu du fichier texte
    fid = fopen(filename, 'r', 'n', 'UTF-8'); 
    txt = fscanf(fid, '%c');                  
    fclose(fid);

    % Encoder le texte avec EncodeText_2
    R = EncodeText_2(txt);

    % Construire la structure résultat
    result = struct();
    result.originalFile    = filename;
    result.originalText    = txt;
    result.encoded         = R.encoded;
    result.L_uncoded_bits  = R.L_uncoded_bits;
    result.L_coded_bits    = R.L_coded_bits;
    result.dict            = R.dict;

end
