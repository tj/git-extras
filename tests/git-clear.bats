# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command clear
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'tracked' > tracked
	printf '%s\n' 'ignored' > .gitignore
	git add tracked .gitignore
	git commit -m 'initial commit'
}

@test "clear force restores tracked files and removes all untracked files" {
	printf '%s\n' 'changed' > tracked
	printf '%s\n' 'discard me' > untracked
	mkdir -p ignored-dir
	printf '%s\n' 'discard me too' > ignored-dir/item
	printf '%s\n' 'discard me too' > ignored-file
	printf '%s\n' 'ignored-file' >> .gitignore
	printf '%s\n' 'ignored-dir/' >> .gitignore

	run git clear --force
	assert_success

	run cat tracked
	assert_output tracked
	[[ ! -e untracked ]]
	[[ ! -e ignored-file ]]
	[[ ! -e ignored-dir ]]
}
