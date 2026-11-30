# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command delete-submodule
}

setup() {
	test_util.cd_test

	mkdir source
	git -C source init --initial-branch main >/dev/null
	git -C source config user.name Name
	git -C source config user.email name@example.com
	git -C source commit --allow-empty -m 'submodule content'
	git clone --bare source "$BATS_TEST_TMPDIR/submodule.git" >/dev/null

	mkdir parent
	cd parent
	test_util.git_init
	git commit --allow-empty -m 'parent initial commit'
	git -c protocol.file.allow=always submodule add "$BATS_TEST_TMPDIR/submodule.git" vendor/lib
	git commit -m 'add submodule'
}

@test "delete-submodule removes its config, worktree, and gitmodule entry" {
	run git delete-submodule vendor/lib
	assert_success
	assert_output --partial 'Successfully deleted vendor/lib.'

	[[ ! -e vendor/lib ]]
	run git config --file=.gitmodules --get-regexp '^submodule\.'
	assert_failure
	run git diff --cached --name-only
	assert_line '.gitmodules'
	assert_line 'vendor/lib'
}
