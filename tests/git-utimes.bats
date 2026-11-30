# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command utimes
}

file_mtime() {
	if date -j >/dev/null 2>&1; then
		stat -f %m "$1"
	else
		stat -c %Y "$1"
	fi
}

setup() {
	test_util.cd_test
	test_util.git_init
	printf '%s\n' 'clean' > clean.txt
	printf '%s\n' 'dirty' > dirty.txt
	git add .
	GIT_AUTHOR_DATE='2000-01-01T00:00:00Z' \
	GIT_COMMITTER_DATE='2000-01-01T00:00:00Z' \
		git commit -m "Initial commit"
	touch -t 202001010000 clean.txt dirty.txt
	printf '%s\n' 'modified' >> dirty.txt
}

@test "restores clean files to their commit time without touching dirty files" {
	local commit_time dirty_time
	commit_time=$(git log -1 --format=%ct -- clean.txt)
	dirty_time=$(file_mtime dirty.txt)

	run git utimes
	assert_success

	assert_equal "$(file_mtime clean.txt)" "$commit_time"
	assert_equal "$(file_mtime dirty.txt)" "$dirty_time"
}
