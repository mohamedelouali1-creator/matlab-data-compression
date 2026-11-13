function decodedText = DecodeText_2(encodedData, dict, algorithm, sym)
% DecodeText_2 - Décode un message encodé avec LZ78Decoder ou LZWDecoder

    if nargin < 3
        algorithm = 'LZ78';
    end

    if nargin < 4
        sym = [];
    end

    % Choix du décodeur
    switch upper(algorithm)
        case 'LZ78'
            fprintf('Appel LZ78Decoder avec encodedData taille: %s, dict longueur: %d\n', ...
                mat2str(size(encodedData)), length(dict));
            [decodedArray, ~] = LZ78Decoder(encodedData, length(dict));
            
            % Convertir en texte lisible
            if iscell(decodedArray)
                if ~isempty(decodedArray)
                    decodedText = char(decodedArray{1});
                else
                    decodedText = '';
                end
            elseif isnumeric(decodedArray)
                decodedText = char(decodedArray);
            else
                decodedText = char(decodedArray);
            end

        case 'LZW'
            fprintf('Appel LZWDecoder avec encodedData taille: %s, sym: %s, dict longueur: %d\n', ...
                mat2str(size(encodedData)), sym, length(dict));
            
            if isempty(sym)
                [decodedArray, ~] = LZWDecoder(encodedData, length(dict));
            else
                [decodedArray, ~] = LZWDecoder(encodedData, sym, length(dict));
            end
            
            % Convertir en texte lisible
            if iscell(decodedArray)
                % Si c'est une cellule, extraire le contenu
                if ~isempty(decodedArray)
                    if iscell(decodedArray{1})
                        % Si c'est une cellule dans une cellule
                        decodedText = cell2mat(decodedArray{1});
                    else
                        decodedText = char(decodedArray{1});
                    end
                else
                    decodedText = '';
                end
            elseif isnumeric(decodedArray)
                decodedText = char(decodedArray);
            elseif ischar(decodedArray)
                decodedText = decodedArray;
            else
                decodedText = char(decodedArray);
            end

        otherwise
            error('Algorithm must be ''LZ78'' or ''LZW''.');
    end
    
    fprintf('Décodage terminé. Taille du texte décodé: %d\n', length(decodedText));
end