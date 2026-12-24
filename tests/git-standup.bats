# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command standup
}

setup() {
	local commit_date
	test_util.cd_test

	test_util.git_init
	if date -j &>/dev/null; then
		commit_date=$(date -u -v-1d '+%Y-%m-%dT%H:%M:%SZ')
	else
		commit_date=$(date -u -d '1 day ago' '+%Y-%m-%dT%H:%M:%SZ')
	fi
	GIT_AUTHOR_DATE="$commit_date" \
	GIT_COMMITTER_DATE="$commit_date" \
		git commit --allow-empty -m "Report previous date"
}

@test "reports matching commits from the requested author and range" {
	run git standup -a Name -d 2 -D iso-strict
	assert_success
	assert_line -p "Report previous date"
	assert_line -p "<Name>"
}

@test "does not execute code from branch names" {
	git branch 'x;touch${IFS}standup_pwned'

	run git standup -B -d 2
	assert_success
	assert_not_exists standup_pwned
	assert_output --partial 'x;touch${IFS}standup_pwned'
}
