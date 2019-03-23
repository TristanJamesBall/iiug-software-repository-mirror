-- @(#)bom.sql	1.3 93/02/27
-- Parts explosion (schema and data)

CREATE TABLE parts
(
	pno		CHAR(3) NOT NULL
			PRIMARY KEY CONSTRAINT pk_part,
	pname	VARCHAR(30) NOT NULL
);

INSERT INTO parts VALUES("P02", "Pump Vanes");
INSERT INTO parts VALUES("P10", "Pump Assembly");
INSERT INTO parts VALUES("P11", "Pump Rotor");
INSERT INTO parts VALUES("P12", "Pump Housing A");
INSERT INTO parts VALUES("P13", "Pump Seals");
INSERT INTO parts VALUES("P14", "Pump Housing B");
INSERT INTO parts VALUES("P16", "Annealed flange 5D");
INSERT INTO parts VALUES("P17", "Base Assembly P");
INSERT INTO parts VALUES("P18", "Baseplate R3");
INSERT INTO parts VALUES("P19", "3mm D x 70mm Rotor Shaft");
INSERT INTO parts VALUES("P21", "Mounting Plate R3");
INSERT INTO parts VALUES("P23", "Vane Springs");
INSERT INTO parts VALUES("P24", "4mm x M1.5 Bolt");
INSERT INTO parts VALUES("P26", "3mm x M1.2 Bolt");
INSERT INTO parts VALUES("P27", "Base Bearing");
INSERT INTO parts VALUES("P28", "Bearing Outer Case");
INSERT INTO parts VALUES("P29", "Bearing Inner Case");
INSERT INTO parts VALUES("P30", "0.35mm Ball Bearings");
INSERT INTO parts VALUES("P32", "6mm D x 37mm Connecting hose");
INSERT INTO parts VALUES("P33", "6mm Jubilee clip");
INSERT INTO parts VALUES("P34", "3mm x M1.5 Bolt");
INSERT INTO parts VALUES("P35", "M1.5 Nut");
INSERT INTO parts VALUES("P36", "6mm Jubilee clip body");
INSERT INTO parts VALUES("P07", "6mm D x 37mm Hose Assembly");
INSERT INTO parts VALUES("P68", "12mm D x 30T Cog (3mm bore)");
INSERT INTO parts VALUES("P39", "47mm D x 150T Cog (6mm bore)");
INSERT INTO parts VALUES("P40", "2mm x M1.2 Grub Screw");
INSERT INTO parts VALUES("P41", "Bearing Cage");
INSERT INTO parts VALUES("P45", "6mm shakeproof washer");
INSERT INTO parts VALUES("P47", "Annealed flange 6B");
INSERT INTO parts VALUES("P49", "Pump Sub-assembly");
INSERT INTO parts VALUES("P55", "13mm x M2.5 Bolt");
INSERT INTO parts VALUES("P56", "Baseplate type A");
INSERT INTO parts VALUES("P62", "Widget Sub-assembly A");
INSERT INTO parts VALUES("P71", "Widget Assembly");
INSERT INTO parts VALUES("P72", "Pump Vane Housing");
INSERT INTO parts VALUES("P74", "25mm x M6 Bolt");
INSERT INTO parts VALUES("P85", "1.5mm Shakeproof Washer");
INSERT INTO parts VALUES("P88", "Baseplate type B");
INSERT INTO parts VALUES("P93", "Widget Sub-assembly B");

CREATE TABLE bom 
(
    p1		CHAR(3) NOT NULL
			REFERENCES parts  CONSTRAINT f1_bom,
    p2		CHAR(3) NOT NULL
			REFERENCES parts  CONSTRAINT f2_bom,
    qty		INTEGER NOT NULL,
    PRIMARY KEY (p1,p2) CONSTRAINT pk_bom
);

INSERT INTO bom VALUES("P71", "P62", 2);		-- Widget Assembly
INSERT INTO bom VALUES("P71", "P93", 1);
INSERT INTO bom VALUES("P71", "P74", 4);
INSERT INTO bom VALUES("P71", "P45", 3);
INSERT INTO bom VALUES("P71", "P49", 1);
INSERT INTO bom VALUES("P62", "P74", 2);		-- Widget Sub-assembly A
INSERT INTO bom VALUES("P62", "P56", 1);
INSERT INTO bom VALUES("P62", "P47", 2);
INSERT INTO bom VALUES("P93", "P74", 6);		-- Widget Sub-assembly B
INSERT INTO bom VALUES("P93", "P45", 6);
INSERT INTO bom VALUES("P93", "P47", 3);
INSERT INTO bom VALUES("P93", "P88", 1);
INSERT INTO bom VALUES("P49", "P74", 10);		-- Pump Sub-assembly
INSERT INTO bom VALUES("P49", "P45", 10);
INSERT INTO bom VALUES("P49", "P10", 2);
INSERT INTO bom VALUES("P49", "P07", 2);
INSERT INTO bom VALUES("P49", "P39", 1);
INSERT INTO bom VALUES("P49", "P40", 3);
INSERT INTO bom VALUES("P10", "P11", 1);		-- Pump Assembly
INSERT INTO bom VALUES("P10", "P12", 1);
INSERT INTO bom VALUES("P10", "P13", 2);
INSERT INTO bom VALUES("P10", "P14", 1);
INSERT INTO bom VALUES("P10", "P55", 16);
INSERT INTO bom VALUES("P10", "P16", 2);
INSERT INTO bom VALUES("P10", "P17", 1);
INSERT INTO bom VALUES("P10", "P18", 1);
INSERT INTO bom VALUES("P10", "P07", 2);
INSERT INTO bom VALUES("P10", "P68", 1);
INSERT INTO bom VALUES("P10", "P40", 1);
INSERT INTO bom VALUES("P11", "P19", 1);		-- Rotor
INSERT INTO bom VALUES("P11", "P02", 4);
INSERT INTO bom VALUES("P11", "P72", 1);
INSERT INTO bom VALUES("P11", "P23", 8);
INSERT INTO bom VALUES("P11", "P24", 8);
INSERT INTO bom VALUES("P11", "P85", 8);
INSERT INTO bom VALUES("P11", "P26", 4);
INSERT INTO bom VALUES("P18", "P21", 2);		-- Baseplate R3
INSERT INTO bom VALUES("P18", "P24", 4);
INSERT INTO bom VALUES("P18", "P26", 4);
INSERT INTO bom VALUES("P18", "P27", 1);
INSERT INTO bom VALUES("P27", "P28", 1);		-- Base Bearing R3
INSERT INTO bom VALUES("P27", "P29", 1);
INSERT INTO bom VALUES("P27", "P30", 12);
INSERT INTO bom VALUES("P27", "P41", 1);
INSERT INTO bom VALUES("P07", "P32", 1);		-- Hose Assembly
INSERT INTO bom VALUES("P07", "P33", 2);
INSERT INTO bom VALUES("P33", "P34", 1);		-- Jubilee Clip
INSERT INTO bom VALUES("P33", "P35", 1);
INSERT INTO bom VALUES("P33", "P36", 1);
