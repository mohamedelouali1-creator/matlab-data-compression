text = "ABRACADABRA";
r1 = EncodeText_X(text, 'huffman', 1);
r2 = EncodeText_X(text, 'huffman', 3);

fprintf('Sans extension : L = %.3f\n', r1.stats.avgLength);
fprintf('Avec extension k=3 : L = %.3f\n', r2.stats.avgLength);
