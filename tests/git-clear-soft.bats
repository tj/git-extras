# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command clear-soft
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'ignored-cache/' > .gitignore
	printf '%s\n' 'tracked' > tracked
	git add .gitignore tracked
	git commit -m 'initial commit'
}

@test "clear-soft removes untracked files but preserves ignored files" {
	printf '%s\n' 'changed' > tracked
	printf '%s\n' 'discard me' > untracked
	mkdir ignored-cache
	printf '%s\n' 'keep me' > ignored-cache/data

	run bash -c 'printf "y\n" | git clear-soft'
	assert_success

	run cat tracked
	assert_output tracked
	run cat ignored-cache/data
	assert_output 'keep me'
	[[ ! -e untracked ]]
}
