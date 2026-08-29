==========================================================
-- SQL Murder Mystery Investigation
-- Investigation Murder case in SQL City
==========================================================


  
import kagglehub
# Download latest version
path = kagglehub.dataset_download("johnp47/sql-murder-mystery-database")
print("Path to dataset files:", path)

print(os.listdir(path))

import sqlite3
conn = sqlite3.connect(
    "/kaggle/input/datasets/johnp47/sql-murder-mystery-database/sql-murder-mystery.db"
  )
print("Database connected successfully!")

cursor = conn.cursor()
cursor.execute("""
SELECT name
FROM sqlite_master
WHERE type = 'table';
""")
cursor.fetchall()


-- 1- Find the murder report:
SELECT *
FROM crime_scene_report
WHERE city = 'SQL City'
AND type = 'murder';

SELECT *
FROM crime_scene_report
WHERE city = 'SQL City'
AND type = 'murder'
AND date = 20180115;

-- The report identified two witnesses.
-- The first witness lives at the last house on Northwestern Dr.
-- The second witness is Annabel, who lives on Franklin Ave.

-- 2- first witness:

SELECT name, address_number, address_street_name
FROM person
WHERE address_street_name = 'Northwestern Dr'
ORDER BY address_number DESC
LIMIT 1;

-- The first witness is Morty Schapiro and lives at 4919 Northwestern Dr.


-- 3- second witness 
SELECT name, address_number, address_street_name
FROM person
WHERE name LIKE 'Annabel%'
AND address_street_name = 'Franklin Ave';

-- second witness is Annabel Miller and lives at 103 Franklin Ave


-- 4- witness interviews

SELECT p.name, i.transcript
FROM person AS p
INNER JOIN interview AS i
    ON p.id = i.person_id
WHERE p.name IN ('Morty Schapiro', 'Annabel Miller');

--Morty Schapiro:
-- A man leaving the scene with a Get Fit Now Gym bag,his car with a plate that included "H42W" and  car's plate contained "H42W".

--Annabel Miller
-- recognized the killer from her gym, she saw him working out on January 9th.



-- 5. Identify gym members matching the witness description

SELECT id, person_id, name, membership_status
FROM get_fit_now_member
WHERE id LIKE '48Z%'
AND membership_status = 'gold';


-- Two gold members matched the gym bag clue: 1- Joe Germuska 2- Jeremy Bowers.


-- 6. Use the car plate clue to identify the killer

SELECT p.name, f.id, p.license_id, d.plate_number
FROM person p
INNER JOIN get_fit_now_member f
    ON p.id = f.person_id
INNER JOIN drivers_license d
    ON p.license_id = d.id
WHERE f.id LIKE '48Z%'
AND f.membership_status = 'gold'
AND d.plate_number LIKE '%H42W%';

-- Jeremy Bowers matched both witness clues:
-- A gold gym membership starting with "48Z"
-- and a car plate containing "H42W".

-- 7.Jeremy Bowers' interview

SELECT p.name, i.transcript
FROM person p
INNER JOIN interview i
ON p.id = i.person_id
WHERE p.name = 'Jeremy Bowers';

-- Finding:
-- Jeremy was hired by a wealthy woman.
-- She had red hair, drove a Tesla Model S, was approximately 65–67 inches tall, and attended the SQL Symphony Concert three times in December 2017.


-- 8. Identify suspects matching Jeremy's description

SELECT id, gender, height, hair_color, car_make, car_model, age
FROM drivers_license
WHERE (height = 65 OR height = 67)
AND gender = 'female'
AND hair_color = 'red'
AND car_make = 'Tesla'
AND car_model = 'Model S';

-- Three women matched the physical and vehicle description:
-- Red Korb, Regina George, and Miranda Priestly.

-- 9. Verify concert attendance

SELECT p.name, COUNT(*) AS counting
FROM person p
INNER JOIN facebook_event_checkin e
    ON p.id = e.person_id
WHERE e.person_id = 99716
AND e.event_name = 'SQL Symphony Concert'
AND e.date LIKE '201712%'
GROUP BY p.name
HAVING counting = 3;

 --Miranda Priestly attended the SQL Symphony Concert
-- three times in December 2017, matching Jeremy's statement.


-- Final Conclusion:
-- Based on the witness statements, gym membership records,
-- vehicle information, and event attendance history,
-- Miranda Priestly was identified as the woman who hired
-- Jeremy Bowers.



