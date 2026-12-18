# Rapport de TP – CI/CD M1

Nom(s) : Dalma Greksza
Dépôt : vincitasks

## Jour 1 – Contrôle des changements et premier pipeline
- Règles de protection choisies et justification :

Restrict deletions : Empêche la suppression accidentelle ou malveillante de la branche principale.

Block force pushes : Évite l'écrasement de l'historique Git et la perte de commits existants.

Require a pull request before merging : Garantit que toute modification de main passe par une Pull Request.

Require 1 approval : Assure qu'au moins un autre développeur valide les modifications avant leur intégration.

Dismiss stale pull request approvals when new commits are pushed : Oblige à refaire une revue après chaque nouveau commit afin de valider les dernières modifications.

Require review from Code Owners : Garantit que les responsables des fichiers concernés participent à leur revue.

Require conversation resolution before merging : Empêche la fusion tant que les commentaires de revue ne sont pas résolus.

Bypass list vide : Empêche certains utilisateurs de contourner les règles de protection définies.

Voici les captures d'écran de la configuration :

![Configuration 1](screenshots/preuve_etape3_1.png)

![Configuration 2](screenshots/preuve_etape3_2.png)

![Configuration 3](screenshots/preuve_etape3_3.png)

- Preuve du refus de push direct (capture) :

![Refus du push direct](screenshots/preuve_etape4.png)

- Durée du pipeline avant / après cache : 

Au tout début de l'exercice : 3 s

Question à traiter dans le rapport : combien de temps s'est écoulé entre votre push et le moment où vous avez su que le test échouait ? Pourquoi cette durée est-elle importante pour l'équipe ?

21 s

Cette durée est importante pour l'équipe car elle permet de détecter rapidement les erreurs, de corriger les problèmes avant qu'ils ne soient intégrés dans main et de réduire le temps perdu en débogage. Un retour rapide améliore la productivité, facilite la collaboration et garantit une meilleure qualité du code.

L'erreur vient de la ligne 4 :

tests/test_tasks.py:4: AssertionError
- generated xml file: /home/runner/work/vincitasks/vincitasks/rapport-tests.xml -
=========================== short test summary info ============================
FAILED tests/test_tasks.py::test_health - AssertionError: assert 'ok' == 'ko'
  
  - ko
  + ok
========================= 1 failed, 7 passed in 0.08s ==========================
Error: Process completed with exit code 1.


### Étape 10 – Deux jobs et une matrice

Le pipeline a été séparé en deux jobs indépendants dans leur responsabilité : `lint` et `test`.

Le job `test` dépend du job `lint` grâce à `needs: lint`. Une matrice permet d'exécuter automatiquement les tests sur Python 3.11 et 3.12.

Les rapports de tests au format JUnit sont archivés avec `actions/upload-artifact@v4`, même en cas d'échec.

### Étape 11 – Cache des dépendances pip

Comparaison du temps d'installation des dépendances :

| Exécution | Cache | Durée |
|---|---|---|
| Première exécution | Désactivé | 29 secondes |
| Deuxième exécution | Activé (création) | 36 secondes |
| Troisième exécution | Activé (réutilisation) | 30 secondes |

Le cache pip permet de réutiliser les dépendances téléchargées lors des exécutions précédentes. Cela réduit les téléchargements inutiles et peut accélérer le pipeline CI.



### Étape 12 – Pipeline obligatoire

Les trois status checks (Lint, Test Python 3.11 et Test Python 3.12) ont été ajoutés aux règles de protection de la branche `main`.

L'option `Require branches to be up to date before merging` a également été activée.

Une Pull Request avec des tests échoués ne peut donc pas être fusionnée.

![Pipeline obligatoire](screenshots/preuve_etape12.png)

### Étape 13 – Badge et annulation des exécutions

Un badge CI a été ajouté au README pour afficher le statut du pipeline.

La fonctionnalité `concurrency` a été configurée pour annuler automatiquement les exécutions précédentes lorsqu'un nouveau commit est poussé sur la même branche.


![Badge ajouté](screenshots/preuve_badge.png)

## Bonus – Sécurisation et comparaison des pipelines CI/CD

### 1. Reproduction du pipeline sur GitLab CI/CD

