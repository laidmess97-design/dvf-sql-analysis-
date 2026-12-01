#dvf-sql-analysis

Analyse SQL des ventes immobilières à Paris en 2025, à partir des données publiques DVF (Demandes de valeurs foncières), avec DuckDB.

Objectif

Répondre à 10 questions sur le marché immobilier parisien (volume, prix au m², écarts entre arrondissements, évolution dans l'année) avec du SQL, en documentant chaque choix de nettoyage.

Données
Source : data.gouv.fr, « Demandes de valeurs foncières géolocalisées », fichier full-2025.csv.gz (France entière).
Filtre : département 75 (Paris).
Période couverte : du 2025-01-02 au 2025-12-31.
Les données ne sont pas incluses dans ce dépôt : le fichier est trop volumineux et il appartient à data.gouv.fr. Téléchargez-le vous-même.
Outils

DuckDB, DBeaver (éditeur SQL).

Reproduire l'analyse
Téléchargez full-2025.csv.gz depuis data.gouv.fr.
Ouvrez sql/dvf_questions.sql dans DBeaver (connexion DuckDB).
Remplacez chemin/vers/full-2025.csv.gz par le chemin de votre fichier.
Exécutez la partie « Préparation des données », puis les 10 questions.
Nettoyage des données
Étape	Résultat
Lignes pour Paris	86 190
Ventes distinctes	42 652
Ventes retenues pour l'analyse	29 479 (environ 69 %)

Une vente occupe souvent plusieurs lignes (environ 2 en moyenne, jusqu'à 481 pour une seule vente), avec le même prix répété. Compter les lignes compterait donc plusieurs fois la même vente.

Deux vues SQL appliquent les règles suivantes :

ventes : ventes classiques (nature_mutation = 'Vente'), appartements et maisons uniquement, surface d'au moins 9 m², prix d'au moins 10 000 €. Ces seuils écartent les ventes à 1 € (prix symboliques ou erreurs de saisie) et les surfaces minuscules.
ventes_simples : ventes qui contiennent un seul logement ou local principal. Les dépendances (caves, parkings) sont tolérées, pour ne pas perdre les appartements vendus avec leur cave.

Les 29 479 ventes retenues se répartissent en 29 326 appartements et 153 maisons.

Résultats principaux
Ventes par mois (Q1) : mars est le mois le plus actif (3 621 ventes), août le plus calme (1 296).
Prix au m² par arrondissement (Q2) : le 6e est le plus cher (15 056 €/m²), le 7e (14 806 €) et le 4e (13 316 €) suivent. Les moins chers sont le 19e (8 151 €), le 20e (8 267 €) et le 13e (8 742 €), soit 6 905 €/m² d'écart entre le 6e et le 19e.
Appartements et maisons (Q3) : prix moyen de 566 745 € pour 29 326 appartements, et de 2 365 807 € pour 153 maisons. Les maisons sont trop peu nombreuses pour que leur moyenne soit fiable.
Ventes par arrondissement (Q4) : les 20 arrondissements dépassent 200 ventes. Le 15e est en tête (3 152), puis le 18e (2 994) et le 17e (2 485). Le 1er en compte le moins (263).
Nombre de pièces (Q5) : le prix au m² baisse de 1 à 2 pièces (10 054 à 9 799 €), puis monte jusqu'à 12 599 € pour 6 pièces.
Ventes les plus chères (Q6) : de 10,1 à 44 millions d'euros. Six sont dans le 7e, trois dans le 16e, une dans le 6e.
Moyenne et ventes chères (Q7) : 9 119 ventes sur 29 479 (environ 31 %) dépassent le prix moyen.
Arrondissements au-dessus de la moyenne (Q8) : 10 arrondissements dépassent le prix moyen au m² de Paris.
Médiane contre moyenne (Q9) : la médiane est plus basse que la moyenne dans 17 arrondissements sur 20. L'écart est de 918 € dans le 6e (14 138 € contre 15 056 €).
Évolution par trimestre (Q10) : le prix médian au m² est de 9 632 € aux 1er et 2e trimestres, 9 833 € au 3e et 9 757 € au 4e. On observe une relative stabilité en 2025.

Hypothèse (non démontrée) : quelques ventes très chères tirent la moyenne vers le haut dans les arrondissements les plus chers.

Limites
Les ventes qui contiennent plusieurs logements sont exclues. Au total, 29 479 ventes sur 42 652 sont conservées : le reste inclut aussi des ventes sans logement, des prix symboliques et des surfaces minuscules.
Quelques valeurs extrêmes restent dans l'analyse, par exemple un « appartement » de 1 469 m² vendu 44 M€ dans le 16e, et une maison à 113 718 €/m² dans le 7e. Une piste d'amélioration serait de plafonner la surface.
Seulement 153 maisons : leurs résultats sont peu fiables.
Une seule année de données : on décrit 2025 à Paris, sans en déduire une tendance du marché.
Structure du dépôt
sql/dvf_questions.sql : préparation des données et 10 questions avec leurs résultats.
sql/practice_problems.sql : 6 exercices SQL de pratique (LeetCode, niveau Easy).
