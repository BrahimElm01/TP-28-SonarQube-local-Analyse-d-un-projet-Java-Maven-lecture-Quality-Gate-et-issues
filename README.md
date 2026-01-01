# TP 28 : SonarQube (local) — Analyse d'un projet Java Maven, lecture Quality Gate et issues

## Objectifs
- Démarrer SonarQube en local via Docker
- Créer un projet SonarQube manuellement
- Analyser un projet Java Maven avec SonarQube
- Lire et interpréter le Quality Gate
- Consulter les issues (Bugs, Vulnerabilities, Code Smells)

## Prérequis
- Docker Desktop (ou Docker Engine)
- Navigateur Web
- JDK installé (selon ton projet)
- Maven (ou Maven Wrapper mvnw)
- Un projet Java Maven (présence de `pom.xml`)

---

## Étape 1 — Démarrer SonarQube en local (Docker)

### 1.1 Créer les volumes Docker (persistance)

Ces volumes gardent les données SonarQube entre les redémarrages (plugins, logs, index…).

**Linux/Mac (bash/zsh)** :
```bash
docker volume create sonarqube_data
docker volume create sonarqube_logs
docker volume create sonarqube_extensions
```

**Windows (PowerShell)** :
```powershell
docker volume create sonarqube_data
docker volume create sonarqube_logs
docker volume create sonarqube_extensions
```

**Remarque (débutant)** :
Sans volumes, tout est perdu quand le conteneur est supprimé (projets, règles, historiques…).

### 1.2 Lancer SonarQube

**Linux/Mac (bash/zsh)** :
```bash
docker run -d --name sonarqube -p 9000:9000 \
  -v sonarqube_data:/opt/sonarqube/data \
  -v sonarqube_logs:/opt/sonarqube/logs \
  -v sonarqube_extensions:/opt/sonarqube/extensions \
  sonarqube:lts-community
```

**Windows (PowerShell)** :
```powershell
docker run -d --name sonarqube -p 9000:9000 `
  -v sonarqube_data:/opt/sonarqube/data `
  -v sonarqube_logs:/opt/sonarqube/logs `
  -v sonarqube_extensions:/opt/sonarqube/extensions `
  sonarqube:lts-community
```

**Remarques** :
- Si le port 9000 est occupé : utiliser `-p 9001:9000`, puis ouvrir http://localhost:9001
- Sur Linux, SonarQube peut exiger un paramètre système pour Elasticsearch (`vm.max_map_count`). Si nécessaire :
  ```bash
  sudo sysctl -w vm.max_map_count=262144
  ```
- Attendre quelques secondes que SonarQube démarre (état "Ready")

### 1.3 Vérifier l'accès web

Ouvrir dans le navigateur : **http://localhost:9000**

**Identifiants par défaut** :
- Login : `admin`
- Password : `admin`

