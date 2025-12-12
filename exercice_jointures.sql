USE universite;
-- 1.INNER JOIN
-- récupérer pour chaque examen l'étudiant, le cours, la date et le score.
SELECT 
    e.nom AS etudiant_nom,
    c.titre AS cours_titre,
    ex.date_examen,
    ex.score
FROM EXAMEN ex
INNER JOIN INSCRIPTION i ON ex.inscription_id = i.id
INNER JOIN ETUDIANT e ON i.etudiant_id = e.id
INNER JOIN ENSEIGNEMENT ens ON i.enseignement_id = ens.id
INNER JOIN COURS c ON ens.cours_id = c.id;

-- 2.LEFT JOIN
-- ficher tous les étudiants et le nombre d'examens qu'ils ont passés (0 si aucun).
SELECT 
    e.id AS etudiant_id,
    e.nom,
    COUNT(ex.id) AS total_examens
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
LEFT JOIN EXAMEN ex ON i.id = ex.inscription_id
GROUP BY e.id, e.nom;

-- 3.RIGHT JOIN
-- afficher tous les cours et compter combien d'étudiants sont inscrits à un enseignement de ce cours (0 si aucun).
SELECT
    c.id AS cours_id,
    c.titre,
    COUNT(DISTINCT i.etudiant_id) AS nb_etudiants
FROM COURS c
RIGHT JOIN ENSEIGNEMENT ens ON c.id = ens.cours_id
RIGHT JOIN INSCRIPTION i ON ens.id = i.enseignement_id
GROUP BY c.id, c.titre;

-- 4.CROSS JOIN
-- générer toutes les combinaisons Étudiant–Professeur. Limité à 20 lignes ,et le  produit cartésien → nombre_étudiants × nombre_profs
SELECT *
FROM ETUDIANT
CROSS JOIN PROFESSEUR
LIMIT 20;

-- 5.Création de vue
-- inclut étudiants sans examen
CREATE OR REPLACE VIEW vue_performances AS
SELECT
    e.id AS etudiant_id,
    e.nom,
    AVG(ex.score) AS moyenne_score
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
LEFT JOIN EXAMEN ex ON i.id = ex.inscription_id
GROUP BY e.id, e.nom;

-- 6.Common Table Expression (CTE)
-- citer les 3 cours aux meilleurs scores moyens
WITH top_cours AS (
    SELECT
        c.id,
        c.titre,
        c.credits,
        AVG(ex.score) AS moyenne_score
    FROM COURS c
    INNER JOIN ENSEIGNEMENT ens ON c.id = ens.cours_id
    INNER JOIN INSCRIPTION i ON ens.id = i.enseignement_id
    INNER JOIN EXAMEN ex ON i.id = ex.inscription_id
    GROUP BY c.id, c.titre, c.credits
    ORDER BY moyenne_score DESC
    LIMIT 3
)

SELECT
    titre,
    credits,
    moyenne_score
FROM top_cours;
