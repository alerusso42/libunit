#!/bin/bash

#SECTION - global variables

readonly G_TARGET_DIR="./real-tests"
readonly G_BACKUP_DIR="./backup"
readonly G_CONFIG_FILE="./setup_test.ini"
readonly G_MAKEFILE="$G_TARGET_DIR/Makefile"
readonly G_HEADER_NAME="tests.h"
readonly G_HEADER="$G_TARGET_DIR/$G_HEADER_NAME"
readonly G_MAIN="$G_TARGET_DIR/main.c"
readonly G_LAUNCHER_NAME="launcher"
readonly G_TEMPLATE_NAME="__template.cc"
export USER="alerusso"
#@type {Map<module_name, Array<test_name>>}
declare -A G_MODULES=()
#@type {Map<module_name, proto_name}
declare -A G_PROTOS=()
#@type {Array<logPath>>}
declare -A G_LOGS=()
#conf global variables
G_CONF_OBJ="empty"
G_CONF_INC="empty"
G_CONF_OUTPUT="false"
G_CONF_TEMPLATE="false"
G_CONF_PROTO="false"
G_CONF_FUNCTION="false"
G_CONF_STDERR="false"
G_CONF_EXPECTED_OUTPUT="0"

#SECTION - utilities


LIBUNITlog_info()	{ echo -e "\033[1;34m[INFO]\033[0m $1"; }
LIBUNITlog_success(){ echo -e "\033[1;32m[SUCCESS]\033[0m $1"; }
LIBUNITlog_warn()	{ echo -e "\033[1;33m[WARNING]\033[0m $1"; }
LIBUNITlog_error()	{ echo -e "\033[1;31m[ERROR]\033[0m $1"; }

#@description signal handler given to trap
#@param {number} $1:LINENO 			last executed line in script
#@param {string} $2:BASH_COMMAND 	last command executed
LIBUNITcatch_error()
{
	LIBUNITlog_error "line $1: '$2'" >&2
	exit 1
}

#@description prints an error and exits
#@param {string} $1:message
LIBUNITerror()
{
	LIBUNITlog_error "$1" >&2
	exit 1
}

LIBUNITutils_setup()
{
	set -e				#DOC	=> e: exit on errors (check only )
	set -u				#DOC	=> u:track undefined variables
	set -E				#DOC	=> E:track functions
	shopt -s extglob	#DOC	=> shopt: allows shell to parse regex safely
	#set -x		#DEBUG	=> x: prints every command run
	mkdir -p "$G_TARGET_DIR"
	mkdir -p "$G_BACKUP_DIR"
	#DOC	=> trap is like UNIX signal with argument handling
	#DOC	=> LINENO:last executed line in script
	#DOC	=> BASH_COMMAND: last command executed
	trap 'LIBUNITcatch_error ${LINENO} "${BASH_COMMAND}"' ERR 
	if test "$USER" = "" || test "$USER" = "codespace";then
		LIBUNITerror "Variable USER unset. Set it at the top of this script"
	fi
}

#@description creates a string of n spaces
#@param {number} $1:spaces	number of spaces
#@print {string} n_spaces_string
LIBUNITutils_putspace()
{
	local	str=""
	local	spaces;

	set +u	#DOC	=>	deactivates undefined variable check
	if (($1 < 0));then
		spaces="0"
	else
		spaces="$1"
	fi
	set -u
	for ((i = 0; i != "$spaces"; i++)); do
		str="$str "
	done
	echo "$str"
}

#@description creates a string of n spaces
#@param {string} $1:str		str to trim
#@param {number} $2:from	starting pos DEFAULT: 0
#@param {number} $3:to		end pos	DEFAULT: str.length
#@print {string} trimmed_str
LIBUNITutils_strtrim()
{
	local	str;
	local	from;
	local	to;

	str="$1"
	set +u
	if test "$2" = "";then
		from="0"
	else
		from="$2"
	fi
	if test "$3" = "";then
		to="${#str}"
	else
		to="$3"
	fi
	set -u
	str="${str:$from:$to}"
	echo "$str"
}

