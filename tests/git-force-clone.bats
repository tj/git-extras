# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command force-clone

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"

	source_dir="$BATS_TEST_TMPDIR/source"
	remote_dir="$BATS_TEST_TMPDIR/remote.git"
	destination_dir="$BATS_TEST_TMPDIR/destination"

	git init --initial-branch main "$source_dir"
	git -C "$source_dir" config user.name Name
	git -C "$source_dir" config user.email name@example.com
	printf '%s\n' one > "$source_dir/tracked.txt"
	git -C "$source_dir" add tracked.txt
	git -C "$source_dir" commit -m 'Initial commit'
	git clone --bare --quiet "$source_dir" "$remote_dir"
	git clone --quiet "$remote_dir" "$destination_dir"
}

@test "resets an existing repository to match the requested remote branch" {
	git -C "$destination_dir" config user.name Name
	git -C "$destination_dir" config user.email name@example.com
	git -C "$destination_dir" checkout -b obsolete
	printf '%s\n' local-change > "$destination_dir/tracked.txt"
	git -C "$destination_dir" remote add extra "$remote_dir"

	printf '%s\n' two > "$source_dir/tracked.txt"
	git -C "$source_dir" commit -am 'Remote update'
	git -C "$source_dir" push "$remote_dir" main

	run git force-clone "$remote_dir" "$destination_dir"
	assert_success

	run git -C "$destination_dir" show HEAD:tracked.txt
	assert_output two
	run git -C "$destination_dir" remote
	assert_output origin
	run git -C "$destination_dir" symbolic-ref --short HEAD
	assert_output main
	run git -C "$destination_dir" branch --list obsolete
	assert_output ''
}

@test "clones into a new destination" {
	rm -rf "$destination_dir"

	run git force-clone "$remote_dir" "$destination_dir"
	assert_success
	assert [ -d "$destination_dir/.git" ]
	assert [ "$(git -C "$destination_dir" show HEAD:tracked.txt)" = one ]
}
