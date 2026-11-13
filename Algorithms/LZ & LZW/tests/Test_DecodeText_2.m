% Décoder

msg = "ABABABAABABA";

% Appel de la fonction
%result = EncodeText_2(msg, 'LZW');
[y, dict] = LZWEncoder(msg, unique(msg), 0);
msgDec = DecodeText_2(y, dict, 'LZW', unique(msg));

disp(msgDec);
