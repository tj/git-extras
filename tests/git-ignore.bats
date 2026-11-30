# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command ignore

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	rm -rf "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	export TMPDIR="$BATS_TEST_TMPDIR/tmp"
	mkdir -p "$TMPDIR"
	test_util.git_init
}

@test "adds local patterns once" {
	run git ignore '*.log' '*.log'
	assert_success

	run cat .gitignore
	assert_output '*.log'
	run git check-ignore sample.log
	assert_output sample.log
}

@test "adds a global pattern under XDG config" {
	run git ignore --global build/
	assert_success

	run cat "$XDG_CONFIG_HOME/git/ignore"
	assert_output 'build/'
}

@test "removes a local pattern literally" {
	printf '%s\n' '*.log' 'keep.txt' > .gitignore

	run git ignore --local --remove '*.log'
	assert_success
	run cat .gitignore
	assert_output 'keep.txt'
}
