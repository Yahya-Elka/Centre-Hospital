-- changer le statut d'un medecin

delimiter //

create procedure sp_changer_statut_medecin(
    in v_email varchar(100),
    in new_statut varchar(20),
    out result varchar(100)
)
begin
    declare v_id_medecin int;
    declare old_statut varchar(20);

    -- njibo id w statut l-qdim men table Medecins
    select id, statut into v_id_medecin, old_statut 
    from Medecins 
    where email = v_email;

    if v_id_medecin is null then
        set result = 'Medecin introuvable';
    elseif new_statut not in ('Disponible', 'En consultation', 'En congé', 'De garde') then
        set result = 'Erreur de saisie du statut';
    elseif old_statut = new_statut then
        set result = 'Le medecin a deja ce statut';
    else
        if new_statut = 'En congé' and exists (
            select 1 from rendez_vous 
            where id_medecin = v_id_medecin 
              and date(date_rdv) between curdate() and date_add(curdate(), interval 2 day)
        ) then
            set result = 'Impossible de prendre conge, il y a des engagements';
        else
            update Medecins 
            set statut = new_statut 
            where id = v_id_medecin;
            
            set result = 'Statut mis a jour avec succes';
        end if;
    end if;
end //

delimiter ;


-- Rechercher medecins disponibles

delimiter //

create procedure sp_rechercher_medecins_disponibles(
    in v_specialite varchar(100),
    out result varchar(100)
)
begin 
    if not exists (select 1 from Medecins where specialite = v_specialite) then
        set result = 'Specialite introuvable';
    elseif not exists (
        select 1 from Medecins 
        where specialite = v_specialite 
          and statut in ('Disponible', 'De garde')
    ) then
        set result = 'Aucun medecin disponible pour cette specialite';
    else
        select 
            m.id,
            m.nom, 
            m.prenom, 
            m.email, 
            m.statut, 
            count(r.id) as nb_rdv_aujourdhui
        from Medecins m
        left join rendez_vous r 
            on m.id = r.id_medecin 
            and date(r.date_rdv) = curdate()
        where m.specialite = v_specialite 
          and m.statut in ('Disponible', 'De garde')
        group by m.id, m.nom, m.prenom, m.email, m.statut
        order by nb_rdv_aujourdhui asc;

        set result = 'Les medecins disponibles sont affiches';
    end if;
end //

delimiter ;