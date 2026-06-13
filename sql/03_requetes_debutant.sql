-- ============================================================
-- MODULE 3 : REQUETES DE BASE (Niveau Débutant)
-- Commandes : SELECT, WHERE, ORDER BY, LIMIT
-- ============================================================


-- -------------------------------------------------------
-- 3.1 SELECT – Lire des données
-- -------------------------------------------------------

-- Tous les clients
SELECT * FROM client;

-- Seulement certaines colonnes
SELECT nom, prenom, ville FROM client;

-- Tous les produits avec leur prix
SELECT nom_produit, prix_unitaire FROM produit;


-- -------------------------------------------------------
-- 3.2 WHERE – Filtrer les résultats
-- -------------------------------------------------------

-- Clients de Paris
SELECT nom, prenom, email
FROM client
WHERE ville = 'Paris';

-- Produits qui coûtent moins de 50 €
SELECT nom_produit, prix_unitaire
FROM produit
WHERE prix_unitaire < 50;

-- Produits entre 20 € et 100 €
SELECT nom_produit, prix_unitaire
FROM produit
WHERE prix_unitaire BETWEEN 20 AND 100;

-- Commandes livrées
SELECT id_commande, id_client, date_commande
FROM commande
WHERE statut = 'livrée';

-- Commandes de janvier 2024
SELECT id_commande, date_commande, statut
FROM commande
WHERE date_commande BETWEEN '2024-01-01' AND '2024-01-31';

-- Clients hors de France
SELECT nom, prenom, pays
FROM client
WHERE pays != 'France';


-- -------------------------------------------------------
-- 3.3 AND / OR – Combiner des conditions
-- -------------------------------------------------------

-- Clients de Paris inscrits après 2023
SELECT nom, prenom, ville, date_inscription
FROM client
WHERE ville = 'Paris'
  AND date_inscription > '2023-01-01';

-- Produits dans la catégorie 1 (Électronique) avec stock > 100
SELECT nom_produit, stock
FROM produit
WHERE id_categorie = 1
  AND stock > 100;

-- Commandes livrées OU expédiées
SELECT id_commande, statut
FROM commande
WHERE statut = 'livrée'
   OR statut = 'expédiée';

-- Même chose avec IN (plus lisible)
SELECT id_commande, statut
FROM commande
WHERE statut IN ('livrée', 'expédiée');


-- -------------------------------------------------------
-- 3.4 LIKE – Recherche par pattern (motif)
-- -------------------------------------------------------

-- Clients dont le nom commence par 'M'
SELECT nom, prenom FROM client WHERE nom LIKE 'M%';

-- Clients avec 'gmail' dans l'email
SELECT nom, email FROM client WHERE email LIKE '%gmail%';

-- Produits dont le nom contient 'bio'
SELECT nom_produit FROM produit WHERE nom_produit LIKE '%bio%';


-- -------------------------------------------------------
-- 3.5 ORDER BY – Trier les résultats
-- -------------------------------------------------------

-- Produits du moins cher au plus cher
SELECT nom_produit, prix_unitaire
FROM produit
ORDER BY prix_unitaire ASC;

-- Produits du plus cher au moins cher
SELECT nom_produit, prix_unitaire
FROM produit
ORDER BY prix_unitaire DESC;

-- Clients par ville, puis par nom
SELECT nom, prenom, ville
FROM client
ORDER BY ville ASC, nom ASC;

-- Commandes de la plus récente à la plus ancienne
SELECT id_commande, date_commande, statut
FROM commande
ORDER BY date_commande DESC;


-- -------------------------------------------------------
-- 3.6 LIMIT – Limiter le nombre de résultats
-- -------------------------------------------------------

-- Les 5 produits les plus chers
SELECT nom_produit, prix_unitaire
FROM produit
ORDER BY prix_unitaire DESC
LIMIT 5;

-- Les 3 dernières commandes passées
SELECT id_commande, date_commande
FROM commande
ORDER BY date_commande DESC
LIMIT 3;


-- -------------------------------------------------------
-- 3.7 NULL – Gérer les valeurs manquantes
-- -------------------------------------------------------

-- Clients sans ville renseignée
SELECT nom, prenom FROM client WHERE ville IS NULL;

-- Clients avec une ville renseignée
SELECT nom, prenom, ville FROM client WHERE ville IS NOT NULL;

-- Afficher 'Non renseigné' si la ville est NULL
SELECT nom, prenom,
       COALESCE(ville, 'Non renseigné') AS ville
FROM client;


-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   SELECT *            → toutes les colonnes
--   SELECT col1, col2   → colonnes spécifiques
--   WHERE               → filtrer les lignes
--   BETWEEN x AND y     → plage de valeurs
--   IN (val1, val2)     → liste de valeurs acceptées
--   LIKE '%motif%'      → recherche textuelle
--   AND / OR            → combiner des conditions
--   ORDER BY ... ASC/DESC → trier
--   LIMIT n             → limiter les résultats
--   IS NULL / IS NOT NULL → valeurs manquantes
--   COALESCE(col, val)  → remplacer NULL par une valeur
-- ============================================================
