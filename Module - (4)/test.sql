USE centre_hospitalier;

-- TESTS - MODULE 4 : CONSULTATIONS & PRESCRIPTIONS MEDICALES

-- 1. Enregistrer un traitement pour un rendez-vous Planifie (ex : id = 3)
-- (Execute avant d'annuler le RDV 3, ou utilise l'ID d'un nouveau RDV planifie)
CALL sp_enregistrer_traitement(
    3,
    'Douleurs thoraciques legeres, repos recommande',
    'Aspirine 100mg, Magnesium 300mg'
);

-- 2. Consulter l'historique des prescriptions d'un patient
CALL sp_historique_prescriptions_patient(1);
CALL sp_historique_prescriptions_patient(2);

-- 3. Tests des cas d'erreur (decommente une ligne a la fois) :
-- CALL sp_enregistrer_traitement(999, 'Test', 'Test');  -- RDV inexistant
-- CALL sp_enregistrer_traitement(4, 'Test', 'Test');    -- RDV Annule
-- CALL sp_enregistrer_traitement(1, 'Test', 'Test');    -- RDV deja Termine
-- CALL sp_historique_prescriptions_patient(999);        -- Patient inexistant