#@description returns first index of
#@param {string} $1:haystack	big string
#@param {string} $2:needle		little string
#@print {number} -1 for not found, else index
LIBUNITutils_index_of()
{
	local	str

	if [[ "$1" != *"$2"* ]] ;then
		echo "-1";
		return ;
	fi
	str="${1%%"$2"*}"
	echo "${#str}"
}

#@description split a string into spaces
#@param {string} $1:src
#@param {string} $2:sep
#@print {number} src with spaces instead of sep
LIBUNITutils_split()
{
	local	i
	local	i_next
	local	tmp
	local	src
	local	sep

	src="$1"
	sep="$2"
	i="$(LIBUNITutils_index_of "$src" "$sep")"
	while test "$i" != "-1";do
		tmp="$(LIBUNITutils_strtrim "$src" "0" "$i")"
		i_next=$((i + 1))
		src="$(LIBUNITutils_strtrim "$src" $i_next)"
		echo -n "$tmp "
		i="$(LIBUNITutils_index_of "$src" "$sep")"
	done
	echo -n "$src"
}

#@description format number so that one digit number gets a 0 prefix
#@param {number} $1:counter
#@print {string} indexed_counter	0=>	00;	8=>	08;	12=> 12
LIBUNITutils_index_number()
{
	local	counter="$1"

	if test "${#counter}" = "1";then
		echo "0$counter"
	else
		echo "$counter"
	fi 
}

#@description format a filename with xx_testname.c
#@param {string} $1:testname
#@param {number} $2:counter
#@print {string} indexed_testname	xx_testname.c
LIBUNITutils_index_file()
{
	local	testname=$1

	echo "$(LIBUNITutils_index_number "$2")""_$testname.c" 
}

#@description get the full filepath
#@param {string} $1:testname
#@param {number} $2:counter
#@param {string} $3:module
#@print {string} path	./real_tests/testmod/xx_testname.c
LIBUNITutils_get_testpath()
{
	local	testname
	local	module=$3

	testname="$(LIBUNITutils_index_file "$1" "$2")"
	echo "$G_TARGET_DIR/$module/$testname" 
}

#@description get the full filepath in the backup dir
#@param {string} $1:testname
#@param {number} $2:counter
#@param {string} $3:module
#@print {string} path	./real_tests/testmod/xx_testname.c
LIBUNITutils_get_backpath()
{
	local	testname
	local	module=$3

	testname="$(LIBUNITutils_index_file "$1" "$2")"
	echo "$G_BACKUP_DIR/$module/$testname" 
}

