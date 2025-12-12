use bibliotheque;
-- Étape 2 – Jointures classiques
-- NNER JOIN
SELECT e.id, a.nom, e.date_debut
FROM emprunt e
INNER JOIN abonne a 
  ON e.abonne_id = a.id;
-- LEFT JOIN
SELECT o.titre, MAX(e.date_debut) AS dernier_emprunt
FROM ouvrage o
LEFT JOIN emprunt e 
  ON e.ouvrage_id = o.id
GROUP BY o.id, o.titre;
-- CROSS JOIN 
SELECT a.nom AS abonne, au.nom AS auteur
FROM abonne a
CROSS JOIN auteur au;
-- Étape 3 – Création et utilisation de vues
-- Créer une vue
CREATE VIEW vue_emprunts_par_abonne AS
SELECT a.id, a.nom, COUNT(e.id) AS total_emprunts
FROM abonne a
LEFT JOIN emprunt e 
  ON e.abonne_id = a.id
GROUP BY a.id, a.nom;
-- Interroger la vue
SELECT * 
FROM vue_emprunts_par_abonne
WHERE total_emprunts > 5;
-- Modifier et supprimer une vue
DROP VIEW vue_emprunts_par_abonne;
-- Étape 4 – Sous-requêtes non corrélées
-- Sous-requête dans SELECT
SELECT 
  titre,
  (SELECT COUNT(*) 
   FROM emprunt e 
   WHERE e.ouvrage_id = o.id
  ) AS nb_emprunts
FROM ouvrage o;
-- Sous-requête dans WHERE
SELECT nom, email
FROM abonne
WHERE id IN (
  SELECT abonne_id
  FROM emprunt
  GROUP BY abonne_id
  HAVING COUNT(*) > 3
);
-- Étape 5 – Sous-requêtes corrélées
SELECT a.nom,
  (SELECT o.titre 
   FROM emprunt e2 
   JOIN ouvrage o ON e2.ouvrage_id = o.id
   WHERE e2.abonne_id = a.id
   ORDER BY e2.date_debut
   LIMIT 1
  ) AS premier_titre
FROM abonne a;
-- Étape 6 – Combiner vues et sous-requêtes
CREATE VIEW vue_emprunts_mensuels AS
SELECT 
  YEAR(date_debut) AS annee,
  MONTH(date_debut) AS mois,
  COUNT(*) AS total_emprunts
FROM emprunt
GROUP BY annee, mois;
SELECT v.annee, v.mois, v.total_emprunts
FROM vue_emprunts_mensuels v
WHERE v.total_emprunts = (
  SELECT MAX(total_emprunts)
  FROM vue_emprunts_mensuels
  WHERE annee = v.annee
);
-- Étape 7 – Exercices pratiques
-- Exercice 1
SELECT au.id, au.nom
FROM auteur au
LEFT JOIN ouvrage o ON au.id = o.auteur_id
WHERE o.id IS NULL;
-- Exercice 2
CREATE OR REPLACE VIEW vue_abonnes_actifs_mensuels AS
SELECT 
    YEAR(e.date_debut) AS annee,
    MONTH(e.date_debut) AS mois,
    COUNT(DISTINCT e.abonne_id) AS abonnes_actifs
FROM emprunt e
GROUP BY annee, mois;
-- exercice 2 
SELECT 
    o.titre,
    o.id AS ouvrage_id,
    (SELECT a.nom
     FROM emprunt e2
     JOIN abonne a ON e2.abonne_id = a.id
     WHERE e2.ouvrage_id = o.id
     ORDER BY e2.date_debut DESC
     LIMIT 1
    ) AS dernier_emprunteur
FROM ouvrage o
WHERE  (
    SELECT 1
    FROM emprunt e3
    WHERE e3.ouvrage_id = o.id
);
