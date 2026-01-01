# Script d'aide pour gérer SonarQube (Windows PowerShell)
# Usage: .\sonarqube.ps1 [start|stop|restart|status|logs|clean]

param(
    [Parameter(Position=0)]
    [ValidateSet("start", "stop", "restart", "status", "logs", "clean")]
    [string]$Action = "status"
)

$SONARQUBE_NAME = "sonarqube"
$SONARQUBE_PORT = "9000"
$SONARQUBE_IMAGE = "sonarqube:lts-community"

switch ($Action) {
    "start" {
        Write-Host "=== Démarrage de SonarQube ===" -ForegroundColor Cyan
        # Vérifier si le conteneur existe déjà
        $existingContainer = docker ps -a | Select-String "$SONARQUBE_NAME"
        if ($existingContainer) {
            Write-Host "Conteneur existant trouvé, démarrage..." -ForegroundColor Yellow
            docker start $SONARQUBE_NAME
        } else {
            Write-Host "Création et démarrage d'un nouveau conteneur..." -ForegroundColor Yellow
            # Vérifier si les volumes existent
            $volumes = docker volume ls | Select-String "sonarqube_data"
            if (-not $volumes) {
                Write-Host "Création des volumes..." -ForegroundColor Yellow
                docker volume create sonarqube_data
                docker volume create sonarqube_logs
                docker volume create sonarqube_extensions
            }
            docker run -d --name $SONARQUBE_NAME -p "${SONARQUBE_PORT}:9000" `
              -v sonarqube_data:/opt/sonarqube/data `
              -v sonarqube_logs:/opt/sonarqube/logs `
              -v sonarqube_extensions:/opt/sonarqube/extensions `
              $SONARQUBE_IMAGE
        }
        Write-Host "SonarQube démarre... Attendez quelques secondes." -ForegroundColor Green
        Write-Host "Accès web : http://localhost:$SONARQUBE_PORT" -ForegroundColor Green
        Write-Host "Identifiants par défaut : admin / admin" -ForegroundColor Green
    }
    "stop" {
        Write-Host "=== Arrêt de SonarQube ===" -ForegroundColor Cyan
        docker stop $SONARQUBE_NAME
        Write-Host "SonarQube arrêté." -ForegroundColor Green
    }
    "restart" {
        Write-Host "=== Redémarrage de SonarQube ===" -ForegroundColor Cyan
        docker restart $SONARQUBE_NAME
        Write-Host "SonarQube redémarré." -ForegroundColor Green
    }
    "status" {
        Write-Host "=== État de SonarQube ===" -ForegroundColor Cyan
        $status = docker ps | Select-String "$SONARQUBE_NAME"
        if ($status) {
            Write-Host ""
            Write-Host "SonarQube est en cours d'exécution." -ForegroundColor Green
            Write-Host "Accès web : http://localhost:$SONARQUBE_PORT" -ForegroundColor Green
        } else {
            Write-Host "SonarQube n'est pas en cours d'exécution." -ForegroundColor Yellow
        }
    }
    "logs" {
        Write-Host "=== Logs de SonarQube ===" -ForegroundColor Cyan
        docker logs -f $SONARQUBE_NAME
    }
    "clean" {
        Write-Host "=== ⚠️  ATTENTION : Suppression complète de SonarQube ===" -ForegroundColor Red
        $confirm = Read-Host "Cela supprimera le conteneur ET les volumes (toutes les données). Continuer? (oui/non)"
        if ($confirm -eq "oui") {
            docker stop $SONARQUBE_NAME 2>$null
            docker rm $SONARQUBE_NAME 2>$null
            docker volume rm sonarqube_data sonarqube_logs sonarqube_extensions 2>$null
            Write-Host "SonarQube et toutes les données ont été supprimés." -ForegroundColor Green
        } else {
            Write-Host "Opération annulée." -ForegroundColor Yellow
        }
    }
    default {
        Write-Host "Usage: .\sonarqube.ps1 [start|stop|restart|status|logs|clean]"
        Write-Host ""
        Write-Host "  start   - Démarrer SonarQube"
        Write-Host "  stop    - Arrêter SonarQube"
        Write-Host "  restart - Redémarrer SonarQube"
        Write-Host "  status  - Afficher l'état"
        Write-Host "  logs    - Voir les logs (temps réel)"
        Write-Host "  clean   - Supprimer le conteneur et les volumes (⚠️  supprime tout)"
    }
}

