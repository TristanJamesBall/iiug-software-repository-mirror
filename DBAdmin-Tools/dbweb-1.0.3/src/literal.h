#ifndef LITERAL_H
	#define LITERAL_H

	int	lit_number(void);
	int	lit_integer(void);
	int	lit_string(void);
	int	lit_datetime(void);
	int	lit_interval(void);

	int	numeric_date(void);	/* datetime or interval */
#endif
