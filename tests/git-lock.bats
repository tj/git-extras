# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command lock

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init
	printf '%s\n' original > local.conf
	git add local.conf
	git commit -m 'Add local config'
}

@test "marks a tracked file so local changes are omitted from status" {
	run git lock local.conf
	assert_success
	printf '%s\n' changed > local.conf

	run git status --short
	assert_output ''
	run git ls-files -v local.conf
	assert_output 'S local.conf'
}
