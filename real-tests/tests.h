/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   tests.h                                            :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: alerusso <alerusso@student.42.fr>          +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/12/30 00:12:11 by alerusso            #+#    #+#           */
/*   Updated: 2026/12/30 00:12:11 by alerusso         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef TESTS_H
# define TESTS_H

# include "../framework/libunit.h"
# include "../../libft.h"

//SECTION - string
int	string_launcher(void);
int	string_01_empty(void);
int	string_02_len1(void);
int	string_03_len2(void);
int	string_04_len10(void);
int	string_05_len100(void);
int	string_06_n2(void);
int	string_07_n3(void);
//SECTION - err_string
int	err_string_launcher(void);
int	err_string_01_key(void);
//SECTION - empty
int	empty_launcher(void);
int	empty_01_minimal(void);
//SECTION - err_empty
int	err_empty_launcher(void);
int	err_empty_01_empty(void);
int	err_empty_02_start(void);
int	err_empty_03_end(void);
int	err_empty_04_overend(void);

#endif
