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
-- Table Critère (pour chaque poste)
-- ===========================
CREATE TABLE critere (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    type_critere_id INT NOT NULL,   -- exemple: niveau d'étude, expérience
    nom VARCHAR(50) NOT NULL,       -- exemple: Baccalaureat, Expérience
    valeur_min INT,                 -- valeur minimale exigée
    points INT NOT NULL,            -- points attribués si critère rempli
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
    statut VARCHAR(20)  DEFAULT 'ouverte', -- 'ouverte', 'fermée', 'archivée'
    date_publication DATE,
    date_expiration DATE,
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Historique Annonce
-- ===========================
CREATE TABLE historique_annonce (
    id SERIAL PRIMARY KEY,
    annonce_id INT NOT NULL,
    statut VARCHAR(20),
    date_changement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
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
    date_candidature DATE DEFAULT CURRENT_DATE,
    FOREIGN KEY (annonce_id) REFERENCES annonce(id)
);

-- ===========================
-- Table CV
-- ===========================
CREATE TABLE cv (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    chemin_fichier VARCHAR(255),
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
);

-- ===========================
-- Table Critère du Candidat
-- ===========================
CREATE TABLE critere_candidat (
    id SERIAL PRIMARY KEY,
    cv_id INT NOT NULL,
    critere_id INT NOT NULL,
    valeur INT,               -- valeur réelle du candidat
    points_obtenus INT,       -- points obtenus selon le critère
    FOREIGN KEY (cv_id) REFERENCES cv(id),
    FOREIGN KEY (critere_id) REFERENCES critere(id)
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
-- Table Entretien
-- ===========================
CREATE TABLE entretien (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    question TEXT NOT NULL,
    points_max INT NOT NULL,
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Planification des Entretiens
-- ===========================
CREATE TABLE entretien_planifie (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    entretien_id INT NOT NULL,
    date_entretien DATE NOT NULL,
    heure_debut TIME,
    heure_fin TIME,
    intervieweur VARCHAR(100),
    statut VARCHAR(20) DEFAULT 'prévu',
    FOREIGN KEY (candidat_id) REFERENCES candidat(id),
    FOREIGN KEY (entretien_id) REFERENCES entretien(id)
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

-- Détails des réponses QCM
CREATE TABLE resultat_qcm_detail (
    id SERIAL PRIMARY KEY,
    resultat_qcm_id INT NOT NULL,
    choix_qcm_id INT NOT NULL,
    est_correct BOOLEAN,
    FOREIGN KEY (resultat_qcm_id) REFERENCES resultat_qcm(id),
    FOREIGN KEY (choix_qcm_id) REFERENCES choix_qcm(id)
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
    date_embauche DATE,
    FOREIGN KEY (candidat_id) REFERENCES candidat(id),
    FOREIGN KEY (cv_id) REFERENCES cv(id),
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Contrat d'Essai
-- ===========================
CREATE TABLE contrat_essai (
    id SERIAL PRIMARY KEY,
    employe_id INT NOT NULL,
    date_debut DATE NOT NULL,
    duree_mois INT NOT NULL,
    type_contrat VARCHAR(50),
    statut VARCHAR(20) DEFAULT 'actif',
    FOREIGN KEY (employe_id) REFERENCES employe(id)
);
