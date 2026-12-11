-- ============================================================================
-- TEST COMPLET & DEMO LIVE — PROJET CENTRE HOSPITALIER (MySQL Procédural)
-- ============================================================================
-- Ce fichier teste les fonctions globales, les procédures globales,
-- les 8 modules, les 4 vues temps réel, et inclut les tests de sécurité
-- (Triggers & SIGNAL SQLSTATE '45000') prêts pour la démo en direct.
-- ============================================================================

USE centre_hospitalier;

-- ============================================================================
-- 0. REINITIALISATION DES DONNEES DE TEST (pour pouvoir relancer ce script
--    autant de fois que voulu sans erreur de doublon ou de statut déjà traité)
-- ============================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE planning_personnel;
TRUNCATE TABLE Personnel;
TRUNCATE TABLE Hospitalisations;
TRUNCATE TABLE Urgences;
TRUNCATE TABLE Factures;
TRUNCATE TABLE Traitements;
TRUNCATE TABLE rendez_vous;
TRUNCATE TABLE Medecins;
TRUNCATE TABLE Patients;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Patients (nom, prenom, date_naissance, genre, adresse, telephone, email, date_enregistrement) VALUES
    ('Alami', 'Youssef', '1995-03-14', 'H', 'Boukhalef, Tanger', '0612345678', 'youssef.alami@email.com', '2026-01-10 09:00:00'),
    ('Bennani', 'Sara', '1988-07-22', 'F', 'Malabata, Tanger', '0623456789', 'sara.bennani@email.com', '2026-02-15 10:30:00'),
    ('Tazi', 'Karim', '2001-11-05', 'H', 'Iberia, Tanger', '0634567890', 'karim.tazi@email.com', '2026-03-20 14:15:00'),
    ('Idrissi', 'Nadia', '1979-09-30', 'F', 'Marshan, Tanger', '0645678901', 'nadia.idrissi@email.com', '2026-04-05 16:00:00');

INSERT INTO Medecins (nom, specialite, telephone, email, statut) VALUES
    ('Dr. Mansouri', 'Cardiologie', '0655112233', 'mansouri@hopital.ma', 'Disponible'),
    ('Dr. Berrada', 'Urgentiste', '0655223344', 'berrada@hopital.ma', 'De garde'),
    ('Dr. Chraibi', 'Chirurgie', '0655334455', 'chraibi@hopital.ma', 'En congé'),
    ('Dr. El Amrani', 'Medecine Generale', '0655445566', 'elamrani@hopital.ma', 'Disponible');

INSERT INTO rendez_vous (id_patient, id_medecin, date_rdv, motif, statut) VALUES
    (1, 1, '2026-11-20 09:30:00', 'Controle cardiaque', 'Terminé'),
    (2, 4, '2026-11-22 11:00:00', 'Fievre et fatigue', 'Terminé'),
    (3, 1, '2026-12-05 14:30:00', 'Douleurs thoraciques', 'Planifié'),
    (4, 3, '2026-12-10 10:00:00', 'Consultation pre-operatoire', 'Annulé');

INSERT INTO Traitements (id_rdv, description, medicaments_prescrits, date_traitement) VALUES
    (1, 'Traitement hypertenseur leger et repos', 'Amlodipine 5mg, Aspirine 100mg', '2026-11-20'),
    (2, 'Traitement viral saisonnier', 'Paracetamol 1000mg, Vitamine C', '2026-11-22');

INSERT INTO Factures (id_patient, montant, date_facture, payee, mode_paiement) VALUES
    (1, 450.00, '2026-11-20 10:00:00', TRUE, 'Carte'),
    (2, 250.00, '2026-11-22 11:30:00', TRUE, 'Espèces'),
    (3, 1200.00, '2026-11-25 15:00:00', FALSE, NULL),
    (4, 3500.00, '2026-11-28 09:45:00', FALSE, NULL);

INSERT INTO Urgences (id_patient, date_arrivee, gravite) VALUES
    (3, '2026-11-25 02:15:00', 'Urgent'),
    (4, '2026-11-27 18:40:00', 'Critique'),
    (1, '2026-11-29 14:10:00', 'Mineur');

INSERT INTO Hospitalisations (id_patient, id_medecin, date_entree, date_sortie, service, chambre) VALUES
    (3, 1, '2026-11-25 04:00:00', '2026-11-28 11:00:00', 'Cardiologie', 'B-102'),
    (4, 2, '2026-11-27 20:00:00', NULL, 'Reanimation', 'R-05');

