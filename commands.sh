#!/usr/bin/env bash
# Fichier de commandes rapides pour le TP 28 (SonarQube)
# Usage: source commands.sh ou copier-coller les commandes

# ============================================
# ÉTAPE 1 - Création des volumes Docker
# ============================================
echo "=== Création des volumes Docker ==="
docker volume create sonarqube_data
docker volume create sonarqube_logs
docker volume create sonarqube_extensions

# ============================================
# ÉTAPE 2 - Démarrer SonarQube
# ============================================
echo ""
echo "=== Démarrage de SonarQube ==="
echo "Commande à exécuter (décommentez si nécessaire) :"
echo ""
echo "docker run -d --name sonarqube -p 9000:9000 \\"
echo "  -v sonarqube_data:/opt/sonarqube/data \\"
echo "  -v sonarqube_logs:/opt/sonarqube/logs \\"
echo "  -v sonarqube_extensions:/opt/sonarqube/extensions \\"
echo "  sonarqube:lts-community"
echo ""
echo "Ou si le port 9000 est occupé, utiliser 9001 :"
echo ""
echo "docker run -d --name sonarqube -p 9001:9000 \\"
echo "  -v sonarqube_data:/opt/sonarqube/data \\"
echo "  -v sonarqube_logs:/opt/sonarqube/logs \\"
echo "  -v sonarqube_extensions:/opt/sonarqube/extensions \\"
echo "  sonarqube:lts-community"

# Décommentez la ligne suivante pour démarrer automatiquement :
# docker run -d --name sonarqube -p 9000:9000 \
#   -v sonarqube_data:/opt/sonarqube/data \
#   -v sonarqube_logs:/opt/sonarqube/logs \
#   -v sonarqube_extensions:/opt/sonarqube/extensions \
#   sonarqube:lts-community

# ============================================
# VÉRIFICATIONS
# ============================================
echo ""
echo "=== Vérification de l'état du conteneur ==="
docker ps | grep sonarqube

echo ""
echo "=== Vérification des logs (10 dernières lignes) ==="
docker logs --tail 10 sonarqube

echo ""
echo "=== Accès web ==="
echo "Ouvrir dans le navigateur : http://localhost:9000"
echo "Identifiants par défaut : admin / admin"

# ============================================
# COMMANDES UTILES - Gestion du conteneur
# ============================================
echo ""
echo "=== Commandes utiles ==="
echo "# Arrêter SonarQube :"
echo "docker stop sonarqube"
echo ""
echo "# Démarrer SonarQube (si déjà créé) :"
echo "docker start sonarqube"
echo ""
echo "# Redémarrer SonarQube :"
echo "docker restart sonarqube"
echo ""
echo "# Voir les logs en temps réel :"
echo "docker logs -f sonarqube"
echo ""
echo "# Supprimer le conteneur (⚠️ garde les volumes) :"
echo "docker rm sonarqube"
echo ""
echo "# Supprimer les volumes (⚠️ supprime toutes les données) :"
echo "docker volume rm sonarqube_data sonarqube_logs sonarqube_extensions"

# ============================================
# ÉTAPE 6 - Commande Maven (à adapter)
# ============================================
echo ""
echo "=== Commande Maven d'analyse ==="
echo "Se placer dans le dossier du projet Maven (contenant pom.xml)"
echo ""
echo "Remplacer :"
echo "  - PROJECT_KEY par la clé du projet créé dans SonarQube"
echo "  - VOTRE_TOKEN par le token généré dans SonarQube"
echo "  - Le port 9000 si différent (ex: 9001)"
echo ""
echo "mvn clean verify sonar:sonar \\"
echo "  -Dsonar.projectKey=PROJECT_KEY \\"
echo "  -Dsonar.host.url=http://localhost:9000 \\"
echo "  -Dsonar.login=VOTRE_TOKEN"
echo ""
echo "Exemple :"
echo "mvn clean verify sonar:sonar \\"
echo "  -Dsonar.projectKey=Student_class \\"
echo "  -Dsonar.host.url=http://localhost:9000 \\"
echo "  -Dsonar.login=your_token_here"

# ============================================
# LINUX : Configuration Elasticsearch (si nécessaire)
# ============================================
echo ""
echo "=== Configuration Elasticsearch (Linux uniquement) ==="
echo "Si vous obtenez une erreur Elasticsearch, exécutez :"
echo ""
echo "sudo sysctl -w vm.max_map_count=262144"
echo ""
echo "Pour rendre permanent, ajouter dans /etc/sysctl.conf :"
echo "vm.max_map_count=262144"