SonarQube demande ensuite de changer le mot de passe (choisir un mot de passe que tu n'oublieras pas).

**Vérifier l'état du conteneur** :
```bash
docker ps | grep sonarqube
```

Ou consulter les logs :
```bash
docker logs sonarqube
```

---

## Étape 2 — Comprendre l'écran "Overview" et le Quality Gate

Après connexion, SonarQube affiche un tableau de bord où le **Quality Gate** indique si le projet respecte les critères minimaux (bugs, vulnérabilités, coverage, duplications… selon la configuration).

### 2.1 Exemple "Quality Gate Failed"

Un Quality Gate peut échouer si, par exemple :
- Il y a trop de bugs (ex: > 5 bugs)
- Une couverture de tests trop faible
- Une note de sécurité trop basse
- Trop de code smells

### 2.2 Exemple "Quality Gate Passed"

Quand toutes les conditions sont satisfaites, le projet est "Passed".

**Remarque (débutant)** :
Le but n'est pas "zéro problème" immédiatement, mais de :
1. Corriger les **Bugs** et **Vulnerabilities** en priorité
2. Réduire progressivement les **Code Smells** (maintenabilité)
3. Améliorer la couverture de tests (Coverage)

---

## Étape 3 — Créer un projet SonarQube (mode manuel / local)

### 3.1 Ouvrir "Projects"

Dans la barre du haut → cliquer sur **"Projects"**.

### 3.2 Cliquer sur "Create Project"

En haut à droite, généralement un bouton **"Create Project"** (ou "+").

### 3.3 Menu "Create Project" (choix Manually)

Dans certains écrans, "Create Project" ouvre un menu déroulant avec plusieurs options (Manually / GitHub / GitLab / etc.).

### 3.4 Choisir "Manually" (projet local)

Si le code est sur la machine locale (pas sur GitHub/GitLab intégré à SonarQube), choisir **"Manually"**.

### 3.5 Renseigner "Project display name" et "Project key"

- **Project display name** : nom lisible (ex : `Student_class`, `MyProject`, etc.)
- **Project key** : identifiant unique (souvent identique au nom, mais peut être différent)
  - Exemples : `Student_class`, `student_class`, `my-project`
  - Éviter les espaces ; utiliser `_` ou `-`

**Remarque (débutant)** :
La `project key` est utilisée par la commande Maven (`-Dsonar.projectKey=...`).
Éviter les espaces ; utiliser `_` ou `-`.

Cliquer sur **"Set Up"** ou **"Continue"**.

---

## Étape 4 — Choisir "Analyser localement"

Après création, SonarQube demande comment analyser le dépôt :
- **CI** (Jenkins/GitHub Actions/GitLab…) — pour l'intégration continue
- **Localement** — pour les tests locaux (choisir cette option pour le TP)

Choisir **"Locally"**.

---

## Étape 5 — Générer un token (obligatoire)

Le token sert d'authentification pour autoriser l'analyse.

### 5.1 Générer un "project token"

- **Token name** (ex : `Analyze "Student_class"`)
- **Expiration** (ex : 30 days, ou No expiration pour les tests locaux)
- Cliquer **"Generate"**

### 5.2 Récupérer le token généré

**⚠️ IMPORTANT** : Copier et garder le token en lieu sûr. Il ne sera plus affiché après fermeture de la fenêtre.

**Remarque importante (sécurité)** :
Le token est un secret :
- Ne pas le publier
- Ne pas le commiter dans Git
- Si un token apparaît dans des captures partagées, il faut le révoquer et en régénérer un

---

## Étape 6 — Choisir le scanner Maven et exécuter l'analyse

### 6.1 SonarQube propose la commande selon le build (Maven/Gradle/…)

Choisir **Maven** (si le projet est Maven).

### 6.2 Copier la commande Maven SonarScanner

SonarQube affiche une commande similaire à :

**Linux/Mac (bash/zsh)** :
```bash
mvn clean verify sonar:sonar \
  -Dsonar.projectKey=Student_class \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.login=VOTRE_TOKEN
```

**Windows (cmd)** :
```cmd
mvn clean verify sonar:sonar ^
  -Dsonar.projectKey=Student_class ^
  -Dsonar.host.url=http://localhost:9000 ^
  -Dsonar.login=VOTRE_TOKEN
```

**Windows (PowerShell)** :
```powershell
mvn clean verify sonar:sonar `
  -Dsonar.projectKey=Student_class `
  -Dsonar.host.url=http://localhost:9000 `
  -Dsonar.login=VOTRE_TOKEN
```

**Remarques** :
- `clean verify` : compile + lance les tests (si présents)
- `sonar:sonar` : envoie le rapport à SonarQube
- Si SonarQube tourne sur un autre port (ex 9001), modifier `sonar.host.url`
- Remplacer `VOTRE_TOKEN` par le token généré à l'étape 5

### 6.3 Se placer dans le dossier du projet Maven

Le dossier doit contenir `pom.xml`.

```bash
cd /chemin/vers/votre/projet/java
```

### 6.4 Lancer la commande d'analyse

Ouvrir un terminal dans ce dossier puis exécuter la commande copiée.

**Résultat attendu** :
- Maven télécharge des dépendances (si nécessaire)
- Lance les tests (si présents)
- Envoie l'analyse vers SonarQube
- Message final proche de : **"ANALYSIS SUCCESSFUL"**

**Temps d'exécution** :
L'analyse peut prendre quelques minutes selon la taille du projet.

---

## Étape 7 — Consulter les résultats dans SonarQube

### 7.1 Ouvrir le projet

Dans SonarQube : **Projects** → sélectionner votre projet (ex: `Student_class`).

### 7.2 Lire les sections principales

1. **Overview** : résumé + Quality Gate
   - Statut du Quality Gate (Passed/Failed)
   - Métriques principales (Bugs, Vulnerabilities, Code Smells, Coverage, etc.)

2. **Issues** : liste détaillée
   - Bugs
   - Vulnerabilities
   - Code Smells
   - Filtres par sévérité, type, statut, etc.

3. **Security Hotspots** : points à valider (revue sécurité)
   - Points de code qui nécessitent une revue manuelle de sécurité

4. **Measures** : métriques
   - Duplication
   - Complexité cyclomatique
   - Coverage (couverture de tests)
   - Lignes de code
   - etc.

5. **Code** : code annoté + explications règle par règle
   - Navigation dans le code source
   - Annotation des issues directement dans le code

6. **Activity** : historique des analyses
   - Évolution des métriques au fil du temps
   - Historique des analyses précédentes

**Remarque (débutant)** : ordre conseillé pour corriger
1. **Bugs** — priorité absolue
2. **Vulnerabilities / Hotspots** — sécurité
3. **Code Smells** — petit à petit (maintenabilité)
4. **Coverage** — ajout de tests progressif

---

## Dépannage (problèmes fréquents)

### Erreur 401 / Unauthorized
**Cause** : token invalide ou expiré
**Solution** : régénérer un nouveau token dans SonarQube et relancer l'analyse

### Connection refused
**Cause** : SonarQube non démarré / mauvaise URL
**Solution** :
- Vérifier que le conteneur tourne : `docker ps | grep sonarqube`
- Vérifier l'URL : `http://localhost:9000` (ou le port utilisé)
- Vérifier les logs : `docker logs sonarqube`

### Projet introuvable
**Cause** : `sonar.projectKey` différent de celui créé dans SonarQube
**Solution** : vérifier que la clé du projet correspond exactement (sensible à la casse)

### Analyse très lente
**Cause** : machine chargée / SonarQube pas encore "Ready"
**Solution** :
- Attendre que SonarQube soit complètement démarré (vérifier dans l'interface web)
- Vérifier les ressources système (RAM, CPU)

### Port 9000 déjà utilisé
**Cause** : un autre service utilise le port 9000
**Solution** : utiliser un autre port, par exemple :
```bash
docker run -d --name sonarqube -p 9001:9000 ...
```
Puis utiliser `http://localhost:9001` dans `sonar.host.url`

### Erreur Elasticsearch sur Linux
**Cause** : `vm.max_map_count` trop faible
**Solution** :
```bash
sudo sysctl -w vm.max_map_count=262144
```
Pour rendre permanent, ajouter dans `/etc/sysctl.conf` :
```
vm.max_map_count=262144
```

---

## Commandes utiles (résumé)

### Démarrer SonarQube
Voir `commands.sh` (Linux/Mac) ou `commands.ps1` (Windows)

### Arrêter SonarQube
```bash
docker stop sonarqube
```

### Redémarrer SonarQube
```bash
docker start sonarqube
```

### Supprimer le conteneur (⚠️ garde les volumes)
```bash
docker rm sonarqube
```

### Supprimer les volumes (⚠️ supprime toutes les données)
```bash
docker volume rm sonarqube_data sonarqube_logs sonarqube_extensions
```

### Voir les logs
```bash
docker logs sonarqube
docker logs -f sonarqube  # suivi en temps réel
```

---

## Travail demandé

### Captures / preuves :
1. **Capture d'écran** : Interface SonarQube avec le projet créé
2. **Capture d'écran** : Quality Gate (Passed ou Failed avec détails)
3. **Capture d'écran** : Liste des Issues (au moins Bugs et Vulnerabilities)
4. **Capture d'écran** : Section Measures avec les métriques (Coverage, Duplications, etc.)
5. **Sortie terminal** : Résultat de la commande Maven (`ANALYSIS SUCCESSFUL`)

### Conclusion (5-10 lignes)
Expliquer :
1. L'intérêt de SonarQube pour la qualité de code
2. L'importance du Quality Gate dans un processus de développement
3. Comment interpréter les métriques (Bugs, Vulnerabilities, Code Smells, Coverage)
4. L'ordre de priorité pour corriger les problèmes détectés

---

## Mini-récap (à écrire dans le compte rendu)

- ✅ SonarQube tourne en local via Docker sur `localhost:9000`
- ✅ Projet créé en mode **Manually**
- ✅ Token généré et utilisé dans Maven
- ✅ Analyse déclenchée via `mvn clean verify sonar:sonar`
- ✅ Lecture du Quality Gate et des issues (priorité : bugs + sécurité)

---

## Ressources supplémentaires

- [Documentation officielle SonarQube](https://docs.sonarqube.org/)
- [Analyse avec Maven](https://docs.sonarqube.org/latest/analysis/scan/sonarscanner-for-maven/)
- [Quality Gates](https://docs.sonarqube.org/latest/user-guide/quality-gates/)
- [Issues](https://docs.sonarqube.org/latest/user-guide/issues/)

