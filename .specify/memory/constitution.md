# Crocket Constitution

## Core Principles

### I. Scene-Based Architecture
Chaque élément du jeu est une scène Godot autonome et réutilisable. Les scènes doivent être indépendantes avec des interfaces claires via signals. Privilégier la composition à l'héritage.

### II. Signal-Driven Communication
Les communications inter-objets passent par les signals Godot. Pas de références directes entre scènes non-parentes. Un Autoload EventBus pour les événements globaux (game_over, round_start, etc.).

### III. Séparation Logique/Présentation
Les scripts de logique de jeu ne manipulent pas directement les visuels. Utiliser des AnimationPlayers et des scripts dédiés pour les effets visuels. Facilite le testing et la maintenance.

### IV. Testing via GUT
Tests unitaires avec GUT (Godot Unit Testing). Tester la logique de jeu indépendamment des nodes visuels. Focus sur: mécanique de tir, détection de collision, renvoi de roquettes.

### V. Performance First
Le jeu doit tourner à 60 FPS stable. Utiliser le système de collision intégré de Godot. Éviter les allocations en boucle de jeu. Object pooling pour les roquettes et explosions.

## Contraintes Techniques

**Moteur**: Godot 4.x (GDScript)
**Vue**: Top-down 2D avec TileMap
**Physique**: CharacterBody2D pour les joueurs, Area2D pour les roquettes
**Input**: Support clavier et manette
**Multijoueur**: Local uniquement (2-4 joueurs sur même écran)

## Structure du Projet

```
project.godot
scenes/
├── main/           # Menu, Game manager
├── player/         # Joueur et ses composants
├── rocket/         # Roquette et explosion
├── arena/          # Arènes et obstacles
└── ui/             # HUD, menus
scripts/
├── autoload/       # Singletons (EventBus, GameState)
├── resources/      # Custom Resources
└── components/     # Scripts réutilisables
assets/
├── sprites/
├── audio/
└── fonts/
tests/              # Tests GUT
```

## Governance

La constitution guide toutes les décisions d'architecture. Les déviations doivent être documentées et justifiées dans le code. La simplicité prime: YAGNI (You Aren't Gonna Need It).

**Version**: 1.0.0 | **Ratified**: 2025-12-07 | **Last Amended**: 2025-12-07
