function VisualizeTree(inputData, algorithm)
% VISUALIZETREE Visualise un arbre de codage (Huffman ou Shannon-Fano)

    % Vérification de l'algorithme
    algorithm = lower(algorithm);
    if ~ismember(algorithm, ["huffman", "shannonfano"])
        error("Algorithm must be 'huffman' or 'shannonfano'");
    end

    % Déterminer si inputData est une image ou texte
    if ischar(inputData) || isstring(inputData)
        isText = true;
    elseif isnumeric(inputData)
        isText = false;
    else
        error("Input must be text or an image matrix");
    end

    % CAS : TEXTE

    if isText
        Message = char(inputData);

        switch algorithm
            case "shannonfano"
                fprintf("→ Shannon-Fano sur message texte\n");
                ShannonFanoTree(Message);

            case "huffman"
                fprintf("→ Huffman sur message texte\n");
                HuffmanTree(Message);
        end

        return;
    end

    % CAS : IMAGE

    % Convertir image en niveaux de gris si nécessaire
    if ndims(inputData) == 3
        inputData = rgb2gray(inputData);
    end

    % Histogramme des symboles
    X = unique(inputData(:));
    counts = histcounts(inputData(:), [X(:)' max(X)+1]);
    P = counts / sum(counts);   % Probabilités

    % Nettoyage (moins de symboles avec proba non nulle)
    X = X(P > 0);
    P = P(P > 0);

    switch algorithm

        case "shannonfano"
            fprintf("→ Shannon-Fano sur image\n");

            code = ShannonFanoCode(X, P);

            EntropyCodeShow(code);
            EntropyCodeTree(code, 1);

        case "huffman"
            fprintf("→ Huffman sur image\n");

            code = HuffmanCode(X, P);

            EntropyCodeShow(code);
            EntropyCodeTree(code, 1);
    end
end
