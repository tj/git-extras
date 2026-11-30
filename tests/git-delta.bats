# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command delta

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init

	printf '%s\n' original > modified.txt
	printf '%s\n' keep > deleted.txt
	git add .
	git commit -m 'Initial commit'
}

@test "lists added and modified files by default" {
	printf '%s\n' changed > modified.txt
	printf '%s\n' new > added.txt
	git add added.txt

	run git delta main
	assert_success
	assert_line added.txt
	assert_line modified.txt
	refute_line deleted.txt
}

@test "accepts a diff filter" {
	rm deleted.txt

	run git delta main D
	assert_success
	assert_output deleted.txt
}
