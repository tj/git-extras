# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command cp
}

setup() {
	test_util.cd_test

	test_util.git_init
	printf '%s\n' 'a' > file
	printf '%s\n' 'a' > other
	git add .
	git commit -m "Initial commit"
}

@test "copying leaves unstaged changes to other files alone" {
	printf '%s\n' 'not ready' >> other
	run git cp file copy
	assert_success

	run cat copy
	assert_output 'a'
	run git diff --name-only
	assert_output 'other'
}

@test "copying refuses to commit staged changes" {
	printf '%s\n' 'not ready' >> other
	git add other
	run git cp file copy
	assert_failure

	run git diff --cached --name-only
	assert_output 'other'
	run git rev-list --count HEAD
	assert_output '1'
}

@test "copying refuses when the source file has changes" {
	printf '%s\n' 'edited' >> file
	run git cp file copy
	assert_failure

	run git branch --show-current
	assert_output 'main'
	run git diff --name-only
	assert_output 'file'
	[ ! -e copy ]
}

@test "copying a file whose name looks like a pattern ignores other edited files" {
	printf '%s\n' 'a' > 'fil?'
	git add 'fil?'
	git commit -m "Add fil?"
	printf '%s\n' 'edited' >> file
	run git cp 'fil?' copy
	assert_success

	run cat copy
	assert_output 'a'
}
