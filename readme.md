# 🎮 Reborn Slayer

*Reborn Slayer* est un jeu vidéo 3D développé avec **Ruby on Rails** et **Three.js**.
Le joueur incarne un personnage qu’il choisit en début de partie et part à l’aventure dans un monde rempli de quêtes, de combats et de créatures variées.

## ✨ Fonctionnalités principales

* 🧑‍🎤 **Choix du personnage** (3D) au lancement du jeu.
* 🌍 **Univers en 3D** grâce à Three.js pour une immersion totale.
* 📜 **Système de quêtes** permettant d’évoluer dans l’histoire.
* ⚔️ **Combats dynamiques** contre des PNJ et créatures.
* 💰 **Gestion de monnaie virtuelle** pour acheter et vendre des objets.
* 🎒 **Inventaire du joueur** pour gérer ses équipements et consommables.
* 🏪 **Boutique** intégrée pour acquérir armes, armures et objets spéciaux.

## 🛠️ Technologies utilisées

* **Ruby on Rails** – Back-end et logique métier.
* **Three.js** – Moteur 3D pour l’affichage des personnages, combats et environnement.
* **PostgreSQL** (ou SQLite en local) – Base de données pour gérer les joueurs, inventaires et quêtes.
* **Webpack / ES6** – Gestion des assets et scripts modernes.

## 🚀 Installation et lancement

### 1. Cloner le projet

```bash
git clone https://github.com/DBouraoui/rebornSlayer.git
cd reborn-slayer
```

### 2. Installer les dépendances

```bash
bundle install
yarn install
```

### 3. Configurer la base de données

```bash
rails db:create
rails db:migrate
rails db:seed
```

### 4. Lancer le serveur

```bash
rails server
```

👉 Le jeu sera disponible à l’adresse : [http://localhost:3000](http://localhost:3000)

## 🎮 Jouer

1. Inscrivez-vous ou connectez-vous.
2. Choisissez votre personnage.
3. Explorez le monde, acceptez des quêtes et combattez des ennemis.
4. Utilisez votre monnaie virtuelle pour acheter des objets en boutique.
5. Gérez vos ressources et équipements via l’inventaire.

---