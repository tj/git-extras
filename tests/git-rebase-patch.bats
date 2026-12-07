# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command rebase-patch
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' alpha > old-name.txt
	git add old-name.txt
	git commit -m 'base'

	printf '%s\n' alpha beta > old-name.txt
	git diff > "$BATS_TEST_TMPDIR/change.patch"
	git checkout -- old-name.txt

	git mv old-name.txt new-name.txt
	git commit -m 'rename file'
}

@test "rebase-patch finds an earlier commit where a patch applies" {
	run git rebase-patch "$BATS_TEST_TMPDIR/change.patch"
	assert_success

	assert_output --partial 'Patch applied to'
	run cat new-name.txt
	assert_output $'alpha\nbeta'
	run git log -1 --format=%s
	assert_output --partial 'change.patch'
}
