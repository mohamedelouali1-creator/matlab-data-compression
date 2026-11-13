%% Script main pour lancer l'application

scriptFolder = fileparts(mfilename('fullpath'));

guiFolder = fullfile(scriptFolder, 'GUI');

addpath(genpath(guiFolder));
%Lancer l'application
app
