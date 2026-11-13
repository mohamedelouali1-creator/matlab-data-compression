# MATLAB Data Compression — Codage & Décodage Application

Application MATLAB de **codage et décodage** de données (texte, fichiers et images) implémentant les principaux algorithmes de compression sans perte, avec une **interface graphique (App Designer)**.

![MATLAB](https://img.shields.io/badge/MATLAB-R2021a%2B-0076A8?logo=mathworks&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

## Fonctionnalités

- **Codage / décodage de texte** (texte simple ou fichier `.txt`)
- **Codage / décodage de fichiers**
- **Codage / décodage d'images** (RGB ou niveaux de gris) avec recadrage, padding et parcours (horizontal, vertical, zig-zag)
- **Statistiques de compression** : entropie, longueur moyenne, taux de compression, bits optimisés
- **Visualisation des arbres de codage** (Shannon-Fano / Huffman) et des dictionnaires (LZ78 / LZW)
- **Comparaison automatique** : meilleur algorithme entropique et meilleur algorithme par dictionnaire
- Export des résultats au format `.mat`

## Algorithmes implémentés

| Famille | Algorithmes |
| --- | --- |
| Codage entropique | Shannon-Fano, Huffman |
| Codage par dictionnaire | LZ78, LZW |

## Structure du dépôt

```text
├── Main.m                     # Point d'entrée : lance l'application GUI
├── GUI/
│   ├── app.mlapp              # Interface graphique (MATLAB App Designer)
│   └── Logo.png               # Logo de l'application
├── Algorithms/
│   ├── Shanon-Fano & Huffman/ # Codage/décodage Shannon-Fano & Huffman
│   │   ├── src/               # Encode/Decode Texte, Fichier, Image
│   │   ├── utils/             # Arbres, codes, encodeur/décodeur entropiques
│   │   └── tests/             # Scripts de test (+ images de test, ex. Lenna)
│   └── LZ & LZW/              # Codage/décodage LZ78 & LZW
│       ├── src/               # Encode/Decode Texte & Fichier
│       ├── utils/             # Encodeurs/décodeurs LZ78 & LZW
│       └── tests/             # Scripts de test
└── Results/                   # Résultats d'exemple (images décodées, .mat)
```

## Prérequis

- **MATLAB** (R2021a ou plus récent recommandé)
- **App Designer** (pour exécuter `GUI/app.mlapp`)

## Utilisation

1. Cloner le dépôt :
   ```bash
   git clone https://github.com/mohamedelouali1-creator/matlab-data-compression.git
   cd matlab-data-compression
   ```
2. Ouvrir MATLAB dans le dossier du projet.
3. Lancer l'application :
   ```matlab
   Main
   ```
   (ou ouvrir `GUI/app.mlapp` dans App Designer et cliquer sur **Run**)

Depuis l'interface, choisir l'onglet **Texte** ou **Image**, sélectionner les algorithmes (Shannon-Fano, Huffman, LZ78, LZW), puis lancer le codage ou le décodage.

## Auteur

**EL OUALI Mohamed** — Projet de codage & décodage (compression de données).
