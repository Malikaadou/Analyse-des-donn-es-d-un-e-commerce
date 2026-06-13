-- ============================================================
-- MODULE 6 : SOUS-REQUETES ET CTE (Niveau Avancé)
-- Sous-requêtes (subqueries) et Common Table Expressions (WITH)
-- ============================================================


-- -------------------------------------------------------
-- 6.1 Sous-requête dans WHERE
-- -------------------------------------------------------

-- Produits dont le prix est supérieur au prix moyen
SELECT nom_produit, prix_unitaire
FROM produit
WHERE prix_unitaire > (SELECT AVG(prix_unitaire) FROM produit)
ORDER BY prix_unitaire DESC;

-- Clients ayant passé au moins une commande
SELECT nom, prenom, email
FROM client
WHERE id_client IN (
    SELECT DISTINCT id_client FROM commande
);

-- Clients n'ayant jamais passé de commande
SELECT nom, prenom, email
FROM client
WHERE id_client NOT IN (
    SELECT DISTINCT id_client FROM commande WHERE id_client IS NOT NULL
);

-- Produits qui n'ont jamais été commandés
SELECT nom_produit, prix_unitaire
FROM produit
WHERE id_produit NOT IN (
    SELECT DISTINCT id_produit FROM ligne_commande
);


-- -------------------------------------------------------
-- 6.2 Sous-requête dans FROM (table dérivée)
-- -------------------------------------------------------

-- Panier moyen global (calculé à partir des totaux par commande)
SELECT AVG(total_commande) AS panier_moyen_global
FROM (
    SELECT id_commande,
           SUM(quantite * prix_vente) AS total_commande
    FROM ligne_commande
    GROUP BY id_commande
) AS totaux;

-- Catégories avec un prix moyen supérieur à 50 €
SELECT cat.nom_categorie, stats.prix_moyen
FROM categorie cat
JOIN (
    SELECT id_categorie,
           AVG(prix_unitaire) AS prix_moyen
    FROM produit
    GROUP BY id_categorie
) AS stats ON cat.id_categorie = stats.id_categorie
WHERE stats.prix_moyen > 50
ORDER BY stats.prix_moyen DESC;


-- -------------------------------------------------------
-- 6.3 Sous-requête corrélée (utilise la table externe)
-- -------------------------------------------------------

-- Pour chaque produit, afficher si son prix est au-dessus
-- de la moyenne de sa catégorie
SELECT
    p.nom_produit,
    p.prix_unitaire,
    ROUND((
        SELECT AVG(p2.prix_unitaire)
        FROM produit p2
        WHERE p2.id_categorie = p.id_categorie
    ), 2) AS prix_moyen_categorie,
    CASE
        WHEN p.prix_unitaire > (
            SELECT AVG(p2.prix_unitaire)
            FROM produit p2
            WHERE p2.id_categorie = p.id_categorie
        ) THEN 'Au-dessus de la moyenne'
        ELSE 'Sous la moyenne'
    END AS position
FROM produit p
ORDER BY p.id_categorie, p.prix_unitaire DESC;


-- -------------------------------------------------------
-- 6.4 CTE – Common Table Expression (WITH)
-- Plus lisible que les sous-requêtes imbriquées
-- -------------------------------------------------------

-- CTE simple : total de chaque commande
WITH totaux_commandes AS (
    SELECT
        id_commande,
        SUM(quantite * prix_vente) AS total
    FROM ligne_commande
    GROUP BY id_commande
)
SELECT
    co.id_commande,
    co.date_commande,
    co.statut,
    tc.total
FROM commande co
JOIN totaux_commandes tc ON co.id_commande = tc.id_commande
ORDER BY tc.total DESC;


-- CTE multiples enchaînées : analyse complète du CA par client
WITH
-- Étape 1 : CA par commande
ca_commande AS (
    SELECT
        id_commande,
        SUM(quantite * prix_vente) AS montant
    FROM ligne_commande
    GROUP BY id_commande
),
-- Étape 2 : CA total et nb commandes par client
ca_client AS (
    SELECT
        co.id_client,
        COUNT(*)         AS nb_commandes,
        SUM(cc.montant)  AS ca_total
    FROM commande co
    JOIN ca_commande cc ON co.id_commande = cc.id_commande
    WHERE co.statut != 'annulée'
    GROUP BY co.id_client
)
-- Requête finale : afficher avec le nom du client
SELECT
    cl.nom,
    cl.prenom,
    cac.nb_commandes,
    ROUND(cac.ca_total, 2)                     AS ca_total,
    ROUND(cac.ca_total / cac.nb_commandes, 2)  AS panier_moyen
FROM client cl
JOIN ca_client cac ON cl.id_client = cac.id_client
ORDER BY ca_total DESC;


-- -------------------------------------------------------
-- 6.5 CASE WHEN – Logique conditionnelle
-- -------------------------------------------------------

-- Classer les produits par gamme de prix
SELECT
    nom_produit,
    prix_unitaire,
    CASE
        WHEN prix_unitaire < 30             THEN 'Entrée de gamme'
        WHEN prix_unitaire BETWEEN 30 AND 100 THEN 'Milieu de gamme'
        WHEN prix_unitaire > 100            THEN 'Premium'
    END AS gamme
FROM produit
ORDER BY prix_unitaire;

-- Statut de stock (rupture, faible, normal)
SELECT
    nom_produit,
    stock,
    CASE
        WHEN stock = 0       THEN 'Rupture de stock'
        WHEN stock < 50      THEN 'Stock faible'
        WHEN stock < 200     THEN 'Stock normal'
        ELSE                      'Stock élevé'
    END AS etat_stock
FROM produit
ORDER BY stock;

-- Compter les commandes par statut sur une seule ligne (pivot)
SELECT
    COUNT(CASE WHEN statut = 'livrée'     THEN 1 END) AS livrees,
    COUNT(CASE WHEN statut = 'expédiée'  THEN 1 END) AS expediees,
    COUNT(CASE WHEN statut = 'en_attente' THEN 1 END) AS en_attente,
    COUNT(CASE WHEN statut = 'annulée'   THEN 1 END) AS annulees,
    COUNT(*)                                           AS total
FROM commande;


-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   Sous-requête dans WHERE   → filtrer avec une requête
--   IN / NOT IN               → tester l'appartenance à une liste
--   Sous-requête dans FROM    → table temporaire calculée
--   Sous-requête corrélée     → utilise des colonnes de la requête externe
--   WITH nom AS (...)         → CTE, alias de requête réutilisable
--   CASE WHEN ... THEN ... END → logique conditionnelle
--   ROUND(val, décimales)     → arrondir un nombre
-- ============================================================
