CREATE DATABASE universite CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE universite;
CREATE TABLE ETUDIANT (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
) ENGINE=InnoDB;
CREATE TABLE PROFESSEUR (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    departement VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE COURS (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titre VARCHAR(200) NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL,
    credits INT NOT NULL CHECK (credits > 0)
) ENGINE=InnoDB;
CREATE TABLE ENSEIGNEMENT (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cours_id INT NOT NULL,
    professeur_id INT NULL,
    semestre VARCHAR(20) NOT NULL,

    FOREIGN KEY (cours_id)
        REFERENCES COURS(id) ON DELETE CASCADE,

    FOREIGN KEY (professeur_id)
        REFERENCES PROFESSEUR(id) ON DELETE SET NULL
) ENGINE=InnoDB;


CREATE TABLE INSCRIPTION (
    id INT AUTO_INCREMENT PRIMARY KEY,
    etudiant_id INT NOT NULL,
    enseignement_id INT NOT NULL,
    date_inscription DATE NOT NULL DEFAULT (CURRENT_DATE),
    UNIQUE (etudiant_id, enseignement_id),
    FOREIGN KEY (etudiant_id) REFERENCES ETUDIANT(id) ON DELETE CASCADE,
    FOREIGN KEY (enseignement_id) REFERENCES ENSEIGNEMENT(id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE EXAMEN (
    id INT AUTO_INCREMENT PRIMARY KEY,
    inscription_id INT NOT NULL,
    date_examen DATE NOT NULL,
    score DECIMAL(4,2) NOT NULL CHECK (score BETWEEN 0 AND 20),
    FOREIGN KEY (inscription_id) REFERENCES INSCRIPTION(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- C. Insertion et tests

INSERT INTO ETUDIANT (nom,email) VALUES 
('Assiya ait salem','assiya123@gmail.com'),
('salma anas','salma456@gmail.com'),
('Alice diplit', 'alice45@email.com'),
('amir ahmed','amir678@gmail.com');


INSERT INTO PROFESSEUR (nom, email, departement) VALUES
('PR.ADAM NASSIR','adamnassir@email.uca','informatique'),
('PR.ASMA TALIB','asmatalib@email.uca','informatique'),
('PR.AHMED DOINIT','ahmeddounit@email.uca','anglais');

INSERT INTO COURS (titre, code, credits) VALUES
('base de données', 'CS101', 5),
('Systeme exploitation', 'CS102', 6),
('Analyse', 'CS103', 7);

INSERT INTO ENSEIGNEMENT (cours_id, professeur_id, semestre) VALUES
(1,1,'16/05/2024'),
(2,2,'10/04/2024'),
(3,3,'11/01/2024');

INSERT INTO INSCRIPTION (etudiant_id, enseignement_id, date_inscription)
VALUES
(1, 1, '2024-06-01'),
(1, 2, '2024-06-02'),
(2, 1, '2024-06-03'),
(3, 3, '2024-06-03');

INSERT INTO EXAMEN (inscription_id, date_examen, score) VALUES
(1, '2025-12-15', 16.5),
(2, '2025-06-10', 14.0),
(3, '2025-12-15', 18.0),
(4, '2025-12-20', 15.5);
INSERT INTO EXAMEN (inscription_id, date_examen, score) VALUES
(1, '2023-12-15', 25);


-- D. Sélection et filtrage


SELECT e.nom, e.email
FROM ETUDIANT e
INNER JOIN INSCRIPTION i ON e.id = i.etudiant_id
INNER JOIN ENSEIGNEMENT ens ON i.enseignement_id = ens.id
INNER JOIN COURS c ON ens.cours_id = c.id
WHERE c.code = 'CS101';


SELECT nom, email
FROM PROFESSEUR
WHERE departement = 'Informatique' ;

SELECT c.titre, ens.semestre, i.date_inscription
FROM INSCRIPTION i
INNER JOIN ENSEIGNEMENT ens ON i.enseignement_id = ens.id
INNER JOIN COURS c ON ens.cours_id = c.id
INNER JOIN ETUDIANT e ON i.etudiant_id = e.id
WHERE e.nom LIKE '%Alice%'
ORDER BY i.date_inscription DESC;

-- E. Jointures et sous-requêtes

SELECT 
    e.nom AS etudiant_nom,
    c.titre AS cours_titre,
    ens.semestre,
    i.date_inscription
FROM INSCRIPTION i
INNER JOIN ETUDIANT e ON i.etudiant_id = e.id
INNER JOIN ENSEIGNEMENT ens ON i.enseignement_id = ens.id
INNER JOIN COURS c ON ens.cours_id = c.id;

SELECT 
    e.nom,
    e.email,
    (SELECT COUNT(*) 
     FROM INSCRIPTION i 
     WHERE i.etudiant_id = e.id) AS nombre_cours
FROM ETUDIANT e;


CREATE OR REPLACE VIEW vue_etudiant_charges AS
SELECT 
    e.id,
    e.nom,
    e.email,
    COUNT(i.id) AS nombre_inscriptions,
    SUM(c.credits) AS total_credits
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
LEFT JOIN ENSEIGNEMENT ens ON i.enseignement_id = ens.id
LEFT JOIN COURS c ON ens.cours_id = c.id
GROUP BY e.id, e.nom, e.email;

-- F. Agrégation et rapports

SELECT 
    c.code,
    c.titre,
    COUNT(i.id) AS nombre_inscriptions
FROM COURS c
LEFT JOIN ENSEIGNEMENT ens ON c.id = ens.cours_id
LEFT JOIN INSCRIPTION i ON ens.id = i.enseignement_id
GROUP BY c.id, c.code, c.titre;

SELECT 
    c.code,
    c.titre,
    COUNT(i.id) AS nombre_inscriptions
FROM COURS c
INNER JOIN ENSEIGNEMENT ens ON c.id = ens.cours_id
INNER JOIN INSCRIPTION i ON ens.id = i.enseignement_id
GROUP BY c.id, c.code, c.titre
HAVING COUNT(i.id) > 10;


SELECT 
    ens.semestre,
    ROUND(AVG(ex.score), 2) AS moyenne_scores
FROM EXAMEN ex
INNER JOIN INSCRIPTION i ON ex.inscription_id = i.id
INNER JOIN ENSEIGNEMENT ens ON i.enseignement_id = ens.id
GROUP BY ens.semestre
ORDER BY ens.semestre;

-- G. Maintenance du schéma

ALTER TABLE EXAMEN 
ADD COLUMN commentaire TEXT AFTER score;


