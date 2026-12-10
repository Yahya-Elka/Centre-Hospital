USE centre_hospitalier;

-- TESTS — MODULE 7 : FACTURATION & ENCAISSEMENT
SELECT
    fn_calculer_montant_sejour(1, 500.00) AS montant_sejour_1;

SELECT
    fn_calculer_montant_sejour(2, 800.00) AS montant_sejour_2_en_cours;

CALL sp_generer_facture('youssef.alami@email.com', fn_calculer_montant_sejour(1, 500.00));

SELECT * FROM v_factures_impayees;

CALL sp_encaisser_facture(3, 'Chèque');
:
-- SELECT fn_calculer_montant_sejour(999, 500.00);                  
-- CALL sp_generer_facture('youssef.alami@email.com', -100.00);     
-- CALL sp_encaisser_facture(1, 'Carte');                         
-- CALL sp_encaisser_facture(4, 'Bitcoin');                         
-- CALL sp_annuler_facture(1);                                      
