CREATE DATABASE IF NOT EXISTS centre_hospitalier;
USE centre_hospitalier;

-- 1. Table Patients
CREATE TABLE Patients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    date_naissance DATE NOT NULL,
    genre ENUM('H', 'F') NOT NULL,
    adresse VARCHAR(150),
    telephone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    date_enregistrement DATE NOT NULL
);

-- 2. Table Medecins
CREATE TABLE Medecins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    specialite VARCHAR(80) NOT NULL,
    telephone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    statut ENUM('Actif', 'En conge', 'Inactif') DEFAULT 'Actif'
);

-- 3. Table rendez_vous
CREATE TABLE rendez_vous (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_patient INT NOT NULL,
    id_medecin INT NOT NULL,
    date_rdv DATETIME NOT NULL,
    motif VARCHAR(200),
    statut ENUM('Planifie', 'Termine', 'Annule') DEFAULT 'Planifie',
    FOREIGN KEY (id_patient) REFERENCES Patients(id) ON DELETE CASCADE,
    FOREIGN KEY (id_medecin) REFERENCES Medecins(id) ON DELETE CASCADE
);

-- 4. Table Traitements
CREATE TABLE Traitements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_rdv INT NOT NULL,
    description TEXT NOT NULL,
    medicaments_prescrits TEXT,
    date_traitement DATE NOT NULL,
    FOREIGN KEY (id_rdv) REFERENCES rendez_vous(id) ON DELETE CASCADE
);

-- 5. Table Factures
CREATE TABLE Factures (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_patient INT NOT NULL,
    montant DECIMAL(10, 2) NOT NULL,
    date_facture DATE NOT NULL,
    payee BOOLEAN DEFAULT FALSE,
    mode_paiement ENUM('Especes', 'Carte', 'Virement', 'Mutuelle'),
    FOREIGN KEY (id_patient) REFERENCES Patients(id) ON DELETE CASCADE
);

-- 6. Table Urgences
CREATE TABLE Urgences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_patient INT NOT NULL,
    date_arrivee DATETIME NOT NULL,
    gravite ENUM('Faible', 'Moyenne', 'Elevee', 'Critique') NOT NULL,
    FOREIGN KEY (id_patient) REFERENCES Patients(id) ON DELETE CASCADE
);

-- 7. Table Hospitalisations
CREATE TABLE Hospitalisations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_patient INT NOT NULL,
    id_medecin INT NOT NULL,
    date_entree DATETIME NOT NULL,
    date_sortie DATETIME NULL,
    service VARCHAR(80) NOT NULL,
    chambre VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_patient) REFERENCES Patients(id) ON DELETE CASCADE,
    FOREIGN KEY (id_medecin) REFERENCES Medecins(id) ON DELETE CASCADE
);

-- 8. Table Personnel
CREATE TABLE Personnel (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    poste VARCHAR(60) NOT NULL,
    service VARCHAR(80) NOT NULL,
    email VARCHAR(100) UNIQUE,
    actif BOOLEAN DEFAULT TRUE
);

-- 9. Table planning_personnel
CREATE TABLE planning_personnel (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_personnel INT NOT NULL,
    date_jour DATE NOT NULL,
    shift ENUM('Matin', 'Soir', 'Nuit') NOT NULL,
    present BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_personnel) REFERENCES Personnel(id) ON DELETE CASCADE
);

-- ==========================================
-- INSERTION DES DONNÉES DE TEST
-- ==========================================

INSERT INTO Patients (nom, prenom, date_naissance, genre, adresse, telephone, email, date_enregistrement) VALUES
    ('Alami', 'Youssef', '1995-03-14', 'H', 'Boukhalef, Tanger', '0612345678', 'youssef.alami@email.com', '2026-01-10'),
    ('Bennani', 'Sara', '1988-07-22', 'F', 'Malabata, Tanger', '0623456789', 'sara.bennani@email.com', '2026-02-15'),
    ('Tazi', 'Karim', '2001-11-05', 'H', 'Iberia, Tanger', '0634567890', 'karim.tazi@email.com', '2026-03-20'),
    ('Idrissi', 'Nadia', '1979-09-30', 'F', 'Marshan, Tanger', '0645678901', 'nadia.idrissi@email.com', '2026-04-05');

INSERT INTO Medecins (nom, specialite, telephone, email, statut) VALUES
    ('Dr. Mansouri', 'Cardiologie', '0655112233', 'mansouri@hopital.ma', 'Actif'),
    ('Dr. Berrada', 'Urgentiste', '0655223344', 'berrada@hopital.ma', 'Actif'),
    ('Dr. Chraibi', 'Chirurgie', '0655334455', 'chraibi@hopital.ma', 'En conge'),
    ('Dr. El Amrani', 'Medecine Generale', '0655445566', 'elamrani@hopital.ma', 'Actif');

INSERT INTO rendez_vous (id_patient, id_medecin, date_rdv, motif, statut) VALUES
    (1, 1, '2026-11-20 09:30:00', 'Controle cardiaque', 'Termine'),
    (2, 4, '2026-11-22 11:00:00', 'Fievre et fatigue', 'Termine'),
    (3, 1, '2026-12-05 14:30:00', 'Douleurs thoraciques', 'Planifie'),
    (4, 3, '2026-12-10 10:00:00', 'Consultation pre-operatoire', 'Annule');

INSERT INTO Traitements (id_rdv, description, medicaments_prescrits, date_traitement) VALUES
    (1, 'Traitement hypertenseur leger et repos', 'Amlodipine 5mg, Aspirine 100mg', '2026-11-20'),
    (2, 'Traitement viral saisonnier', 'Paracetamol 1000mg, Vitamine C', '2026-11-22');

INSERT INTO Factures (id_patient, montant, date_facture, payee, mode_paiement) VALUES
    (1, 450.00, '2026-11-20', TRUE, 'Carte'),
    (2, 250.00, '2026-11-22', TRUE, 'Especes'),
    (3, 1200.00, '2026-11-25', FALSE, 'Mutuelle'),
    (4, 3500.00, '2026-11-28', FALSE, 'Virement');

INSERT INTO Urgences (id_patient, date_arrivee, gravite) VALUES
    (3, '2026-11-25 02:15:00', 'Elevee'),
    (4, '2026-11-27 18:40:00', 'Critique'),
    (1, '2026-11-29 14:10:00', 'Faible');

INSERT INTO Hospitalisations (id_patient, id_medecin, date_entree, date_sortie, service, chambre) VALUES
    (3, 1, '2026-11-25 04:00:00', '2026-11-28 11:00:00', 'Cardiologie', 'B-102'),
    (4, 2, '2026-11-27 20:00:00', NULL, 'Reanimation', 'R-05');

INSERT INTO Personnel (nom, poste, service, email, actif) VALUES
    ('Samira Ouazzani', 'Infirmiere Chef', 'Urgences', 's.ouazzani@hopital.ma', TRUE),
    ('Mehdi Fassi', 'Aide-soignant', 'Cardiologie', 'm.fassi@hopital.ma', TRUE),
    ('Houda Benjelloun', 'Secretaire Medicale', 'Accueil', 'h.benjelloun@hopital.ma', TRUE),
    ('Rachid Kettani', 'Technicien Labo', 'Analyses', 'r.kettani@hopital.ma', FALSE);

INSERT INTO planning_personnel (id_personnel, date_jour, shift, present) VALUES
    (1, '2026-12-01', 'Matin', TRUE),
    (2, '2026-12-01', 'Soir', TRUE),
    (3, '2026-12-01', 'Matin', FALSE),
    (1, '2026-12-02', 'Nuit', TRUE);
