#!/usr/bin/env bash
# Script d'aide pour gérer SonarQube (Linux/Mac)
# Usage: ./sonarqube.sh [start|stop|restart|status|logs|clean]

SONARQUBE_NAME="sonarqube"
SONARQUBE_PORT="9000"
SONARQUBE_IMAGE="sonarqube:lts-community"

case "$1" in
    start)
        echo "=== Démarrage de SonarQube ==="
        # Vérifier si le conteneur existe déjà
        if docker ps -a | grep -q "$SONARQUBE_NAME"; then
            echo "Conteneur existant trouvé, démarrage..."
            docker start "$SONARQUBE_NAME"
        else
            echo "Création et démarrage d'un nouveau conteneur..."
            # Vérifier si les volumes existent
            if ! docker volume ls | grep -q sonarqube_data; then
                echo "Création des volumes..."
                docker volume create sonarqube_data
                docker volume create sonarqube_logs
                docker volume create sonarqube_extensions
            fi
            docker run -d --name "$SONARQUBE_NAME" -p "$SONARQUBE_PORT:9000" \
              -v sonarqube_data:/opt/sonarqube/data \
              -v sonarqube_logs:/opt/sonarqube/logs \
              -v sonarqube_extensions:/opt/sonarqube/extensions \
              "$SONARQUBE_IMAGE"
        fi
        echo "SonarQube démarre... Attendez quelques secondes."
        echo "Accès web : http://localhost:$SONARQUBE_PORT"
        echo "Identifiants par défaut : admin / admin"
        ;;
    stop)
        echo "=== Arrêt de SonarQube ==="
        docker stop "$SONARQUBE_NAME"
        echo "SonarQube arrêté."
        ;;
    restart)
        echo "=== Redémarrage de SonarQube ==="
        docker restart "$SONARQUBE_NAME"
        echo "SonarQube redémarré."
        ;;
    status)
        echo "=== État de SonarQube ==="
        docker ps | grep "$SONARQUBE_NAME"
        if [ $? -eq 0 ]; then
            echo ""
            echo "SonarQube est en cours d'exécution."
            echo "Accès web : http://localhost:$SONARQUBE_PORT"
        else
            echo "SonarQube n'est pas en cours d'exécution."
        fi
        ;;
    logs)
        echo "=== Logs de SonarQube ==="
        docker logs -f "$SONARQUBE_NAME"
        ;;
    clean)
        echo "=== ⚠️  ATTENTION : Suppression complète de SonarQube ==="
        read -p "Cela supprimera le conteneur ET les volumes (toutes les données). Continuer? (oui/non) " -n 3 -r
        echo
        if [[ $REPLY =~ ^[Oo][Uu][Ii]$ ]]; then
            docker stop "$SONARQUBE_NAME" 2>/dev/null
            docker rm "$SONARQUBE_NAME" 2>/dev/null
            docker volume rm sonarqube_data sonarqube_logs sonarqube_extensions 2>/dev/null
            echo "SonarQube et toutes les données ont été supprimés."
        else
            echo "Opération annulée."
        fi
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|status|logs|clean}"
        echo ""
        echo "  start   - Démarrer SonarQube"
        echo "  stop    - Arrêter SonarQube"
        echo "  restart - Redémarrer SonarQube"
        echo "  status  - Afficher l'état"
        echo "  logs    - Voir les logs (temps réel)"
        echo "  clean   - Supprimer le conteneur et les volumes (⚠️  supprime tout)"
        exit 1
        ;;
esac

