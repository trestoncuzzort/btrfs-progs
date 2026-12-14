#!/bin/bash
# Test parsing of option 'defrag -c'

source "$TEST_TOP/common" || exit

setup_root_helper
prepare_test_dev

run_check_mkfs_test_dev
run_check_mount_test_dev
run_check $SUDO_HELPER dd if=/dev/zero of="$TEST_MNT"/file bs=1M count=1
run_check $SUDO_HELPER "$TOP/btrfs" filesystem defrag -v -c "$TEST_MNT/file"
run_check $SUDO_HELPER "$TOP/btrfs" filesystem defrag -v -clzo "$TEST_MNT/file"
run_check $SUDO_HELPER "$TOP/btrfs" filesystem defrag -v -czlib "$TEST_MNT/file"
run_check $SUDO_HELPER "$TOP/btrfs" filesystem defrag -v -czstd "$TEST_MNT/file"

# Compression and --nocomp exclude each other, in any order of the options
for opts in "-czstd --nocomp" "-c --nocomp" "-czlib -L 5 --nocomp" \
	    "--nocomp -czstd" "--nocomp -c"; do
	run_mustfail_stdout "defrag $opts accepted" \
		$SUDO_HELPER "$TOP/btrfs" filesystem defrag $opts "$TEST_MNT/file" |
		_log_stdout |
		grep -q "cannot use .* with" ||
		_fail "no expected error message for defrag $opts"
done
run_check_umount_test_dev
