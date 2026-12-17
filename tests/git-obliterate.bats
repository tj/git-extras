# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command obliterate
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' secret > secret.txt
	printf '%s\n' public > public.txt
	git add .
	git commit -m 'initial'
}

@test "obliterate removes a file from every commit" {
	FILTER_BRANCH_SQUELCH_WARNING=1 run git obliterate secret.txt
	assert_success

	run git log --format=%H HEAD -- secret.txt
	assert_output ''
	run git ls-files
	assert_output 'public.txt'
}

@test "does not execute code from file names" {
	FILTER_BRANCH_SQUELCH_WARNING=1 run git obliterate 'evil;touch${IFS}obliterate_pwned'
	assert_success
	assert_not_exists obliterate_pwned
}

@test "obliterate supports restricting to a rev range" {
	printf '%s\n' more > public.txt
	git add public.txt
	git commit -m 'second'

	FILTER_BRANCH_SQUELCH_WARNING=1 run git obliterate secret.txt -- HEAD~1..HEAD
	assert_success

	run git show 'HEAD~1:secret.txt'
	assert_success
	run git show HEAD:secret.txt
	assert_failure
}
