-- ============================================================
-- MODULE 8 : ANALYSES E-COMMERCE AVANCEES (Niveau Expert)
-- KPIs et métriques métier réels utilisés dans le e-commerce
-- ============================================================


-- -------------------------------------------------------
-- 8.1 KPI GLOBAL – Tableau de bord résumé
-- -------------------------------------------------------
SELECT
    COUNT(DISTINCT cl.id_client)                                       AS nb_clients_total,
    COUNT(DISTINCT co.id_commande)
        FILTER (WHERE co.statut != 'annulée')                          AS nb_commandes_valides,
    ROUND(SUM(lc.quantite * lc.prix_vente), 2)                         AS ca_total,
    ROUND(AVG(totaux.total), 2)                                        AS panier_moyen,
    ROUND(
        100.0 * COUNT(CASE WHEN co.statut = 'annulée' THEN 1 END)
            / COUNT(*),
        1
    )                                                                  AS taux_annulation_pct
FROM client cl
LEFT JOIN commande       co  ON cl.id_client   = co.id_client
LEFT JOIN ligne_commande lc  ON co.id_commande = lc.id_commande
LEFT JOIN (
    SELECT id_commande, SUM(quantite * prix_vente) AS total
    FROM ligne_commande
    GROUP BY id_commande
) AS totaux ON co.id_commande = totaux.id_commande;


-- -------------------------------------------------------
-- 8.2 CA PAR MOIS – Évolution temporelle
-- -------------------------------------------------------
SELECT
    TO_CHAR(co.date_commande, 'YYYY-MM')        AS mois,
    COUNT(DISTINCT co.id_commande)              AS nb_commandes,
    SUM(lc.quantite * lc.prix_vente)            AS ca_mensuel,
    ROUND(AVG(totaux.total), 2)                 AS panier_moyen_mensuel
FROM commande co
JOIN ligne_commande lc ON co.id_commande = lc.id_commande
JOIN (
    SELECT id_commande, SUM(quantite * prix_vente) AS total
    FROM ligne_commande GROUP BY id_commande
) AS totaux ON co.id_commande = totaux.id_commande
WHERE co.statut != 'annulée'
GROUP BY TO_CHAR(co.date_commande, 'YYYY-MM')
ORDER BY mois;


-- -------------------------------------------------------
-- 8.3 ANALYSE RFM (Récence, Fréquence, Montant)
-- Segmenter les clients selon leur comportement d'achat
-- -------------------------------------------------------
WITH rfm_base AS (
    SELECT
        co.id_client,
        MAX(co.date_commande)                            AS derniere_commande,
        COUNT(DISTINCT co.id_commande)                   AS frequence,
        SUM(lc.quantite * lc.prix_vente)                 AS montant_total,
        -- Récence : nombre de jours depuis la dernière commande
        CURRENT_DATE - MAX(co.date_commande)             AS jours_depuis_achat
    FROM commande co
    JOIN ligne_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut != 'annulée'
    GROUP BY co.id_client
),
rfm_scores AS (
    SELECT
        id_client,
        jours_depuis_achat,
        frequence,
        ROUND(montant_total, 2) AS montant_total,
        -- Scores de 1 (mauvais) à 3 (excellent)
        CASE
            WHEN jours_depuis_achat <= 60  THEN 3
            WHEN jours_depuis_achat <= 120 THEN 2
            ELSE                                1
        END AS score_recence,
        CASE
            WHEN frequence >= 3 THEN 3
            WHEN frequence = 2  THEN 2
            ELSE                     1
        END AS score_frequence,
        CASE
            WHEN montant_total > 500  THEN 3
            WHEN montant_total > 200  THEN 2
            ELSE                           1
        END AS score_montant
    FROM rfm_base
)
SELECT
    cl.nom,
    cl.prenom,
    s.jours_depuis_achat,
    s.frequence,
    s.montant_total,
    s.score_recence + s.score_frequence + s.score_montant AS score_rfm_total,
    CASE
        WHEN s.score_recence + s.score_frequence + s.score_montant >= 8 THEN 'Champion'
        WHEN s.score_recence + s.score_frequence + s.score_montant >= 6 THEN 'Fidèle'
        WHEN s.score_recence + s.score_frequence + s.score_montant >= 4 THEN 'Potentiel'
        ELSE                                                                  'À risque'
    END AS segment
FROM rfm_scores s
JOIN client cl ON s.id_client = cl.id_client
ORDER BY score_rfm_total DESC;


-- -------------------------------------------------------
-- 8.4 PRODUITS FREQUEMMENT ACHETES ENSEMBLE (Market Basket)
-- Paires de produits qui apparaissent dans la même commande
-- -------------------------------------------------------
SELECT
    p1.nom_produit AS produit_1,
    p2.nom_produit AS produit_2,
    COUNT(*)       AS nb_fois_ensemble
