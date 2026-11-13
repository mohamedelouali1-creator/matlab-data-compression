function ShannonFanoTree(Message)
%SHANNONFANOTREE Visualise l'arbre de codage de Shannon-Fano pour un message
%   ShannonFanoTree(Message) génère la visualisation de l'arbre
%   de Shannon-Fano pour la chaîne de caractères spécifiée

% Calculer les probabilités des caractères
[unique_chars, ~, idx] = unique(Message);
char_probs = zeros(size(unique_chars));

for i = 1:length(unique_chars)
    char_probs(i) = sum(idx == i);
end

% Normaliser les probabilités
char_probs = char_probs / sum(char_probs);

% Générer le code Shannon-Fano
code = ShannonFanoCode(unique_chars, char_probs, 0, 0);

% Construire la structure de l'arbre à partir du code
[parent, node_labels, weights] = buildTreeFromCode(code, unique_chars);

% Visualisation de l'arbre
figure;
treeplot(parent);
title(strcat('Arbre de codage de Shannon-Fano - "', Message, '"'));

[xs, ys, h, s] = treelayout(parent);

% Afficher les labels des nœuds
for i = 1:length(node_labels)
    if ~isempty(node_labels{i})
        text(xs(i), ys(i), node_labels{i}, 'HorizontalAlignment', 'center', ...
             'FontSize', 8, 'FontWeight', 'bold');
    end
end

% Afficher les poids sur les branches
for i = 2:length(parent)
    if parent(i) ~= 0 && ~isempty(weights{i})
        my_x = xs(i);
        my_y = ys(i);
        parent_x = xs(parent(i));
        parent_y = ys(parent(i));
        mid_x = (my_x + parent_x) / 2;
        mid_y = (my_y + parent_y) / 2;
        
        % Ajuster la position pour une meilleure lisibilité
        dx = parent_x - my_x;
        dy = parent_y - my_y;
        norm_factor = sqrt(dx^2 + dy^2);
        offset_x = -dy / norm_factor * 0.03;
        offset_y = dx / norm_factor * 0.03;
        
        text(mid_x + offset_x, mid_y + offset_y, num2str(weights{i}), ...
             'FontSize', 8, 'Color', 'red', 'FontWeight', 'bold');
    end
end

% Ajuster la taille de la figure pour une meilleure visualisation
set(gcf, 'Position', [100, 100, 800, 600]);

end

function [parent, node_labels, weights] = buildTreeFromCode(code, symbols)
% Construit la structure d'arbre à partir du code Shannon-Fano

% Initialiser les structures
max_nodes = 100; % Taille maximale estimée
parent = zeros(1, max_nodes);
node_labels = cell(1, max_nodes);
weights = cell(1, max_nodes);

current_node = 1;
parent(current_node) = 0;
node_labels{current_node} = 'Root';
node_count = 1;

% Pour chaque symbole, construire le chemin dans l'arbre
for i = 1:length(code)
    symbol = symbols(i);
    codeword = code{i, 2};
    
    current_index = 1; % Commencer à la racine
    path = '';
    
    for bit_idx = 1:length(codeword)
        bit = codeword(bit_idx);
        path = [path, num2str(bit)];
        
        % Chercher si ce nœud existe déjà
        found = false;
        for j = 1:node_count
            if strcmp(node_labels{j}, path)
                current_index = j;
                found = true;
                break;
            end
        end
        
        if ~found
            % Créer un nouveau nœud
            node_count = node_count + 1;
            parent(node_count) = current_index;
            node_labels{node_count} = path;
            weights{node_count} = bit;
            current_index = node_count;
        end
    end
    
    % Ajouter le nœud feuille pour le symbole
    node_count = node_count + 1;
    parent(node_count) = current_index;
    node_labels{node_count} = char(symbol);
    weights{node_count} = [];
end

% Tronquer les tableaux à la taille réelle
parent = parent(1:node_count);
node_labels = node_labels(1:node_count);
weights = weights(1:node_count);

end

