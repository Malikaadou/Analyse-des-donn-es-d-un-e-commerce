-- ============================================================
-- MODULE 1 : CREATION DES TABLES (DDL - Data Definition Language)
-- Contexte : Base de données d'un site e-commerce
-- ============================================================

-- Supprimer les tables si elles existent déjà (pour pouvoir relancer le script)
DROP TABLE IF EXISTS ligne_commande;
DROP TABLE IF EXISTS commande;
DROP TABLE IF EXISTS produit;
DROP TABLE IF EXISTS categorie;
DROP TABLE IF EXISTS client;

-- -------------------------------------------------------
-- TABLE : client
-- -------------------------------------------------------
CREATE TABLE client (
    id_client     INT PRIMARY KEY,
    nom           VARCHAR(100) NOT NULL,
    prenom        VARCHAR(100) NOT NULL,
    email         VARCHAR(150) UNIQUE NOT NULL,
    ville         VARCHAR(100),
    pays          VARCHAR(50)  DEFAULT 'France',
    date_inscription DATE
);

-- -------------------------------------------------------
-- TABLE : categorie
-- -------------------------------------------------------
CREATE TABLE categorie (
    id_categorie  INT PRIMARY KEY,
    nom_categorie VARCHAR(80) NOT NULL
);

-- -------------------------------------------------------
-- TABLE : produit
-- -------------------------------------------------------
CREATE TABLE produit (
    id_produit    INT PRIMARY KEY,
    nom_produit   VARCHAR(200) NOT NULL,
    id_categorie  INT,
    prix_unitaire DECIMAL(10, 2) NOT NULL,
    stock         INT DEFAULT 0,
    FOREIGN KEY (id_categorie) REFERENCES categorie(id_categorie)
);

-- -------------------------------------------------------
-- TABLE : commande
-- -------------------------------------------------------
CREATE TABLE commande (
    id_commande   INT PRIMARY KEY,
    id_client     INT,
    date_commande DATE NOT NULL,
    statut        VARCHAR(30) DEFAULT 'en_attente',
    -- statuts possibles : en_attente, expédiée, livrée, annulée
    FOREIGN KEY (id_client) REFERENCES client(id_client)
);

-- -------------------------------------------------------
-- TABLE : ligne_commande (table de liaison commande <-> produit)
-- -------------------------------------------------------
CREATE TABLE ligne_commande (
    id_ligne      INT PRIMARY KEY,
    id_commande   INT,
    id_produit    INT,
    quantite      INT NOT NULL CHECK (quantite > 0),
    prix_vente    DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_commande) REFERENCES commande(id_commande),
    FOREIGN KEY (id_produit)  REFERENCES produit(id_produit)
);

-- ============================================================
-- NOTIONS CLES VUES DANS CE MODULE :
--   CREATE TABLE    → créer une table
--   DROP TABLE      → supprimer une table
--   PRIMARY KEY     → identifiant unique de chaque ligne
--   FOREIGN KEY     → lien vers une autre table (intégrité)
--   NOT NULL        → la valeur est obligatoire
--   UNIQUE          → pas de doublon dans cette colonne
--   DEFAULT         → valeur utilisée si rien n'est précisé
--   CHECK           → contrainte de validation
--   VARCHAR / INT / DECIMAL / DATE → types de données courants
-- ============================================================
