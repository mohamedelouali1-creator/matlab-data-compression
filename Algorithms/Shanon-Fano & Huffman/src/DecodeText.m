function result = DecodeText(encodedBits, codeTree, algorithm)
    % Décode un message texte encodé selon l'algorithme choisi
    result = struct(...
        'encoded', [], ...
        'decoded', [], ...
        'tree', [], ...
        'dict', [], ...
        'stats', struct(...
            'entropy', [], ...
            'avgLength', [], ...
            'compressionRate', [] ...
        ) ...
    );
    
    % Décodage selon l'algorithme
    switch lower(algorithm)
        case 'huffman'
            % Pour Huffman, codeTree doit contenir la table de symboles
            % huffmandeco attend [symbol, codeword] table
            decoded_data = huffmandeco(encodedBits, codeTree);
        case 'shannon-fano'
            decoded_data = EntropyDecoder(encodedBits, codeTree);
        otherwise
            error('Algorithme inconnu. Choisissez "huffman" ou "shannon-fano".');
    end
    
    % Conversion en texte
    if iscell(decoded_data)
        decoded_text = char(cell2mat(decoded_data));
    else
        decoded_text = char(decoded_data);
    end
    
    % Remplissage des résultats
    result.encoded = encodedBits;
    result.decoded = decoded_text;
    result.tree = codeTree;
    
    % Calcul des statistiques
    result.stats.avgLength = calculateAverageBitLength(encodedBits, decoded_text);
end

%========================= utilities ==========================
function avgLength = calculateAverageBitLength(encodedBits, decodedText)
    % Calcule la longueur moyenne des bits par caractère
    totalBits = length(encodedBits);
    totalChars = length(decodedText);
    avgLength = totalBits / totalChars;
end