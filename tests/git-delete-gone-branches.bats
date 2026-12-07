# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command delete-gone-branches
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial commit'
	git init --bare "$BATS_TEST_TMPDIR/remote.git" >/dev/null
	git remote add origin "$BATS_TEST_TMPDIR/remote.git"
	git push -u origin main >/dev/null
	git checkout -b gone-feature
	git push -u origin gone-feature >/dev/null
	git checkout main
	git push origin --delete gone-feature >/dev/null
	git update-ref -d refs/remotes/origin/gone-feature
}

@test "delete-gone-branches previews and force-deletes a gone branch" {
	run git delete-gone-branches --dry-run
	assert_success
	assert_output --partial 'gone-feature'
	run git branch --list gone-feature
	assert_output --partial gone-feature

	run git delete-gone-branches --force
	assert_success
	run git branch --list gone-feature
	assert_output ''
}
