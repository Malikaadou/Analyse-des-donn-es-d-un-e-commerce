-- ============================================================
-- MODULE 4 : AGREGATIONS ET GROUPEMENTS (Niveau Intermédiaire)
-- Commandes : COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
-- ============================================================


-- -------------------------------------------------------
-- 4.1 Fonctions d'agrégation simples
-- -------------------------------------------------------

-- Nombre total de clients
SELECT COUNT(*) AS nombre_clients FROM client;

-- Nombre de commandes par statut
SELECT COUNT(*) AS nb_commandes FROM commande WHERE statut = 'livrée';

-- Prix moyen des produits
SELECT AVG(prix_unitaire) AS prix_moyen FROM produit;

-- Produit le moins cher et le plus cher
SELECT MIN(prix_unitaire) AS prix_min,
       MAX(prix_unitaire) AS prix_max
FROM produit;

-- Valeur totale du stock
SELECT SUM(prix_unitaire * stock) AS valeur_stock_total
FROM produit;


-- -------------------------------------------------------
-- 4.2 GROUP BY – Regrouper par catégorie
-- -------------------------------------------------------

-- Nombre de produits par catégorie
SELECT id_categorie,
       COUNT(*) AS nb_produits
FROM produit
GROUP BY id_categorie;

-- Nombre de commandes par statut
SELECT statut,
       COUNT(*) AS nb_commandes
FROM commande
GROUP BY statut;

-- Nombre de clients par pays
SELECT pays,
       COUNT(*) AS nb_clients
FROM client
GROUP BY pays
ORDER BY nb_clients DESC;

-- Nombre de clients par ville (top 5)
SELECT ville,
       COUNT(*) AS nb_clients
FROM client
WHERE ville IS NOT NULL
GROUP BY ville
ORDER BY nb_clients DESC
LIMIT 5;

-- Chiffre d'affaires total par commande
SELECT id_commande,
       SUM(quantite * prix_vente) AS total_commande
FROM ligne_commande
GROUP BY id_commande
ORDER BY total_commande DESC;

-- Quantité totale vendue par produit
SELECT id_produit,
       SUM(quantite) AS quantite_vendue
FROM ligne_commande
GROUP BY id_produit
ORDER BY quantite_vendue DESC;


-- -------------------------------------------------------
-- 4.3 HAVING – Filtrer après un GROUP BY
-- (WHERE filtre AVANT le regroupement, HAVING filtre APRES)
-- -------------------------------------------------------

-- Catégories ayant plus de 2 produits
SELECT id_categorie,
       COUNT(*) AS nb_produits
FROM produit
GROUP BY id_categorie
HAVING COUNT(*) > 2;

-- Commandes dont le total dépasse 500 €
SELECT id_commande,
       SUM(quantite * prix_vente) AS total
FROM ligne_commande
GROUP BY id_commande
HAVING SUM(quantite * prix_vente) > 500
ORDER BY total DESC;

-- Produits vendus plus de 3 fois en cumulé
SELECT id_produit,
       SUM(quantite) AS total_vendu
FROM ligne_commande
GROUP BY id_produit
HAVING SUM(quantite) > 3;

-- Clients ayant passé plus d'une commande
SELECT id_client,
       COUNT(*) AS nb_commandes
FROM commande
GROUP BY id_client
HAVING COUNT(*) > 1
ORDER BY nb_commandes DESC;


-- -------------------------------------------------------
-- 4.4 Combinaison WHERE + GROUP BY + HAVING
-- -------------------------------------------------------

-- CA par mois sur les commandes livrées uniquement
SELECT
    EXTRACT(YEAR  FROM c.date_commande) AS annee,
    EXTRACT(MONTH FROM c.date_commande) AS mois,
    SUM(lc.quantite * lc.prix_vente)    AS ca_mensuel
FROM commande c
JOIN ligne_commande lc ON c.id_commande = lc.id_commande
WHERE c.statut = 'livrée'
GROUP BY annee, mois
ORDER BY annee, mois;

-- Mois avec un CA supérieur à 1000 €
SELECT
    EXTRACT(YEAR  FROM c.date_commande) AS annee,
    EXTRACT(MONTH FROM c.date_commande) AS mois,
    SUM(lc.quantite * lc.prix_vente)    AS ca_mensuel
FROM commande c
JOIN ligne_commande lc ON c.id_commande = lc.id_commande
WHERE c.statut = 'livrée'
GROUP BY annee, mois
HAVING SUM(lc.quantite * lc.prix_vente) > 1000
ORDER BY ca_mensuel DESC;


-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   COUNT(*)          → nombre de lignes
--   SUM(col)          → somme
--   AVG(col)          → moyenne
--   MIN(col)          → valeur minimale
--   MAX(col)          → valeur maximale
--   GROUP BY col      → regrouper les lignes par valeur
--   HAVING condition  → filtrer les groupes (≠ WHERE)
--   EXTRACT(YEAR FROM date) → extraire l'année d'une date
--
-- REGLE : SELECT ne peut contenir que des colonnes
--   présentes dans GROUP BY, ou dans une fonction d'agrégation
-- ============================================================
