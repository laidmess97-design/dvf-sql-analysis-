-- Requêtes avancées sur DVF Paris 2025 : CTE (WITH)
-- Base : DuckDB, vue ventes_simples (voir dvf_questions.sql)

-- 1. Mois dont le nombre de ventes dépasse la moyenne mensuelle
-- Idée : une CTE compte les ventes par mois, une 2e calcule la moyenne de ces comptes,
--        puis un CROSS JOIN (la moyenne n'a qu'une ligne) permet de comparer.
WITH ventes_par_mois AS (
    SELECT DATE_TRUNC('month', date_mutation) AS mois,
           COUNT(*) AS nb_ventes
    FROM ventes_simples
    GROUP BY mois
),
moyenne AS (
    SELECT AVG(nb_ventes) AS moyenne_mensuelle
    FROM ventes_par_mois
)
SELECT mois, nb_ventes
FROM ventes_par_mois
CROSS JOIN moyenne
WHERE nb_ventes > moyenne_mensuelle
ORDER BY nb_ventes DESC;
-- Résultat : 6 mois dépassent la moyenne de 2 457 ventes par mois.
-- Mars est en tête (3 621), puis juillet (3 454) et septembre (3 154). Août est absent.

-- 2. Les 5 arrondissements les plus chers (prix médian au m², appartements)
-- Idée : une CTE calcule la médiane par arrondissement, le SELECT final garde les 5 premiers.
WITH medianes AS (
    SELECT code_postal,
           ROUND(MEDIAN(valeur_fonciere / surface_reelle_bati)) AS prix_m2_median
    FROM ventes_simples
    WHERE type_local = 'Appartement'
    GROUP BY code_postal
)
SELECT *
FROM medianes
ORDER BY prix_m2_median DESC
LIMIT 5;
-- Résultat : le 6e (14 138 €/m²), le 7e (13 942), le 4e (12 800), le 1er (12 059) et le 8e (12 045).

-- 3. Écart entre moyenne et médiane par arrondissement
-- Idée : la CTE calcule médiane et moyenne ; le SELECT final affiche leur écart.
WITH stats AS (
    SELECT code_postal,
           ROUND(MEDIAN(valeur_fonciere / surface_reelle_bati)) AS prix_m2_median,
           ROUND(AVG(valeur_fonciere / surface_reelle_bati)) AS prix_m2_moyen
    FROM ventes_simples
    WHERE type_local = 'Appartement'
    GROUP BY code_postal
)
SELECT code_postal,
       prix_m2_median,
       prix_m2_moyen,
       prix_m2_moyen - prix_m2_median AS ecart
FROM stats
ORDER BY ecart DESC
LIMIT 5;
-- Résultat : l'écart est le plus grand dans le 6e (918 €), le 8e (878) et le 7e (864).
-- Hypothèse (non démontrée) : quelques ventes très chères tirent la moyenne vers le haut.
