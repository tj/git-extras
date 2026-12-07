# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command stamp
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'content' > tracked.txt
	git add tracked.txt
	git commit -m "Initial commit"
}

@test "replace removes older stamps with the same identifier" {
	run git stamp Issue FOO-123
	assert_success
	run git stamp --replace issue BAR-456
	assert_success

	run git log -1 --format=%B
	assert_output $'Initial commit\n\nissue BAR-456'
}
