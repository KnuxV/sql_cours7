-- Base de démonstration pour le cours CTE / Vues
-- 3 tables : employes, departements, ventes

CREATE TABLE departements (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL
);

CREATE TABLE employes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prenom TEXT NOT NULL,
    nom TEXT NOT NULL,
    id_departement INTEGER NOT NULL,
    salaire INTEGER NOT NULL,
    FOREIGN KEY (id_departement) REFERENCES departements(id)
);

CREATE TABLE ventes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_employe INTEGER NOT NULL,
    montant REAL NOT NULL,
    date_vente DATE NOT NULL,
    FOREIGN KEY (id_employe) REFERENCES employes(id)
);

-- Départements
INSERT INTO departements (nom) VALUES
('Commercial'),
('Marketing'),
('Technique');

-- Employés
INSERT INTO employes (prenom, nom, id_departement, salaire) VALUES
('Alice',   'Martin',   1, 35000),
('Bob',     'Dupont',   1, 32000),
('Clara',   'Durand',   2, 38000),
('David',   'Bernard',  2, 34000),
('Emma',    'Petit',    3, 42000),
('Fabien',  'Moreau',   3, 40000),
('Grace',   'Leroy',    1, 36000),
('Hugo',    'Simon',    3, 45000);

-- Ventes (réparties sur quelques mois)
INSERT INTO ventes (id_employe, montant, date_vente) VALUES
(1, 1500,  '2026-01-15'),
(1, 2200,  '2026-02-10'),
(1, 1800,  '2026-03-05'),
(2, 900,   '2026-01-20'),
(2, 1100,  '2026-02-25'),
(3, 3000,  '2026-01-08'),
(3, 2500,  '2026-03-12'),
(4, 1200,  '2026-02-18'),
(5, 500,   '2026-01-30'),
(6, 800,   '2026-03-22'),
(7, 4000,  '2026-01-05'),
(7, 3500,  '2026-02-14'),
(7, 2800,  '2026-03-28');
