# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command reset-file
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' old > tracked.txt
	git add tracked.txt
	git commit -m 'old version'
	printf '%s\n' current > tracked.txt
	git commit -am 'current version'
	printf '%s\n' changed > tracked.txt
}

@test "reset-file restores one file from a specified commit" {
	old_commit=$(git rev-parse HEAD^)

	run git reset-file tracked.txt "$old_commit"
	assert_success
	assert_output "Reset 'tracked.txt' to $old_commit"
	run cat tracked.txt
	assert_output 'old'
}

@test "reset-file restores one file from HEAD by default" {
	run git reset-file tracked.txt
	assert_success
	assert_output "Reset 'tracked.txt' to HEAD"
	run cat tracked.txt
	assert_output 'current'
}
