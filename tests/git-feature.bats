# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command create-branch
	test_util.install_command delete-branch
	test_util.install_command feature

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init
	git commit --allow-empty -m 'Initial commit'
}

@test "creates a feature branch from multiple name words" {
	run git feature dependency tracking
	assert_success

	run git symbolic-ref --short HEAD
	assert_output feature/dependency-tracking
}

@test "finishes a feature branch by merging and deleting it" {
	git feature dependency
	printf '%s\n' ready > dependency.txt
	git add dependency.txt
	git commit -m 'Add dependency'
	git checkout main

	run git feature finish dependency
	assert_success
	assert [ -f dependency.txt ]
	run git branch --list feature/dependency
	assert_output ''
	run git rev-list --parents -1 HEAD
	assert_output --regexp '^[[:xdigit:]]+ [[:xdigit:]]+ [[:xdigit:]]+$'
}
