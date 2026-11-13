function result = DecodeText_X(encodedBits, codeTree, algorithm, k)
% DecodeText_X - Décode un message texte encodé avec extension de source d'ordre k
%
% encodedBits : vecteur ou cell array du texte encodé
% codeTree    : structure ou dictionnaire de l'algorithme
% algorithm   : 'shannon-fano' | 'huffman'
% k           : ordre de l'extension de source (>=1)

    if nargin < 4 || isempty(k)
        k = 1;
    end
    if k < 1 || floor(k) ~= k
        error('k doit être un entier >= 1');
    end

    % ----------------- Initialisation résultat -----------------
    result = struct( ...
        'algorithm', algorithm, ...
        'k', k, ...
        'encoded', encodedBits, ...
        'decoded', [], ...
        'tree', codeTree, ...
        'dict', [], ...
        'stats', struct( ...
            'entropy', [], ...
            'avgLength', [], ...
            'compressionRate', [] ...
        ) ...
    );

    % ----------------- Décodage -----------------
    switch lower(algorithm)
        case 'huffman'
            % codeTree est le dict Huffman
            extendedSymbols = huffmandeco(encodedBits, codeTree);
            result.dict = codeTree;

        case 'shannon-fano'
            extendedSymbols = EntropyDecoder(encodedBits, codeTree);

        otherwise
            error('Algorithme inconnu : %s', algorithm);
    end

    % ----------------- Reconstruction du texte -----------------
    % extendedSymbols peut être cell array ou string array
    if iscell(extendedSymbols)
        extendedSymbols = string(extendedSymbols);
    end

    decoded_text = extendedSymbols;
    decoded_text = char(decoded_text);

    % Suppression du padding éventuel ajouté lors de l'extension
    decoded_text = strrep(decoded_text, '_', '');

    % ----------------- Statistiques -----------------
    result.decoded = decoded_text;
    result.stats.avgLength = calculateAverageBitLength(encodedBits, decoded_text);

end

%========================= utilities ==========================
function avgLength = calculateAverageBitLength(encodedBits, decodedText)
    % Calcule la longueur moyenne des bits par caractère
    if iscell(encodedBits)
        totalBits = sum(cellfun(@length, encodedBits));
    else
        totalBits = length(encodedBits);
    end
    totalChars = length(decodedText);
    avgLength = totalBits / totalChars;
end
