# Feature Specification: Core Gameplay - Crocket

**Feature Branch**: `001-core-gameplay`
**Created**: 2025-12-07
**Status**: Implemented
**Input**: Bomberman-like avec roquettes et mécanique de renvoi

## Clarifications

### Session 2025-12-07

- Q: Cooldown entre chaque tir de roquette ? → A: 3 secondes
- Q: Portée de l'explosion en croix ? → A: 2 tiles de base, extensible via power-ups
- Q: Quels power-ups inclure ? → A: Set complet (Portée, Vitesse joueur, Cooldown réduit, Bouclier, Roquette rapide)
- Q: Timer avant explosion automatique de la roquette ? → A: 5 secondes
- Q: Dimensions de l'arène ? → A: Variable selon nombre de joueurs (ex: 11x9 pour 2J, 13x11 pour 3-4J)

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Déplacement du joueur (Priority: P1)

En tant que joueur, je peux me déplacer librement dans l'arène en vue de dessus pour esquiver les roquettes et me positionner stratégiquement.

**Why this priority**: Le déplacement est la base de tout gameplay. Sans mouvement, aucune autre mécanique ne fonctionne.

**Independent Test**: Peut être testé en lançant le jeu et en vérifiant que le personnage répond aux inputs directionnels (ZQSD/WASD ou stick analogique).

**Acceptance Scenarios**:

1. **Given** un joueur dans l'arène, **When** j'appuie sur une direction, **Then** le personnage se déplace dans cette direction
2. **Given** un joueur face à un mur, **When** j'appuie vers le mur, **Then** le personnage s'arrête au contact sans le traverser
3. **Given** un joueur en mouvement, **When** je relâche les touches, **Then** le personnage s'arrête immédiatement

---

### User Story 2 - Tir de roquette (Priority: P1)

En tant que joueur, je peux tirer une roquette dans la direction où je regarde pour attaquer les adversaires.

**Why this priority**: Mécanique d'attaque principale du jeu, essentielle pour le gameplay.

**Independent Test**: Peut être testé en appuyant sur le bouton de tir et vérifiant qu'une roquette part dans la bonne direction.

**Acceptance Scenarios**:

1. **Given** un joueur orienté vers la droite, **When** j'appuie sur le bouton de tir, **Then** une roquette part vers la droite
2. **Given** une roquette en vol, **When** elle touche un mur destructible, **Then** le mur est détruit et la roquette explose
3. **Given** une roquette en vol, **When** elle touche un mur indestructible, **Then** la roquette explose sans affecter le mur
4. **Given** une roquette en vol, **When** elle touche un joueur, **Then** le joueur meurt et la roquette explose

---

### User Story 3 - Explosion en croix (Priority: P1)

En tant que joueur, je veux que les explosions se propagent en croix (4 directions cardinales) comme dans Bomberman pour créer des zones de danger prévisibles.

**Why this priority**: L'explosion en croix est une mécanique signature du genre qui permet la stratégie et les kills indirects.

**Independent Test**: Peut être testé en faisant exploser une roquette et vérifiant que l'explosion s'étend dans les 4 directions.

**Acceptance Scenarios**:

1. **Given** une roquette qui explose, **When** l'explosion se déclenche, **Then** des flammes apparaissent en croix (haut, bas, gauche, droite)
2. **Given** une explosion en cours, **When** un joueur touche les flammes, **Then** le joueur meurt
3. **Given** une explosion près d'un mur, **When** les flammes atteignent le mur, **Then** l'explosion s'arrête à ce mur (ne traverse pas)
4. **Given** une explosion, **When** elle touche un mur destructible, **Then** le mur est détruit

---

### User Story 4 - Renvoi de roquette (Priority: P1)

En tant que joueur, je peux renvoyer une roquette qui arrive de face en appuyant sur le bouton de renvoi au bon moment pour retourner l'attaque contre l'adversaire.

