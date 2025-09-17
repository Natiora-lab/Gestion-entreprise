\c postgres;
DROP DATABASE gestion_entreprise;
CREATE DATABASE gestion_entreprise;
\c gestion_entreprise;

CREATE TABLE departement(
    idDepartement SERIAL PRIMARY KEY,
    nomDepartement VARCHAR(50)
);

CREATE TABLE poste(
    idPoste SERIAL PRIMARY KEY,
    idDepartement INT,
    nomPoste VARCHAR(50),
    FOREIGN KEY (idDepartement) REFERENCES departement(idDepartement)
);

CREATE TABLE typeCritere(
    idTypeCritere SERIAL PRIMARY KEY,
    nomTypeCritere VARCHAR(50)
);
CREATE TABLE critere(
    idCritere SERIAL PRIMARY KEY,
    idPoste INT,
    idTypeCritere INT,
    nomCritere VARCHAR(50),
    restriction VARCHAR(50),
    pointCritere INT,
    FOREIGN KEY (idTypeCritere) REFERENCES typeCritere(idTypeCritere),
    FOREIGN KEY (idPoste) REFERENCES poste(idPoste)
);

CREATE TABLE annonce(
    idAnnonce SERIAL PRIMARY KEY,
    idPoste INT,
    nomAnnonce VARCHAR(50),
    description TEXT,
    status VARCHAR(20),
    datePublication DATE,
    dateExpiration DATE,
    FOREIGN KEY (idPoste) REFERENCES poste(idPoste)
);


CREATE TABLE historique_annonce(
    idHisorique_annonce SERIAL PRIMARY KEY,
    idAnnonce INT,
    motif VARCHAR(50),
    nomAnnonce VARCHAR(50),
    description TEXT,
    dateLim DATE,
    FOREIGN KEY (idAnnonce) REFERENCES annonce(idAnnonce)
);

CREATE TABLE qcm(
    idQCM SERIAL PRIMARY KEY,
    idPoste INT,
    question TEXT,
    points INT,
    FOREIGN KEY (idPoste) REFERENCES poste(idPoste)
);

CREATE TABLE choixquestion(
    idChoixQuestion SERIAL PRIMARY KEY,
    idQCM INT,
    nomChoix VARCHAR(100),
    estCorrect BOOLEAN,
    FOREIGN KEY (idQCM) REFERENCES qcm(idQCM)
);


CREATE TABLE entretient(
    idEntretient SERIAL PRIMARY KEY,
    idPoste INT,
    question TEXT,
    pointMax INT,
    FOREIGN KEY (idPoste) REFERENCES poste(idPoste)
);

CREATE TABLE candidat(
    idCandidat SERIAL PRIMARY KEY,
    idAnnonce INT,
    nomCandidat VARCHAR(50),
    prenomsCandidat VARCHAR(50),
    telephone VARCHAR(50),
    adresse VARCHAR(50),
    sexe INT, -- 0 ou 1
    dateNaissance DATE,
    dateCandidature DATE,
    FOREIGN KEY (idAnnonce) REFERENCES Annonce(idAnnonce)

);

CREATE TABLE CVcandidat(
    idCV SERIAL PRIMARY KEY,
    idCandidat INT,
    FOREIGN KEY (idCandidat) REFERENCES candidat(idCandidat)
    
);

CREATE TABLE critereCandidat(
    idCritereCandidat SERIAL PRIMARY KEY,
    idCV INT,
    duree INT, 
    nomCriteres VARCHAR(100),
    idTypeCritere INT,
    FOREIGN KEY (idCV) REFERENCES CVcandidat(idCV),
    FOREIGN KEY (idTypeCritere) REFERENCES typeCritere(idTypeCritere)
);

CREATE TABLE Employer(
    idEmployer SERIAL PRIMARY KEY,
    idCandidat INT,
    idCV INT,
    nomEmployer VARCHAR(50),
    prenomsEmployer VARCHAR(50),
    emailEmployer VARCHAR(100),
    telephoneEmployer VARCHAR(15),
    idPoste INT,
    dateDembauche DATE,
    FOREIGN KEY(idCV) REFERENCES cvCandidat(idCV),
    FOREIGN KEY (idPoste) REFERENCES poste(idPoste),
    FOREIGN KEY (idCandidat) REFERENCES candidat(idCandidat)

);



CREATE TABLE ResultatFiltre(
    idResultatFiltre SERIAL PRIMARY KEY,
    idCandidat INT,
    points INT,
    FOREIGN KEY (idCandidat) REFERENCES candidat(idCandidat)
);

CREATE TABLE Resultatqcm(
    idResultatQCM SERIAL PRIMARY KEY,
    idCandidat INT,
    points INT,
    FOREIGN KEY (idCandidat) REFERENCES candidat(idCandidat)
);

CREATE TABLE ResultatEntretient(
    idResultatEntretient SERIAL PRIMARY KEY,
    idCandidat INT,
    points INT,
    FOREIGN KEY (idCandidat) REFERENCES candidat(idCandidat)
);

CREATE TABLE ResultatFinal(
    idResultatFinal SERIAL PRIMARY KEY,
    idCandidat INT,
    points INT,
    FOREIGN KEY (idCandidat) REFERENCES candidat(idCandidat)
);
