# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command commits-since
}

setup() {
	test_util.cd_test
	test_util.git_init
	git config user.name 'Example Author'
	git commit --allow-empty -m 'baseline'
	git tag baseline
	git commit --allow-empty -m 'after baseline'
}

@test "commits-since --ref lists commits after the selected reference" {
	run git commits-since --ref baseline
	assert_success
	assert_output --partial 'Example Author - after baseline'
	refute_output --partial 'Example Author - baseline'
}

@test "commits-since rejects a reference and date together" {
	run git commits-since --ref baseline yesterday
	assert_failure 1
	assert_output "error: '--ref <ref>' and '<date>' are mutually exclusive"
}