#@description gives back a string with 42 header
#@param {string} filename
#@print {string} 42header
LIBUNITutils_42header()
{
	local test_file="$1"
	local sp0=$((51 - ${#test_file}))
	local sp1=$((26 - (${#USER} * 2)))
	local sp2=$((20 - ${#USER}))
	local sp3=$((17 - ${#USER}))

	sp0=$(LIBUNITutils_putspace $sp0)
	sp1=$(LIBUNITutils_putspace $sp1)
	sp2=$(LIBUNITutils_putspace $sp2)
	sp3=$(LIBUNITutils_putspace $sp3)
	cat << EOF
/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   ${test_file}$sp0:+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: $USER <$USER@student.42.fr>$sp1+#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: $(date +'%Y/%m/%d %H:%M:%S') by $USER$sp2#+#    #+#           */
/*   Updated: $(date +'%Y/%m/%d %H:%M:%S') by $USER$sp3###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */
EOF
}

#@description run a function for every test. First arg is counter
#@param {function} filename
#@print {...} args
LIBUNITutils_foreach_test()
{
	local	func
	local	counter
	local	counter_indexed
	local	ret

	func="$1"
	ret=""
	for module in "${!G_MODULES[@]}";do
		tests="${G_MODULES["$module"]}"
		counter=0
		for test in $tests;do
			((counter++)) || ((1))
			counter_indexed="$(LIBUNITutils_index_number $counter)"
			"$func" "$counter_indexed" "$module" "$test"
		done
	done
	echo "$ret"
}

#@description run a function for every test. First arg is counter
#@param {function} filename
#@print {...} args
LIBUNITutils_foreach_module()
{
	local	func
	local	counter
	local	counter_indexed
	local	ret

	func="$1"
	ret=""
	counter=0
	for module in "${!G_MODULES[@]}";do
		((counter++)) || ((1))
		tests="${G_MODULES["$module"]}"
		counter_indexed="$(LIBUNITutils_index_number $counter)"
		"$func" "$counter_indexed" "$module"
	done
	echo "$ret"
}

#@description run a function for every file.
#@param {function} 1:func to run
#@param {function} 2:path where running ls
#@print {...} args
LIBUNITutils_foreach_file()
{
	local	func
	local	path

	func="$1"
	path="$2"
	for file in $(ls "$path" || echo -n "");do
		"$func" "$path/$file"
	done
}

#SECTION - format output

#@param {number} counter
#@param {string} module
#@param {string} test
#@print {...} int	modulename_testname(void);
LIBUNITformat_header()
{
	set +u
	if test "$1" = "01";then
		echo "//SECTION - $2"
		if test "${G_PROTOS["$2"]}" != "";then
			echo "${G_PROTOS["$2"]};"
		fi
		echo "int	${2}_launcher(void);"
	fi
	echo "int	${2}_${1}_${3}(void);"
	set -u
}

#@param {number} counter
#@param {string} module
#@param {string} test
#@print {...} int	modulename_testname(void);
LIBUNITformat_main()
{
	local	module="$2"

	echo "	output -= ${module}_launcher();"
}

LIBUNITformat_launcher()
{
	local	filepath
	local	header42
	local	files
	local	tests
	local	counter
	local	counter_indexed
	local	module
	local	module_upper

	module="$2"
	module_upper="${module^^}"
	filepath="$(LIBUNITutils_get_testpath launcher "0" "$module")"
	header42="$(LIBUNITutils_42header "00_launcher.c")"
	tests="${G_MODULES["$module"]}"
	counter=0
	files=""
	for test in $tests;do
		((counter++)) || ((1))
		counter_indexed="$(LIBUNITutils_index_number $counter)"
		files="$files""
	load_test(&list, \"${test}\", ${module}_${counter_indexed}_${test});"

	done
	cat > "$filepath" << EOF
${header42}

#include "../tests.h"

int	${module}_launcher(void)
{
	t_test_list	list;

	list = (t_test_list){0};${files}
	return (launch_tests(&list, "${module_upper}"));
}
EOF
}

#SECTION - configuration file

LIBUNITconf_create()
{
	touch "$G_CONFIG_FILE"
	cat > "$G_CONFIG_FILE" << EOF
#NOTE - delete '#' you want to try a flag
#SECTION - globals flags: they DON't reset after test ends

#the path to the .o to test. subdirectories are included, files named main.o or *test*.o are not.
; @obj:
#OPTIONAL:the path to the include of the .o
; @inc:/usr/lib/SDL2/SDL2.h
#OPTIONAL:true if the output compare is needed. .output files are generated (default: false)
; @output:true
#OPTIONAL:true if you want to personalize tests (default: false)
#Pro tip: delete foo and bar modules, made your empty modules, run the script and modify the templates
; @template:true
#OPTIONAL:if true, the test fails if it prints something on the stderr (default: false)
; @stderr:true
#OPTIONAL:the expected output of the function to test (default: 0)
; @expected_output:true

#SECTION - module flags: they reset after test ends

#OPTIONAL:the prototype of the function to test (default: int	<module_name>(void))
; @proto:"int	foo(void)"
#OPTIONAL:the name of the function to test (default: <module_name>)
; @function:foo

\$foo
[
	basic
	other
	null
]

#OPTIONAL:the prototype of the function to test (default: int	<module_name>(void))
#@proto:"int	bar(void)"
#OPTIONAL:the name of the function to test (default: <module_name>)
#@function:bar

\$bar
[
	basic
	other
	null
]

EOF
	LIBUNITlog_info "Please edit the file $G_CONFIG_FILE and try again."
	exit 2
}

#@description modify creation behaviour (read README.md)
#@param {number} counter
#@param {string} name:state
LIBUNITconf_params()
{
	local	param
	local	state
	local	counter
	local	ifs

	set +u
	counter=$1
	ifs="$IFS"
	IFS=":"	#DOC =>	changing Internal Field Separator to ":"
	read -r param state <<< "$2"	#DOC =>	"left of : in param, rest in state"
	IFS="$ifs"
	param="G_CONF_${param^^}"
	if test -z "$param";then
		LIBUNITerror "conf_parse, line $counter:missing param $param"
	elif test -z "${!param}";then	#DOC =>	"${!param}": expand a variable twice
		LIBUNITerror "conf_parse, line $counter:invalid param $param"
	elif test -z "$state";then
		LIBUNITerror "conf_parse, line $counter:missing statement after :"
	fi
	declare	-g "$param"="$state"
	echo "$param"="$state"
	set -u
}

LIBUNITconf_parse()
{
	local	counter=0
	local	test_counter=0
	local	test_counter_indexed=""
	local	mod_name=""
	local	tests=""
	local	start=""
	local	end=""
	local	obj_path=""

	# set -x
	test -f "$G_CONFIG_FILE" || LIBUNITconf_create
	#DOC	=> read -r: read \ characters as they are
	#DOC	=> test -n: check if string is nonzero
	while read -r line || test -n "$line"; do
		((counter++)) || ((1))
		start="${line:0:1}"
		end="${line: -1}"
		#DOC=> %: trim this at the end
		#DOC=> why? portability with files that comes from Windows
		line="${line%$'\r'}"
		if test "$line" = "" || test "$start" = ";" || test "$start" = "[" || test "$start" = "#"; then
			continue;
		elif test -n "$mod_name" && test "$start" = "$";then
			LIBUNITerror "conf_parse, line $counter:unclosed module $mod_name"
		elif test -n "$mod_name" && test "$start" = "@";then
			LIBUNITerror "conf_parse, line $counter:@ must be outside modules"
		elif test "$start" = "@";then
			if test "${line:1:1}" = '"' && test "$end" = '"';then
				line="$(LIBUNITutils_strtrim "$line" "1")"
				line="${line%$'"'}"
			fi
			line="$(LIBUNITutils_strtrim "$line" "1")"
			LIBUNITconf_params "$counter" "$line"
		elif test "$start" = "$";then	#DOC	=> create new test module
			mod_name=$(LIBUNITutils_strtrim "$line" 1)
			mkdir -p "$G_TARGET_DIR/$mod_name/"
			if test "$G_CONF_TEMPLATE" = "true";then
				LIBUNITcreate_output_template "$mod_name"
			fi	
		elif test "$start" = "]";then	#DOC	=> close current test module
			G_MODULES["$mod_name"]="$tests"
			if test "$G_CONF_PROTO" != "false";then
				G_PROTOS["$mod_name"]="$G_CONF_PROTO"
			fi
			mod_name=""
			tests=""
			test_counter=0
			G_CONF_FUNCTION="false"
			G_CONF_PROTO="false"
		elif test "$mod_name" = "";then
			LIBUNITerror "conf_parse, line $counter:undefined module"
		elif test "$line" = "$G_LAUNCHER_NAME";then
			LIBUNITerror "conf_parse, line $counter:$G_LAUNCHER_NAME is reserved"
		else	#DOC	=> push to current test array
			((test_counter++)) || ((1))
			tests="$tests $line"
		fi
	done < "$G_CONFIG_FILE"
	obj_path="${G_CONF_OBJ}"
	if test "${obj_path}" = "empty" && test "${G_CONF_INC}" = "empty";then
		LIBUNITerror "conf parse: the field @obj:<path> (or @inc:<path>) is mandatory! give the path to the dir where you keep them. Example: '@obj:../my_awesome_project'. they are found recursively in your workdir"
	fi
	G_CONF_OBJ="$(find "$G_CONF_OBJ" -name "*.o" ! -name "main.o" ! -name "*test*" 2>/dev/null | tr '\n' ' ')"
	if test "${obj_path}" = "empty";then
		echo "PARSE OK!"
		return
	fi
	if test "${obj_path}" = "./";then
		LIBUNITerror "conf parse: the path ./ is not allowed."
	fi
	#DOC => if there are no object in the path, error
	test -d "${obj_path}" || LIBUNITerror "conf parse: the path \"${obj_path}\" does not exist"
	if test "$G_CONF_OBJ" = "";then
		LIBUNITerror "conf parse: the path \"${obj_path}\" and its subdirectories have no object inside. Have you compiled it? tip: main.o and files with 'test' in the name are excluded."
	fi
	echo "Parse OK!"
	# set +x
}

#SECTION - sync #handles file replace, rename, ecc.

#@description save a file in the backup directory
LIBUNITsync_backup_files()
{
	for dir in $(cd "$G_TARGET_DIR" && ls);do
		if test -d "$G_TARGET_DIR/$dir" && test "$(ls "$G_TARGET_DIR/$dir/")" != "";then
			mkdir -p  "$G_BACKUP_DIR/$dir"
			mv "$G_TARGET_DIR/$dir/"* "$G_BACKUP_DIR/$dir"
			rm -rf "$G_BACKUP_DIR/$dir/*.o" "$G_BACKUP_DIR/$dir/00_launcher.c"
		fi
	done
}

#@description checks if a template file must be restored
#@param {number} $1:counter
#@param {string} $2:module
LIBUNITsync_backup_template()
{
	if test ! -d "$G_BACKUP_DIR/$2";then
		return ;
	fi
	if test "$G_CONF_TEMPLATE" = "true" && test -f "$G_BACKUP_DIR/$2/$G_TEMPLATE_NAME";then
		mv "$G_BACKUP_DIR/$2/$G_TEMPLATE_NAME" "$G_TARGET_DIR/$2/$G_TEMPLATE_NAME"
	fi
}

#@description checks if a directory is empty. If it is, it deletes it
#@param {number} $1:dirname
LIBUNITsync_delete_empty_dir()
{
	if test ! -d "$1";then
		return ;
	fi
	if test "$(ls "$1" 2>/dev/null || echo -n "")" = "";then
		rm -rf "$1"
	fi
}

#@description checks if a file must be moved from backup to real_tests
#@param {number} $1:counter
#@param {string} $2:module
#@param {string} $3:testname
LIBUNITsync_rename_files()
{
	local	backup_file
	local	renamed_file
	local	file_without_counter
	local	counter_indexed

	if test ! -d "$G_BACKUP_DIR/$2";then
		return ;
	fi
	backup_file=""
	counter_indexed="$(LIBUNITutils_index_number "$counter")"
	set +euE
	backup_file="$(cd "$G_BACKUP_DIR" 2>/dev/null && ls "$2/"*_"$3".c 2>/dev/null; echo "")"
	set -euE
	if test "$backup_file" = "";then
		return ;
	fi
	mkdir -p "$G_TARGET_DIR/$2"
	file_without_counter="${backup_file##*/}"					#DOC =>	erases module
	file_without_counter="${file_without_counter#+([0-9])_}"	#DOC =>	erares numbers + _
	renamed_file="$2/${counter_indexed}_${file_without_counter}"
	mv "$G_BACKUP_DIR/$backup_file" "$G_TARGET_DIR/$renamed_file"
	#DOC =>	changes output_path macro using sed black magic
	sed -i -E "s|#define OUTPUT_PATH \"[^\"]*\"|#define OUTPUT_PATH \"${module}/${counter_indexed}_$3.output\"|" "$G_TARGET_DIR/$renamed_file"
	#DOC =>	same for .output files
	backup_file=""
	set +euE
	backup_file="$(cd "$G_BACKUP_DIR" 2>/dev/null && ls "$2/"*_"$3".output 2>/dev/null; echo "")"
	set -euE
	if test "$backup_file" = "";then
		return ;
	fi
	file_without_counter="${backup_file##*/}"					#DOC =>	erases module
	file_without_counter="${file_without_counter#+([0-9])_}"	#DOC =>	erares numbers + _
	renamed_file="$2/${counter_indexed}_${file_without_counter}"
	mv "$G_BACKUP_DIR/$backup_file" "$G_TARGET_DIR/$renamed_file"
}

#SECTION - creation

#@description create a template according to @ flags
#@param {string} module 
LIBUNITcreate_output_template()
{
	local	path
	local	module=$1
	local	template
	local	func_name="$module"
	local	brackets="()"
	local	stderr_prefix=""
	local	stderr_suffix=""
	local	log_prefix=""
	local	log_suffix=""
	local module="$1"
	local proto="int	$module"_""\$counter""\$test"(void)"
	local template="	return (-(${module}() != ${G_CONF_EXPECTED_OUTPUT}));"

	path="$G_TARGET_DIR/$module/$G_TEMPLATE_NAME"
	if test -f "$path";then
		return ;
	fi
	if test "$G_CONF_FUNCTION" != "false";then
		func_name="$G_CONF_FUNCTION"
	fi
	#DOC =>	if func_name has already brackets, don't add others
	if test "$(LIBUNITutils_index_of "$func_name" "(")" != "-1";then
		brackets=""
	fi
	touch "$path"
	if test "$G_CONF_OUTPUT" = "true" || test "$G_CONF_STDERR" = "true";then
		if test "$G_CONF_STDERR" = "true";then
			stderr_prefix="	child_redirect(&data, 2);
"
			stderr_suffix="	if (child_cmp(&data, LIBUNIT_FLAGS_EXIST, 2) != 0)
		return (child_cleanup(&data), -1);
"

		fi
		if test "$G_CONF_OUTPUT" = "true";then
			log_prefix="	child_redirect(&data, 1);
"
			log_suffix="	if (child_cmp(&data, LIBUNIT_FLAGS_ZERO, 1) != 0)
		return (child_cleanup(&data), -1);
"

		fi
		template="$(cat << EOF
#include "../tests.h"
#define OUTPUT_PATH "${module}/\$counter\$test.output"

${proto}
{
	t_test_fds		data;
	data = child_init(OUTPUT_PATH);
${log_prefix}${stderr_prefix}	if (${func_name}${brackets} != ${G_CONF_EXPECTED_OUTPUT})
		return (child_cleanup(&data), -1);
${log_suffix}${stderr_suffix}	child_cleanup(&data);
	return (0);
}

EOF
)"
	echo "$template" > "$path"
	else
		echo "#include \"../tests.h\"
#define OUTPUT_PATH \"${module}/\$counter\$test.output\"

${proto}
{
	return (-(${func_name}${brackets} != ${G_CONF_EXPECTED_OUTPUT}));
}" > "$path"
	fi
}

#@description generates a template for the test
#@param {string} $1:test
#@param {number} $2:counter
#@param {string} $3:module
LIBUNITcreate_test_template()
{
	local test="$1"
	local counter_var=$(LIBUNITutils_index_number $2)
	local test_file="$counter_var""_$1.c"
	local module="$3"
	local path="$(LIBUNITutils_get_testpath "$1" $2 "$3")"
	local header="$(LIBUNITutils_42header "$test_file")"
	local template="	return (-(${module}() != ${G_CONF_EXPECTED_OUTPUT}));"

	test -f "$path" && return
	mkdir -p "$G_TARGET_DIR/$module/"
	#DOC	=>s:exist and is non empty
	if test -s "$G_TARGET_DIR/$module/$G_TEMPLATE_NAME";then
		export counter="$counter_var"
		export test="_$test"
		template="$(envsubst < $G_TARGET_DIR/$module/$G_TEMPLATE_NAME)"
		unset counter
		unset test
	fi
	cat > "$path" << EOF
${header}

${template}
EOF
}

LIBUNITcreate_files()
{
	local	tests
	local	backup_output
	local	real_output
	local	path
	local	i

	for module in "${!G_MODULES[@]}";do
		tests="${G_MODULES["$module"]}"
		i="0"
		for test in $tests;do
			((i++)) || ((1))
			path="$(LIBUNITutils_get_testpath "$test" "$i" "$module")"
			#test -f "$path" && LIBUNITsync_backup_files "$test" "$i" "$module"
			LIBUNITcreate_test_template "$test" "$i" "$module"
			backup_output="$G_BACKUP_DIR/$module/$(LIBUNITutils_index_number "$i")_$test.output"
			real_output="$G_TARGET_DIR/$module/$(LIBUNITutils_index_number "$i")_$test.output"
			if test -f "$real_output";then
				touch "$real_output"
			elif test -f "$backup_output";then
				mv "$backup_output" "$real_output"
			elif test "$G_CONF_OUTPUT" != "false";then
				touch "$real_output"
			fi
		done
	done
}

LIBUNITcreate_makefile()
{
	local	files
	local	tests
	local	includes
	local	obj_rule
	local	ifs

	files="SRC = main.c"
	includes="-I ${G_CONF_INC} -I ./"
	if test "${G_CONF_INC}" = "empty";then
		includes=""
	fi
	for module in "${!G_MODULES[@]}";do
		files="$files"'\
	$(addprefix '"$module"'/, $(shell ls '"$module"' | grep '\''\.c'\'' | grep -v '"$G_TEMPLATE_NAME"'))'
	done
	ifs="$IFS"
	IFS=" 	"
	obj_rule="PROJ_OBJ = "
	for obj in ${G_CONF_OBJ[@]};do
		obj_rule="$obj_rule ../$obj"
	done
	IFS="$ifs"
	cat > "$G_MAKEFILE" << EOF
${files}
NAME = test.out
LIBUNIT = ../libunit.a
PROJ_INC_DIR = ${includes}
${obj_rule}
OBJ = \$(SRC:.c=.o)
COMP = gcc -g -Wall -Werror -Wextra

all: \$(NAME)
	
\$(NAME) : \$(LIBUNIT) \$(OBJ) 
	echo \$(SRC)
	\$(COMP) \$(OBJ) \$(PROJ_OBJ) \$(LIBUNIT) -o \$(NAME)

\$(LIBUNIT):
	\$(MAKE) -C ../

%.o: %.c
	\$(COMP) -c \$< -o \$@

clean: 
	rm -f \$(OBJ) \$(OBJ_BONUS) *.out

fclean: clean
	rm -f \$(NAME)

re: fclean all

test: all
	./\$(NAME)

val: all
	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --trace-children=yes --track-fds=yes  --quiet -s ./\$(NAME)
# 	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --child-silent-after-fork=yes --trace-children=no --track-fds=yes  -s ./\$(NAME)

gdb: all
	gdb ./test.out --quiet

.PHONY: all clean fclean re test
.SILENT:
EOF
}

LIBUNITcreate_header()
{
	local	header42
	local	files
	local	inc

	header42="$(LIBUNITutils_42header $G_HEADER_NAME)"
	inc="# include \"../$G_CONF_INC\""
	if test "$G_CONF_INC" = "empty"; then
		inc=""
	fi
	files="$(LIBUNITutils_foreach_test LIBUNITformat_header)"
	cat > "$G_HEADER" << EOF
${header42}

#ifndef TESTS_H
# define TESTS_H

# include "../framework/libunit.h"
${inc}

${files}

#endif
EOF
}

LIBUNITcreate_main()
{
	local	header42
	local	files

	header42="$(LIBUNITutils_42header $G_HEADER_NAME)"
	files="$(LIBUNITutils_foreach_module LIBUNITformat_main)"
	cat > "$G_MAIN" << EOF
${header42}

#include "tests.h"

int	main(void)
{
	int	output;

	output = 0;
${files}
	if (output == 0)
		write(1, "\033[1;32mTEST OK.\n\033[0m", 18);
	else
		write(1, "\033[1;31mTEST KO.\n\033[0m", 18);
	return (-(output != 0));
}
EOF
}

LIBUNITcreate_launcher()
{
	LIBUNITutils_foreach_module LIBUNITformat_launcher
}

#SECTION - main

LIBUNITmain()
{
	LIBUNITutils_setup
	LIBUNITconf_parse
	LIBUNITsync_backup_files
	LIBUNITutils_foreach_test LIBUNITsync_rename_files
	LIBUNITutils_foreach_module LIBUNITsync_backup_template
	LIBUNITcreate_files
	LIBUNITcreate_makefile
	LIBUNITcreate_header
	LIBUNITcreate_main
	LIBUNITcreate_launcher
	LIBUNITutils_foreach_file LIBUNITsync_delete_empty_dir "$G_BACKUP_DIR"
	LIBUNITutils_foreach_file LIBUNITsync_delete_empty_dir "$G_TARGET_DIR"
	for module in "${!G_MODULES[@]}";do
		echo "$module:	" "${G_MODULES["$module"]}"
		rm -f "${G_BACKUP_DIR}/${module}/"*.o
	done
}

LIBUNITmain "$@"