# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command gh-pages

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	mkdir repo
	cd repo
	test_util.git_init
	git commit --allow-empty -m 'Initial commit'

	remote_dir="$BATS_TEST_TMPDIR/site.git"
	git init --bare --initial-branch main "$remote_dir"
	git config --global url."$remote_dir".insteadOf https://github.com/example/site.git
}

@test "creates and pushes an initial gh-pages branch" {
	run bash -c 'printf "example\nsite\n" | git gh-pages'
	assert_success
	assert_output --partial Complete

	run git symbolic-ref --short HEAD
	assert_output gh-pages
	run git --git-dir="$remote_dir" show gh-pages:index.html
	assert_output 'My Page'
	run git --git-dir="$remote_dir" log -1 --format=%s gh-pages
	assert_output 'Initial commit'
}