- Création d'un projet sur GitLab.com et configuration du dépôt distant `gitlab`.
- Publication du code source sur GitLab.
- Création du fichier `.gitlab-ci.yml` à la racine du projet.
- Reproduction des deux étapes du pipeline :
  - `lint` : installation des dépendances et vérification du code avec Ruff.
  - `test` : exécution des tests automatisés avec Python 3.11 et 3.12 grâce à `parallel.matrix`.
- Configuration du cache pip pour accélérer l'installation des dépendances.
- Publication des rapports de tests au format JUnit avec `artifacts` et `when: always`.
- Configuration de `workflow: rules` pour déclencher le pipeline lors des pushs sur les branches et des événements de Merge Request.

**Justification :** reproduire le pipeline GitHub Actions sur une seconde plateforme afin de comparer les outils d'intégration continue et de comprendre leurs mécanismes de configuration.

![Pipeline CI passé sur Gitlab](screenshots/preuve_gitlab1.png)

![Repo sur Gitlab](screenshots/preuve_gitlab2.png)

### 2. Exiger des commits signés avec une clé SSH

- Génération d'une clé SSH dédiée à la signature des commits.
- Ajout de la clé publique dans les paramètres GitHub avec le type `Signing Key`.
- Configuration de Git pour utiliser le format SSH et signer automatiquement les nouveaux commits.
- Activation de `commit.gpgsign=true`.
- Vérification des signatures avec `git verify-commit HEAD`.
- Activation de la règle `Require signed commits` sur la branche `main`.

**Justification :** garantir l'authenticité et l'intégrité des commits en permettant de vérifier leur signature avant leur intégration dans la branche principale.

![Commit signé](screenshots/preuve_commit_signe.png)
![Commit vérifié sur Github](screenshots/preuve_commit_verified.png)

### 3. Ajouter un hook pre-commit exécutant Ruff

- Ajout de `pre-commit` dans les dépendances de développement (`requirements-dev.txt`).
- Création du fichier `.pre-commit-config.yaml` avec un hook local exécutant `ruff check` sur les fichiers Python.
- Installation du hook avec `pre-commit install`.
- Exécution automatique de Ruff avant chaque commit.

**Justification :** détecter les erreurs de qualité du code dès le développement et empêcher la création de commits contenant des erreurs de linting.

### 4. Tests et validation

- Test du hook avec un import inutilisé afin de provoquer une erreur Ruff.
- Vérification du blocage du commit par le hook pre-commit.
- Correction automatique de l'organisation des imports avec `ruff check --fix`.
- Nouvelle tentative de commit avec validation réussie du hook.
- Vérification de la signature SSH du commit avec `git verify-commit HEAD`.
- Vérification du statut `Verified` sur GitHub.

**Résultat :** les commits sont automatiquement signés et contrôlés avant leur création. Le hook Ruff bloque les commits contenant des erreurs de linting, tandis que la signature SSH permet de vérifier leur authenticité.

![Precommit - tests non passés](screenshots/preuve_precommit.png)
![Precommit - tests passés](screenshots/preuve_precommit_passed.png)

### 5. Comparaison des syntaxes GitHub Actions et GitLab CI/CD

| Fonctionnalité | GitHub Actions | GitLab CI/CD |
|---|---|---|
| Fichier de configuration | `.github/workflows/ci.yml` | `.gitlab-ci.yml` |
| Déclencheurs | `on:` | `workflow: rules` |
| Organisation | Jobs et Steps | Stages et Jobs |
| Dépendances entre jobs | `needs` | Ordre des stages ou `needs` |
| Matrice de versions | `strategy.matrix` | `parallel.matrix` |
| Image d'exécution | `runs-on` et `setup-python` | `image` |
| Commandes | `run` | `script` |
| Cache | `actions/cache` ou `setup-python` | `cache` |
| Rapports de tests | `actions/upload-artifact` | `artifacts:reports:junit` |

**Conclusion :** GitHub Actions et GitLab CI/CD permettent tous deux d'automatiser les contrôles de qualité et les tests. GitHub Actions repose sur une organisation en jobs et steps, tandis que GitLab CI/CD structure les exécutions autour de stages. Les deux solutions offrent des fonctionnalités similaires, mais utilisent des syntaxes et des mécanismes de configuration différents.

