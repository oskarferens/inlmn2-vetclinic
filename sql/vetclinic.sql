-- Inlämningsuppgift 2 - vetclinic

-- ===== Del A =====

-- 2.
DROP DATABASE IF EXISTS vetclinic;
CREATE DATABASE vetclinic;
USE vetclinic;

CREATE TABLE owner (
                       owner_id INT AUTO_INCREMENT PRIMARY KEY,
                       name     VARCHAR(100) NOT NULL,
                       phone    VARCHAR(20)
);

CREATE TABLE pet (
                     pet_id   INT AUTO_INCREMENT PRIMARY KEY,
                     name     VARCHAR(50),
                     species  VARCHAR(50),
                     owner_id INT NOT NULL,
                     CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES owner (owner_id)
);

CREATE TABLE visit (
                       visit_id   INT AUTO_INCREMENT PRIMARY KEY,
                       pet_id     INT NOT NULL,
                       visit_date DATE NOT NULL,
                       diagnosis  VARCHAR(100),
                       fee        DECIMAL(8, 2), -- decimal for money
                       CONSTRAINT fk_visit_pet FOREIGN KEY (pet_id) REFERENCES pet (pet_id)
);

SHOW TABLES;

-- 3.
INSERT INTO owner (name, phone) VALUES ('Anna Berg', '070-111 11 11');
INSERT INTO owner (name, phone) VALUES ('Erik Holm', '070-222 22 22');
INSERT INTO owner (name, phone) VALUES ('Sara Lind', '070-333 33 33');

INSERT INTO pet (name, species, owner_id) VALUES ('Rex', 'Hund', 1);
INSERT INTO pet (name, species, owner_id) VALUES ('Misse', 'Katt', 1);
INSERT INTO pet (name, species, owner_id) VALUES ('Bella', 'Hund', 2);
INSERT INTO pet (name, species, owner_id) VALUES ('Pelle', 'Kanin', 3);

INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (1, '2026-01-10', 'Vaccination', 450);
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (1, '2026-03-02', 'Klokklippning', 150);
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (2, '2026-02-14', 'Öroninflammation', 600);
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (3, '2026-01-20', 'Hälta', 800);
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (3, '2026-04-05', 'Kontroll', 300);
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (4, '2026-02-28', 'Tandkontroll', 350);

-- me + my pet (fake phone number)
INSERT INTO owner (name, phone) VALUES ('Oskar Ferens', '070-444 44 44');
INSERT INTO pet (name, species, owner_id) VALUES ('Simba', 'Katt', 4);

SELECT COUNT(*) FROM owner; -- 4
SELECT COUNT(*) FROM pet;   -- 5
SELECT COUNT(*) FROM visit; -- 6

-- check that the original table can be rebuilt with joins
SELECT o.name, o.phone, p.name, p.species, v.visit_date, v.diagnosis, v.fee
FROM visit v
         JOIN pet p ON p.pet_id = v.pet_id
         JOIN owner o ON o.owner_id = p.owner_id
ORDER BY o.name, p.name, v.visit_date;

-- ===== Del B =====

-- 4.
ALTER TABLE pet MODIFY name VARCHAR(50) NOT NULL;
ALTER TABLE owner ADD CONSTRAINT uq_owner_phone UNIQUE (phone);
ALTER TABLE visit ADD CONSTRAINT chk_visit_fee CHECK (fee >= 0);

SHOW CREATE TABLE pet;
SHOW CREATE TABLE owner;
SHOW CREATE TABLE visit;

-- 5. these should fail
-- foreign key (owner 999 doesn't exist)
INSERT INTO pet (name, species, owner_id) VALUES ('Ghost', 'Katt', 999);
-- error:

-- check (negative fee)
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (1, '2026-05-01', 'Kontroll', -100);
-- error:

-- unique (Anna's phone)
INSERT INTO owner (name, phone) VALUES ('Anna Kopia', '070-111 11 11');
-- error:

-- 6. new owner takes over Pelle (pet_id 4) - run all 4 lines together
START TRANSACTION;
INSERT INTO owner (name, phone) VALUES ('Lisa Ek', '070-555 55 55');
UPDATE pet SET owner_id = LAST_INSERT_ID() WHERE pet_id = 4;
COMMIT;

SELECT p.name, o.name
FROM pet p
         JOIN owner o ON o.owner_id = p.owner_id
WHERE p.pet_id = 4;

-- ===== Del D - run after the java part =====

-- 9.
CREATE TABLE species (
                         species_id INT AUTO_INCREMENT PRIMARY KEY,
                         name       VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO species (name)
SELECT DISTINCT species FROM pet;

ALTER TABLE pet ADD COLUMN species_id INT;

UPDATE pet p
    JOIN species s ON s.name = p.species
    SET p.species_id = s.species_id;

SELECT * FROM pet WHERE species_id IS NULL; -- should be empty

ALTER TABLE pet
    MODIFY species_id INT NOT NULL,
    ADD CONSTRAINT fk_pet_species FOREIGN KEY (species_id) REFERENCES species (species_id);

ALTER TABLE pet DROP COLUMN species;

SELECT p.name, s.name
FROM pet p
         JOIN species s ON s.species_id = p.species_id;

-- should fail now (species 999 doesn't exist)
INSERT INTO pet (name, owner_id, species_id) VALUES ('Nemo', 1, 999);
-- error:







SELECT
    (SELECT COUNT(*) FROM owner) AS owners,
    (SELECT COUNT(*) FROM pet)   AS pets,
    (SELECT COUNT(*) FROM visit) AS visits;

SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'vetclinic'
ORDER BY TABLE_NAME;


SELECT
    (SELECT COUNT(*) FROM owner) AS owners,
    (SELECT COUNT(*) FROM pet)   AS pets,
    (SELECT COUNT(*) FROM visit) AS visits;