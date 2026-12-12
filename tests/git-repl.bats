# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command repl
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial'
	printf '%s\n' tracked > tracked.txt
	git add tracked.txt
	git commit -m 'tracked file'
	mkdir -p "$BATS_TEST_TMPDIR/state"
}

@test "repl accepts a git command as command-line arguments" {
	run env XDG_STATE_HOME="$BATS_TEST_TMPDIR/state" git repl branch --show-current </dev/null
	assert_success
	assert_output --partial 'main'
}

@test "repl maps ls to git ls-files" {
	run env XDG_STATE_HOME="$BATS_TEST_TMPDIR/state" git repl ls </dev/null
	assert_success
	assert_output --partial 'tracked.txt'
}
