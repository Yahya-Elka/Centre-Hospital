USE centre_hospitalier;

-- === TESTS — MODULE 5 : GESTION DES URGENCES & TRIAGE ====
CALL sp_admission_urgence('youssef.alami@email.com', 'Mineur');
CALL sp_admission_urgence('sara.bennani@email.com', 'Critique');
CALL sp_admission_urgence('karim.tazi@email.com', 'Urgent');
CALL sp_admission_urgence('nadia.idrissi@email.com', 'Modere');

CALL sp_file_attente_urgences();

SELECT * FROM v_urgences_24h;

CALL sp_rapport_urgences_24h();

-- 5. Tests des cas d'erreur :
-- CALL sp_admission_urgence('inconnu@email.com', 'Critique');   -- Patient inexistant
-- CALL sp_admission_urgence('youssef.alami@email.com', 'TresGrave'); -- Gravité invalide
-- CALL sp_annuler_urgence(999);                                 -- Urgence inexistante