INSERT INTO Personnel (nom, poste, service, email, actif) VALUES
    ('Samira Ouazzani', 'Infirmiere Chef', 'Urgences', 's.ouazzani@hopital.ma', TRUE),
    ('Mehdi Fassi', 'Aide-soignant', 'Cardiologie', 'm.fassi@hopital.ma', TRUE),
    ('Houda Benjelloun', 'Secretaire Medicale', 'Accueil', 'h.benjelloun@hopital.ma', TRUE),
    ('Rachid Kettani', 'Technicien Labo', 'Analyses', 'r.kettani@hopital.ma', FALSE);

-- ============================================================================
-- 0b. VERIFICATION GLOBALE DES OBJETS DE LA BASE
-- ============================================================================
SELECT 'Tables' AS Type_Objet, COUNT(*) AS Total
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'centre_hospitalier' AND TABLE_TYPE = 'BASE TABLE'
UNION ALL
SELECT 'Vues', COUNT(*)
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'centre_hospitalier'
UNION ALL
SELECT 'Procedures', COUNT(*)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'centre_hospitalier' AND ROUTINE_TYPE = 'PROCEDURE'
UNION ALL
SELECT 'Fonctions', COUNT(*)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'centre_hospitalier' AND ROUTINE_TYPE = 'FUNCTION'
UNION ALL
SELECT 'Triggers', COUNT(*)
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'centre_hospitalier';


-- ============================================================================
-- 1. FONCTIONS & PROCEDURES GLOBALES (02_fonctions / 03_procedures)
-- ============================================================================
SELECT
    rechercher_patient('youssef.alami@email.com') AS id_patient_youssef,
    rechercher_medecin('mansouri@hopital.ma')     AS id_medecin_mansouri,
    rechercher_personnel('s.ouazzani@hopital.ma') AS id_personnel_samira,
    Verifier_email('youssef.alami@email.com', 'Patients') AS email_patient_existe,
    Verifier_email('inconnu@email.com', 'Patients')       AS email_inconnu_existe;

-- Ajout d'un médecin et d'un membre du personnel
CALL AjouterMedecin('Dr. Benali', '0661998877', 'Dermatologie', 'benali@hopital.ma', 'Disponible');
CALL AjouterPresoonel('Omar Ziani', 'Infirmier', 'Cardiologie', 'o.ziani@hopital.ma', '1');


-- ============================================================================
-- 2. MODULE 1 : GESTION DES PATIENTS
-- ============================================================================
SELECT fn_calculer_age_patient('youssef.alami@email.com') AS age_youssef;

CALL sp_enregistrer_patient(
    'El Fassi', 'Amina', '1998-05-12', 'F',
    'Centre Ville, Tanger', '0655998877', 'amina.elfassi@email.com',
    @res_patient
);
SELECT @res_patient AS resultat_enregistrement_patient;

-- Dossier complet d'un patient (infos, RDV/traitements, hospitalisations, factures)
CALL sp_dossier_complet_patient('youssef.alami@email.com');


-- ============================================================================
-- 3. MODULE 2 : GESTION DES MEDECINS
-- ============================================================================
CALL sp_changer_statut_medecin('chraibi@hopital.ma', 'Disponible', @res_statut_med);
SELECT @res_statut_med AS resultat_changement_statut;

CALL sp_rechercher_medecins_disponibles('Cardiologie', @res_med_dispo);
SELECT @res_med_dispo AS resultat_recherche_medecins;


-- ============================================================================
-- 4. MODULE 3 : GESTION DES RENDEZ-VOUS
-- ============================================================================
SELECT fn_verifier_disponibilite_rdv('mansouri@hopital.ma', '2026-12-20 10:00:00') AS creneau_disponible;

CALL sp_planifier_rendez_vous(
    'mansouri@hopital.ma',
    'amina.elfassi@email.com',
    '2026-12-20 10:00:00',
    'Bilan cardiaque annuel'
);

-- Annuler le RDV nouvellement créé (statut Planifié -> Annulé)
SELECT MAX(id) INTO @id_rdv_test FROM rendez_vous;
CALL sp_cloturer_ou_annuler_rdv(@id_rdv_test, 'Annulé');


-- ============================================================================
-- 5. MODULE 4 : TRAITEMENTS & PRESCRIPTIONS (TRANSACTION / COMMIT)
-- ============================================================================
-- Enregistre le traitement et clôture automatiquement le RDV n°3 en 'Terminé'
CALL sp_enregistrer_traitement(
    3,
    'ECG normal, léger stress',
    'Magnésium B6, Repos 48h'
);

-- Historique des prescriptions du patient n°3 (Karim Tazi)
CALL sp_historique_prescriptions_patient(3);


