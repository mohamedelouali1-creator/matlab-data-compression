function result = EncodeImage(img, ~, BandNoir, method, algorithm)
% EncodeImage - Encode une image (robuste GUI)

% ---------------- Sécurisation paramètres ----------------
if nargin < 3 || isempty(BandNoir)
    BandNoir = 0;
end
if nargin < 4 || isempty(method)
    method = 'vertical';
end
if nargin < 5 || isempty(algorithm)
    algorithm = 'shannon-fano';
end

method    = lower(strtrim(method));
algorithm = lower(strtrim(algorithm));

% ---------------- Chargement image ----------------
x = imread(strtrim(img));
x = MakeSquare(x, BandNoir);
originalSize = size(x);

% ---------------- Initialisation résultat ----------------
result = struct();
result.originalSize = originalSize;
result.method = method;
result.algorithm = algorithm;

% ================= ENCODAGE =================
if ndims(x) == 3   % RGB
    encodedData = cell(1,3);
    code        = cell(1,3);
    entropyVal  = zeros(1,3);
    avgLength   = zeros(1,3);
    compressionRate = zeros(1,3);

    for c = 1:3
        % ---------- Lecture ----------
        switch method
            case 'horizontal'
                vec = lect_hor(x(:,:,c));
            case 'vertical'
                vec = lect_vert(x(:,:,c));
            case 'zigzag'
                vec = lect_zigzag(x(:,:,c));
            otherwise
                error('Méthode inconnue : %s', method);
        end

        % ---------- Histogramme ----------
        P = imhist(x(:,:,c));
        P = P / sum(P);
        X = 0:255;
        idx = P > 0;
        P = P(idx);
        X = X(idx);

        % ---------- Code ----------
        switch algorithm
            case 'shannon-fano'
                code{c} = ShannonFanoCode(X, P);
            case 'huffman'
                code{c} = HuffmanCode(X, P);
            otherwise
                error('Algorithme inconnu : %s', algorithm);
        end

        % ---------- Encodage ----------
        [encodedData{c}, avgLength(c)] = EntropyEncoder(vec, code{c});
        entropyVal(c) = -sum(P .* log2(P));

        % ---------- Compression rate ROBUSTE ----------
        totalBits = sum(cellfun(@numel, encodedData{c}));
        compressionRate(c) = numel(vec) * 8 / totalBits;
    end

else   % Niveaux de gris
    switch method
        case 'horizontal'
            vec = lect_hor(x);
        case 'vertical'
            vec = lect_vert(x);
        case 'zigzag'
            vec = lect_zigzag(x);
        otherwise
            error('Méthode inconnue : %s', method);
    end

    P = imhist(x);
    P = P / sum(P);
    X = 0:255;
    idx = P > 0;
    P = P(idx);
    X = X(idx);

    switch algorithm
        case 'shannon-fano'
            code = ShannonFanoCode(X, P);
        case 'huffman'
            code = HuffmanCode(X, P);
        otherwise
            error('Algorithme inconnu : %s', algorithm);
    end

    [encodedData, avgLength] = EntropyEncoder(vec, code);
    entropyVal = -sum(P .* log2(P));

    totalBits = sum(cellfun(@numel, encodedData));
    compressionRate = numel(vec) * 8 / totalBits;
end

% ---------------- Sortie ----------------
result.encodedData = encodedData;
result.code = code;
result.stats.entropy = entropyVal;
result.stats.avgLength = avgLength;
result.stats.compressionRate = compressionRate;

end

% ========================= UTILITIES =========================

function out = MakeSquare(img, BandNoir)
[h, w, c] = size(img);
if h == w
    out = img;
    return;
end

if BandNoir == 1
    newSize = max(h, w);
    out = cast(zeros(newSize, newSize, c), class(img));
    yStart = floor((newSize - h)/2) + 1;
    xStart = floor((newSize - w)/2) + 1;
    out(yStart:yStart+h-1, xStart:xStart+w-1, :) = img;
else
    minSize = min(h, w);
    yStart = floor((h - minSize)/2) + 1;
    xStart = floor((w - minSize)/2) + 1;
    out = img(yStart:yStart+minSize-1, xStart:xStart+minSize-1, :);
end
end

function H = lect_hor(M)
    H = M';
    H = H(:);
end

function V = lect_vert(M)
    V = M(:);
end

function Z = lect_zigzag(M)
n = size(M,1);
Z = zeros(n*n,1);
k = 1;

for s = 1:2*n-1
    if mod(s,2)==0
        for i = max(1,s-n+1):min(n,s)
            j = s-i+1;
            Z(k) = M(i,j); k = k+1;
        end
    else
        for i = min(n,s):-1:max(1,s-n+1)
            j = s-i+1;
            Z(k) = M(i,j); k = k+1;
        end
    end
end
end
