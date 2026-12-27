/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   02_start.c                                         :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: alerusso42 <alerusso42@student.42.fr>      +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/12/27 16:12:45 by alerusso          #+#    #+#             */
/*   Updated: 2026/12/27 17:23:47 by alerusso42       ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "../tests.h"
#define OUTPUT_PATH "err_empty/02_start.output"

int	err_empty_02_start(void)
{
	t_test_fds		data;
	t_json			json;

	data = child_init(OUTPUT_PATH);
	child_redirect(&data, 1);
	child_redirect(&data, 2);
	if (jsonParse(&json, OUTPUT_PATH) != true)
		return (child_cleanup(&data), 0);
	if (jsonStringify(&json, 1) != true)
		return (child_cleanup(&data), -1);
	if (child_cmp(&data, LIBUNIT_FLAGS_ZERO, 1) != 0)
		return (child_cleanup(&data), -1);
	if (child_cmp(&data, LIBUNIT_FLAGS_EXIST, 2) != 0)
		return (child_cleanup(&data), -1);
	child_cleanup(&data);
	return (-1);
}