**Why this priority**: Mécanique différenciante du jeu par rapport à Bomberman classique. Ajoute de la profondeur et du skill.

**Independent Test**: Peut être testé en tirant une roquette vers un joueur qui appuie sur renvoi, vérifiant que la roquette repart en sens inverse.

**Acceptance Scenarios**:

1. **Given** une roquette arrivant de face, **When** j'appuie sur renvoi au bon timing, **Then** la roquette repart dans la direction opposée
2. **Given** une roquette arrivant de côté ou derrière, **When** j'appuie sur renvoi, **Then** rien ne se passe (renvoi impossible)
3. **Given** une roquette renvoyée plusieurs fois, **When** elle dépasse un certain temps de vol, **Then** elle explose automatiquement (timeout)
4. **Given** un joueur, **When** j'appuie sur renvoi sans roquette proche, **Then** une animation de renvoi se joue mais sans effet

---

### User Story 5 - Timer de roquette (Priority: P2)

En tant que joueur, je veux que les roquettes explosent après un certain temps pour éviter les parties de ping-pong infinies.

**Why this priority**: Évite les situations de blocage et force l'action.

**Independent Test**: Peut être testé en renvoyant une roquette plusieurs fois et vérifiant qu'elle finit par exploser.

**Acceptance Scenarios**:

1. **Given** une roquette tirée, **When** elle vole pendant 5 secondes sans collision, **Then** elle explose automatiquement
2. **Given** une roquette renvoyée, **When** le timer total atteint la limite, **Then** elle explose même si renvoyée récemment

---

### User Story 6 - Condition de victoire (Priority: P2)

En tant que joueur, je veux savoir qui gagne quand tous les autres joueurs sont morts pour déterminer le vainqueur du round.

**Why this priority**: Nécessaire pour que le jeu ait un objectif et une fin.

**Independent Test**: Peut être testé en éliminant tous les joueurs sauf un et vérifiant l'affichage de victoire.

**Acceptance Scenarios**:

1. **Given** plusieurs joueurs en vie, **When** il ne reste qu'un joueur, **Then** ce joueur est déclaré vainqueur du round
2. **Given** un round terminé, **When** le vainqueur est affiché, **Then** le score du joueur est incrémenté
3. **Given** tous les joueurs morts simultanément, **When** le round se termine, **Then** le round est déclaré nul

---

### User Story 7 - Arène avec obstacles (Priority: P2)

En tant que joueur, je veux une arène avec des murs destructibles et indestructibles pour créer des situations tactiques.

**Why this priority**: L'environnement est crucial pour la profondeur stratégique du jeu.

**Independent Test**: Peut être testé en chargeant une arène et vérifiant la présence de différents types de murs.

**Acceptance Scenarios**:

1. **Given** une arène chargée, **When** je regarde le terrain, **Then** je vois des murs indestructibles formant la bordure et la structure
2. **Given** une arène chargée, **When** je regarde le terrain, **Then** je vois des murs destructibles répartis aléatoirement ou selon un pattern
3. **Given** un mur destructible, **When** une explosion le touche, **Then** il est détruit et laisse un passage libre

---

### User Story 8 - Power-ups (Priority: P2)

En tant que joueur, je peux ramasser des power-ups sur le terrain pour améliorer mes capacités et obtenir un avantage tactique.

**Why this priority**: Les power-ups ajoutent de la variété et de la rejouabilité, mais le jeu fonctionne sans.

**Independent Test**: Peut être testé en détruisant un mur destructible et vérifiant qu'un power-up peut apparaître et être ramassé.

**Acceptance Scenarios**:

