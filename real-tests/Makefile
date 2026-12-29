SRC = main.c\
	$(addprefix string/, $(shell ls string | grep '\.c' | grep -v __template.cc))\
	$(addprefix err_string/, $(shell ls err_string | grep '\.c' | grep -v __template.cc))\
	$(addprefix empty/, $(shell ls empty | grep '\.c' | grep -v __template.cc))\
	$(addprefix err_empty/, $(shell ls err_empty | grep '\.c' | grep -v __template.cc))
NAME = test.out
LIBUNIT = ../libunit.a
PROJ_INC_DIR = -I ../libft.h -I ./
PROJ_OBJ =  ../../obj_dir/algorythm/bfs/DEMO.o ../../obj_dir/algorythm/bfs/bfs.o ../../obj_dir/algorythm/bfs/bfs_draw.o ../../obj_dir/algorythm/bfs/bfs_utils.o ../../obj_dir/checks/ft_isalnum.o ../../obj_dir/checks/ft_isalpha.o ../../obj_dir/checks/ft_isascii.o ../../obj_dir/checks/ft_isdigit.o ../../obj_dir/checks/ft_isprint.o ../../obj_dir/checks/ft_isspace.o ../../obj_dir/data/matrix/ft_split.o ../../obj_dir/data/matrix/matrix.o ../../obj_dir/data/array/best.o ../../obj_dir/data/array/exec.o ../../obj_dir/data/array/find.o ../../obj_dir/data/array/mem_manage.o ../../obj_dir/data/array/sort.o ../../obj_dir/data/list/ft_lstadd.o ../../obj_dir/data/list/ft_lstadd_back.o ../../obj_dir/data/list/ft_lstadd_front.o ../../obj_dir/data/list/ft_lstclear.o ../../obj_dir/data/list/ft_lstdelone.o ../../obj_dir/data/list/ft_lstdetach.o ../../obj_dir/data/list/ft_lstget.o ../../obj_dir/data/list/ft_lstiter.o ../../obj_dir/data/list/ft_lstlast.o ../../obj_dir/data/list/ft_lstnew.o ../../obj_dir/data/list/ft_lstsize.o ../../obj_dir/data/htable/add.o ../../obj_dir/data/htable/clear.o ../../obj_dir/data/htable/delete.o ../../obj_dir/data/htable/free.o ../../obj_dir/data/htable/get.o ../../obj_dir/data/htable/init.o ../../obj_dir/data/htable/next.o ../../obj_dir/data/htable/rehash.o ../../obj_dir/data/htable/replace.o ../../obj_dir/data/htable/utils_error.o ../../obj_dir/data/htable/utils_find.o ../../obj_dir/data/htable/utils_hash.o ../../obj_dir/data/htable/utils_insert.o ../../obj_dir/data/json/jsonError.o ../../obj_dir/data/json/mem_utils.o ../../obj_dir/data/json/userFunctions.o ../../obj_dir/data/json/jsonStringify.o ../../obj_dir/data/json/jsonParse.o ../../obj_dir/events/time/timer.o ../../obj_dir/files/gnl.o ../../obj_dir/files/mfile_store_fds_user.o ../../obj_dir/files/mfile_store_fds_utils.o ../../obj_dir/files/reset_fd.o ../../obj_dir/files/syscall.o ../../obj_dir/math/bitwise.o ../../obj_dir/math/compare.o ../../obj_dir/math/num_size.o ../../obj_dir/math/piscine_factorial.o ../../obj_dir/math/piscine_find_next_prime.o ../../obj_dir/math/piscine_isprime.o ../../obj_dir/math/piscine_power.o ../../obj_dir/math/piscine_sqrt.o ../../obj_dir/mem/deep_copy.o ../../obj_dir/mem/ft_bzero.o ../../obj_dir/mem/ft_calloc.o ../../obj_dir/mem/ft_memchr.o ../../obj_dir/mem/ft_memcmp.o ../../obj_dir/mem/ft_memcpy.o ../../obj_dir/mem/ft_memmove.o ../../obj_dir/mem/ft_memset.o ../../obj_dir/printf/ansi_handler.o ../../obj_dir/printf/cmd_handler.o ../../obj_dir/printf/ft_printf.o ../../obj_dir/printf/ft_putchar_fd.o ../../obj_dir/printf/ft_putendl_fd.o ../../obj_dir/printf/ft_putnbr_fd.o ../../obj_dir/printf/ft_putstr_fd.o ../../obj_dir/printf/type_handler.o ../../obj_dir/printf/ui.o ../../obj_dir/printf/utils.o ../../obj_dir/string/class.o ../../obj_dir/string/class_checks.o ../../obj_dir/string/class_garbage_collector.o ../../obj_dir/string/class_matr_convert.o ../../obj_dir/string/class_utils.o ../../obj_dir/string/ft_append.o ../../obj_dir/string/ft_atoi.o ../../obj_dir/string/ft_count.o ../../obj_dir/string/ft_cpy.o ../../obj_dir/string/ft_cut.o ../../obj_dir/string/ft_diff.o ../../obj_dir/string/ft_excpy.o ../../obj_dir/string/ft_find.o ../../obj_dir/string/ft_first.o ../../obj_dir/string/ft_incpy.o ../../obj_dir/string/ft_itoa.o ../../obj_dir/string/ft_join.o ../../obj_dir/string/ft_last.o ../../obj_dir/string/ft_mem.o ../../obj_dir/string/ft_ncpy.o ../../obj_dir/string/ft_push.o ../../obj_dir/string/ft_reverse.o ../../obj_dir/string/ft_reverse_diff.o ../../obj_dir/string/ft_reverse_find.o ../../obj_dir/string/ft_sort.o ../../obj_dir/string/ft_strchr.o ../../obj_dir/string/ft_strcmp.o ../../obj_dir/string/ft_strdup.o ../../obj_dir/string/ft_striteri.o ../../obj_dir/string/ft_strjoin.o ../../obj_dir/string/ft_strlcat.o ../../obj_dir/string/ft_strlcpy.o ../../obj_dir/string/ft_strlen.o ../../obj_dir/string/ft_strmapi.o ../../obj_dir/string/ft_strncmp.o ../../obj_dir/string/ft_strnstr.o ../../obj_dir/string/ft_strrchr.o ../../obj_dir/string/ft_strtrim.o ../../obj_dir/string/ft_substr.o ../../obj_dir/string/ft_uplowcase.o ../../obj_dir/string/other_add_sign.o ../../obj_dir/string/other_sub_string_tools.o
OBJ = $(SRC:.c=.o)
COMP = gcc -g -Wall -Werror -Wextra

all: $(NAME)
	
$(NAME) : $(LIBUNIT) $(OBJ) 
	echo $(SRC)
	$(COMP) $(OBJ) $(PROJ_OBJ) $(LIBUNIT) -o $(NAME)

$(LIBUNIT):
	$(MAKE) -C ../

%.o: %.c
	$(COMP) -c $< -o $@

clean: 
	rm -f $(OBJ) $(OBJ_BONUS) *.out

fclean: clean
	rm -f $(NAME)

re: fclean all

test: all
	./$(NAME)

val: all
	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --trace-children=yes --track-fds=yes  --quiet -s ./$(NAME)
# 	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --child-silent-after-fork=yes --trace-children=no --track-fds=yes  -s ./$(NAME)

gdb: all
	gdb ./test.out --quiet

.PHONY: all clean fclean re test
.SILENT:
