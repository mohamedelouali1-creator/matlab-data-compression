text = 'AAAAAAAAAAABBBCDD';

EncodeResult = EncodeText(text, 'Shannon-Fano');
save("encodedData.mat", "EncodeResult")

decoded = DecodeText();
disp(decoded.decoded)
