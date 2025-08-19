# Makefile pour le projet Reborn Slayer

# Variables
COMPOSE = docker-compose

# Commandes principales
.PHONY: start stop build logs ps shell db console

# Démarrer les conteneurs en arrière-plan
start:
	$(COMPOSE) up -d
	@echo "L'application est disponible sur http://localhost:3000"
	@echo "phpMyAdmin est disponible sur http://localhost:8080"

# Arrêter les conteneurs
stop:
	$(COMPOSE) down

# Construire ou reconstruire les images
build:
	$(COMPOSE) build

# Afficher les logs
logs:
	$(COMPOSE) logs -f

# Afficher la liste des conteneurs en cours d'exécution
ps:
	$(COMPOSE) ps

# Ouvrir un shell dans le conteneur web
shell:
	$(COMPOSE) exec reborn_web bash

# Exécuter les migrations
db:
	$(COMPOSE) exec reborn_web rails db:migrate

# Ouvrir la console Rails
console:
	$(COMPOSE) exec reborn_web rails console