-- Analyse des ventes immobilières à Paris (DVF 2025)
-- Outil : DuckDB (via DBeaver)
-- Source : data.gouv.fr, « Demandes de valeurs foncières géolocalisées »,
--          fichier full-2025.csv.gz (France entière, filtré sur Paris)

-- ============================================================
-- 1. PRÉPARATION DES DONNÉES
-- ============================================================

-- Charger uniquement Paris (département 75)
-- À adapter : remplacer le chemin par celui de votre fichier
CREATE TABLE dvf AS
SELECT *
FROM read_csv_auto('chemin/vers/full-2025.csv.gz', sample_size = -1)
WHERE CAST(code_departement AS VARCHAR) = '75';

-- Vue 1 : ventes de logements, sans prix symboliques ni surfaces minuscules
CREATE VIEW ventes AS
SELECT *
FROM dvf
WHERE nature_mutation = 'Vente'
  AND type_local IN ('Appartement', 'Maison')
  AND surface_reelle_bati >= 9
  AND valeur_fonciere >= 10000;

-- Vue 2 : une seule ligne principale par vente
-- (limite : les ventes de plusieurs logements à la fois sont exclues)
CREATE VIEW ventes_simples AS
SELECT *
FROM ventes
WHERE id_mutation IN (
    SELECT id_mutation
    FROM dvf
    WHERE type_local IN ('Appartement', 'Maison',
                         'Local industriel. commercial ou assimilé')
    GROUP BY id_mutation
    HAVING COUNT(*) = 1
);

-- ============================================================
-- 2. LES 10 QUESTIONS
-- ============================================================
-- ============================================================
-- Analyse des ventes immobilières à Paris (DVF 2025)
-- Outil : DuckDB (via DBeaver)
-- Source : data.gouv.fr, « Demandes de valeurs foncières géolocalisées »,
--          fichier full-2025.csv.gz (France entière, filtré sur Paris)
-- ============================================================

-- ============================================================
-- 1. PRÉPARATION DES DONNÉES
-- ============================================================

-- Charger uniquement Paris (département 75).
-- À adapter : remplacer le chemin par celui de votre fichier.
CREATE TABLE dvf AS
SELECT *
FROM read_csv_auto('chemin/vers/full-2025.csv.gz', sample_size = -1)
WHERE CAST(code_departement AS VARCHAR) = '75';

-- Constats après exploration de la table brute :
--   86 190 lignes pour 42 652 ventes distinctes (une vente occupe souvent
--   plusieurs lignes : logement + cave + parking, avec le même prix répété).
--   Période : du 2025-01-02 au 2025-12-31.
--   Surfaces manquantes : 0,7 % des lignes. Les dépendances ont une surface de 0.
--   Types de bien : dépendances 48,1 %, appartements 44,8 %, locaux
--   industriels ou commerciaux 6,2 %, autre/vide 0,7 %, maisons 0,2 %.
--   Prix aberrants : des appartements vendus 1 € (prix symboliques ou erreurs).

-- Vue 1 : ventes de logements, sans prix symboliques ni surfaces minuscules.
CREATE VIEW ventes AS
SELECT *
FROM dvf
WHERE nature_mutation = 'Vente'
  AND type_local IN ('Appartement', 'Maison')
  AND surface_reelle_bati >= 9
  AND valeur_fonciere >= 10000;

-- Vue 2 : une seule ligne principale par vente.
-- Limite : les ventes de plusieurs logements à la fois sont exclues.
CREATE VIEW ventes_simples AS
SELECT *
FROM ventes
WHERE id_mutation IN (
    SELECT id_mutation
    FROM dvf
    WHERE type_local IN ('Appartement', 'Maison',
                         'Local industriel. commercial ou assimilé')
    GROUP BY id_mutation
    HAVING COUNT(*) = 1
);

-- Après nettoyage : 29 479 ventes dans ventes_simples
-- (sur 42 652 ventes au départ, soit environ 69 %).

-- ============================================================
-- 2. LES 10 QUESTIONS
-- ============================================================

-- ============================================================
-- Analyse des ventes immobilières à Paris (DVF 2025)
-- Outil : DuckDB (via DBeaver)
-- Source : data.gouv.fr, « Demandes de valeurs foncières géolocalisées »,
--          fichier full-2025.csv.gz (France entière, filtré sur Paris)
-- ============================================================

-- ============================================================
-- 1. PRÉPARATION DES DONNÉES
-- ============================================================

-- Charger uniquement Paris (département 75).
-- À adapter : remplacer le chemin par celui de votre fichier.
CREATE TABLE dvf AS
SELECT *
FROM read_csv_auto('chemin/vers/full-2025.csv.gz', sample_size = -1)
WHERE CAST(code_departement AS VARCHAR) = '75';

