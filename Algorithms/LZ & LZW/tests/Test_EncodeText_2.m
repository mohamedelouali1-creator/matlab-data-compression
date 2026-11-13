% ===== Test_EncodeText_2.m =====

msg = "ABABABAABABA";

% Appel de la fonction
result = EncodeText_2(msg, 'LZW');
disp(result.stats.L_uncoded_bits);
disp(result.stats.L_coded_bits);
disp(result.stats.optimized_bits);


