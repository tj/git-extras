# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command brv
}

setup() {
	test_util.cd_test
	test_util.git_init

	GIT_AUTHOR_DATE='2024-01-01T00:00:00Z' GIT_COMMITTER_DATE='2024-01-01T00:00:00Z' \
		git commit --allow-empty -m 'older main commit'
	git checkout -b newer
	GIT_AUTHOR_DATE='2024-02-01T00:00:00Z' GIT_COMMITTER_DATE='2024-02-01T00:00:00Z' \
		git commit --allow-empty -m 'newer branch commit'
	git checkout main
}

@test "brv lists the most recently committed branch first" {
	run env TZ=UTC git brv
	assert_success
	[[ "${lines[0]}" == *'2024-02-01 newer '* ]]
	[[ "${lines[1]}" == *'2024-01-01 main '* ]]
}

@test "brv reverse places the oldest branch first" {
	run env TZ=UTC git brv --reverse
	assert_success
	[[ "${lines[0]}" == *'2024-01-01 main '* ]]
	[[ "${lines[1]}" == *'2024-02-01 newer '* ]]
}
