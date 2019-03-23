-- @(#)pp.sql	1.1 93/02/27
-- @(#)Table and Data for Part Explosion Experiments

CREATE TABLE pp
(
	major_p	CHAR(2) NOT NULL,
	minor_p CHAR(2) NOT NULL
);

INSERT INTO pp (major_p, minor_p) VALUES ("P1", "P2");
INSERT INTO pp (major_p, minor_p) VALUES ("P1", "P3");
INSERT INTO pp (major_p, minor_p) VALUES ("P1", "P4");
INSERT INTO pp (major_p, minor_p) VALUES ("P2", "P3");
INSERT INTO pp (major_p, minor_p) VALUES ("P2", "P5");
INSERT INTO pp (major_p, minor_p) VALUES ("P3", "P5");
INSERT INTO pp (major_p, minor_p) VALUES ("P3", "P6");
INSERT INTO pp (major_p, minor_p) VALUES ("P4", "P3");
INSERT INTO pp (major_p, minor_p) VALUES ("P4", "P6");
INSERT INTO pp (major_p, minor_p) VALUES ("P7", "P8");
INSERT INTO pp (major_p, minor_p) VALUES ("P7", "P9");
