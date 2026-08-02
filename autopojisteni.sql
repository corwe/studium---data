
ALTER TABLE autopojisteni RENAME COLUMN KIDSDRIV TO pocet_mladych_ridicu;
ALTER TABLE autopojisteni RENAME COLUMN BIRTH TO datum_narozeni;
ALTER TABLE autopojisteni RENAME COLUMN AGE TO vek;
ALTER TABLE autopojisteni RENAME COLUMN HOMEKIDS TO pocet_deti_doma;
ALTER TABLE autopojisteni RENAME COLUMN PARENT1 TO samozivitel_rodic; 
ALTER TABLE autopojisteni RENAME COLUMN MSTATUS TO zenaty_vdana;
ALTER TABLE autopojisteni RENAME COLUMN GENDER TO pohlavi;
ALTER TABLE autopojisteni RENAME COLUMN YOJ TO roky_v_zamestnani;
ALTER TABLE autopojisteni RENAME COLUMN INCOME TO prijem;
ALTER TABLE autopojisteni RENAME COLUMN HOME_VAL TO hodnota_domu;
ALTER TABLE autopojisteni RENAME COLUMN EDUCATION TO nejvyssi_vzdelani;
ALTER TABLE autopojisteni RENAME COLUMN OCCUPATION TO povolani;
ALTER TABLE autopojisteni RENAME COLUMN TRAVTIME TO doba_dojizdeni;
ALTER TABLE autopojisteni RENAME COLUMN CAR_USE TO ucel_vyuziti_auta;
ALTER TABLE autopojisteni RENAME COLUMN BLUEBOOK TO tabulkova_hodnota_auta;
ALTER TABLE autopojisteni RENAME COLUMN CAR_TYPE TO typ_vozidla;
ALTER TABLE autopojisteni RENAME COLUMN RED_CAR TO cervene_auto;
ALTER TABLE autopojisteni RENAME COLUMN CAR_AGE TO stari_auta;
ALTER TABLE autopojisteni RENAME COLUMN TIF TO delka_pojisteni_u_nas;
ALTER TABLE autopojisteni RENAME COLUMN OLDCLAIM TO vyplaceno_za_5_let;
ALTER TABLE autopojisteni RENAME COLUMN CLM_FREQ TO pocet_skod_za_5_let;
ALTER TABLE autopojisteni RENAME COLUMN REVOKED TO ridicak_odebran;
ALTER TABLE autopojisteni RENAME COLUMN MVR_PTS TO trestne_body;
ALTER TABLE autopojisteni RENAME COLUMN CLAIM_FLAG TO aktualni_nehoda;
ALTER TABLE autopojisteni RENAME COLUMN CLM_AMT TO vyse_aktualni_skody;
ALTER TABLE autopojisteni RENAME COLUMN URBANICITY TO typ_lokality;

SELECT *
FROM autopojisteni
LIMIT 1000;

SELECT COUNT(cervene_auto)
FROM autopojisteni
WHERE cervene_auto LIKE "yes";

-- více nehod řidičů co byly bez řidičáku a ti co o něj nikdy nepřišli
SELECT 
    ridicak_odebran,
    COUNT(*) AS celkovy_pocet_ridicu,
    SUM(aktualni_nehoda) AS pocet_nehod,
    ROUND(SUM(aktualni_nehoda) * 100.0 / COUNT(*), 2) AS procento_nehodovosti
FROM autopojisteni
GROUP BY ridicak_odebran;

SELECT 
    aktualni_nehoda,
    COUNT(*) AS pocet_ridicu,
    ROUND(AVG(trestne_body), 2) AS prumerny_pocet_bodu
FROM autopojisteni
GROUP BY aktualni_nehoda;

-- Podle červého auta :D
SELECT 
    cervene_auto,
    COUNT(*) AS celkovy_pocet_aut,
    SUM(aktualni_nehoda) AS pocet_nehod,
    ROUND(SUM(aktualni_nehoda) * 100.0 / COUNT(*), 2) AS procento_nehodovosti
FROM autopojisteni
GROUP BY cervene_auto;

 -- Počet škod podle věku
SELECT vek, SUM(pocet_skod_za_5_let) AS počet_škod
FROM autopojisteni
GROUP BY vek
ORDER BY počet_škod DESC;

-- průměrná částka podle věku
SELECT 
vek,
    COUNT(*) AS celkovy_pocet_aut,
    SUM(aktualni_nehoda) AS pocet_nehod,
    ROUND(SUM(aktualni_nehoda) * 100.0 / COUNT(*), 2) AS procento_nehodovosti,
    ROUND(AVG(CAST(REPLACE(REPLACE(vyse_aktualni_skody, '$', ''), ',', '') AS SIGNED)), 2) AS prumerna_skoda
FROM autopojisteni
GROUP BY vek
order by vek DESC;

-- Podle veku -- nehodovost
SELECT 
    CASE 
        WHEN vek < 25 THEN 'Do 25 let'
        WHEN vek BETWEEN 25 AND 45 THEN '25 - 45 let'
        WHEN vek BETWEEN 46 AND 65 THEN '46 - 65 let'
        ELSE 'Nad 65 let'
    END AS vekova_skupina,
    COUNT(*) AS celkem_ridicu,
    ROUND(SUM(aktualni_nehoda) * 100.0 / COUNT(*), 2) AS procento_nehodovosti
FROM autopojisteni
GROUP BY vekova_skupina
ORDER BY procento_nehodovosti DESC;

-- Podle typu vozidla
SELECT 
    typ_vozidla,
    COUNT(*) AS celkem_aut,
    ROUND(SUM(aktualni_nehoda) * 100.0 / COUNT(*)) AS procento_nehodovosti,
    ROUND(AVG(vyse_aktualni_skody), 0) AS prumerna_skoda_v_dolarech
FROM autopojisteni
GROUP BY typ_vozidla
ORDER BY prumerna_skoda_v_dolarech DESC;


UPDATE autopojisteni
SET vyplaceno_za_5_let = REPLACE(REPLACE(vyplaceno_za_5_let, '$', ''), ',', '');

-- Podle lokality
SELECT 
    typ_lokality,
    COUNT(*) AS celkem_ridicu,
    ROUND(SUM(aktualni_nehoda) * 100.0 / COUNT(*), 2) AS procento_nehodovosti,
    ROUND(AVG(vyse_aktualni_skody), 0) AS prumerna_skoda
FROM autopojisteni
GROUP BY typ_lokality;

SELECT 
    delka_pojisteni_u_nas,
    COUNT(*) AS celkem_ridicu,
    ROUND(SUM(pocet_skod_za_5_let), 2) AS pocet_nehod,
    ROUND(SUM(vyplaceno_za_5_let) / 100 * COUNT(*) , 0) AS celkova_skoda_prumer,
    ROUND(SUM(vyplaceno_za_5_let)) AS celkova_skoda
FROM autopojisteni
GROUP BY delka_pojisteni_u_nas
ORDER BY delka_pojisteni_u_nas DESC;

SELECT 
	CASE
		WHEN trestne_body < 3 THEN 'Do 2 bodů'
        WHEN trestne_body BETWEEN 3 AND 6 THEN '3 - 6 bodů'
        WHEN trestne_body BETWEEN 7 AND 10 THEN '7 - 10 bodů'
		WHEN trestne_body BETWEEN 10 AND 15 THEN '10 - 15 bodů'
        ELSE 'Nad 15 let'
	END AS trestne_body_full,
    SUM(pocet_skod_za_5_let) AS pocet_skod
FROM autopojisteni
	GROUP BY trestne_body_full;


