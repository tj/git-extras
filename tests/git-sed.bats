# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command sed
}

setup() {
	test_util.cd_test

	test_util.git_init
}

@test "leaves binary files alone" {
	printf '%s\n' 'import old_name' > app.py
	printf 'old_name\0binary' > lib.bin
	git add .
	git commit -m "Initial commit"

	run git sed old_name new_name
	assert_success

	run cat app.py
	assert_output 'import new_name'
	run git status --short lib.bin
	assert_output ''
}
