#ifndef TRIGGER_H
	#define TRIGGER_H
	int	 trigger_name(void);

	int		triggered_action(void);
	int		triggered_action_list(void);
	int		action_clause(void);
	int		action_clause_referencing(void);
	int		ins_referencing(void);
	int		del_referencing(void);
	int		upd_referencing(void);
	void	trigger_object_mode(void);
	int		create_trigger(void);
#endif