1. **Given** un mur destructible détruit, **When** l'explosion se dissipe, **Then** un power-up peut apparaître (probabilité)
2. **Given** un power-up sur le sol, **When** un joueur marche dessus, **Then** le joueur obtient le bonus correspondant
3. **Given** un joueur avec power-up Portée, **When** sa roquette explose, **Then** l'explosion a +1 tile de portée
4. **Given** un joueur avec power-up Vitesse, **When** il se déplace, **Then** il va plus vite
5. **Given** un joueur avec power-up Cooldown, **When** il tire, **Then** le cooldown est réduit
6. **Given** un joueur avec power-up Bouclier, **When** il est touché, **Then** il survit une fois (bouclier consommé)
7. **Given** un joueur avec power-up Roquette rapide, **When** il tire, **Then** la roquette va plus vite

---

### Edge Cases

- Que se passe-t-il si deux roquettes se croisent ? Elles se traversent (pas de collision entre roquettes)
- Que se passe-t-il si un joueur tire alors qu'une roquette est devant lui ? La roquette tirée part normalement, collision détectée après
- Que se passe-t-il si deux joueurs meurent exactement en même temps ? Match nul pour le round
- Que se passe-t-il si le joueur spam le bouton de renvoi ? Cooldown court sur le renvoi pour éviter l'abus

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Le système DOIT permettre 2 à 4 joueurs en local sur le même écran
- **FR-002**: Chaque joueur DOIT pouvoir se déplacer dans les 4 directions cardinales
- **FR-003**: Chaque joueur DOIT pouvoir tirer une roquette avec un bouton dédié (cooldown de 3 secondes entre chaque tir)
- **FR-004**: Chaque joueur DOIT pouvoir renvoyer une roquette frontale avec un bouton dédié
- **FR-005**: Les roquettes DOIVENT exploser à l'impact (mur, joueur, obstacle)
- **FR-006**: Les explosions DOIVENT se propager en croix sur 2 tiles de base (extensible via power-ups)
- **FR-007**: Les roquettes DOIVENT exploser automatiquement après 5 secondes de vol
- **FR-008**: Le système DOIT détecter quand il ne reste qu'un joueur et déclarer la victoire
- **FR-009**: Les murs destructibles DOIVENT être détruits par les explosions
- **FR-010**: Les murs indestructibles DOIVENT bloquer les roquettes et explosions
- **FR-011**: Le renvoi DOIT avoir une fenêtre de timing précise (pas trop facile, pas impossible)
- **FR-012**: Le renvoi DOIT ne fonctionner que si la roquette arrive de face (arc de ~90 degrés)
- **FR-013**: Des power-ups DOIVENT apparaître à la destruction des murs : Portée (+1 tile), Vitesse joueur, Cooldown réduit, Bouclier (1 hit), Roquette rapide
- **FR-014**: La taille de l'arène DOIT s'adapter au nombre de joueurs (11x9 pour 2 joueurs, 13x11 pour 3-4 joueurs)

### Key Entities

- **Player**: Personnage contrôlé, position, direction, état (vivant/mort), input mappings, score
- **Rocket**: Projectile, position, direction, vitesse, timer de vie, propriétaire (qui l'a tiré/renvoyé en dernier)
- **Explosion**: Zone de dégâts en croix, durée, portée, tiles affectés
- **Arena**: Grille de tiles (11x9 pour 2J, 13x11 pour 3-4J), murs destructibles/indestructibles, spawn points
- **GameState**: Round en cours, scores, joueurs restants, état du jeu (menu/playing/round_end)
- **PowerUp**: Type (portée/vitesse/cooldown/bouclier/roquette_rapide), position, effet sur le joueur

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Le jeu tourne à 60 FPS stable avec 4 joueurs et 10 roquettes simultanées
- **SC-002**: Le délai input-to-action est inférieur à 50ms (réactivité)
- **SC-003**: Les joueurs comprennent la mécanique de renvoi en moins de 3 essais
- **SC-004**: Une partie complète (best of 5 rounds) dure entre 3 et 10 minutes
- **SC-005**: Le renvoi réussit ~70% du temps quand bien timé (fenêtre de ~200ms)
