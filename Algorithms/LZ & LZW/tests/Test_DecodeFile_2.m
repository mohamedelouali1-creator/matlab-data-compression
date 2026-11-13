% Encoder un fichier
res = EncodeFile_2('C:\Users\Simo\Documents\MATLAB\Application_Codage\Algorithms\LZ & LZW\tests\Test.txt');

% Décoder le message encodé
msgDec = DecodeFile_2(res.encoded, res.dict);

disp(msgDec); 
