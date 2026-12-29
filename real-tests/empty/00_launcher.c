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

int	empty_launcher(void)
{
	t_test_list	list;

	list = (t_test_list){0};
	load_test(&list, "minimal", empty_01_minimal);
	return (launch_tests(&list, "EMPTY"));
}
