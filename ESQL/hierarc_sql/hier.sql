-- @(#)hier.sql	1.2 93/02/27
-- @(#)Table and sample data for illustrating hierarchical data

CREATE TABLE hierarchy
(
	body	INTEGER  NOT NULL,
	name	CHAR(25) NOT NULL,
	boss	INTEGER  NOT NULL
);

INSERT INTO hierarchy VALUES (12, "Sales Manager 3", 25);
INSERT INTO hierarchy VALUES (13, "Sales Person 1", 12);
INSERT INTO hierarchy VALUES (14, "Sales Person 2", 50);
INSERT INTO hierarchy VALUES (16, "Sales Person 4", 61);
INSERT INTO hierarchy VALUES (18, "Sales Person 6", 50);
INSERT INTO hierarchy VALUES (19, "Sales Person 7", 12);
INSERT INTO hierarchy VALUES (21, "Junior Accountant 2", 39);
INSERT INTO hierarchy VALUES (24, "Junior Accountant 5", 48);
INSERT INTO hierarchy VALUES (25, "Sales Director", 71);
INSERT INTO hierarchy VALUES (26, "Junior Accountant 7", 48);
INSERT INTO hierarchy VALUES (27, "Junior Accountant 8", 39);
INSERT INTO hierarchy VALUES (28, "Junior Accountant 9", 39);
INSERT INTO hierarchy VALUES (29, "Accountancy Clerk 1", 72);
INSERT INTO hierarchy VALUES (30, "Accountancy Clerk 2", 24);
INSERT INTO hierarchy VALUES (31, "Technical Director", 71);
INSERT INTO hierarchy VALUES (32, "Accountancy Clerk 4", 90);
INSERT INTO hierarchy VALUES (37, "Accountant 1", 66);
INSERT INTO hierarchy VALUES (38, "Development Manager", 31);
INSERT INTO hierarchy VALUES (39, "Accountant 3", 66);
INSERT INTO hierarchy VALUES (44, "Marketing Director", 71);
INSERT INTO hierarchy VALUES (45, "Junior Accountant 6", 37);
INSERT INTO hierarchy VALUES (48, "Accountant 2", 66);
INSERT INTO hierarchy VALUES (50, "Sales Manager 1", 25);
INSERT INTO hierarchy VALUES (53, "Junior Accountant 4", 48);
INSERT INTO hierarchy VALUES (57, "Sales Person 5", 12);
INSERT INTO hierarchy VALUES (61, "Sales Manager 2", 25);
INSERT INTO hierarchy VALUES (62, "Development Engineer 2", 38);
INSERT INTO hierarchy VALUES (63, "Accountancy Clerk 5", 90);
INSERT INTO hierarchy VALUES (64, "Development Engineer 1", 38);
INSERT INTO hierarchy VALUES (66, "Chief Accountant", 92);
INSERT INTO hierarchy VALUES (71, "President", 0);
INSERT INTO hierarchy VALUES (72, "Junior Accountant 3", 37);
INSERT INTO hierarchy VALUES (82, "Accountancy Clerk 3", 45);
INSERT INTO hierarchy VALUES (85, "Sales Person 3", 61);
INSERT INTO hierarchy VALUES (90, "Junior Accountant 1", 37);
INSERT INTO hierarchy VALUES (92, "Finance Director", 71);
INSERT INTO hierarchy VALUES (94, "Marketing Executive", 44);

CREATE UNIQUE INDEX pk_hierarchy ON hierarchy(body);
