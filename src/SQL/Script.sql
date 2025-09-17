-- Connexion à PostgreSQL
\c postgres;

-- Supprimer et recréer la base
DROP DATABASE IF EXISTS gestion_entreprise;
CREATE DATABASE gestion_entreprise;
\c gestion_entreprise;

-- ===========================
-- Table Département
-- ===========================
CREATE TABLE departement (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(50) NOT NULL
);

-- ===========================
-- Table Utilisateurs
-- ===========================
CREATE TABLE utilisateurs (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    departement_id INT,
    FOREIGN KEY (departement_id) REFERENCES departement(id)
);

-- ===========================
-- Table Poste
-- ===========================
CREATE TABLE poste (
    id SERIAL PRIMARY KEY,
    departement_id INT NOT NULL,
    nom VARCHAR(50) NOT NULL,
    FOREIGN KEY (departement_id) REFERENCES departement(id)
);

-- ===========================
-- Table Type de Critère
-- ===========================
CREATE TABLE type_critere (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(50) NOT NULL
);

-- ===========================
-- Table Critère par Poste
-- ===========================
CREATE TABLE critere_poste (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    type_critere_id INT NOT NULL,
    nom VARCHAR(50) NOT NULL,
    valeur_min INT,
    points INT NOT NULL,
    FOREIGN KEY (poste_id) REFERENCES poste(id),
    FOREIGN KEY (type_critere_id) REFERENCES type_critere(id)
);

-- ===========================
-- Table Annonce
-- ===========================
CREATE TABLE annonce (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    titre VARCHAR(100) NOT NULL,
    description TEXT,
    statut VARCHAR(20) DEFAULT 'ouverte', -- 'ouverte', 'fermée', 'archivée'
    date_publication TIMESTAMP,
    date_expiration TIMESTAMP,
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Historique Annonce
-- ===========================
CREATE TABLE historique_annonce (
    id SERIAL PRIMARY KEY,
    annonce_id INT NOT NULL,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ancien_statut VARCHAR(20),
    nouveau_statut VARCHAR(20),
    motif TEXT,
    FOREIGN KEY (annonce_id) REFERENCES annonce(id)
);

-- ===========================
-- Table Candidat
-- ===========================
CREATE TABLE candidat (
    id SERIAL PRIMARY KEY,
    annonce_id INT NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    nom VARCHAR(50) NOT NULL,
    telephone VARCHAR(20),
    email VARCHAR(100),
    sexe CHAR(1), -- 'M' ou 'F'
    date_naissance DATE,
    date_candidature TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (annonce_id) REFERENCES annonce(id)
);

-- ===========================
-- Table CV du Candidat
-- ===========================
CREATE TABLE cv_candidat (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    chemin_fichier VARCHAR(255),
    critere_id INT NOT NULL,
    valeur INT,
    points_obtenus INT,
    FOREIGN KEY (candidat_id) REFERENCES candidat(id),
    FOREIGN KEY (critere_id) REFERENCES critere_poste(id)
);

-- ===========================
-- Table QCM
-- ===========================
CREATE TABLE qcm (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    question TEXT NOT NULL,
    points INT NOT NULL,
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Choix de Question QCM
-- ===========================
CREATE TABLE choix_qcm (
    id SERIAL PRIMARY KEY,
    qcm_id INT NOT NULL,
    texte VARCHAR(255) NOT NULL,
    est_correct BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (qcm_id) REFERENCES qcm(id)
);

-- ===========================
-- Table Critères Entretien
-- ===========================
CREATE TABLE critere_entretien (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    qualification TEXT NOT NULL,
    points_max INT NOT NULL,
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Planification des Entretiens
-- ===========================
CREATE TABLE entretien_planifie (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    date_entretien TIMESTAMP NOT NULL,
    duree INT,
    lieu VARCHAR(100) DEFAULT 'en ligne',
    statut VARCHAR(20) DEFAULT 'prévu', -- 'prévu', 'réalisé', 'annulé'
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
);

-- ===========================
-- Table Historique des Entretiens
-- ===========================
CREATE TABLE historique_entretien (
    id SERIAL PRIMARY KEY,
    entretien_planifie_id INT NOT NULL,
    ancien_statut VARCHAR(20),
    nouveau_statut VARCHAR(20),
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motif TEXT,
    FOREIGN KEY (entretien_planifie_id) REFERENCES entretien_planifie(id)
);

-- ===========================
-- Table Résultats QCM
-- ===========================
CREATE TABLE resultat_qcm (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    points_total INT,
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
);

-- ===========================
-- Table Résultats Entretien
-- ===========================
CREATE TABLE resultat_entretien (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    points_total INT,
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
);

-- ===========================
-- Table Résultat Final
-- ===========================
CREATE TABLE resultat_final (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    points_total INT,
    statut VARCHAR(20), -- 'accepté', 'refusé', 'en_attente'
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
);

-- ===========================
-- Historique Résultat Final
-- ===========================
CREATE TABLE historique_resultat_final (
    id SERIAL PRIMARY KEY,
    resultat_final_id INT NOT NULL,
    ancien_statut VARCHAR(20),
    nouveau_statut VARCHAR(20),
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motif TEXT,
    FOREIGN KEY (resultat_final_id) REFERENCES resultat_final(id)
);

-- ===========================
-- Table Employé
-- ===========================
CREATE TABLE employe (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    cv_id INT NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    nom VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    telephone VARCHAR(20),
    poste_id INT NOT NULL,
    date_embauche TIMESTAMP,
    FOREIGN KEY (candidat_id) REFERENCES candidat(id),
    FOREIGN KEY (cv_id) REFERENCES cv_candidat(id),
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Contrat d'Essai
-- ===========================
CREATE TABLE contrat_essai (
    id SERIAL PRIMARY KEY,
    employe_id INT NOT NULL,
    date_debut TIMESTAMP NOT NULL,
    duree_mois INT NOT NULL,
    type_contrat VARCHAR(50),
    statut VARCHAR(20) DEFAULT 'active', -- 'active', 'terminé', 'renouvelé'
    FOREIGN KEY (employe_id) REFERENCES employe(id)
);

-- ===========================
-- Historique Contrat d'Essai
-- ===========================
CREATE TABLE historique_contrat_essai (
    id SERIAL PRIMARY KEY,
    contrat_essai_id INT NOT NULL,
    ancien_statut VARCHAR(20),
    nouveau_statut VARCHAR(20),
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    motif TEXT,
    FOREIGN KEY (contrat_essai_id) REFERENCES contrat_essai(id)
);
