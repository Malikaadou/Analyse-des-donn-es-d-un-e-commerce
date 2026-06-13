-- ============================================================
-- MODULE 7 : FONCTIONS DE FENETRE (Window Functions) – Niveau Avancé
-- ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, SUM cumulé, etc.
-- ============================================================
-- Les window functions calculent une valeur pour chaque ligne
-- EN TENANT COMPTE des autres lignes d'un "groupe" (la fenêtre),
-- SANS réduire le nombre de lignes (contrairement à GROUP BY).
-- Syntaxe : FONCTION() OVER (PARTITION BY ... ORDER BY ...)
-- ============================================================


-- -------------------------------------------------------
-- 7.1 ROW_NUMBER – Numéroter les lignes
-- -------------------------------------------------------

-- Numéroter tous les produits par ordre de prix décroissant
SELECT
    ROW_NUMBER() OVER (ORDER BY prix_unitaire DESC) AS rang,
    nom_produit,
    prix_unitaire
FROM produit;

-- Numéroter les produits PAR CATEGORIE par ordre de prix décroissant
SELECT
    id_categorie,
    nom_produit,
    prix_unitaire,
    ROW_NUMBER() OVER (
        PARTITION BY id_categorie
        ORDER BY prix_unitaire DESC
    ) AS rang_dans_categorie
FROM produit;


-- -------------------------------------------------------
-- 7.2 RANK et DENSE_RANK – Classer avec gestion des ex-aequo
-- -------------------------------------------------------
-- RANK       : 1, 2, 2, 4  (saute le rang 3 après un ex-aequo)
-- DENSE_RANK : 1, 2, 2, 3  (ne saute pas de rang)

SELECT
    nom_produit,
    prix_unitaire,
    RANK()       OVER (ORDER BY prix_unitaire DESC) AS rank_prix,
    DENSE_RANK() OVER (ORDER BY prix_unitaire DESC) AS dense_rank_prix
FROM produit;


-- -------------------------------------------------------
-- 7.3 Cas concret : top 1 produit le plus cher par catégorie
-- -------------------------------------------------------
WITH classement AS (
    SELECT
        p.nom_produit,
        c.nom_categorie,
        p.prix_unitaire,
        RANK() OVER (
            PARTITION BY p.id_categorie
            ORDER BY p.prix_unitaire DESC
        ) AS rang
    FROM produit p
    JOIN categorie c ON p.id_categorie = c.id_categorie
)
SELECT nom_categorie, nom_produit, prix_unitaire
FROM classement
WHERE rang = 1;


-- -------------------------------------------------------
-- 7.4 SUM cumulé et moyennes glissantes
-- -------------------------------------------------------

-- CA cumulé par date de commande (somme cumulative)
WITH ca_jour AS (
    SELECT
        co.date_commande,
        SUM(lc.quantite * lc.prix_vente) AS ca_du_jour
    FROM commande co
    JOIN ligne_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut != 'annulée'
    GROUP BY co.date_commande
)
SELECT
    date_commande,
    ca_du_jour,
    SUM(ca_du_jour) OVER (
        ORDER BY date_commande
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS ca_cumule
FROM ca_jour
ORDER BY date_commande;

-- Pourcentage du CA par rapport au total (chaque commande)
SELECT
    id_commande,
    SUM(quantite * prix_vente)  AS total_commande,
    ROUND(
        100.0 * SUM(quantite * prix_vente)
            / SUM(SUM(quantite * prix_vente)) OVER (),
        2
    ) AS pct_ca_total
FROM ligne_commande
GROUP BY id_commande
ORDER BY total_commande DESC;


-- -------------------------------------------------------
-- 7.5 LAG et LEAD – Accéder à la ligne précédente/suivante
-- -------------------------------------------------------

-- Pour chaque commande d'un client, voir la commande précédente
SELECT
    co.id_client,
    co.id_commande,
    co.date_commande,
    LAG(co.date_commande)  OVER (
        PARTITION BY co.id_client
        ORDER BY co.date_commande
    ) AS commande_precedente,
    LEAD(co.date_commande) OVER (
        PARTITION BY co.id_client
        ORDER BY co.date_commande
    ) AS commande_suivante
FROM commande co
ORDER BY co.id_client, co.date_commande;

-- Nombre de jours entre deux commandes du même client
SELECT
    co.id_client,
    co.date_commande,
    LAG(co.date_commande) OVER (
        PARTITION BY co.id_client
        ORDER BY co.date_commande
    ) AS commande_precedente,
    co.date_commande - LAG(co.date_commande) OVER (
        PARTITION BY co.id_client
        ORDER BY co.date_commande
    ) AS jours_entre_commandes
FROM commande co
ORDER BY co.id_client, co.date_commande;


-- -------------------------------------------------------
-- 7.6 NTILE – Diviser en groupes égaux (quartiles, déciles…)
-- -------------------------------------------------------

-- Classer les clients en 4 groupes selon leur CA (quartiles)
WITH ca_client AS (
    SELECT
        co.id_client,
        SUM(lc.quantite * lc.prix_vente) AS ca_total
    FROM commande co
    JOIN ligne_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut != 'annulée'
    GROUP BY co.id_client
)
SELECT
    cl.nom,
    cl.prenom,
    ROUND(ca.ca_total, 2) AS ca_total,
    NTILE(4) OVER (ORDER BY ca.ca_total DESC) AS quartile
FROM ca_client ca
JOIN client cl ON ca.id_client = cl.id_client
ORDER BY ca.ca_total DESC;


-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   OVER ()                         → définit la fenêtre
--   PARTITION BY col                → diviser la fenêtre par groupe
--   ORDER BY col OVER (...)         → ordre dans la fenêtre
--   ROW_NUMBER()                    → numéro de ligne unique
--   RANK()                          → rang avec saut en cas d'ex-aequo
--   DENSE_RANK()                    → rang sans saut
--   SUM() OVER (ORDER BY ...)       → somme cumulative
--   SUM() OVER ()                   → total global (pour les %)
--   LAG(col) / LEAD(col)            → valeur de la ligne précédente/suivante
--   NTILE(n)                        → découper en n groupes égaux
--   ROWS BETWEEN ... AND ...        → définir la plage de lignes
-- ============================================================
