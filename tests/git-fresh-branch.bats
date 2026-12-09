# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command fresh-branch

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init
	printf '%s\n' tracked > tracked.txt
	printf '%s\n' '.env' > .gitignore
	git add tracked.txt .gitignore
	git commit -m 'Initial commit'
}

@test "creates an empty branch and removes the old work tree" {
	run git fresh-branch docs
	assert_success

	run git symbolic-ref --short HEAD
	assert_output docs
	run git rev-parse --verify HEAD
	assert_failure
	assert [ ! -e tracked.txt ]
}

@test "does not discard changes when confirmation is declined" {
	printf '%s\n' work > tracked.txt

	run bash -c 'printf "n\n" | git fresh-branch docs'
	assert_success
	run git symbolic-ref --short HEAD
	assert_output main
	run cat tracked.txt
	assert_output work
}

@test "keeps ignored files" {
	printf '%s\n' 'SECRET=1' > .env

	run git fresh-branch docs
	assert_success

	assert [ ! -e tracked.txt ]
	run cat .env
	assert_output 'SECRET=1'
}