-- Constats après exploration de la table brute :
--   86 190 lignes pour 42 652 ventes distinctes (une vente occupe souvent
--   plusieurs lignes : logement + cave + parking, avec le même prix répété).
--   Période : du 2025-01-02 au 2025-12-31.
--   Surfaces manquantes : 0,7 % des lignes. Les dépendances ont une surface de 0.
--   Types de bien : dépendances 48,1 %, appartements 44,8 %, locaux
--   industriels ou commerciaux 6,2 %, autre/vide 0,7 %, maisons 0,2 %.
--   Prix aberrants : des appartements vendus 1 € (prix symboliques ou erreurs).

-- Vue 1 : ventes de logements, sans prix symboliques ni surfaces minuscules.
CREATE VIEW ventes AS
SELECT *
FROM dvf
WHERE nature_mutation = 'Vente'
  AND type_local IN ('Appartement', 'Maison')
  AND surface_reelle_bati >= 9
  AND valeur_fonciere >= 10000;

-- Vue 2 : une seule ligne principale par vente.
-- Limite : les ventes de plusieurs logements à la fois sont exclues.
CREATE VIEW ventes_simples AS
SELECT *
FROM ventes
WHERE id_mutation IN (
    SELECT id_mutation
    FROM dvf
    WHERE type_local IN ('Appartement', 'Maison',
                         'Local industriel. commercial ou assimilé')
    GROUP BY id_mutation
    HAVING COUNT(*) = 1
);

-- Après nettoyage : 29 479 ventes dans ventes_simples
-- (sur 42 652 ventes au départ, soit environ 69 %).

-- ============================================================
-- 2. LES 10 QUESTIONS
-- ============================================================

-- Q1. Combien de ventes par mois ?
SELECT DATE_TRUNC('month', date_mutation) AS mois,
       COUNT(*) AS nb_ventes
FROM ventes_simples
GROUP BY mois
ORDER BY mois;
-- Résultat : le mois le plus actif est mars (3 621 ventes), devant juillet
-- (3 454) et septembre (3 154). Le plus calme est août (1 296 ventes), suivi
-- d'avril (1 662). Mars compte près de 3 fois plus de ventes qu'août.
-- Total : 29 479 ventes de logements sur l'année.


-- Q2. Prix moyen au m² par arrondissement (appartements)
SELECT code_postal,
       ROUND(AVG(valeur_fonciere / surface_reelle_bati)) AS prix_m2_moyen,
       COUNT(*) AS nb_ventes
FROM ventes_simples
WHERE type_local = 'Appartement'
GROUP BY code_postal
ORDER BY prix_m2_moyen DESC;
-- Résultat : les plus chers sont le 6e (15 056 €/m²), le 7e (14 806 €/m²)
-- et le 4e (13 316 €/m²). Les moins chers sont le 19e (8 151 €/m²),
-- le 20e (8 267 €/m²) et le 13e (8 742 €/m²).
-- Écart entre le plus cher et le moins cher : 6 905 €/m², soit un prix
-- presque deux fois plus élevé dans le 6e que dans le 19e.


-- Q3. Appartements vs maisons : nombre de ventes et prix moyen
SELECT type_local,
       COUNT(*) AS nb_ventes,
       ROUND(AVG(valeur_fonciere)) AS prix_moyen
FROM ventes_simples
GROUP BY type_local;
-- Résultat : 29 326 ventes d'appartements (prix moyen : 566 745 €) et
-- 153 ventes de maisons (prix moyen : 2 365 807 €), soit environ 0,5 % des ventes.
-- Le prix moyen d'une maison est plus de 4 fois celui d'un appartement, mais
-- les maisons sont très peu nombreuses à Paris : ce chiffre est peu fiable
-- (quelques ventes très chères pèsent beaucoup).


-- Q4. Arrondissements avec au moins 200 ventes
SELECT code_postal, COUNT(*) AS nb_ventes
FROM ventes_simples
GROUP BY code_postal
HAVING COUNT(*) >= 200
ORDER BY nb_ventes DESC;
-- Résultat : les 20 arrondissements dépassent 200 ventes. Le 15e compte le
-- plus de ventes (3 152), devant le 18e (2 994) et le 17e (2 485).
-- Le 1er en compte le moins (263), ce qui rend sa moyenne moins fiable.


-- Q5. Prix moyen et prix au m² selon le nombre de pièces (appartements)
SELECT nombre_pieces_principales AS pieces,
       COUNT(*) AS nb_ventes,
       ROUND(AVG(valeur_fonciere)) AS prix_moyen,
       ROUND(AVG(valeur_fonciere / surface_reelle_bati)) AS prix_m2_moyen
FROM ventes_simples
WHERE type_local = 'Appartement'
  AND nombre_pieces_principales BETWEEN 1 AND 6
GROUP BY nombre_pieces_principales
ORDER BY pieces;
-- Résultat : le prix moyen monte avec la taille, de 229 494 € (1 pièce)
-- à 2 086 193 € (6 pièces). Le prix au m² baisse de 1 à 2 pièces
-- (10 054 € puis 9 799 €), puis monte jusqu'à 12 599 € pour 6 pièces.


