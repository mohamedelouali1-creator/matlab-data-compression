function result = EncodeText(text, algorithm)
% Encode un message texte

    if nargin < 2
        algorithm = 'shannon-Fano';
    end

    result = struct( ... 
        'algorithm', algorithm, ...
        'encoded', [], ...
        'decoded', [], ...
        'tree', [], ...
        'dict', [], ...
        'stats', struct( ...
            'entropy', [], ...
            'avgLength', [], ...
            'compressionRate', [] ...
        ) ...
    );

    % --- Calcul des symboles et probabilités ---
    [symbols, probabilities] = calculateSymbolProbabilities(text);
    
    % --- Sélection de l'algorithme ---
    switch lower(algorithm)
        
        case 'shannon-fano'
            code = ShannonFanoCode(symbols, probabilities);

            [encoded_cell, avgLength] = EntropyEncoder(text, code);
            encoded_bits = cellArrayToBitstream(encoded_cell);

            result.tree = code;
            result.stats.avgLength = avgLength;

        case 'huffman'
            dict = huffmandict(cellstr(symbols'), probabilities);

            encoded_bits = huffmanenco(cellstr(text')', dict);

            avgLength = computeAvgLength(dict, probabilities);

            result.dict = dict;
            result.stats.avgLength = avgLength;

        otherwise
            error('Algorithme inconnu : %s', algorithm);
    end

    % --- Résultats communs ---
    result.encoded = encoded_bits;
    result.stats.entropy = calculateEntropy(probabilities);
    
    % ---- Correction du taux de compression ----
    result.stats.compressionRate = result.stats.entropy / result.stats.avgLength;
end

%---------------------------- utilities --------------------------------

function [symbols, probabilities] = calculateSymbolProbabilities(text)
    symbols = unique(char(text));
    counts = zeros(1, length(symbols));
    
    for i = 1:length(symbols)
        counts(i) = sum(text == symbols(i));
    end
    probabilities = counts / sum(counts);

    [probabilities, sort_idx] = sort(probabilities, 'descend');
    symbols = symbols(sort_idx);
end

function bitstream = cellArrayToBitstream(cellArray)
    bitstream = [];
    for i = 1:length(cellArray)
        bitstream = [bitstream cellArray{i}];
    end
end

function entropy = calculateEntropy(probabilities)
    probabilities = probabilities(probabilities > 0);
    entropy = -sum(probabilities .* log2(probabilities));
end

function L = computeAvgLength(dict, P)
    L = 0;
    for i = 1:length(P)
        L = L + length(dict{i,2}) * P(i);
    end
end
