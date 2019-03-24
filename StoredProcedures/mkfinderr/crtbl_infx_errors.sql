create table "informix".infx_errors
  (
    error_no integer,
    error_text varchar(254),
    primary key (error_no)
  ) in datadbs_s3 extent size 16 next size 16 lock mode page;

CREATE PROCEDURE "informix".finderr(p_errorno INTEGER)
RETURNING VARCHAR(254);
DEFINE v_error_text VARCHAR(254);
IF p_errorno > 0
THEN
    RETURN "Error numbers are negitive, please pass a value less than 0.";
END IF;

LET v_error_text = NULL;

SELECT error_text
INTO v_error_text
FROM infx_errors
WHERE error_no = p_errorno;

IF v_error_text IS NULL
THEN
    RETURN "Error Number Not Found.";
ELSE
    RETURN v_error_text;
END IF;

END PROCEDURE;

