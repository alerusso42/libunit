/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   00_launcher.c                                      :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: alerusso <alerusso@student.42.fr>          +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/12/30 00:12:11 by alerusso            #+#    #+#           */
/*   Updated: 2026/12/30 00:12:11 by alerusso         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "../tests.h"

int	err_empty_launcher(void)
{
	t_test_list	list;

	list = (t_test_list){0};
	load_test(&list, "empty", err_empty_01_empty);
	load_test(&list, "start", err_empty_02_start);
	load_test(&list, "end", err_empty_03_end);
	load_test(&list, "overend", err_empty_04_overend);
	return (launch_tests(&list, "ERR_EMPTY"));
}
