USE centre_hospitalier;

-- TESTS - MODULE 1 : GESTION DES PATIENTS & DOSSIER MEDICAL

-- 1. Recuperer ID et age d'un patient
SELECT fn_get_id('youssef.alami@email.com') AS id_patient;
SELECT fn_calculer_age_patient('youssef.alami@email.com') AS age_patient;

-- 2. Enregistrer un nouveau patient
CALL sp_enregistrer_patient(
    'El Fassi', 'Omar', '1992-06-18', 'H',
    'Centre Ville, Tanger', '0661234567', 'omar.elfassi@email.com',
    @res
);
SELECT @res AS resultat_insertion;

-- 3. Tester doublon email
CALL sp_enregistrer_patient(
    'El Fassi', 'Omar', '1992-06-18', 'H',
    'Centre Ville, Tanger', '0661234567', 'omar.elfassi@email.com',
    @res
);
SELECT @res AS resultat_doublon;

-- 4. Afficher le dossier complet d'un patient
CALL sp_dossier_complet_patient('youssef.alami@email.com');

-- 5. Tester le trigger trg_before_delete_patient (doit bloquer : patient 3 a une facture impayee)
-- DELETE FROM Patients WHERE id = 3;
