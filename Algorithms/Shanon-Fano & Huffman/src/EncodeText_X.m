function result = EncodeText_X(text, algorithm, k)
% Encode un message texte avec extension de source d'ordre k
%
% text      : message à encoder (char ou string)
% algorithm : 'shannon-fano' | 'huffman'
% k         : ordre d'extension (entier >= 1)

    % ----------------- Valeurs par défaut -----------------
    if nargin < 2 || isempty(algorithm)
        algorithm = 'shannon-fano';
    end
    if nargin < 3 || isempty(k)
        k = 1;
    end
    if k < 1 || floor(k) ~= k
        error('k doit être un entier >= 1');
    end

    % ----------------- Initialisation résultat -----------------
    result = struct( ...
        'algorithm', algorithm, ...
        'k', k, ...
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

    % ----------------- Extension de la source -----------------
    extendedText = sourceExtension(text, k);

    % ----------------- Symboles & probabilités -----------------
    [symbols, probabilities] = calculateSymbolProbabilities(extendedText);

    % ----------------- Sélection de l'algorithme -----------------
    switch lower(algorithm)

        case 'shannon-fano'
            code = ShannonFanoCode(symbols, probabilities);

            [encoded_cell, avgLength] = EntropyEncoder(extendedText, code);
            encoded_bits = cellArrayToBitstream(encoded_cell);

            result.tree = code;
            result.stats.avgLength = avgLength / k; % normalisation

        case 'huffman'
            dict = huffmandict(cellstr(symbols), probabilities);

            encoded_bits = huffmanenco(cellstr(extendedText), dict);

            avgLength = computeAvgLength(dict, probabilities) / k;

            result.dict = dict;
            result.stats.avgLength = avgLength;

        otherwise
            error('Algorithme inconnu : %s', algorithm);
    end

    % ----------------- Statistiques communes -----------------
    result.encoded = encoded_bits;
    result.stats.entropy = calculateEntropy(probabilities) / k;
    result.stats.compressionRate = ...
        result.stats.entropy / result.stats.avgLength;
end


%------------------ Utils -------------------------------
function extendedSymbols = sourceExtension(text, k)
    text = char(text);
    N = length(text);

    % Padding si nécessaire
    r = mod(N, k);
    if r ~= 0
        text = [text repmat('_', 1, k - r)];
    end

    M = length(text) / k;
    extendedSymbols = strings(1, M);

    idx = 1;
    for i = 1:M
        extendedSymbols(i) = string(text(idx:idx+k-1));
        idx = idx + k;
    end
end



function [symbols, probabilities] = calculateSymbolProbabilities(seq)
    symbols = unique(seq);
    counts = zeros(1, length(symbols));

    for i = 1:length(symbols)
        counts(i) = sum(seq == symbols(i));
    end

    probabilities = counts / sum(counts);

    [probabilities, idx] = sort(probabilities, 'descend');
    symbols = symbols(idx);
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