- Difficultés rencontrées :

## Jour 2 – Build, versionnement et déploiement continu

- Etape 1 et Etape 2 :

![La taille des images Docker](screenshots/preuve_images_taille.png)

![Résultat du curl](screenshots/preuve_curl.png)


- Etape 3 : 


### Étape 4 – Première version (v1.0.0)

La première version livrable de l'application a été créée à l'aide du tag Git `v1.0.0`, puis poussée sur GitHub avec `git push origin v1.0.0`. Le pipeline CD a automatiquement construit et publié l'image Docker dans GitHub Container Registry (GHCR).

**Image publiée :**
- Package : `ghcr.io/grekszadalma/vincitasks`
- Tag de version : `1.0.0`
- Tag de commit : `sha-7e2b639`
- Digest : `sha256:cbf34bd7bb5215c065ee1ba544fe3abbab1b95c2f6adca3c5d495258ea20ef99`


**Différence entre un tag et un digest :**

Un tag est une référence lisible et modifiable qui permet d'identifier une version d'une image Docker, par exemple `1.0.0`. Un digest est une empreinte cryptographique SHA-256 immuable qui identifie précisément le contenu de l'image et garantit son intégrité.

Dans le projet, j'ai ajouté le champ priority aux tâches. C'est une nouvelle fonctionnalité qui ne casse pas les fonctionnalités existantes (donc type d'incrément mineur).

Donc :
- Ancienne version : v1.0.0
- Nouvelle version : v1.1.0
- Type d'incrément : MINOR.

### Étape 5


![Créer l'environment recette](screenshots/environment_recette.png)
![Créer l'environment production partie 1](screenshots/environment_production1.png)
![Créer l'environment production partie 2](screenshots/environment_production2.png)

### Étape 7 


![Approbation en attente](screenshots/approbation_attente.png)
![Le résumé du déploiement](screenshots/deployment_summary.png)


### Étape 8

C'est un incrément mineur car c'est une nouvelle fonctionnalité compatible.

### Étape 10
Rollback a été déclenché à 10h45. Il a terminé à 10h47.

- Deux idées pour réduire le temps de restauration:

1. Rollback automatique si le test de fumée échoue après un déploiement. Aujourd'hui, le temps se perd dans la détection, la décision et l'approbation. Si le test de fumée tourne juste après le déploiement de la 1.1.0 et déclenche le retour à la 1.0.0 dès qu'il échoue, la personne n'intervient plus que pour valider l'incident. Cela supprime une bonne partie de l'attente.
2. Préparer la cible et réduire les erreurs de saisie. Remplacer le champ libre version par une liste déroulante des versions valides évite les fautes de frappe, qui obligent à relancer le workflow. Ajouter un runbook qui indique la version de secours et les personnes à solliciter pour l'approbation évite de chercher la procédure sous pression. Vous pouvez aussi garder l'image de la 1.0.0 déjà présente sur le serveur pour gagner le temps du téléchargement.



## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)




### Étape 2

1. Révoquer ou désactiver les clés exposées chez le fournisseur sans attendre, au
plus tard sous 24 h comme le demande la PSSI, puis créer de nouvelles clés avec
seulement les droits nécessaires. Supprimer le texte du dépôt ne désactive pas
une clé.
2. Prévenir le propriétaire du service, l'équipe et le responsable sécurité avec un
canal adapté, sans recopier la valeur du secret dans un message ou dans le rapport.
3. Regarder les journaux du fournisseur, les connexions et les opérations effectuées
depuis l'exposition pour chercher une utilisation anormale. En cas de doute,
suivre la procédure d'incident de l'équipe.
4. Mettre les nouvelles valeurs dans un gestionnaire de secrets, supprimer les valeurs
du code courant et relancer les controles. Vérifier aussi les copies et les accès.
5. Si nécessaire, organiser la réécriture de l'historique avec l'équipe : elle réduit
la présence des valeurs dans le dépôt, mais oblige les collaborateurs à se
resynchroniser et ne nettoie pas automatiquement les clones, forks ou caches.
Elle ne remplace jamais la révocation de la clé exposée.

### Étape 3

Voir le code

### Étape 4

![Github token error](screenshots/github_token_error.png)
![La pipeline secret échoue](screenshots/secret_pipeline_echoue.png)


## TP 3B – Pipeline de sécurité

### Étape 7 – Compléter security.yml

Le workflow `security.yml` a été complété avec quatre déclencheurs :
- Push sur la branche `main`.
- Pull Request vers `main`.
- Exécution planifiée chaque lundi à 6 h UTC (`0 6 * * 1`).
- Déclenchement manuel avec `workflow_dispatch`.

Cinq jobs indépendants sont exécutés en parallèle :

| Job | Outil | Rôle | Bloquant |
|---|---|---|---|
| secrets | Gitleaks | Détection des secrets exposés dans le dépôt. | Oui |
| sast | Semgrep | Analyse statique du code Python avec les règles `p/python` et `p/owasp-top-ten`. Export des résultats au format SARIF. | Non |
| bandit | Bandit | Détection des mauvaises pratiques de sécurité dans les fichiers Python (`app/` et `wsgi.py`). | Oui |
| sca | pip-audit et Trivy | Recherche des vulnérabilités dans les dépendances Python et le système de fichiers. | Oui |
| image | Trivy | Construction et analyse de l'image Docker, puis génération d'un SBOM au format CycloneDX. | Oui |

Les analyses Trivy ciblent les vulnérabilités de sévérité HIGH et CRITICAL non corrigées (`ignore-unfixed: true`).

Le rapport SARIF généré par Semgrep est envoyé à GitHub Code Scanning. Le SBOM CycloneDX est archivé comme artifact GitHub pendant 90 jours.

Les permissions ont été limitées au niveau de chaque job selon le principe du moindre privilège.

### Étape 8 – Rendre les contrôles obligatoires

Les status checks suivants ont été ajoutés aux contrôles obligatoires de la branche `main` :
- `secrets`
- `bandit`
- `sca`
- `image`

Le job Semgrep n'est pas obligatoire, car il est configuré comme non bloquant.

Après exécution du workflow sur le code actuel, les résultats des différents outils ont été consultés dans GitHub Actions. Les alertes Semgrep sont également accessibles dans **Security → Code scanning**.

#### Résultats des analyses


| Outil | Règle / CVE détectée | Fichier / composant concerné | Sévérité |
|---|---|---|---|
| Gitleaks | Aucune fuite de secret détectée | 1 commit analysé | — |
| Semgrep | 20 findings détectés (20 blocking) – règles à détailler dans Code Scanning | 28 fichiers analysés |  |
| Bandit | B104 – hardcoded_bind_all_interfaces | `wsgi.py:6` | Medium |
| Bandit | B608 – hardcoded_sql_expressions | `app/routes.py:80` | Medium |
| Bandit | B506 – yaml_load | `app/routes.py:88` | Medium |
| pip-audit | Analyse non exécutée / résultat indisponible | — | — |
| Trivy filesystem | Analyse non exécutée : action Trivy introuvable | — | — |
| Trivy image | Analyse non exécutée : action Trivy introuvable | — | — |


#### Conclusion

Cette pipeline permet d'intégrer plusieurs contrôles de sécurité directement dans le processus CI/CD. Elle détecte les secrets exposés, les problèmes de sécurité dans le code source, les dépendances vulnérables et les vulnérabilités présentes dans l'image Docker.

Les contrôles bloquants empêchent la validation d'une modification lorsque des problèmes dépassant les seuils définis sont détectés. Le rapport SARIF et le SBOM permettent également de conserver une trace des analyses effectuées.

- Etape 9:

![Tests non passés](screenshots/preuve_3C_etape9_tests_echoues.png)
![Tests passés](screenshots/preuve_3C_etape9_tests_passes.png)


- Etape 12 :

## Annexe A – Matrice de conformité

| Règle | Exigence | État actuel | Éléments mis en place / preuves | Actions restantes |
|---|---|---|---|---|
| R1 | Aucun secret (mot de passe, clé, token, certificat privé) dans le code source ou l'historique Git. Tout secret exposé doit être révoqué sous 24 h. | Partiel | Gitleaks est intégré à la CI avec un historique Git complet (`fetch-depth: 0`). Trivy permet également de rechercher des secrets dans l'image. Les paramètres sensibles ont été déplacés vers des variables d'environnement. | Vérifier la procédure de révocation sous 24 h et utiliser GitHub Secrets ou un gestionnaire de secrets pour les valeurs sensibles. |
| R2 | Toute modification destinée à la production doit être revue par une personne différente de l'auteur, avec une approbation traçable avant le déploiement. | Non couvert | Aucun mécanisme d'approbation obligatoire avant déploiement n'a été confirmé. | Protéger la branche principale, imposer une approbation de Pull Request par une autre personne et conditionner le déploiement à cette approbation. |
| R3 | Aucune vulnérabilité élevée ou critique disposant d'un correctif disponible ne doit être présente dans un composant en production. | Partiel | `pip-audit` contrôle les dépendances Python. Dependabot signale les mises à jour disponibles. Trivy analyse les images conteneur. | Vérifier que les vulnérabilités High et Critical avec correctif bloquent effectivement la pipeline, et corriger les vulnérabilités détectées avant publication. |
| R4 | Une analyse automatisée de sécurité du code source doit être exécutée à chaque modification ; les résultats de sévérité moyenne ou supérieure doivent bloquer la livraison. | Partiel | Semgrep et Bandit sont intégrés aux contrôles de sécurité de la CI. | Configurer explicitement l'échec de la pipeline dès qu'une vulnérabilité de sévérité Medium ou supérieure est détectée. Vérifier le déclenchement sur chaque Pull Request et chaque push concerné. |
| R5 | Les conteneurs doivent utiliser une image de base minimale et maintenue, fonctionner sans privilèges root et être analysés avant publication. | Partiel | Le Dockerfile utilise une construction multi-stage et l'application s'exécute avec un utilisateur non-root (UID 10001). Trivy analyse l'image. | Confirmer que l'image de base est minimale et régulièrement maintenue. Rendre bloquant l'échec du scan en cas de vulnérabilité dépassant le seuil défini. |
| R6 | Un SBOM doit être généré et conservé pour chaque version publiée. | Partiel | Trivy peut générer un SBOM à partir de l'image conteneur. | Générer automatiquement un SBOM pour chaque version publiée et l'archiver comme artefact associé à cette version. |
| R7 | Les comptes de service et les pipelines doivent respecter le principe du moindre privilège ; les secrets doivent être stockés dans un coffre-fort ou un gestionnaire dédié. | Partiel | Des permissions restrictives (`permissions: {}`) ont été ajoutées au niveau des workflows. Les paramètres de configuration sensibles sont lus depuis des variables d'environnement. | Définir les permissions minimales nécessaires pour chaque job. Stocker les secrets dans GitHub Secrets ou un gestionnaire dédié (par exemple Vault) et éviter leur exposition dans les logs. |
| R8 | Toute exception doit être justifiée, validée par le RSSI et limitée à 30 jours maximum. | Partiel | Un fichier `.trivyignore` illustre le mécanisme d'exception avec une justification et une date d'expiration. `.gitleaksignore` peut également documenter des empreintes de secrets révoqués. | Faire valider chaque exception réelle par le RSSI, conserver une preuve de cette validation et contrôler systématiquement que l'exception expire sous 30 jours. L'approbation fictive utilisée pour l'exercice ne constitue pas une validation réelle. |
| R9 | Un test DAST doit être exécuté en environnement de recette avant la mise en production. | Non couvert | Les tests Pytest vérifient le comportement de l'application, mais ne constituent pas un test DAST. | Ajouter un scan DAST, par exemple avec OWASP ZAP, sur une instance de recette avant le déploiement en production. |
| R10 | Les logs de pipeline et les éléments de preuve doivent être conservés pendant au moins 90 jours. | Non couvert | GitHub Actions fournit des logs d'exécution, mais leur durée de conservation effective et l'archivage des preuves n'ont pas été vérifiés. | Vérifier ou configurer une rétention d'au moins 90 jours et archiver les rapports de sécurité, SBOM et autres preuves comme artefacts. |


Cette évaluation décrit l'état des contrôles identifiés dans le projet
au moment de l'audit. Une règle classée « partiel » nécessite encore
les actions indiquées pour être considérée comme pleinement conforme.


## Jour 4 – DAST, non-régression, performance du pipeline
