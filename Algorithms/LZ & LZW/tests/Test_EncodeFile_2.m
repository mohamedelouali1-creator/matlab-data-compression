% Encoder un fichier texte
res = EncodeFile_2('C:\Users\Simo\Documents\MATLAB\Application_Codage\Algorithms\LZ & LZW\tests\Test.txt');

% Afficher les infos
disp(res.originalFile);
disp(res.L_uncoded_bits);
disp(res.L_coded_bits);
disp(res.encoded); 
disp(res.dict);
