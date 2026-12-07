# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command lock
	test_util.install_command locked

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init
	printf '%s\n' one > locked.txt
	printf '%s\n' two > unlocked.txt
	git add .
	git commit -m 'Add files'
	git lock locked.txt
}

@test "lists locked files only" {
	run git locked
	assert_success
	assert_output locked.txt
}
