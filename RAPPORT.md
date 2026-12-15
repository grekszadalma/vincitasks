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

Avant : 3 s
Après : 
- Difficultés rencontrées :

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


### Étape 11 – Cache des dépendances pip

Comparaison du temps d'installation des dépendances :

| Exécution | Cache | Durée |
|---|---|---|
| Première exécution | Désactivé | 29 secondes |
| Deuxième exécution | Activé (création) | XX secondes |
| Troisième exécution | Activé (réutilisation) | XX secondes |

Le cache pip permet de réutiliser les dépendances téléchargées lors des exécutions précédentes. Cela réduit les téléchargements inutiles et peut accélérer le pipeline CI.




## Jour 2 – Build, versionnement et déploiement continu

## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)



## Jour 4 – DAST, non-régression, performance du pipeline
