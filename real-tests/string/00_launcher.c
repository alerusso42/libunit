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

int	string_launcher(void)
{
	t_test_list	list;

	list = (t_test_list){0};
	load_test(&list, "empty", string_01_empty);
	load_test(&list, "len1", string_02_len1);
	load_test(&list, "len2", string_03_len2);
	load_test(&list, "len10", string_04_len10);
	load_test(&list, "len100", string_05_len100);
	load_test(&list, "n2", string_06_n2);
	load_test(&list, "n3", string_07_n3);
	return (launch_tests(&list, "STRING"));
}