-- Q6. Les 10 ventes les plus chères
SELECT date_mutation,
       code_postal,
       type_local,
       surface_reelle_bati,
       valeur_fonciere,
       ROUND(valeur_fonciere / surface_reelle_bati) AS prix_m2
FROM ventes_simples
ORDER BY valeur_fonciere DESC
LIMIT 10;
-- Résultat : la vente la plus chère est un appartement de 1 469 m² dans le 16e,
-- vendu 44 000 000 € le 20 mai (29 952 €/m²). Les 10 ventes vont de 10,1 à
-- 44 millions d'euros : 6 sont dans le 7e, 3 dans le 16e et 1 dans le 6e
-- (7 appartements et 3 maisons). Leur prix va de 26 298 à 113 718 €/m²,
-- bien au-dessus des 8 000 à 15 000 €/m² des arrondissements.
-- À vérifier : un « appartement » de 1 469 m² (peut-être un immeuble ou un
-- hôtel particulier enregistré comme un seul bien) et une maison à 113 718 €/m²
-- (277 m² vendus 31,5 M€). Ces ventes atypiques restent dans l'analyse.
-- Piste d'amélioration : plafonner la surface (par exemple 300 m²) pour
-- les exclure.


-- Q7. Combien de ventes dépassent le prix moyen ? (sous-requête)
SELECT COUNT(*) AS nb_ventes_au_dessus,
       (SELECT COUNT(*) FROM ventes_simples) AS nb_ventes_total
FROM ventes_simples
WHERE valeur_fonciere > (SELECT AVG(valeur_fonciere) FROM ventes_simples);
-- Résultat : 9 119 ventes sur 29 479 (environ 31 %) dépassent le prix moyen.
-- Quelques ventes très chères tirent la moyenne vers le haut.


-- Q8. Quels arrondissements dépassent le prix moyen au m² de Paris ?
-- (sous-requête + HAVING)
SELECT code_postal,
       ROUND(AVG(valeur_fonciere / surface_reelle_bati)) AS prix_m2_moyen,
       COUNT(*) AS nb_ventes
FROM ventes_simples
WHERE type_local = 'Appartement'
GROUP BY code_postal
HAVING AVG(valeur_fonciere / surface_reelle_bati) >
       (SELECT AVG(valeur_fonciere / surface_reelle_bati)
        FROM ventes_simples
        WHERE type_local = 'Appartement')
ORDER BY prix_m2_moyen DESC;
-- Résultat : 10 arrondissements dépassent la moyenne de Paris : le 6e, le 7e,
-- le 4e, le 8e, le 1er, le 3e, le 5e, le 16e, le 2e et le 9e.
-- Les plus chers : 6e (15 056 €/m²) et 7e (14 806 €/m²).
-- Parmi ces 10 arrondissements, le 16e compte le plus de ventes (2 451)
-- et le 1er le moins (263).


-- Q9. Prix médian au m² par arrondissement (appartements)
SELECT code_postal,
       ROUND(MEDIAN(valeur_fonciere / surface_reelle_bati)) AS prix_m2_median,
       ROUND(AVG(valeur_fonciere / surface_reelle_bati)) AS prix_m2_moyen,
       COUNT(*) AS nb_ventes
FROM ventes_simples
WHERE type_local = 'Appartement'
GROUP BY code_postal
ORDER BY prix_m2_median DESC;
-- Résultat : la médiane est plus basse que la moyenne dans 17 arrondissements
-- sur 20. L'écart est le plus grand dans les arrondissements chers : 6e
-- (14 138 contre 15 056 €/m², soit 918 € de moins), 8e (878 € de moins)
-- et 7e (864 € de moins). Dans les arrondissements moins chers (10e, 11e,
-- 12e, 14e, 17e, 20e), les deux valeurs sont proches (moins de 100 € d'écart).
-- Hypothèse : quelques ventes très chères tirent la moyenne vers le haut
-- dans les quartiers chers.
-- Avec la médiane, le 1er et le 8e (ainsi que le 2e et le 16e) échangent
-- leur place par rapport à la moyenne.


-- Q10. Évolution du prix médian au m² par trimestre (appartements)
SELECT DATE_TRUNC('quarter', date_mutation) AS trimestre,
       COUNT(*) AS nb_ventes,
       ROUND(MEDIAN(valeur_fonciere / surface_reelle_bati)) AS prix_m2_median
FROM ventes_simples
WHERE type_local = 'Appartement'
GROUP BY trimestre
ORDER BY trimestre;
-- Résultat : on observe un prix médian au m² stable en 2025 : 9 632 € aux
-- 1er et 2e trimestres, 9 833 € au 3e (+2,1 % par rapport au 1er), puis
-- 9 757 € au 4e (+1,3 % par rapport au 1er).
-- Nombre de ventes d'appartements : 7 667, 6 446, 7 862 et 7 351 (total :
-- 29 326). Le 2e trimestre est le plus calme, le 3e le plus actif.
-- Une seule année de données : on ne peut pas parler de tendance du marché.
