# Fichier de commandes rapides pour le TP 28 (SonarQube) - PowerShell
# Usage: . .\commands.ps1 ou copier-coller les commandes

# ============================================
# ÉTAPE 1 - Création des volumes Docker
# ============================================
Write-Host "=== Création des volumes Docker ===" -ForegroundColor Cyan
docker volume create sonarqube_data
docker volume create sonarqube_logs
docker volume create sonarqube_extensions

# ============================================
# ÉTAPE 2 - Démarrer SonarQube
# ============================================
Write-Host "`n=== Démarrage de SonarQube ===" -ForegroundColor Cyan
Write-Host "Commande à exécuter (décommentez si nécessaire) :" -ForegroundColor Yellow
Write-Host ""
Write-Host "docker run -d --name sonarqube -p 9000:9000 \"
Write-Host "  -v sonarqube_data:/opt/sonarqube/data \"
Write-Host "  -v sonarqube_logs:/opt/sonarqube/logs \"
Write-Host "  -v sonarqube_extensions:/opt/sonarqube/extensions \"
Write-Host "  sonarqube:lts-community"
Write-Host ""
Write-Host "Ou si le port 9000 est occupé, utiliser 9001 :"
Write-Host ""
Write-Host "docker run -d --name sonarqube -p 9001:9000 \"
Write-Host "  -v sonarqube_data:/opt/sonarqube/data \"
Write-Host "  -v sonarqube_logs:/opt/sonarqube/logs \"
Write-Host "  -v sonarqube_extensions:/opt/sonarqube/extensions \"
Write-Host "  sonarqube:lts-community"

# Décommentez les lignes suivantes pour démarrer automatiquement :
# docker run -d --name sonarqube -p 9000:9000 `
#   -v sonarqube_data:/opt/sonarqube/data `
#   -v sonarqube_logs:/opt/sonarqube/logs `
#   -v sonarqube_extensions:/opt/sonarqube/extensions `
#   sonarqube:lts-community

# ============================================
# VÉRIFICATIONS
# ============================================
Write-Host "`n=== Vérification de l'état du conteneur ===" -ForegroundColor Cyan
docker ps | Select-String sonarqube

Write-Host "`n=== Vérification des logs (10 dernières lignes) ===" -ForegroundColor Cyan
docker logs --tail 10 sonarqube

Write-Host "`n=== Accès web ===" -ForegroundColor Cyan
Write-Host "Ouvrir dans le navigateur : http://localhost:9000" -ForegroundColor Green
Write-Host "Identifiants par défaut : admin / admin" -ForegroundColor Green

# ============================================
# COMMANDES UTILES - Gestion du conteneur
# ============================================
Write-Host "`n=== Commandes utiles ===" -ForegroundColor Cyan
Write-Host "# Arrêter SonarQube :"
Write-Host "docker stop sonarqube"
Write-Host ""
Write-Host "# Démarrer SonarQube (si déjà créé) :"
Write-Host "docker start sonarqube"
Write-Host ""
Write-Host "# Redémarrer SonarQube :"
Write-Host "docker restart sonarqube"
Write-Host ""
Write-Host "# Voir les logs en temps réel :"
Write-Host "docker logs -f sonarqube"
Write-Host ""
Write-Host "# Supprimer le conteneur (⚠️ garde les volumes) :"
Write-Host "docker rm sonarqube"
Write-Host ""
Write-Host "# Supprimer les volumes (⚠️ supprime toutes les données) :"
Write-Host "docker volume rm sonarqube_data sonarqube_logs sonarqube_extensions"

# ============================================
# ÉTAPE 6 - Commande Maven (à adapter)
# ============================================
Write-Host "`n=== Commande Maven d'analyse ===" -ForegroundColor Cyan
Write-Host "Se placer dans le dossier du projet Maven (contenant pom.xml)"
Write-Host ""
Write-Host "Remplacer :"
Write-Host "  - PROJECT_KEY par la clé du projet créé dans SonarQube"
Write-Host "  - VOTRE_TOKEN par le token généré dans SonarQube"
Write-Host "  - Le port 9000 si différent (ex: 9001)"
Write-Host ""
Write-Host "mvn clean verify sonar:sonar \"
Write-Host "  -Dsonar.projectKey=PROJECT_KEY \"
Write-Host "  -Dsonar.host.url=http://localhost:9000 \"
Write-Host "  -Dsonar.login=VOTRE_TOKEN"
Write-Host ""
Write-Host "Exemple :"
Write-Host "mvn clean verify sonar:sonar \"
Write-Host "  -Dsonar.projectKey=Student_class \"
Write-Host "  -Dsonar.host.url=http://localhost:9000 \"
Write-Host "  -Dsonar.login=your_token_here"

