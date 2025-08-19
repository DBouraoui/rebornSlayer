# Dockerfile
FROM ruby:3.4

# Installation des dépendances
RUN apt-get update -qq && apt-get install -y nodejs default-mysql-client

# Définition du répertoire de travail
WORKDIR /app

# Copie des fichiers Gemfile
COPY Gemfile Gemfile.lock ./

# Installation des gems
RUN bundle install

# Copie de l'application
COPY . .

# Exposition du port
EXPOSE 3000

# Commande pour démarrer le serveur Rails
CMD ["rails", "server", "-b", "0.0.0.0"]