-- ============================================================================
-- 6. MODULE 5 : URGENCES (TRIAGE, VUE 24H, CURSEUR + TABLE TEMPORAIRE)
-- ============================================================================
CALL sp_admission_urgence('youssef.alami@email.com', 'Critique');
CALL sp_admission_urgence('sara.bennani@email.com', 'Urgent');
CALL sp_admission_urgence('amina.elfassi@email.com', 'Mineur');

-- File d'attente triée par gravité (Critique -> Mineur)
CALL sp_file_attente_urgences();

-- Vue temps réel des urgences des dernières 24h
SELECT * FROM v_urgences_24h;

-- Rapport 24h généré via Curseur + LOOP + Table Temporaire
CALL sp_rapport_urgences_24h();


-- ============================================================================
-- 7. MODULE 6 : HOSPITALISATIONS (CHAMBRES, SORTIE, TRIGGER DATES, VUE)
-- ============================================================================
SELECT fn_chambre_est_libre('Cardiologie', 'C-205') AS chambre_C205_libre;

-- Admission d'un patient dans une chambre libre
CALL sp_admettre_hospitalisation(
    'amina.elfassi@email.com',
    'mansouri@hopital.ma',
    'Cardiologie',
    'C-205'
);

-- Vue des hospitalisations en cours
SELECT * FROM v_hospitalisations_en_cours;

-- Sortie d'hospitalisation (Nadia Idrissi, admise le 2026-11-27 en Réanimation R-05)
CALL sp_sortie_hospitalisation('nadia.idrissi@email.com', '2026-12-01 10:00:00');


-- ============================================================================
-- 8. MODULE 7 : FACTURATION & ENCAISSEMENT
-- ============================================================================
-- Calcul du montant d'un séjour (Hospitalisation n°1 à 800 DH/jour)
SELECT fn_calculer_montant_sejour(1, 800.00) AS montant_sejour_1;

-- Générer une facture pour Amina El Fassi
CALL sp_generer_facture('amina.elfassi@email.com', 1600.00);

-- Encaisser la facture n°3 (impayée) par Carte
CALL sp_encaisser_facture(3, 'Carte');

-- Vue des factures impayées
SELECT * FROM v_factures_impayees;


-- ============================================================================
-- 9. MODULE 8 : RESSOURCES HUMAINES & PLANNING (BOUCLE WHILE, VUE JOUR)
-- ============================================================================
-- Génération automatique d'un planning sur 5 jours (boucle WHILE)
CALL sp_generer_planning_semaine('s.ouazzani@hopital.ma', CURDATE(), 5, 'Matin');

-- Affectation ponctuelle pour aujourd'hui
CALL sp_affecter_planning('m.fassi@hopital.ma', CURDATE(), 'Après-midi');

-- Pointer une absence sur le premier planning créé
SELECT id INTO @id_plan_test FROM planning_personnel ORDER BY id ASC LIMIT 1;
CALL sp_pointer_presence(@id_plan_test, 0);

-- Bilan d'absentéisme du service Urgences pour le mois courant
CALL sp_bilan_absences_service('Urgences', MONTH(CURDATE()), YEAR(CURDATE()));

-- Vue du planning du jour
SELECT * FROM v_planning_jour;


-- ============================================================================
-- 10. TESTS DE SECURITE & BLOCAGES (LIVE DEMO — A EXECUTER UN PAR UN)
-- ============================================================================
-- Décommentez une ligne à la fois pour démontrer les blocages de sécurité :

-- [Trigger Mod. 1] Bloquer la suppression d'un patient avec facture impayée / séjour actif :
-- DELETE FROM Patients WHERE id = 4;

-- [Mod. 5] Bloquer une gravité invalide (SIGNAL SQLSTATE '45000') :
-- CALL sp_admission_urgence('youssef.alami@email.com', 'TresGrave');

-- [Mod. 6] Bloquer l'admission dans une chambre déjà occupée :
-- CALL sp_admettre_hospitalisation('youssef.alami@email.com', 'mansouri@hopital.ma', 'Cardiologie', 'C-205');

-- [Trigger Mod. 6] Bloquer une date de sortie antérieure à la date d'entrée :
-- UPDATE Hospitalisations SET date_sortie = '2020-01-01 00:00:00' WHERE id = 1;

-- [Mod. 7] Bloquer le double paiement d'une facture déjà payée :
-- CALL sp_encaisser_facture(1, 'Espèces');

-- [Mod. 8] Bloquer l'affectation d'un employé inactif (Rachid Kettani) :
-- CALL sp_affecter_planning('r.kettani@hopital.ma', CURDATE(), 'Nuit');