FROM ligne_commande lc1
JOIN ligne_commande lc2
    ON lc1.id_commande = lc2.id_commande
    AND lc1.id_produit < lc2.id_produit   -- évite les doublons et l'auto-comparaison
JOIN produit p1 ON lc1.id_produit = p1.id_produit
JOIN produit p2 ON lc2.id_produit = p2.id_produit
GROUP BY p1.nom_produit, p2.nom_produit
ORDER BY nb_fois_ensemble DESC
LIMIT 10;


-- -------------------------------------------------------
-- 8.5 TAUX DE REACHAT – Clients ayant commandé plusieurs fois
-- -------------------------------------------------------
WITH commandes_par_client AS (
    SELECT id_client, COUNT(*) AS nb_commandes
    FROM commande
    WHERE statut != 'annulée'
    GROUP BY id_client
)
SELECT
    COUNT(*) FILTER (WHERE nb_commandes > 1) AS clients_fideles,
    COUNT(*)                                  AS clients_total,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE nb_commandes > 1) / COUNT(*),
        1
    ) AS taux_reachat_pct
FROM commandes_par_client;


-- -------------------------------------------------------
-- 8.6 ANALYSE DES VENTES PAR CATEGORIE ET PAR MOIS (pivot)
-- -------------------------------------------------------
SELECT
    TO_CHAR(co.date_commande, 'YYYY-MM') AS mois,
    SUM(CASE WHEN cat.nom_categorie = 'Électronique'   THEN lc.quantite * lc.prix_vente ELSE 0 END) AS electronique,
    SUM(CASE WHEN cat.nom_categorie = 'Vêtements'      THEN lc.quantite * lc.prix_vente ELSE 0 END) AS vetements,
    SUM(CASE WHEN cat.nom_categorie = 'Maison & Jardin' THEN lc.quantite * lc.prix_vente ELSE 0 END) AS maison_jardin,
    SUM(CASE WHEN cat.nom_categorie = 'Sport & Loisirs' THEN lc.quantite * lc.prix_vente ELSE 0 END) AS sport_loisirs,
    SUM(CASE WHEN cat.nom_categorie = 'Beauté & Santé' THEN lc.quantite * lc.prix_vente ELSE 0 END) AS beaute_sante,
    SUM(lc.quantite * lc.prix_vente)                                                                  AS total
FROM commande co
JOIN ligne_commande lc ON co.id_commande = lc.id_commande
JOIN produit        p  ON lc.id_produit  = p.id_produit
JOIN categorie     cat ON p.id_categorie = cat.id_categorie
WHERE co.statut != 'annulée'
GROUP BY TO_CHAR(co.date_commande, 'YYYY-MM')
ORDER BY mois;


-- -------------------------------------------------------
-- 8.7 STOCK EN ALERTE – Produits à réapprovisionner
-- -------------------------------------------------------
WITH ventes_30j AS (
    SELECT
        lc.id_produit,
        SUM(lc.quantite) AS vendus_30j
    FROM ligne_commande lc
    JOIN commande co ON lc.id_commande = co.id_commande
    WHERE co.date_commande >= CURRENT_DATE - INTERVAL '30 days'
      AND co.statut != 'annulée'
    GROUP BY lc.id_produit
)
SELECT
    p.nom_produit,
    p.stock             AS stock_actuel,
    COALESCE(v.vendus_30j, 0) AS vendus_30_derniers_jours,
    CASE
        WHEN p.stock = 0                          THEN 'RUPTURE'
        WHEN p.stock < COALESCE(v.vendus_30j, 0) THEN 'CRITIQUE'
        WHEN p.stock < COALESCE(v.vendus_30j, 0) * 2 THEN 'FAIBLE'
        ELSE                                           'OK'
    END AS alerte_stock
FROM produit p
LEFT JOIN ventes_30j v ON p.id_produit = v.id_produit
ORDER BY
    CASE
        WHEN p.stock = 0 THEN 0
        WHEN p.stock < COALESCE(v.vendus_30j, 0) THEN 1
        ELSE 2
    END,
    p.stock;


-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   KPI (Key Performance Indicator) : métriques business clés
--   Analyse RFM : segmentation client Récence/Fréquence/Montant
--   Market Basket Analysis : produits achetés ensemble
--   Taux de réachat : fidélité client
--   FILTER (WHERE ...) : agrégation conditionnelle (PostgreSQL)
--   Pivot avec CASE WHEN : tableau croisé
--   INTERVAL '30 days' : calcul de période
--   TO_CHAR(date, 'YYYY-MM') : formater une date en texte
-- ============================================================