function code=ShannonFanoCode(X,P,bShow,bTree)
% code=ShannonFanoCode(X,P,bShow,bTree)
% Generate a Shannon-Fano code from a source (X,P).

code=[];

if nargin<2
    disp('Two input arguments should be given as description of the random source to be coded!');
    return;
end
if nargin<3
    bShow=0;
end
if nargin<4
    bTree=bShow;
end

n=numel(X);
P_n=numel(P);
if P_n>n
    disp('The probability distribution does not match the set of symbols!');
    return;
end
P=reshape(P,1,P_n);
if P_n<n
    disp('The number of probabilities is less than the number of symbols! Zero probabilities are appended!');
    P=[P zeros(1,n-P_n)];
end

index=find(P>0); % Find the non-zero probabilities.
X=X(index);
P=P(index); % Remove zero probabilities.

if sum(P)~=1
    P=P/sum(P); % Due to the quantization errors, most P will not satisfy the condition sum(P)==1.
end

n=numel(X);

if n==1
    if P==1
        disp('The given probability is an absolute event which does not need to be coded!');
        return;
    else
        disp('The given probability is not valid!');
        return;
    end
end

if ~iscell(X)
    X=num2cell(X); % Unify X as a cell array.
end

code=cell(n,3); % Initialize the output cell array.
code(:,1)=X; % Set the symbols.
code(:,3)=num2cell(reshape(P,n,1)); % Set the probabilities.

if n==2
    code{1,2}=logical(rand>0.5); % Randomly assign a bit to the first entry.
    code{2,2}=~code{1,2};
    if bShow
        EntropyCodeShow(code);
    end
    if bTree
        EntropyCodeTree(code,0,1);
    end
    return;
end

tree={1:n}; % Initially, all nodes are below the same root node.
tree_number=1;
codewords=cell(1,n); % Initially, the codewords are empty.
while tree_number<n
    for i=1:tree_number
        if isscalar(tree{i})
            continue; 
        end
        indices=divide_indices(P(tree{i}));
        for j=1:2
            indices_j=indices{j};
            for k=1:numel(indices_j)
                index=tree{i}(indices_j(k));
                codewords{index}=[codewords{index} j-1]; % Append a new bit.
            end
        end
        tree{tree_number+1}=tree{i}(indices{1});
        tree{tree_number+2}=tree{i}(indices{2});
        tree(i)=[]; 
        tree_number=tree_number+1;
    end
end

code(:,2)=codewords;

if bShow
    EntropyCodeShow(code);
end
if bTree
    EntropyCodeTree(code,0,1);
end

end

function indices=divide_indices(x)

n=numel(x);
[xs,xs_index]=sort(x);
set2diff=zeros(1,n-1);
for i=1:n-1
    set2diff(i)=abs(sum(xs(1:i))-sum(xs(i+1:n)));
end
[m,index]=min(set2diff);
indices{1}=xs_index(1:index);
indices{2}=xs_index(index+1:n);

end

% Fonctions auxiliaires (simplifiées pour l'affichage)
function EntropyCodeShow(code)
    fprintf('\nShannon-Fano Code:\n');
    fprintf('Symbol\tProbability\tCodeword\n');
    for i = 1:size(code,1)
        if iscell(code{i,1})
            symbol_str = char(code{i,1});
        else
            symbol_str = char(code{i,1});
        end
        fprintf('%s\t%.4f\t\t', symbol_str, code{i,3});
        fprintf('%d', code{i,2});
        fprintf('\n');
    end
end

function EntropyCodeTree(code,level,index)
    % Fonction simplifiée pour l'arbre d'affichage texte
    if level == 0
        fprintf('\nCode Tree Structure:\n');
    end
    indent = repmat('  ', 1, level);
    if iscell(code{index,1})
        symbol_str = char(code{index,1});
    else
        symbol_str = char(code{index,1});
    end
    fprintf('%s%s: ', indent, symbol_str);
    if ~isempty(code{index,2})
        fprintf('[%s]', num2str(code{index,2}));
    end
    fprintf(' (p=%.3f)\n', code{index,3});
end