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
<img width="1297" height="651" alt="9ef6ca50-d575-4e8b-bcca-19397b58e7d8" src="https://github.com/user-attachments/assets/fdae1a87-a2e8-48b9-b73a-8561ef04a4bb" />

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
<img width="1310" height="657" alt="84d2dc3b-d03c-4248-8a42-42d7c123ca45" src="https://github.com/user-attachments/assets/49ceb796-8e65-4dc9-abd0-c9efe59e70d1" />

Après connexion, SonarQube affiche un tableau de bord où le **Quality Gate** indique si le projet respecte les critères minimaux (bugs, vulnérabilités, coverage, duplications… selon la configuration).

### 2.1 Exemple "Quality Gate Failed"
<img width="957" height="445" alt="f57735d1-6cae-425a-953e-337553e9fbe7" src="https://github.com/user-attachments/assets/9a302a6a-a685-4b78-a6e5-e641193e3e2d" />

Un Quality Gate peut échouer si, par exemple :
- Il y a trop de bugs (ex: > 5 bugs)
- Une couverture de tests trop faible
- Une note de sécurité trop basse
- Trop de code smells

### 2.2 Exemple "Quality Gate Passed"
<img width="961" height="444" alt="46fd8915-3756-455f-8ebe-1a5fce064e0f" src="https://github.com/user-attachments/assets/cbc728ba-0afc-40ac-bbf4-171da87ee611" />

Quand toutes les conditions sont satisfaites, le projet est "Passed".

**Remarque (débutant)** :
Le but n'est pas "zéro problème" immédiatement, mais de :
1. Corriger les **Bugs** et **Vulnerabilities** en priorité
2. Réduire progressivement les **Code Smells** (maintenabilité)
3. Améliorer la couverture de tests (Coverage)

---

## Étape 3 — Créer un projet SonarQube (mode manuel / local)

### 3.1 Ouvrir "Projects"
<img width="661" height="150" alt="7b734a7c-e718-474a-81e9-8f360604f5d2" src="https://github.com/user-attachments/assets/3af2b647-1fa6-40aa-ab96-a267d0d11675" />

Dans la barre du haut → cliquer sur **"Projects"**.

### 3.2 Cliquer sur "Create Project"
<img width="572" height="148" alt="8b50e0f8-9b4a-4f0c-af4f-5618e2e82ae8" src="https://github.com/user-attachments/assets/e69fca21-54f0-403c-823c-ed37fe97665f" />

En haut à droite, généralement un bouton **"Create Project"** (ou "+").

### 3.3 Menu "Create Project" (choix Manually)
<img width="649" height="154" alt="218a08a6-ec1c-4a55-99bf-a8436871e92a" src="https://github.com/user-attachments/assets/f7754f79-250f-4f15-b0fa-d5c99f06fc47" />

Dans certains écrans, "Create Project" ouvre un menu déroulant avec plusieurs options (Manually / GitHub / GitLab / etc.).

### 3.4 Choisir "Manually" (projet local)
<img width="649" height="154" alt="4f630c3c-38f6-4ae7-9e79-2f2f30092786" src="https://github.com/user-attachments/assets/612b78b6-4e4d-409e-bd0d-3c851b2cae41" />

Si le code est sur la machine locale (pas sur GitHub/GitLab intégré à SonarQube), choisir **"Manually"**.

### 3.5 Renseigner "Project display name" et "Project key"
<img width="1229" height="588" alt="e4b54764-3f09-4f6e-b96c-92951813f4f0" src="https://github.com/user-attachments/assets/faf0de30-802f-4e3c-bb50-046445746105" />

- **Project display name** : nom lisible (ex : `Student_class`, `MyProject`, etc.)
- **Project key** : identifiant unique (souvent identique au nom, mais peut être différent)
  - Exemples : `Student_class`, `student_class`, `my-project`
  - Éviter les espaces ; utiliser `_` ou `-`

**Remarque (débutant)** :
La `project key` est utilisée par la commande Maven (`-Dsonar.projectKey=...`).
Éviter les espaces ; utiliser `_` ou `-`.

Cliquer sur **"Set Up"** ou **"Continue"**.
<img width="735" height="401" alt="cf59458c-51d2-4ec2-92fa-42a2e877bd4e" src="https://github.com/user-attachments/assets/070a2069-1486-49b8-bf27-e7d44a32512c" />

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
<img width="1000" height="414" alt="5cc82880-235c-49da-9d99-716001ee037c" src="https://github.com/user-attachments/assets/5748cbd9-fed8-4f50-ad96-da7fda6c5cd4" />

- **Token name** (ex : `Analyze "Student_class"`)
- **Expiration** (ex : 30 days, ou No expiration pour les tests locaux)
- Cliquer **"Generate"**

### 5.2 Récupérer le token généré
<img width="903" height="355" alt="d1ca26cc-1063-4093-bf1a-a0377ad6b589" src="https://github.com/user-attachments/assets/4fbafb4b-e78e-41a1-b472-4c6f2e7fa79a" />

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
<img width="934" height="353" alt="c34694e4-19e7-4035-b546-914be45086fa" src="https://github.com/user-attachments/assets/82b37f3f-e006-4336-a00f-a2f3b6604ece" />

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

