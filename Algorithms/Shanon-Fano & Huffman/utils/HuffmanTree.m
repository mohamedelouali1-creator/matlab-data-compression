function fig = HuffmanTree(Message)
% HUFFMAN_TREE_VISUALIZATION Visualise l'arbre de codage Huffman pour un message texte
% Retourne le handle de la figure

clc;
close all;

if nargin == 0
    error('Veuillez fournir un message en paramètre');
end

% Probabilités basées sur les codes ASCII
prob = double(Message);

% Initialiser les symboles
for i = 1:length(Message)
    sorted_Msg{i} = Message(i);
end

% Sauvegarder les symboles et probabilités initiaux
init_Msg = sorted_Msg;
init_prob = prob;
sorted_prob = prob;

% Construction de l'arbre de Huffman
rear = 1;
while(length(sorted_prob) > 1)
    [sorted_prob, indeces] = sort(sorted_prob, 'ascend');
    sorted_Msg = sorted_Msg(indeces);
    
    new_node = strcat(sorted_Msg(2), sorted_Msg(1));
    new_prob = sum(sorted_prob(1:2));
    
    sorted_Msg = sorted_Msg(3:end);
    sorted_prob = sorted_prob(3:end);
    
    sorted_Msg = [sorted_Msg, new_node];
    sorted_prob = [sorted_prob, new_prob];
    
    newq_str(rear) = new_node;
    newq_prob(rear) = new_prob;
    rear = rear + 1;
end

tree = [newq_str, init_Msg];
tree_prob = [newq_prob, init_prob];

[~, indeces] = sort(tree_prob, 'descend');
sorted_tree = tree(indeces);

% Déterminer la structure parentale
parent(1) = 0;
for i = 2:length(sorted_tree)
    me = sorted_tree{i};
    count = 1;
    parent_maybe = sorted_tree{i - count};
    diff = strfind(parent_maybe, me);
    
    while isempty(diff)
        count = count + 1;
        parent_maybe = sorted_tree{i - count};
        diff = strfind(parent_maybe, me);
    end
    parent(i) = i - count;
end

% Créer une figure plus petite et récupérer son handle
fig = figure('Position', [200, 200, 800, 600]);

% Dessiner l'arbre
treeplot(parent);
title(['Arbre de codage de Huffman - "', Message, '"'], 'FontSize', 12, 'FontWeight', 'bold');

[xs, ys] = treelayout(parent);
text(xs, ys, sorted_tree, 'FontSize', 8, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');

% Ajouter les poids 0/1 sur les arêtes
for i = 2:length(sorted_tree)
    my_x = xs(i); my_y = ys(i);
    parent_x = xs(parent(i)); parent_y = ys(parent(i));
    mid_x = (my_x + parent_x)/2;
    mid_y = (my_y + parent_y)/2;
    slope = (parent_y - my_y)/(parent_x - my_x);
    if slope > 0
        weight(i) = 1;
    else
        weight(i) = 0;
    end
    text(mid_x, mid_y, num2str(weight(i)), 'FontSize', 8, 'FontWeight', 'bold', ...
        'Color', 'red', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');
end

end
