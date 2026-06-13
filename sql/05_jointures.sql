-- ============================================================
-- MODULE 5 : JOINTURES (Niveau Intermédiaire)
-- Relier plusieurs tables entre elles
-- Types : INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL JOIN
-- ============================================================


-- -------------------------------------------------------
-- 5.1 INNER JOIN – Lignes présentes dans LES DEUX tables
-- -------------------------------------------------------

-- Produits avec le nom de leur catégorie
SELECT p.nom_produit,
       p.prix_unitaire,
       c.nom_categorie
FROM produit p
INNER JOIN categorie c ON p.id_categorie = c.id_categorie;

-- Commandes avec les infos du client
SELECT co.id_commande,
       co.date_commande,
       co.statut,
       cl.nom,
       cl.prenom,
       cl.ville
FROM commande co
INNER JOIN client cl ON co.id_client = cl.id_client
ORDER BY co.date_commande DESC;

-- Lignes de commande avec le nom du produit
SELECT lc.id_commande,
       p.nom_produit,
       lc.quantite,
       lc.prix_vente,
       lc.quantite * lc.prix_vente AS sous_total
FROM ligne_commande lc
INNER JOIN produit p ON lc.id_produit = p.id_produit;


-- -------------------------------------------------------
-- 5.2 Jointures sur 3 tables ou plus
-- -------------------------------------------------------

-- Commandes complètes : client + produits commandés
SELECT
    cl.nom        AS client_nom,
    cl.prenom     AS client_prenom,
    co.id_commande,
    co.date_commande,
    p.nom_produit,
    lc.quantite,
    lc.prix_vente,
    lc.quantite * lc.prix_vente AS ligne_total
FROM commande co
INNER JOIN client       cl ON co.id_client    = cl.id_client
INNER JOIN ligne_commande lc ON co.id_commande  = lc.id_commande
INNER JOIN produit       p  ON lc.id_produit   = p.id_produit
ORDER BY co.date_commande, cl.nom;

-- Chiffre d'affaires par catégorie (avec nom de catégorie)
SELECT
    cat.nom_categorie,
    SUM(lc.quantite * lc.prix_vente) AS ca_total
FROM ligne_commande lc
INNER JOIN produit  p   ON lc.id_produit   = p.id_produit
INNER JOIN categorie cat ON p.id_categorie  = cat.id_categorie
GROUP BY cat.nom_categorie
ORDER BY ca_total DESC;


-- -------------------------------------------------------
-- 5.3 LEFT JOIN – Toutes les lignes de la table GAUCHE
--                 + correspondances de la table droite (ou NULL)
-- -------------------------------------------------------

-- Tous les clients, même ceux sans commande
SELECT
    cl.nom,
    cl.prenom,
    co.id_commande,
    co.date_commande
FROM client cl
LEFT JOIN commande co ON cl.id_client = co.id_client
ORDER BY cl.nom;

-- Clients qui n'ont JAMAIS commandé
SELECT cl.nom, cl.prenom, cl.email
FROM client cl
LEFT JOIN commande co ON cl.id_client = co.id_client
WHERE co.id_commande IS NULL;

-- Tous les produits, même ceux qui n'ont jamais été commandés
SELECT
    p.nom_produit,
    COALESCE(SUM(lc.quantite), 0) AS quantite_vendue
FROM produit p
LEFT JOIN ligne_commande lc ON p.id_produit = lc.id_produit
GROUP BY p.id_produit, p.nom_produit
ORDER BY quantite_vendue DESC;


-- -------------------------------------------------------
-- 5.4 Comparaison INNER JOIN vs LEFT JOIN
-- -------------------------------------------------------

-- INNER JOIN : uniquement les catégories qui ont des produits
SELECT cat.nom_categorie, COUNT(p.id_produit) AS nb_produits
FROM categorie cat
INNER JOIN produit p ON cat.id_categorie = p.id_categorie
GROUP BY cat.nom_categorie;

-- LEFT JOIN : toutes les catégories, même sans produit
SELECT cat.nom_categorie, COUNT(p.id_produit) AS nb_produits
FROM categorie cat
LEFT JOIN produit p ON cat.id_categorie = p.id_categorie
GROUP BY cat.nom_categorie;


-- -------------------------------------------------------
-- 5.5 Requêtes analytiques avec jointures (cas e-commerce)
-- -------------------------------------------------------

-- Top 5 des clients par chiffre d'affaires généré
SELECT
    cl.nom,
    cl.prenom,
    COUNT(DISTINCT co.id_commande)      AS nb_commandes,
    SUM(lc.quantite * lc.prix_vente)    AS ca_total
FROM client cl
INNER JOIN commande       co  ON cl.id_client   = co.id_client
INNER JOIN ligne_commande lc  ON co.id_commande = lc.id_commande
WHERE co.statut != 'annulée'
GROUP BY cl.id_client, cl.nom, cl.prenom
ORDER BY ca_total DESC
LIMIT 5;

-- Top 5 des produits les plus vendus (en valeur)
SELECT
    p.nom_produit,
    cat.nom_categorie,
    SUM(lc.quantite)                    AS unites_vendues,
    SUM(lc.quantite * lc.prix_vente)    AS ca_produit
FROM ligne_commande lc
INNER JOIN produit   p   ON lc.id_produit  = p.id_produit
INNER JOIN categorie cat ON p.id_categorie = cat.id_categorie
GROUP BY p.id_produit, p.nom_produit, cat.nom_categorie
ORDER BY ca_produit DESC
LIMIT 5;

-- Panier moyen par client
SELECT
    cl.nom,
    cl.prenom,
    COUNT(DISTINCT co.id_commande)               AS nb_commandes,
    SUM(lc.quantite * lc.prix_vente)             AS ca_total,
    SUM(lc.quantite * lc.prix_vente)
        / COUNT(DISTINCT co.id_commande)         AS panier_moyen
FROM client cl
INNER JOIN commande       co ON cl.id_client   = co.id_client
INNER JOIN ligne_commande lc ON co.id_commande = lc.id_commande
WHERE co.statut != 'annulée'
GROUP BY cl.id_client, cl.nom, cl.prenom
ORDER BY panier_moyen DESC;


-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   INNER JOIN   → intersection des deux tables
--   LEFT JOIN    → toutes les lignes de gauche + match droite
--   ON           → condition de jointure
--   alias (AS)   → renommer une table ou colonne pour lisibilité
--   table.colonne → préciser la table quand il y a ambiguïté
--   COUNT(DISTINCT col) → compter les valeurs uniques
-- ============================================================
