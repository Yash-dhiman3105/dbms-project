-- 1. DATABASE SETUP
CREATE DATABASE IF NOT EXISTS airport_lost_found;
USE airport_lost_found;

-- 2. TABLE CREATION (PHASE 3 FINAL MYSQL SCHEMA: 14 TABLES)

CREATE TABLE Airport (
    Airport_ID INT PRIMARY KEY,
    Airport_Name VARCHAR(120) NOT NULL,
    Airport_Code VARCHAR(10) NOT NULL UNIQUE,
    City VARCHAR(80) NOT NULL,
    Country VARCHAR(80) NOT NULL,
    Address VARCHAR(255),
    Contact_Number VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE Terminal (
    Terminal_ID INT PRIMARY KEY,
    Airport_ID INT NOT NULL,
    Terminal_Name VARCHAR(80) NOT NULL,
    Terminal_Number VARCHAR(10) NOT NULL,
    Terminal_Type VARCHAR(40),
    Operating_Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT uq_terminal_no UNIQUE (Airport_ID, Terminal_Number),
    CONSTRAINT fk_terminal_airport FOREIGN KEY (Airport_ID)
        REFERENCES Airport(Airport_ID),
    CONSTRAINT chk_terminal_status CHECK
        (Operating_Status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE'))
) ENGINE=InnoDB;

CREATE TABLE Passenger (
    Passenger_ID INT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Middle_Name VARCHAR(60),
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(120) UNIQUE,
    Identification_Type VARCHAR(30) NOT NULL,
    Identification_Number VARCHAR(60) NOT NULL,
    Nationality VARCHAR(60)
) ENGINE=InnoDB;

CREATE TABLE PassengerPhone (
    Passenger_ID INT NOT NULL,
    Phone_Number VARCHAR(20) NOT NULL,
    Phone_Label VARCHAR(20) DEFAULT 'Primary',
    PRIMARY KEY (Passenger_ID, Phone_Number),
    CONSTRAINT fk_phone_passenger FOREIGN KEY (Passenger_ID)
        REFERENCES Passenger(Passenger_ID)
) ENGINE=InnoDB;

CREATE TABLE Location (
    Location_ID INT PRIMARY KEY,
    Terminal_ID INT NOT NULL,
    Location_Name VARCHAR(100) NOT NULL,
    Location_Type VARCHAR(40) NOT NULL,
    Floor_Number VARCHAR(20),
    Gate_Number VARCHAR(20),
    Zone VARCHAR(30),
    Description VARCHAR(255),
    CONSTRAINT fk_location_terminal FOREIGN KEY (Terminal_ID)
        REFERENCES Terminal(Terminal_ID)
) ENGINE=InnoDB;

CREATE TABLE Staff (
    Staff_ID INT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Phone_Number VARCHAR(20),
    Department VARCHAR(80) NOT NULL,
    Job_Title VARCHAR(80) NOT NULL,
    Employment_Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT chk_staff_status CHECK
        (Employment_Status IN ('ACTIVE', 'INACTIVE', 'ON_LEAVE'))
) ENGINE=InnoDB;

CREATE TABLE LostItem (
    Lost_Item_ID INT PRIMARY KEY,
    Item_Category VARCHAR(60) NOT NULL,
    Item_Name VARCHAR(100) NOT NULL,
    Brand VARCHAR(80),
    Model VARCHAR(80),
    Colour VARCHAR(40),
    Description VARCHAR(255),
    Serial_Number VARCHAR(100),
    Approximate_Value DECIMAL(10,2),
    Lost_Date DATE NOT NULL,
    Lost_Time TIME,
    Item_Status VARCHAR(25) NOT NULL DEFAULT 'REPORTED',
    Lost_Location_ID INT NOT NULL,
    CONSTRAINT fk_lost_location FOREIGN KEY (Lost_Location_ID)
        REFERENCES Location(Location_ID),
    CONSTRAINT chk_lost_value CHECK
        (Approximate_Value IS NULL OR Approximate_Value >= 0)
) ENGINE=InnoDB;

CREATE TABLE FoundItem (
    Found_Item_ID INT PRIMARY KEY,
    Item_Category VARCHAR(60) NOT NULL,
    Item_Name VARCHAR(100) NOT NULL,
    Brand VARCHAR(80),
    Model VARCHAR(80),
    Colour VARCHAR(40),
    Description VARCHAR(255),
    Serial_Number VARCHAR(100),
    Found_Date DATE NOT NULL,
    Found_Time TIME,
    Storage_Reference VARCHAR(50) UNIQUE,
    Item_Status VARCHAR(25) NOT NULL DEFAULT 'IN_STORAGE',
    Security_Flag BOOLEAN NOT NULL DEFAULT FALSE,
    Registered_By_Staff_ID INT NOT NULL,
    Found_Location_ID INT NOT NULL,
    CONSTRAINT fk_found_staff FOREIGN KEY (Registered_By_Staff_ID)
        REFERENCES Staff(Staff_ID),
    CONSTRAINT fk_found_location FOREIGN KEY (Found_Location_ID)
        REFERENCES Location(Location_ID)
) ENGINE=InnoDB;

CREATE TABLE Report (
    Report_ID INT PRIMARY KEY,
    Report_Date DATE NOT NULL,
    Report_Time TIME,
    Report_Type VARCHAR(20) NOT NULL,
    Report_Description VARCHAR(255),
    Report_Status VARCHAR(25) NOT NULL DEFAULT 'OPEN',
    Passenger_ID INT NOT NULL,
    Lost_Item_ID INT NOT NULL UNIQUE,
    CONSTRAINT fk_report_passenger FOREIGN KEY (Passenger_ID)
        REFERENCES Passenger(Passenger_ID),
    CONSTRAINT fk_report_lost_item FOREIGN KEY (Lost_Item_ID)
        REFERENCES LostItem(Lost_Item_ID),
    CONSTRAINT chk_report_type CHECK
        (Report_Type IN ('LOST', 'FOUND', 'OTHER'))
) ENGINE=InnoDB;

CREATE TABLE Claim (
    Claim_ID INT PRIMARY KEY,
    Claim_Date DATE NOT NULL,
    Claim_Time TIME,
    Claim_Status VARCHAR(25) NOT NULL DEFAULT 'PENDING',
    Claim_Description VARCHAR(255),
    Proof_Description VARCHAR(255),
    Passenger_ID INT NOT NULL,
    Found_Item_ID INT NOT NULL,
    CONSTRAINT fk_claim_passenger FOREIGN KEY (Passenger_ID)
        REFERENCES Passenger(Passenger_ID),
    CONSTRAINT fk_claim_found_item FOREIGN KEY (Found_Item_ID)
        REFERENCES FoundItem(Found_Item_ID)
) ENGINE=InnoDB;

CREATE TABLE SecurityOfficer (
    Security_Officer_ID INT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Badge_Number VARCHAR(30) NOT NULL UNIQUE,
    Department VARCHAR(80) NOT NULL,
    Contact_Number VARCHAR(20),
    Clearance_Level VARCHAR(30) NOT NULL,
    Employment_Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
) ENGINE=InnoDB;

CREATE TABLE Verification (
    Verification_ID INT PRIMARY KEY,
    Verification_Date DATE NOT NULL,
    Verification_Time TIME,
    Verification_Type VARCHAR(40) NOT NULL,
    Verification_Result VARCHAR(25) NOT NULL,
    Verification_Notes VARCHAR(255),
    Claim_ID INT NOT NULL,
    Security_Officer_ID INT NOT NULL,
    CONSTRAINT fk_verification_claim FOREIGN KEY (Claim_ID)
        REFERENCES Claim(Claim_ID),
    CONSTRAINT fk_verification_officer FOREIGN KEY (Security_Officer_ID)
        REFERENCES SecurityOfficer(Security_Officer_ID)
) ENGINE=InnoDB;

CREATE TABLE Handover (
    Handover_ID INT PRIMARY KEY,
    Handover_Date DATE NOT NULL,
    Handover_Time TIME,
    Handover_Method VARCHAR(40) NOT NULL,
    Receipt_Number VARCHAR(40) NOT NULL UNIQUE,
    Handover_Notes VARCHAR(255),
    Claim_ID INT NOT NULL UNIQUE,
    Staff_ID INT NOT NULL,
    CONSTRAINT fk_handover_claim FOREIGN KEY (Claim_ID)
        REFERENCES Claim(Claim_ID),
    CONSTRAINT fk_handover_staff FOREIGN KEY (Staff_ID)
        REFERENCES Staff(Staff_ID)
) ENGINE=InnoDB;

CREATE TABLE ItemMatch (
    Lost_Item_ID INT NOT NULL,
    Found_Item_ID INT NOT NULL,
    Match_Date DATE NOT NULL,
    Match_Score DECIMAL(5,2),
    Match_Status VARCHAR(25) NOT NULL DEFAULT 'PENDING',
    Matching_Basis VARCHAR(120),
    Staff_Notes VARCHAR(255),
    PRIMARY KEY (Lost_Item_ID, Found_Item_ID),
    CONSTRAINT fk_match_lost FOREIGN KEY (Lost_Item_ID)
        REFERENCES LostItem(Lost_Item_ID),
    CONSTRAINT fk_match_found FOREIGN KEY (Found_Item_ID)
        REFERENCES FoundItem(Found_Item_ID),
    CONSTRAINT chk_match_score CHECK
        (Match_Score IS NULL OR (Match_Score >= 0 AND Match_Score <= 100))
) ENGINE=InnoDB;

-- 3. PHASE 3 SAMPLE DATA (INSERT PARENT RECORDS BEFORE CHILD RECORDS)

INSERT INTO Airport
    (Airport_ID, Airport_Name, Airport_Code, City, Country, Address, Contact_Number)
VALUES
    (1, 'Indira Gandhi International Airport', 'DEL', 'New Delhi', 'India',
     'New Delhi, Delhi', '011-12345678');

INSERT INTO Terminal
    (Terminal_ID, Airport_ID, Terminal_Name, Terminal_Number, Terminal_Type, Operating_Status)
VALUES
    (10, 1, 'Terminal 3', 'T3', 'INTERNATIONAL', 'ACTIVE');

INSERT INTO Passenger
    (Passenger_ID, First_Name, Middle_Name, Last_Name, Email,
     Identification_Type, Identification_Number, Nationality)
VALUES
    (101, 'Aarav', NULL, 'Sharma', 'aarav@example.com', 'PASSPORT', 'P1234567', 'Indian'),
    (102, 'Diya', NULL, 'Verma', 'diya@example.com', 'AADHAAR', 'XXXX-XXXX-1234', 'Indian');

INSERT INTO PassengerPhone (Passenger_ID, Phone_Number, Phone_Label)
VALUES
    (101, '9876543210', 'Primary'),
    (101, '9123456780', 'Secondary'),
    (102, '9988776655', 'Primary');

INSERT INTO Location
    (Location_ID, Terminal_ID, Location_Name, Location_Type, Floor_Number,
     Gate_Number, Zone, Description)
VALUES
    (201, 10, 'Gate 24 Waiting Area', 'GATE', 'Level 2', '24', 'A', 'Near boarding gate'),
    (202, 10, 'Baggage Claim Counter 5', 'COUNTER', 'Level 1', NULL, 'B',
     'Baggage collection zone');

INSERT INTO Staff
    (Staff_ID, First_Name, Last_Name, Email, Phone_Number,
     Department, Job_Title, Employment_Status)
VALUES
    (301, 'Rohan', 'Mehta', 'rohan.mehta@airport.example', '9000000001',
     'Lost and Found', 'Operations Executive', 'ACTIVE');

INSERT INTO LostItem
    (Lost_Item_ID, Item_Category, Item_Name, Brand, Model, Colour, Description,
     Serial_Number, Approximate_Value, Lost_Date, Lost_Time, Item_Status, Lost_Location_ID)
VALUES
    (401, 'BAG', 'Black Backpack', 'Skybags', 'Urban Pro', 'Black',
     'Backpack with a blue tag', NULL, 3500.00, '2026-11-01', '09:20:00', 'REPORTED', 201);

INSERT INTO FoundItem
    (Found_Item_ID, Item_Category, Item_Name, Brand, Model, Colour, Description,
     Serial_Number, Found_Date, Found_Time, Storage_Reference, Item_Status,
     Security_Flag, Registered_By_Staff_ID, Found_Location_ID)
VALUES
    (501, 'BAG', 'Black Backpack', 'Skybags', 'Urban Pro', 'Black',
     'Black backpack recovered near baggage claim', NULL, '2026-11-01', '10:05:00',
     'ST-DEL-0051', 'IN_STORAGE', FALSE, 301, 202);

INSERT INTO Report
    (Report_ID, Report_Date, Report_Time, Report_Type, Report_Description,
     Report_Status, Passenger_ID, Lost_Item_ID)
VALUES
    (601, '2026-11-01', '09:45:00', 'LOST',
     'Passenger reported a missing backpack', 'OPEN', 101, 401);

INSERT INTO Claim
    (Claim_ID, Claim_Date, Claim_Time, Claim_Status, Claim_Description,
     Proof_Description, Passenger_ID, Found_Item_ID)
VALUES
    (701, '2026-11-02', '11:10:00', 'PENDING',
     'Passenger claims the recovered backpack', 'Blue tag and contents described', 101, 501);

INSERT INTO SecurityOfficer
    (Security_Officer_ID, First_Name, Last_Name, Badge_Number, Department,
     Contact_Number, Clearance_Level, Employment_Status)
VALUES
    (801, 'Neha', 'Kapoor', 'SEC-801', 'Airport Security',
     '9000000002', 'LEVEL_2', 'ACTIVE');

INSERT INTO Verification
    (Verification_ID, Verification_Date, Verification_Time, Verification_Type,
     Verification_Result, Verification_Notes, Claim_ID, Security_Officer_ID)
VALUES
    (901, '2026-11-02', '12:00:00', 'DOCUMENT_AND_ITEM',
     'MATCHED', 'Identity and item details checked', 701, 801);

INSERT INTO Handover
    (Handover_ID, Handover_Date, Handover_Time, Handover_Method, Receipt_Number,
     Handover_Notes, Claim_ID, Staff_ID)
VALUES
    (1001, '2026-11-02', '13:15:00', 'IN_PERSON', 'RCPT-2026-1001',
     'Item handed over after verification', 701, 301);

INSERT INTO ItemMatch
    (Lost_Item_ID, Found_Item_ID, Match_Date, Match_Score, Match_Status,
     Matching_Basis, Staff_Notes)
VALUES
    (401, 501, '2026-11-01', 96.50, 'CONFIRMED',
     'Category, brand, colour and description match', 'Verified by Lost and Found staff');

-- CONSISTENCY RECONCILIATION FOR THE EXISTING PHASE 3 DEMO RECORD:
-- Claim 701 already has Handover 1001, but the Phase 3 sample row leaves it
-- PENDING and FoundItem 501 IN_STORAGE. These updates align the state with the
-- recorded handover and make the Phase 4 cursor's expected output consistent.
UPDATE Claim
SET Claim_Status = 'COMPLETED'
WHERE Claim_ID = 701;

UPDATE FoundItem
SET Item_Status = 'HANDED OVER'
WHERE Found_Item_ID = 501;

-- 4. PHASE 3 VERIFICATION AND INSPECTION QUERIES

-- 4.1 Verify that all 14 tables exist.
SHOW TABLES;

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'airport_lost_found'
ORDER BY TABLE_NAME;

-- 4.2 Inspect selected table structures and constraints.
DESCRIBE Airport;
DESCRIBE PassengerPhone;
DESCRIBE ItemMatch;
SHOW CREATE TABLE Report;
SHOW CREATE TABLE Handover;

-- 4.3 Passenger, report, lost item and lost location.
SELECT p.Passenger_ID,
       CONCAT(p.First_Name, ' ', p.Last_Name) AS Passenger_Name,
       r.Report_ID, r.Report_Date, r.Report_Status,
       li.Item_Name, li.Item_Category, loc.Location_Name AS Lost_At
FROM Passenger p
JOIN Report r ON r.Passenger_ID = p.Passenger_ID
JOIN LostItem li ON li.Lost_Item_ID = r.Lost_Item_ID
JOIN Location loc ON loc.Location_ID = li.Lost_Location_ID;

-- 4.4 Found item, claim, verification and security officer.
SELECT c.Claim_ID, fi.Item_Name, c.Claim_Status,
       v.Verification_Result,
       CONCAT(so.First_Name, ' ', so.Last_Name) AS Verified_By
FROM Claim c
JOIN FoundItem fi ON fi.Found_Item_ID = c.Found_Item_ID
LEFT JOIN Verification v ON v.Claim_ID = c.Claim_ID
LEFT JOIN SecurityOfficer so
       ON so.Security_Officer_ID = v.Security_Officer_ID;

-- 4.5 Handover with staff and receipt.
SELECT h.Handover_ID, h.Receipt_Number, h.Handover_Date,
       h.Handover_Method,
       CONCAT(s.First_Name, ' ', s.Last_Name) AS Handed_Over_By
FROM Handover h
JOIN Staff s ON s.Staff_ID = h.Staff_ID;

-- 4.6 M:N lost-item/found-item matching relation.
SELECT li.Lost_Item_ID, li.Item_Name AS Lost_Item,
       fi.Found_Item_ID, fi.Item_Name AS Found_Item,
       im.Match_Score, im.Match_Status
FROM ItemMatch im
JOIN LostItem li ON li.Lost_Item_ID = im.Lost_Item_ID
JOIN FoundItem fi ON fi.Found_Item_ID = im.Found_Item_ID;

-- 4.7 Verify multivalued passenger phone records.
SELECT p.Passenger_ID, p.First_Name, pp.Phone_Number, pp.Phone_Label
FROM Passenger p
JOIN PassengerPhone pp ON pp.Passenger_ID = p.Passenger_ID
ORDER BY p.Passenger_ID, pp.Phone_Number;

-- 4.8 Reconstruction check: Report + Passenger + LostItem + Location.
SELECT r.Report_ID, p.Passenger_ID, li.Lost_Item_ID, loc.Location_ID
FROM Report r
JOIN Passenger p ON p.Passenger_ID = r.Passenger_ID
JOIN LostItem li ON li.Lost_Item_ID = r.Lost_Item_ID
JOIN Location loc ON loc.Location_ID = li.Lost_Location_ID;

-- 4.9 Reconstruction check: ItemMatch pair with both item records.
SELECT im.Lost_Item_ID, im.Found_Item_ID,
       li.Item_Name AS Lost_Name, fi.Item_Name AS Found_Name
FROM ItemMatch im
JOIN LostItem li ON li.Lost_Item_ID = im.Lost_Item_ID
JOIN FoundItem fi ON fi.Found_Item_ID = im.Found_Item_ID;

-- 5. PHASE 4 USER-DEFINED FUNCTIONS (CREATE BEFORE PROCEDURES THAT CALL THEM)
DELIMITER $$

DROP FUNCTION IF EXISTS fn_match_score$$
CREATE FUNCTION fn_match_score(
    p_lost_item_id INT,
    p_found_item_id INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_lc VARCHAR(60);
    DECLARE v_fc VARCHAR(60);
    DECLARE v_lb VARCHAR(80);
    DECLARE v_fb VARCHAR(80);
    DECLARE v_lm VARCHAR(80);
    DECLARE v_fm VARCHAR(80);
    DECLARE v_lcol VARCHAR(40);
    DECLARE v_fcol VARCHAR(40);
    DECLARE v_ls VARCHAR(100);
    DECLARE v_fs VARCHAR(100);
    DECLARE v_score DECIMAL(5,2) DEFAULT 0.00;

    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Match score cannot be calculated: lost or found item ID does not exist';
    END;

    SELECT Item_Category, Brand, Model, Colour, Serial_Number
    INTO v_lc, v_lb, v_lm, v_lcol, v_ls
    FROM LostItem
    WHERE Lost_Item_ID = p_lost_item_id;

    SELECT Item_Category, Brand, Model, Colour, Serial_Number
    INTO v_fc, v_fb, v_fm, v_fcol, v_fs
    FROM FoundItem
    WHERE Found_Item_ID = p_found_item_id;

    IF UPPER(v_lc) = UPPER(v_fc) THEN
        SET v_score = v_score + 30;
    END IF;

    IF v_lb IS NOT NULL AND v_fb IS NOT NULL
       AND LOWER(v_lb) = LOWER(v_fb) THEN
        SET v_score = v_score + 20;
    END IF;

    IF v_lm IS NOT NULL AND v_fm IS NOT NULL
       AND LOWER(v_lm) = LOWER(v_fm) THEN
        SET v_score = v_score + 20;
    END IF;

    IF v_lcol IS NOT NULL AND v_fcol IS NOT NULL
       AND LOWER(v_lcol) = LOWER(v_fcol) THEN
        SET v_score = v_score + 15;
    END IF;

    IF v_ls IS NOT NULL AND v_fs IS NOT NULL AND v_ls = v_fs THEN
        SET v_score = v_score + 15;
    END IF;

    RETURN v_score;
END$$

DROP FUNCTION IF EXISTS fn_successful_verification_count$$
CREATE FUNCTION fn_successful_verification_count(p_claim_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_exists
    FROM Claim
    WHERE Claim_ID = p_claim_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Verification count cannot be calculated: claim ID does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Verification
    WHERE Claim_ID = p_claim_id
      AND UPPER(Verification_Result) IN ('PASSED', 'MATCHED');

    RETURN v_count;
END$$

DELIMITER ;

-- 6. PHASE 4 STORED PROCEDURES (4 TOTAL; 2 USE CURSORS)
DELIMITER $$

-- Procedure 1: review all pending/submitted/under-verification claims row by row.
DROP PROCEDURE IF EXISTS sp_review_pending_claims$$
CREATE PROCEDURE sp_review_pending_claims(OUT p_total_rows INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_claim_id INT;
    DECLARE v_passenger_name VARCHAR(130);
    DECLARE v_item_name VARCHAR(100);
    DECLARE v_claim_status VARCHAR(25);
    DECLARE v_rows INT DEFAULT 0;

    DECLARE cur_pending_claims CURSOR FOR
        SELECT c.Claim_ID,
               CONCAT(p.First_Name, ' ', p.Last_Name),
               fi.Item_Name,
               c.Claim_Status
        FROM Claim c
        JOIN Passenger p ON p.Passenger_ID = c.Passenger_ID
        JOIN FoundItem fi ON fi.Found_Item_ID = c.Found_Item_ID
        WHERE UPPER(c.Claim_Status) IN
              ('PENDING', 'SUBMITTED', 'UNDER VERIFICATION')
        ORDER BY c.Claim_Date, c.Claim_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_pending_claims;
        RESIGNAL;
    END;

    SET p_total_rows = 0;
    DROP TEMPORARY TABLE IF EXISTS tmp_pending_claims;

    CREATE TEMPORARY TABLE tmp_pending_claims (
        Claim_ID INT,
        Passenger_Name VARCHAR(130),
        Item_Name VARCHAR(100),
        Claim_Status VARCHAR(25)
    );

    OPEN cur_pending_claims;

    claim_loop: LOOP
        FETCH cur_pending_claims
        INTO v_claim_id, v_passenger_name, v_item_name, v_claim_status;

        IF v_done = 1 THEN
            LEAVE claim_loop;
        END IF;

        INSERT INTO tmp_pending_claims
        VALUES (v_claim_id, v_passenger_name, v_item_name, v_claim_status);

        SET v_rows = v_rows + 1;
    END LOOP;

    CLOSE cur_pending_claims;
    SET p_total_rows = v_rows;

    SELECT * FROM tmp_pending_claims ORDER BY Claim_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_pending_claims;
END$$

-- Procedure 2: count stored found items at each airport location using a cursor.
DROP PROCEDURE IF EXISTS sp_review_found_inventory$$
CREATE PROCEDURE sp_review_found_inventory(OUT p_total_locations INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_location_id INT;
    DECLARE v_location_name VARCHAR(100);
    DECLARE v_item_count INT;
    DECLARE v_rows INT DEFAULT 0;

    DECLARE cur_location_inventory CURSOR FOR
        SELECT l.Location_ID, l.Location_Name, COUNT(fi.Found_Item_ID)
        FROM Location l
        LEFT JOIN FoundItem fi
            ON fi.Found_Location_ID = l.Location_ID
           AND UPPER(fi.Item_Status) <> 'HANDED OVER'
        GROUP BY l.Location_ID, l.Location_Name
        ORDER BY l.Location_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_location_inventory;
        RESIGNAL;
    END;

    SET p_total_locations = 0;
    DROP TEMPORARY TABLE IF EXISTS tmp_location_inventory;

    CREATE TEMPORARY TABLE tmp_location_inventory (
        Location_ID INT,
        Location_Name VARCHAR(100),
        Items_In_Storage INT
    );

    OPEN cur_location_inventory;

    location_loop: LOOP
        FETCH cur_location_inventory
        INTO v_location_id, v_location_name, v_item_count;

        IF v_done = 1 THEN
            LEAVE location_loop;
        END IF;

        INSERT INTO tmp_location_inventory
        VALUES (v_location_id, v_location_name, v_item_count);

        SET v_rows = v_rows + 1;
    END LOOP;

    CLOSE cur_location_inventory;
    SET p_total_locations = v_rows;

    SELECT * FROM tmp_location_inventory ORDER BY Location_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_location_inventory;
END$$

-- Procedure 3: register a claim after validating the passenger and found item.
DROP PROCEDURE IF EXISTS sp_register_claim$$
CREATE PROCEDURE sp_register_claim(
    IN p_claim_id INT,
    IN p_passenger_id INT,
    IN p_found_item_id INT,
    IN p_claim_desc VARCHAR(255),
    IN p_proof_desc VARCHAR(255),
    OUT p_status_msg VARCHAR(150)
)
BEGIN
    DECLARE v_not_found INT DEFAULT 0;
    DECLARE v_passenger_exists INT DEFAULT 0;
    DECLARE v_item_status VARCHAR(25);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_passenger_exists
    FROM Passenger
    WHERE Passenger_ID = p_passenger_id;

    IF v_passenger_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Claim rejected: passenger ID does not exist';
    END IF;

    SET v_not_found = 0;
    SELECT Item_Status INTO v_item_status
    FROM FoundItem
    WHERE Found_Item_ID = p_found_item_id;

    IF v_not_found = 1 OR v_item_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Claim rejected: found item ID does not exist';
    ELSEIF UPPER(v_item_status) <> 'IN_STORAGE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Claim rejected: item is not available for claiming';
    END IF;

    INSERT INTO Claim
        (Claim_ID, Claim_Date, Claim_Time, Claim_Status, Claim_Description,
         Proof_Description, Passenger_ID, Found_Item_ID)
    VALUES
        (p_claim_id, CURDATE(), CURTIME(), 'PENDING', p_claim_desc,
         p_proof_desc, p_passenger_id, p_found_item_id);

    UPDATE FoundItem
    SET Item_Status = 'CLAIMED'
    WHERE Found_Item_ID = p_found_item_id
      AND UPPER(Item_Status) = 'IN_STORAGE';

    COMMIT;
    SET p_status_msg = CONCAT(
        'Claim ', p_claim_id,
        ' registered successfully for Found Item ', p_found_item_id
    );
END$$

-- Procedure 4: approve a claim only after successful security verification.
DROP PROCEDURE IF EXISTS sp_approve_verified_claim$$
CREATE PROCEDURE sp_approve_verified_claim(
    IN p_claim_id INT,
    OUT p_new_status VARCHAR(25),
    OUT p_message VARCHAR(150)
)
BEGIN
    DECLARE v_not_found INT DEFAULT 0;
    DECLARE v_current_status VARCHAR(25);
    DECLARE v_verified_count INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_not_found = 0;
    SELECT Claim_Status INTO v_current_status
    FROM Claim
    WHERE Claim_ID = p_claim_id;

    IF v_not_found = 1 OR v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Approval failed: claim ID does not exist';
    ELSEIF UPPER(v_current_status) IN ('REJECTED', 'CANCELLED', 'COMPLETED') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Approval failed: claim is already closed or rejected';
    END IF;

    SET v_verified_count = fn_successful_verification_count(p_claim_id);

    IF v_verified_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Approval failed: successful security verification is required';
    END IF;

    UPDATE Claim
    SET Claim_Status = 'APPROVED'
    WHERE Claim_ID = p_claim_id;

    COMMIT;
    SET p_new_status = 'APPROVED';
    SET p_message = CONCAT(
        'Claim ', p_claim_id, ' approved after ',
        v_verified_count, ' verified check(s)'
    );
END$$

DELIMITER ;

-- 7. PHASE 4 TRIGGERS (2 TOTAL)
DELIMITER $$

-- Trigger 1: allow verification only for an active officer and an open claim.
DROP TRIGGER IF EXISTS trg_validate_security_officer$$
CREATE TRIGGER trg_validate_security_officer
BEFORE INSERT ON Verification
FOR EACH ROW
BEGIN
    DECLARE v_officer_status VARCHAR(20);
    DECLARE v_claim_status VARCHAR(25);

    SELECT Employment_Status INTO v_officer_status
    FROM SecurityOfficer
    WHERE Security_Officer_ID = NEW.Security_Officer_ID;

    IF v_officer_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Verification rejected: security officer is not active';
    END IF;

    SELECT Claim_Status INTO v_claim_status
    FROM Claim
    WHERE Claim_ID = NEW.Claim_ID;

    IF UPPER(v_claim_status) IN ('REJECTED', 'CANCELLED') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Verification rejected: claim is rejected or cancelled';
    END IF;
END$$

-- Trigger 2: validate handover and synchronize Claim/FoundItem statuses.
DROP TRIGGER IF EXISTS trg_validate_and_update_handover$$
CREATE TRIGGER trg_validate_and_update_handover
AFTER INSERT ON Handover
FOR EACH ROW
BEGIN
    DECLARE v_claim_status VARCHAR(25);
    DECLARE v_found_item_id INT;
    DECLARE v_found_status VARCHAR(25);
    DECLARE v_staff_status VARCHAR(20);
    DECLARE v_passed_count INT DEFAULT 0;

    SELECT Claim_Status, Found_Item_ID
    INTO v_claim_status, v_found_item_id
    FROM Claim
    WHERE Claim_ID = NEW.Claim_ID;

    IF UPPER(v_claim_status) <> 'APPROVED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Handover rejected: claim must be APPROVED';
    END IF;

    SELECT COUNT(*) INTO v_passed_count
    FROM Verification
    WHERE Claim_ID = NEW.Claim_ID
      AND UPPER(Verification_Result) IN ('PASSED', 'MATCHED');

    IF v_passed_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Handover rejected: successful verification is required';
    END IF;

    SELECT Employment_Status INTO v_staff_status
    FROM Staff
    WHERE Staff_ID = NEW.Staff_ID;

    IF v_staff_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Handover rejected: staff member is not active';
    END IF;

    SELECT Item_Status INTO v_found_status
    FROM FoundItem
    WHERE Found_Item_ID = v_found_item_id;

    IF UPPER(v_found_status) = 'HANDED OVER' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Handover rejected: item has already been handed over';
    END IF;

    UPDATE Claim
    SET Claim_Status = 'COMPLETED'
    WHERE Claim_ID = NEW.Claim_ID;

    UPDATE FoundItem
    SET Item_Status = 'HANDED OVER'
    WHERE Found_Item_ID = v_found_item_id;
END$$

DELIMITER ;

-- 8. PHASE 4 FUNCTION AND CURSOR PROCEDURE TEST CALLS
SELECT fn_match_score(401, 501) AS Match_Score;
SELECT fn_successful_verification_count(701) AS Successful_Verifications_For_Claim_701;

CALL sp_review_pending_claims(@pending_count);
SELECT @pending_count AS Pending_Claims_Processed;

CALL sp_review_found_inventory(@location_count);
SELECT @location_count AS Locations_Processed;

-- 9. COMPLETE PHASE 4 END-TO-END TEST (FOUND ITEM 502 -> CLAIM 702 -> HANDOVER 1002)
-- Run this section once after all tables, sample data, functions, procedures and triggers exist.

INSERT INTO FoundItem
    (Found_Item_ID, Item_Category, Item_Name, Brand, Model, Colour, Description,
     Serial_Number, Found_Date, Found_Time, Storage_Reference, Item_Status,
     Security_Flag, Registered_By_Staff_ID, Found_Location_ID)
VALUES
    (502, 'ELECTRONICS', 'Wireless Headphones', 'SoundMax', 'AirPro', 'Black',
     'Black headphones in a case', 'SM-502', CURDATE(), '10:30:00',
     'ST-DEL-0052', 'IN_STORAGE', FALSE, 301, 202);

CALL sp_register_claim(
    702, 102, 502,
    'Passenger claims wireless headphones',
    'Serial SM-502 and case described',
    @reg_msg
);
SELECT @reg_msg AS Registration_Result;

CALL sp_review_pending_claims(@pending_count);
SELECT @pending_count AS Pending_Claims_Processed;

CALL sp_review_found_inventory(@location_count);
SELECT @location_count AS Locations_Processed;

INSERT INTO Verification
    (Verification_ID, Verification_Date, Verification_Time, Verification_Type,
     Verification_Result, Verification_Notes, Claim_ID, Security_Officer_ID)
VALUES
    (902, CURDATE(), CURTIME(), 'DOCUMENT_AND_ITEM', 'PASSED',
     'Serial number and item details verified', 702, 801);

CALL sp_approve_verified_claim(702, @claim_status, @approve_msg);
SELECT @claim_status AS Claim_Status, @approve_msg AS Approval_Message;

INSERT INTO Handover
    (Handover_ID, Handover_Date, Handover_Time, Handover_Method, Receipt_Number,
     Handover_Notes, Claim_ID, Staff_ID)
VALUES
    (1002, CURDATE(), CURTIME(), 'IN_PERSON', 'RCPT-2026-1002',
     'Item returned after successful verification', 702, 301);

SELECT c.Claim_ID, c.Claim_Status, fi.Found_Item_ID, fi.Item_Status
FROM Claim c
JOIN FoundItem fi ON fi.Found_Item_ID = c.Found_Item_ID
WHERE c.Claim_ID = 702;


-- END OF CONSOLIDATED MYSQL SCRIPT
