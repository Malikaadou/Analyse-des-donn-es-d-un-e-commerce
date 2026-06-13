-- ============================================================
-- MODULE 2 : INSERTION DE DONNEES (DML - Data Manipulation Language)
-- Remplissage des tables avec des données de test réalistes
-- ============================================================

-- -------------------------------------------------------
-- Catégories de produits
-- -------------------------------------------------------
INSERT INTO categorie (id_categorie, nom_categorie) VALUES
    (1, 'Électronique'),
    (2, 'Vêtements'),
    (3, 'Maison & Jardin'),
    (4, 'Sport & Loisirs'),
    (5, 'Beauté & Santé');

-- -------------------------------------------------------
-- Produits
-- -------------------------------------------------------
INSERT INTO produit (id_produit, nom_produit, id_categorie, prix_unitaire, stock) VALUES
    (1,  'Smartphone Samsung Galaxy A54',  1, 349.99,  120),
    (2,  'Écouteurs Bluetooth JBL',        1,  59.99,  250),
    (3,  'Tablette iPad 10ème génération', 1, 529.00,   80),
    (4,  'T-shirt coton bio homme',        2,  19.99,  500),
    (5,  'Jean slim femme',                2,  49.99,  300),
    (6,  'Veste imperméable mixte',        2,  89.99,  150),
    (7,  'Aspirateur robot Roomba',        3, 299.00,   60),
    (8,  'Lampe de bureau LED',            3,  34.99,  200),
    (9,  'Tapis de yoga 6mm',              4,  24.99,  400),
    (10, 'Vélo électrique urbain',         4, 899.00,   25),
    (11, 'Crème hydratante SPF 50',        5,  22.50,  350),
    (12, 'Sérum vitamine C',               5,  38.00,  180);

-- -------------------------------------------------------
-- Clients
-- -------------------------------------------------------
INSERT INTO client (id_client, nom, prenom, email, ville, pays, date_inscription) VALUES
    (1,  'Martin',   'Sophie',    'sophie.martin@email.fr',    'Paris',       'France',  '2022-03-15'),
    (2,  'Dupont',   'Lucas',     'lucas.dupont@email.fr',     'Lyon',        'France',  '2022-06-20'),
    (3,  'Bernard',  'Emma',      'emma.bernard@email.fr',     'Marseille',   'France',  '2022-09-01'),
    (4,  'Lefevre',  'Nathan',    'nathan.lefevre@email.fr',   'Bordeaux',    'France',  '2023-01-10'),
    (5,  'Moreau',   'Camille',   'camille.moreau@email.fr',   'Nantes',      'France',  '2023-02-28'),
    (6,  'Simon',    'Julien',    'julien.simon@email.fr',     'Strasbourg',  'France',  '2023-04-05'),
    (7,  'Laurent',  'Manon',     'manon.laurent@email.fr',    'Toulouse',    'France',  '2023-05-18'),
    (8,  'Thomas',   'Antoine',   'antoine.thomas@email.fr',   'Nice',        'France',  '2023-07-22'),
    (9,  'Robert',   'Léa',       'lea.robert@email.fr',       'Rennes',      'France',  '2023-09-14'),
    (10, 'Petit',    'Hugo',      'hugo.petit@email.fr',       'Lille',       'France',  '2023-11-30'),
    (11, 'Rousseau', 'Clara',     'clara.rousseau@email.be',   'Bruxelles',   'Belgique','2024-01-08'),
    (12, 'Garcia',   'Pablo',     'pablo.garcia@email.ch',     'Genève',      'Suisse',  '2024-02-14');

-- -------------------------------------------------------
-- Commandes
-- -------------------------------------------------------
INSERT INTO commande (id_commande, id_client, date_commande, statut) VALUES
    (1001, 1,  '2024-01-05', 'livrée'),
    (1002, 2,  '2024-01-12', 'livrée'),
    (1003, 3,  '2024-01-20', 'livrée'),
    (1004, 4,  '2024-02-03', 'livrée'),
    (1005, 5,  '2024-02-14', 'livrée'),
    (1006, 1,  '2024-02-28', 'livrée'),
    (1007, 6,  '2024-03-10', 'livrée'),
    (1008, 7,  '2024-03-22', 'livrée'),
    (1009, 8,  '2024-04-01', 'livrée'),
    (1010, 9,  '2024-04-15', 'annulée'),
    (1011, 10, '2024-05-02', 'livrée'),
    (1012, 11, '2024-05-18', 'livrée'),
    (1013, 12, '2024-06-01', 'expédiée'),
    (1014, 2,  '2024-06-10', 'expédiée'),
    (1015, 5,  '2024-06-20', 'en_attente');

-- -------------------------------------------------------
-- Lignes de commande
-- -------------------------------------------------------
INSERT INTO ligne_commande (id_ligne, id_commande, id_produit, quantite, prix_vente) VALUES
    (1,  1001, 1,  1, 349.99),
    (2,  1001, 2,  2,  59.99),
    (3,  1002, 4,  3,  19.99),
    (4,  1002, 5,  1,  49.99),
    (5,  1003, 3,  1, 529.00),
    (6,  1003, 11, 2,  22.50),
    (7,  1004, 7,  1, 299.00),
    (8,  1004, 8,  2,  34.99),
    (9,  1005, 9,  1,  24.99),
    (10, 1005, 10, 1, 899.00),
    (11, 1006, 12, 3,  38.00),
    (12, 1006, 6,  1,  89.99),
    (13, 1007, 1,  1, 349.99),
    (14, 1007, 2,  1,  59.99),
    (15, 1008, 5,  2,  49.99),
    (16, 1009, 3,  1, 529.00),
    (17, 1010, 4,  5,  19.99),  -- commande annulée
    (18, 1011, 7,  1, 299.00),
    (19, 1011, 9,  2,  24.99),
    (20, 1012, 11, 1,  22.50),
    (21, 1012, 12, 2,  38.00),
    (22, 1013, 10, 1, 899.00),
    (23, 1014, 1,  2, 349.99),
    (24, 1015, 6,  1,  89.99),
    (25, 1015, 8,  3,  34.99);

-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   INSERT INTO ... VALUES (...)  → insérer une ligne
--   Les valeurs doivent respecter les types et contraintes
--   L'ordre des colonnes doit correspondre aux valeurs
-- ============================================================
