function decodedText = DecodeFile_2(encodedMsg, dict)
% Décode un message encodé LZ78 provenant de EncodeFile

    % Vérifier les entrées
    if isempty(encodedMsg) || isempty(dict)
        error('encodedMsg et dict doivent être fournis.');
    end

    % Appel à DecodeText_2
    decodedText = DecodeText_2(encodedMsg, dict);

end
