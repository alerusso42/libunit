/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   05_len100.c                                        :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: alerusso42 <alerusso42@student.42.fr>      +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/12/29 22:56:39 by alerusso          #+#    #+#             */
/*   Updated: 2026/12/29 23:41:09 by alerusso42       ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "../tests.h"
#define OUTPUT_PATH "string/05_len100.output"

int	string_05_len100(void)
{
	t_test_fds		data;
	t_json			json;

	data = child_init(OUTPUT_PATH);
	child_redirect(&data, 1);
	child_redirect(&data, 2);
	if (jsonParse(&json, OUTPUT_PATH) != true)
		return (child_cleanup(&data), -1);
	if (jsonStringify(&json, 1) != true)
		return (child_cleanup(&data), -1);
	if (child_cmp(&data, LIBUNIT_FLAGS_ZERO, 1) != 0)
		return (child_cleanup(&data), -1);
	if (child_cmp(&data, LIBUNIT_FLAGS_EXIST, 2) != 0)
		return (child_cleanup(&data), -1);
	child_cleanup(&data);
	return (0);
}
