%================= Fonction d'encodage à partir d'un fichier ==============

function result = EncodeFile(filename, algorithm)
% Encode un message texte à partir d'un fichier

    result = struct( ...
        'algorithm', algorithm, ...
        'encoded', [], ...
        'decoded', [], ...
        'tree', [], ...
        'dict', [], ...
        'stats', struct( ...
            'entropy', [], ...
            'avgLength', [], ...
            'compressionRate', [], ...
            'fileInfo', struct( ...
                'filename', [], ...
                'fileSize', [], ...
                'textLength', [] ...
            ) ...
        ) ...
    );

    % Lecture du fichier
    try
        fileID = fopen(filename, 'r');
        if fileID == -1
            error('Impossible d''ouvrir le fichier: %s', filename);
        end
        
        text = fscanf(fileID, '%c');
        fclose(fileID);
                
    catch ME
        error('Erreur lors de la lecture du fichier: %s', ME.message);
    end
    
    if isempty(text)
        error('Le fichier est vide: %s', filename);
    end
    
    % --- Encodage ---
    encodeResult = EncodeText(text, algorithm);

    % Remplissage
    result.encoded = encodeResult.encoded;
    result.tree = encodeResult.tree; 
    result.stats.entropy = encodeResult.stats.entropy;
    result.stats.avgLength = encodeResult.stats.avgLength;
    result.stats.compressionRate = encodeResult.stats.compressionRate;

    result.stats.fileInfo.filename = filename;
    result.stats.fileInfo.textLength = length(text);


end
