/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   tests.h                                            :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: alerusso <alerusso@student.42.fr>          +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/12/27 22:02:22 by alerusso            #+#    #+#           */
/*   Updated: 2026/12/27 22:02:22 by alerusso         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef TESTS_H
# define TESTS_H

# include "../framework/libunit.h"
# include "../../libft.h"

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
