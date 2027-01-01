# Plan du Catan 2D

**Étape en cours :** 2. Plateau

## Comment utiliser ce plan

- On coche une tâche dans le même commit que le code qui la termine.
- Une étape est finie quand son « Terminé quand » est vérifié, pas quand ses cases sont cochées.
- Un choix qui change s'ajoute au journal des décisions, avec la date et la raison.
- Une idée hors périmètre va dans « Plus tard ».

## Comment on décide

1. Chaque étape commence par ses décisions ouvertes.
2. Pour chacune, Claude présente deux ou trois options avec avantages, inconvénients et une recommandation.
3. Si une notion est inconnue, Claude l'explique avec un exemple tiré du jeu avant le choix.
4. Pierre choisit, puis le choix et sa raison vont dans le journal.

Tant qu'une décision est ouverte, les tâches qui en dépendent sont provisoires.

## Périmètre de la version 2D

Jeu en ligne à 3 ou 4 joueurs, règles de base complètes, interface en français. Sans bots, sans extensions, sans 3D.

## Architecture

| Brique | Rôle | Port en dev |
|---|---|---|
| `parties_api` | Joueurs, lobby, parties, règles, temps réel | 3000 |
| `classement_service` | Résultats, statistiques, classement | 3001 |
| `front` | Interface React + TypeScript, construite avec Vite | 5173 |

**Règles sur le serveur seul :** Rails lance les dés, valide chaque coup et envoie la liste des coups permis. Le front ne contient aucune règle.

**Docker Compose en développement :** chaque brique tourne dans son conteneur, `docker compose up` lance le tout.

## Décisions ouvertes

| Question | Options | À trancher avant |
|---|---|---|
| Comment charger les données dans le front ? | `useEffect` et `fetch`, `use` et `Suspense`, TanStack Query | Étape 2 |
| Comment structurer le moteur ? | Ruby pur, modèles Active Record | Étape 3 |
| Comment enregistrer une partie ? | État JSON et journal, tables relationnelles, événements seuls | Étape 4 |
| Comment prévenir les autres joueurs ? | Action Cable, SSE, interrogation régulière | Étape 5 |
| Où garder le jeton du joueur ? | Cookie `httpOnly`, `localStorage` | Étape 5 |
| Comment transmettre les résultats ? | HTTP avec job, HTTP direct, file de messages | Étape 7 |

## Étapes

### 1. Socle

Une notion Docker à la fois, expliquée avant d'être utilisée.

| Tâche | Notion découverte |
|---|---|
| 1a | Image et conteneur |
| 1b | Dockerfile, ports, volumes |
| 1c | Compose et réseau entre conteneurs |

#### 1a. Installer Docker

- [x] Installer Docker Engine et Compose : Claude donne les commandes, Pierre les lance (droits administrateur)
- [x] Lancer `docker run hello-world` et comprendre ce qui s'est passé

#### 1b. Un premier service dans un conteneur

- [x] `Dockerfile.dev` pour `parties_api`. Le `Dockerfile` existant est prévu pour la production, on n'y touche pas
- [x] Code monté en volume, pour qu'une modification soit prise en compte sans reconstruire l'image
- [x] Conteneur lancé avec l'utilisateur 1000, pour que les fichiers créés appartiennent à Pierre

#### 1c. Les trois briques ensemble

- [x] Créer `front` (Vite, React, TypeScript, ESLint, Vitest)
- [x] `compose.yaml` à la racine : `parties-api`, puis `classement-service`, puis `front`. Tirets et non tirets bas, car ces noms servent de noms d'hôte
- [x] Proxy Vite vers les deux services, donc une seule adresse pour le navigateur et pas de CORS

#### 1d. Qualité

- [x] CI unique dans `.github/workflows/ci.yml` : une matrice pour les deux apps Rails, un job pour le front
- [x] `dependabot.yml` à la racine, puis suppression des `.github` des sous-dossiers, que GitHub ignore
- [x] README : installation, lancement et commandes Docker utiles

**Terminé quand** `docker compose up` lance les trois briques, que la page d'accueil affiche l'état des deux services, qu'une modification de code apparaît sans reconstruire d'image et que la CI est verte.

### 2. Plateau

**Style retenu**

- Plateau vu de biais, dessiné en SVG. Le relief est un dessin, pas de la vraie 3D
- Chaque forme a un côté clair, un côté foncé et une ombre douce au sol, sans contour
- Environ cinq dessins par case : sapins, gros épis, moutons, carrière avec tas de briques, montagnes, désert avec cactus
- Joueurs en rouge, bleu, blanc et orange. Colonie : une maison. Ville : un petit château
- Routes d'un coin à l'autre. Celles d'un même joueur se rejoignent, celles de deux joueurs laissent un petit espace
- Ports : des bateaux dont la voile reprend le dessin de la case
- Tout se dessine du fond vers l'avant, et deux faces voisines se chevauchent un peu pour ne pas laisser de trait entre elles

**Tâches**

- [x] Topologie : hexagones, sommets, arêtes et leurs voisinages
- [ ] Génération aléatoire des terrains, jetons et ports, sans 6 et 8 adjacents
- [ ] `POST /games` et `GET /games/:id` dans `parties_api`, appelés par le front sous `/api/parties`
- [ ] Affichage SVG : terrains, jetons, ports, voleur

