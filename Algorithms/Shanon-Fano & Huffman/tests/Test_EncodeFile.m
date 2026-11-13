%% Script de test pour EncodeText avec fichier .txt
clear; clc;

% 1. Définir le chemin du fichier (à adapter selon votre ordinateur)
% Astuce : Utilisez un chemin absolu si le fichier n'est pas dans le dossier courant
filePath = 'C:\Users\Simo\Documents\MATLAB\Application_Codage\Algorithms\LZ & LZW\tests\Test.txt'; 

% 2. Vérification de l'existence du fichier
if ~isfile(filePath)
    error('Le fichier "%s" est introuvable. Vérifiez le chemin.', filePath);
end

% 3. Lecture du fichier (Méthode fopen / fscanf demandée)
try
    fileID = fopen(filePath, 'r');
    if fileID == -1
        error('Impossible d''ouvrir le fichier.');
    end
    inputText = fscanf(fileID, '%c'); % Lecture de tout le texte
    fclose(fileID);
    
    fprintf('--- Fichier lu avec succès ---\n');
    fprintf('Nombre de caractères : %d\n', length(inputText));
    fprintf('Aperçu du contenu : \n"%s"\n', inputText(1:min(end, 50))); % Affiche les 50 premiers caractères
    fprintf('------------------------------\n\n');
catch ME
    rethrow(ME);
end

% 4. Test de la fonction EncodeText (Cas Huffman)
try
    algorithm = 'huffman';
    result = EncodeText(inputText, algorithm);
    
    % 5. Affichage des résultats pour validation
    fprintf('=== RÉSULTATS DU TEST [%s] ===\n', upper(algorithm));
    fprintf('Entropie : %.4f bits/symbole\n', result.stats.entropy);
    fprintf('Longueur moyenne : %.4f bits/symbole\n', result.stats.avgLength);
    fprintf('Taux de compression : %.2f%%\n', result.stats.compressionRate * 100);
    
    % Affichage d'un extrait du dictionnaire
    fprintf('\nExtrait du dictionnaire (5 premiers symboles) :\n');
    disp(result.dict(1:min(end, 5), :));
    
catch ME
    fprintf('\n[ERREUR DÉTECTÉE] :\n');
    fprintf('Message : %s\n', ME.message);
    fprintf('Ligne : %d\n', ME.stack(1).line);
    
    % Aide au débuggage si l'erreur d'index persiste
    if contains(ME.message, 'bounds')
        fprintf('\nConseil : Vérifiez que EncodeText utilise bien num2cell() au lieu de cellstr().\n');
    end
end