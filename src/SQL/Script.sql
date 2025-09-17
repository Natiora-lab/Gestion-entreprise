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
-- Table Posteddd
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
CREATE TABLE criterePoste (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    type_critere_id INT NOT NULL,   -- exemple: niveau d'étude, expérience
    nom VARCHAR(50) NOT NULL,       -- exemple: Baccalaureat,
    valeur_min INT,                 -- valeur minimale exigée: 5 (signifie bacc +5)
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
    date_changement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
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
    date_candidature DATE DEFAULT CURRENT_DATE,
    FOREIGN KEY (annonce_id) REFERENCES annonce(id)
);

-- ===========================
-- Table CV
-- ===========================
CREATE TABLE cv_candidat (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    chemin_fichier VARCHAR(255),
    critere_id INT NOT NULL,
    valeur INT,               -- valeur réelle du candidat
    points_obtenus INT,       -- points obtenus selon le critère
    FOREIGN KEY (cv_id) REFERENCES cv(id),
    FOREIGN KEY (critere_id) REFERENCES criterePoste(id),
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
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
CREATE TABLE critereEntretien (
    id SERIAL PRIMARY KEY,
    poste_id INT NOT NULL,
    Qualification TEXT NOT NULL,
    points_max INT NOT NULL,
    FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- ===========================
-- Table Planification des Entretiens
-- ===========================
CREATE TABLE entretien_planifie (
    id SERIAL PRIMARY KEY,
    candidat_id INT NOT NULL,
    date_entretien DATE NOT NULL,
    duree_ INT,
    lieu VARCHAR(100) DEFAULT 'enligne', -- 'enligne' ou adresse physique
    statut VARCHAR(20) DEFAULT 'prévu', -- 'prévu', 'réalisé', 'annulé'
    FOREIGN KEY (candidat_id) REFERENCES candidat(id)
);
   
CREATE TABLE historique_entretien (
    id SERIAL PRIMARY KEY,
    ancien_statut VARCHAR(20),
    nouveau_statut VARCHAR(20),
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- date du changement
    motif TEXT,                        -- commentaire éventuel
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


CREATE TABLE historique_resultat_final (
    id SERIAL PRIMARY KEY,
    resultat_final_id INT NOT NULL,      -- référence au résultat final
    ancien_statut VARCHAR(20),           -- statut avant modification
    nouveau_statut VARCHAR(20),          -- statut après modification
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- date du changement
    motif TEXT,                       -- commentaire éventuel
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
    statut VARCHAR(20) DEFAULT 'active', -- 'active', 'terminé', 'renouvelé'
    FOREIGN KEY (employe_id) REFERENCES employe(id)
);
