%================= Fonction de décodage à partir d'un fichier ==============

function result = DecodeFile(filename, algorithm)
% DecodeFile - Décode un message Shannon-Fano à partir d'un fichier texte

    % Structure de sortie
    result = struct( ...
        'encoded', [], ...
        'decoded', [], ...
        'tree', [], ...
        'stats', [] ...
    );

    try
        fileText = fileread(filename);
    catch
        error("Impossible de lire le fichier : %s", filename);
    end

    encodedSection = extractBetween(fileText, ...
        "===== MESSAGE ENCODÉ =====", ...
        "===== ARBRE DE CODAGE =====");

    if isempty(encodedSection)
        error("Impossible de trouver la section MESSAGE ENCODÉ.");
    end

    encodedStr = strtrim(encodedSection{1});

    encodedBits = str2num(encodedStr); %#ok<ST2NM>

    if isempty(encodedBits)
        error("Erreur : impossible d'interpréter le bitstream encodé.");
    end

    treeSection = extractAfter(fileText, "===== ARBRE DE CODAGE =====");

    if isempty(treeSection)
        error("Impossible de trouver la section ARBRE DE CODAGE.");
    end

    % Chaque ligne contient : {'a'}    {[0 1 1]}    {[0.1429]}
    treeLines = regexp(treeSection, '\n', 'split');

    codeTree = cell(0,3);

    for k = 1:length(treeLines)
        line = strtrim(treeLines{k});

        if isempty(line)
            continue;
        end

        % Extraire l'entrée sous forme de { 'x' }  {[0 1 ...]} {[p]}
        tokens = regexp(line, '\{''(.)''\}\s+\{\[(.*?)\]\}\s+\{\[(.*?)\]\}', 'tokens');

        if ~isempty(tokens)
            char_val = tokens{1}{1};
            bit_vals = str2num(tokens{1}{2}); %#ok<ST2NM>
            prob_val = str2double(tokens{1}{3});

            codeTree(end+1,:) = {char_val, bit_vals, prob_val};
        end
    end

    if isempty(codeTree)
        error("Erreur : impossible de reconstruire le codeTree.");
    end

    decodeResult = DecodeText(encodedBits, codeTree, algorithm);

    result.encoded = encodedBits;
    result.decoded = decodeResult.decoded;
    result.tree = codeTree;
    result.stats = decodeResult.stats;

    try
        out = fopen("Decoded_message.txt", "w");
        if out == -1
            warning('Impossible de créer le fichier "Decoded_message.txt".');
        else
            fprintf(out, "%s", result.decoded);
            fclose(out);
            fprintf("\nMessage décodé sauvegardé dans 'Decoded_message.txt'\n");
        end
    catch
        warning("Erreur lors de l'écriture dans Decoded message.txt.");
    end

end
