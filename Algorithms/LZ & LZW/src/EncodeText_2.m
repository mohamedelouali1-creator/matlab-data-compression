function result = EncodeText_2(message, algorithm)
% EncodeText_2 - Encode un message texte avec LZ78Encoder ou LZWEncoder

    if nargin < 2
        algorithm = 'LZ78';
    end

    % Convertir le message en tableau de caractères
    v = char(message);
    x = double(v);

    % Choix de l'algorithme
    switch upper(algorithm)
        case 'LZ78'
            [y, dict] = LZ78Encoder(x, 0);
            N_pairs = size(y,1);

        case 'LZW'
            [y, dict] = LZWEncoder(x, unique(x), 0);
            N_pairs = length(y);

        otherwise
            error('Algorithm must be ''LZ78'' or ''LZW''.');
    end

    % Calcul des longueurs en bits
    L_uncoded_bits = length(v) * 8;

    % Nombre d'entrées du dictionnaire
    D = length(dict);

    % Bits nécessaires pour encoder l'index
    bits_index = max(1, ceil(log2(max(1,D))));

    % Nombre de paires / codes encodés selon l'algorithme

    % Longueur codée finale 
    L_coded_bits = N_pairs * bits_index;

    % Structure finale
    result.encoded         = y;
    result.stats.L_uncoded_bits  = L_uncoded_bits;
    result.stats.L_coded_bits    = L_coded_bits;
    result.stats.optimized_bits    = L_uncoded_bits - L_coded_bits;
    result.dict            = dict;
    result.algorithm       = algorithm;
    result.symbols         = unique(message);

end