**Terminé quand** les tests confirment 19 hexagones, 54 sommets, 72 arêtes et 9 ports, et que le plateau s'affiche.

### 3. Moteur minimal
- [ ] Placement initial en serpentin, ressources de la deuxième colonie
- [ ] Tour de jeu : dés, production, fin de tour
- [ ] Routes, colonies et villes : coûts, règle de distance, stock de pièces
- [ ] Banque limitée à 19 cartes par ressource, avec la règle de pénurie
- [ ] Coups légaux pour un joueur donné
- [ ] Victoire à 10 points pendant son tour

Un 7 ne produit rien et n'a pas d'autre effet jusqu'à l'étape 6.

**Terminé quand** une simulation joue des coups légaux au hasard sans erreur et sans jamais créer ni perdre de carte.

### 4. Jouable sur un seul écran
- [ ] Enregistrement des coups, rejet d'un coup joué sur un état périmé
- [ ] Sommets et arêtes cliquables selon les coups légaux
- [ ] Panneaux : mains, scores, dés, construction, joueur actif

**Terminé quand** on termine une partie dans le navigateur en contrôlant tous les joueurs, y compris après un rechargement de page.

### 5. Multijoueur
- [ ] Pseudo, avec jeton dans un cookie signé `httpOnly`
- [ ] Lobby : créer, rejoindre par code, couleur, lancement à 3 ou 4
- [ ] Action Cable : une diffusion personnalisée par joueur
- [ ] Mains adverses masquées, seul le nombre de cartes est visible
- [ ] Reconnexion et indicateur de présence

**Terminé quand** trois profils de navigateur jouent ensemble, et qu'un test prouve qu'aucune carte adverse ne sort du serveur.

### 6. Règles complètes
- [ ] Voleur : défausse au-delà de 7 cartes, déplacement, vol
- [ ] Commerce avec la banque et les ports : 4:1, 3:1, 2:1
- [ ] Échanges entre joueurs : offre, acceptation, refus, annulation
- [ ] Cartes développement et armée la plus grande
- [ ] Route la plus longue, coupée par une colonie adverse

**Terminé quand** chaque règle a ses tests et que la simulation de l'étape 3 passe avec toutes les règles.

### 7. Classement
- [ ] Comptes avec mot de passe, rattachement d'un pseudo existant
- [ ] Job d'envoi du résultat en HTTP, avec réessais et secret partagé
- [ ] `classement_service` : un seul résultat accepté par partie
- [ ] Page de classement : parties, victoires, taux de victoire

**Terminé quand** une partie finie pendant que `classement_service` est arrêté apparaît une seule fois après son redémarrage.

### 8. Finitions 2D
- [ ] Animations : dés, production, voleur
- [ ] Historique de partie lisible
- [ ] Affichage mobile
- [ ] Joueur absent : délai de tour ou abandon

**Terminé quand** une partie complète entre vraies personnes se joue sans aide.

## Journal des décisions

| Date | Décision | Raison |
|---|---|---|
| 2026-12-31 | 2D avant 3D | Valider les règles et le multijoueur d'abord |
| 2026-12-31 | Code en anglais, interface en français | Conventions Rails ; `parties` devient `Party` au singulier |
| 2026-12-31 | Pseudo d'abord, comptes à l'étape 7 | Jouer en ligne plus tôt ; seul le classement exige une identité durable |
| 2026-12-31 | Règles sur le serveur seul | Écrites une seule fois, triche très difficile ; l'aller-retour réseau gêne peu au tour par tour |
| 2026-12-31 | Front avec Vite | Simple, indépendant des services Rails, convient aussi à la 3D |
| 2026-12-31 | Docker Compose pour le développement | Apprendre Docker avec ce projet |
| 2027-01-01 | Une seule adresse une fois en ligne, comme en développement | Pas de CORS, cookies simples. Un serveur d'entrée (Nginx ou Caddy) remplacera le proxy de Vite |
| 2027-01-01 | Front en TypeScript, avec des types simples | Erreurs signalées dès l'écriture, code plus facile à relire |
| 2027-01-01 | Tests du front à côté des fichiers testés | On voit d'un coup d'œil ce qui n'est pas testé |
| 2027-01-01 | Plateau en SVG, avec un relief dessiné | Net à toutes les tailles, chaque case, coin et bord est cliquable, pas de bibliothèque 3D. La vraie 3D reste dans « Plus tard » |
| 2027-01-01 | Un seul style pour les cases, les pièces et les ports, sans contour | Tout va ensemble, et les pièces se voient grâce à leur couleur et à leur volume |
| 2027-01-01 | Orange comme quatrième couleur | Choisi face au violet |
| 2027-01-01 | Cases, coins et bords repérés par des numéros, dans l'ordre de lecture | Un seul nom par endroit, même pour un coin partagé par trois cases. La liste des voisins est calculée au chargement à partir de la forme 3, 4, 5, 4, 3 |

## Plus tard

- Plateau 3D, en remplaçant uniquement le composant plateau
- Bots
- Extension 5-6 joueurs
- Classement Elo
- Mise en ligne. Corriger avant les deux `Dockerfile` de production : il y manque `libssl-dev`, donc `bundle install` échoue sur la gem `openssl`
