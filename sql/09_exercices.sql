-- ============================================================
-- MODULE 9 : EXERCICES PRATIQUES
-- Testez vos connaissances ! Les corrigés sont en dessous.
-- ============================================================
-- CONSEIL : essayez de répondre AVANT de regarder le corrigé !
-- ============================================================


-- -------------------------------------------------------
-- EXERCICE 1 (Débutant) ★☆☆
-- Affichez le nom et le prix de tous les produits
-- dont le stock est inférieur à 100.
-- Triez par prix décroissant.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 1 :
/*
SELECT nom_produit, prix_unitaire, stock
FROM produit
WHERE stock < 100
ORDER BY prix_unitaire DESC;
*/


-- -------------------------------------------------------
-- EXERCICE 2 (Débutant) ★☆☆
-- Combien de clients habitent en France ?
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 2 :
/*
SELECT COUNT(*) AS nb_clients_france
FROM client
WHERE pays = 'France';
*/


-- -------------------------------------------------------
-- EXERCICE 3 (Débutant) ★☆☆
-- Listez les commandes passées au mois de mars 2024.
-- Affichez : id_commande, date_commande, statut.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 3 :
/*
SELECT id_commande, date_commande, statut
FROM commande
WHERE date_commande BETWEEN '2024-03-01' AND '2024-03-31'
ORDER BY date_commande;
*/


-- -------------------------------------------------------
-- EXERCICE 4 (Intermédiaire) ★★☆
-- Calculez le chiffre d'affaires total par catégorie.
-- Affichez le nom de la catégorie, pas son id.
-- Triez du CA le plus élevé au plus faible.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 4 :
/*
SELECT
    cat.nom_categorie,
    SUM(lc.quantite * lc.prix_vente) AS ca_total
FROM ligne_commande lc
JOIN produit        p   ON lc.id_produit  = p.id_produit
JOIN categorie      cat ON p.id_categorie = cat.id_categorie
GROUP BY cat.nom_categorie
ORDER BY ca_total DESC;
*/


-- -------------------------------------------------------
-- EXERCICE 5 (Intermédiaire) ★★☆
-- Trouvez les 3 clients qui ont dépensé le plus.
-- Excluez les commandes annulées.
-- Affichez : prénom, nom, montant total dépensé.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 5 :
/*
SELECT
    cl.prenom,
    cl.nom,
    ROUND(SUM(lc.quantite * lc.prix_vente), 2) AS total_depense
FROM client cl
JOIN commande       co ON cl.id_client   = co.id_client
JOIN ligne_commande lc ON co.id_commande = lc.id_commande
WHERE co.statut != 'annulée'
GROUP BY cl.id_client, cl.prenom, cl.nom
ORDER BY total_depense DESC
LIMIT 3;
*/


-- -------------------------------------------------------
-- EXERCICE 6 (Intermédiaire) ★★☆
-- Listez les produits qui n'ont jamais été commandés.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 6 :
/*
-- Méthode 1 : NOT IN
SELECT nom_produit
FROM produit
WHERE id_produit NOT IN (
    SELECT DISTINCT id_produit FROM ligne_commande
);

-- Méthode 2 : LEFT JOIN
SELECT p.nom_produit
FROM produit p
LEFT JOIN ligne_commande lc ON p.id_produit = lc.id_produit
WHERE lc.id_ligne IS NULL;
*/


-- -------------------------------------------------------
-- EXERCICE 7 (Avancé) ★★★
-- Pour chaque mois de 2024, affichez :
--   - le CA du mois
--   - le CA du mois précédent
--   - la variation en %
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 7 :
/*
WITH ca_mensuel AS (
    SELECT
        TO_CHAR(co.date_commande, 'YYYY-MM') AS mois,
        SUM(lc.quantite * lc.prix_vente)     AS ca
    FROM commande co
    JOIN ligne_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut != 'annulée'
    GROUP BY TO_CHAR(co.date_commande, 'YYYY-MM')
)
SELECT
    mois,
    ROUND(ca, 2)                                AS ca_mensuel,
    ROUND(LAG(ca) OVER (ORDER BY mois), 2)      AS ca_mois_precedent,
    ROUND(
        100.0 * (ca - LAG(ca) OVER (ORDER BY mois))
            / LAG(ca) OVER (ORDER BY mois),
        1
    )                                           AS variation_pct
FROM ca_mensuel
ORDER BY mois;
*/


-- -------------------------------------------------------
-- EXERCICE 8 (Avancé) ★★★
-- Classez les produits au sein de chaque catégorie
-- par CA généré (rang 1 = produit le plus rentable).
-- Affichez uniquement le produit n°1 par catégorie.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 8 :
/*
WITH ca_produit AS (
    SELECT
        p.id_produit,
        p.nom_produit,
        cat.nom_categorie,
        SUM(lc.quantite * lc.prix_vente) AS ca,
        RANK() OVER (
            PARTITION BY p.id_categorie
            ORDER BY SUM(lc.quantite * lc.prix_vente) DESC
        ) AS rang
    FROM ligne_commande lc
    JOIN produit   p   ON lc.id_produit  = p.id_produit
    JOIN categorie cat ON p.id_categorie = cat.id_categorie
    GROUP BY p.id_produit, p.nom_produit, p.id_categorie, cat.nom_categorie
)
SELECT nom_categorie, nom_produit, ROUND(ca, 2) AS ca
FROM ca_produit
WHERE rang = 1
ORDER BY ca DESC;
*/


-- -------------------------------------------------------
-- EXERCICE 9 (Expert) ★★★★
-- Calculez le panier moyen mensuel et identifiez
-- les mois où il est supérieur au panier moyen global.
-- -------------------------------------------------------

-- Votre réponse :


-- CORRIGE 9 :
/*
WITH totaux AS (
    SELECT
        co.id_commande,
        TO_CHAR(co.date_commande, 'YYYY-MM') AS mois,
        SUM(lc.quantite * lc.prix_vente)     AS total_commande
    FROM commande co
    JOIN ligne_commande lc ON co.id_commande = lc.id_commande
    WHERE co.statut != 'annulée'
    GROUP BY co.id_commande, co.date_commande
),
panier_mensuel AS (
    SELECT
        mois,
        AVG(total_commande) AS panier_moyen_mensuel
    FROM totaux
    GROUP BY mois
),
panier_global AS (
    SELECT AVG(total_commande) AS panier_moyen_global FROM totaux
)
SELECT
    pm.mois,
    ROUND(pm.panier_moyen_mensuel, 2) AS panier_moyen_mensuel,
    ROUND(pg.panier_moyen_global,  2) AS panier_moyen_global,
    CASE
        WHEN pm.panier_moyen_mensuel > pg.panier_moyen_global
        THEN 'Au-dessus de la moyenne'
        ELSE 'Sous la moyenne'
    END AS performance
FROM panier_mensuel pm, panier_global pg
ORDER BY pm.mois;
*/


-- ============================================================
-- PROGRESSION RECOMMANDEE :
--   Module 1-2 : Créer et peupler des tables
--   Module 3   : SELECT, WHERE, ORDER BY, LIMIT
--   Module 4   : GROUP BY, COUNT, SUM, HAVING
--   Module 5   : INNER JOIN, LEFT JOIN, multi-tables
--   Module 6   : Sous-requêtes, CTE (WITH), CASE WHEN
--   Module 7   : Window functions (ROW_NUMBER, LAG, SUM cumulé)
--   Module 8   : Analyses e-commerce (RFM, KPIs, Market Basket)
--   Module 9   : Exercices pratiques
-- ============================================================
