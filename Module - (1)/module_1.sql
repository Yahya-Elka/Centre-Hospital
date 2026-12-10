-- prendre id

delimiter //
create function fn_get_id(p_email varchar(100))
returns int
reads sql data
begin  
    return (select id from Patients where email = p_email);
end //
delimiter ;

-- Fonction de l'age

delimiter //
create function fn_calculer_age_patient(p_email varchar(100))
    returns int
    reads sql data
    begin
        -- variables 
        declare p_id_patient int;
        declare age int;
        declare v_date_naissance date;

        -- get id
        select fn_get_id(p_email) into p_id_patient;

        select date_naissance into v_date_naissance from Patients where id = p_id_patient;
        set age = timestampdiff(year, v_date_naissance, curdate());
        return age;
    end //
delimiter ;


-- Enregitrer pateint 

delimiter //
create procedure sp_enregistrer_patient(
    in p_nom varchar(50),
    in p_prenom varchar(50),
    in p_date_naissance date,
    in p_genre varchar(2),
    in p_adresse varchar(150),
    in p_telephone varchar(20),
    in p_email varchar(100),
    in p_date_enregistrement date,
    out result varchar(20)
)
    begin
            if not exists (select 1 from Patients where email = p_email) then 
                insert into Patients 
                (nom, prenom, date_naissance, genre, adresse, telephone, email, date_enregistrement)
                values 
                (p_nom, p_prenom, p_date_naissance, p_genre, p_adresse, p_telephone, p_email, p_date_enregistrement);
                set result = 'Insertion complet';
            else 
                set result = 'Patient deja insere';
            end if;
        
    end //
delimiter ;


-- Dossier complet patient Serch

delimiter //
create procedure sp_dossier_complet_patient(in p_email varchar(100))
    begin
        -- variables 
        declare p_id_patient int;

        -- get id
        select fn_get_id(p_email) into p_id_patient;

        if p_id_patient is null then 
            select 'Patient introuvable';   
        else

            -- infos personnel
            select *, fn_calculer_age_patient(p_email) as age 
            from Patients where id = p_id_patient;

            -- infos rdv traitement
            select r.id, r.date_rdv, r.motif, r.statut, m.nom as medecin, m.specialite, t.description, t.medicaments_prescrits, t.date_traitement
            from rendez_vous r
            inner join Medecins m on r.id_medecin = m.id
            left join Traitements t on r.id = t.id_rdv
            where r.id_patient = p_id_patient
            order by r.date_rdv desc;

            -- infos hospitaliation
            select h.id, h.date_entree, h.date_sortie, h.service, h.chambre, m.nom as medecin
            from Hospitalisations h
            inner join Medecins m on h.id_medecin = m.id
            where h.id_patient = p_id_patient
            order by h.date_entree desc;

            -- infos facture
            select count(*) as nb_facture, 
            coalesce(sum(montant), 0) as montant_total, 
            coalesce(sum(case when payee = 1 then montant else 0), 0) as montant_paye,
            coalesce(sum(case when payee = 0 then montant else 0), 0) as montant_impaye
            from Factures where id_patient = p_id_patient;

        end if;
    end //
delimiter ;


-- trigger pour la securite des donnees de patient

delimiter //
create trigger trg_before_delete_patient
before delete on Patients
for each row
begin
    if exists (select 1 from Factures where id_patient = old.id and payee = 0) or
    exists (select 1 from Hospitalisations where id_patient = old.id and date_sortie is null) then
    signal sqlstate '45000'
    set message_text = 'error : imposible de supprime ce patient il y a des engagement';
    end if;
end //
delimiter ;

@id_patient 