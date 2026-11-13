clc; clear; close all;

% -------------------- Message à encoder --------------------
text = 'AAAAAAAAAAABBBCDD';

% -------------------- Shannon-Fano --------------------
result_SF = EncodeText(text, 'Shannon-Fano');
fprintf('--- Shannon-Fano ---\n');
fprintf('Longueur moyenne : %.3f bits/symbole\n', result_SF.stats.avgLength);
fprintf('Taux de compression : %.3f\n', result_SF.stats.compressionRate);
fprintf('Entropie : %.3f bits/symbole\n', result_SF.stats.entropy);

% Afficher le code SF
disp('Dictionnaire Shannon-Fano :');
for i = 1:length(result_SF.tree)
    fprintf('%s -> [%s]\n', result_SF.tree{i,1}, num2str(result_SF.tree{i,2}));
end

% -------------------- Huffman --------------------
result_Huff = EncodeText(text, 'Huffman');
fprintf('\n--- Huffman ---\n');
fprintf('Longueur moyenne : %.3f bits/symbole\n', result_Huff.stats.avgLength);
fprintf('Taux de compression : %.3f\n', result_Huff.stats.compressionRate);
fprintf('Entropie : %.3f bits/symbole\n', result_Huff.stats.entropy);

% Afficher le dictionnaire Huffman
disp('Dictionnaire Huffman :');
for i = 1:length(result_Huff.dict)
    fprintf('%s -> [%s]\n', result_Huff.dict{i,1}, num2str(result_Huff.dict{i,2}));
end

% -------------------- Comparer le code encodé --------------------
fprintf('\nMessage original : %s\n', text);
fprintf('Encodé Shannon-Fano : ');
fprintf('%d', result_SF.encoded);
fprintf('\nEncodé Huffman      : ');
fprintf('%d', result_Huff.encoded);
fprintf('\n');
