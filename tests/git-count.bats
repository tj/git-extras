# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command count
}

setup() {
	test_util.cd_test
	test_util.git_init
	git config user.name 'Alice'
	printf '%s\n' first > commits.txt
	git add commits.txt
	git commit -m first
	printf '%s\n' second >> commits.txt
	git add commits.txt
	git commit -m second
	git config user.name 'Bob'
	printf '%s\n' third >> commits.txt
	git add commits.txt
	git commit -m third
}

@test "count shows the total number of commits" {
	run git count
	assert_success
	assert_output 'total 3'
}

@test "count --all includes per-author totals" {
	run git count --all
	assert_success
	assert_line 'Alice (2)'
	assert_line 'Bob (1)'
	assert_line 'total 3'
}
