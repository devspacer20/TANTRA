# Tantra OS — build helpers.
# Building an archiso ISO needs root (loop devices, chroot, pacstrap):
# run `make build` on an Arch-based host with archiso installed.

OUT_DIR := out
ISO := $(firstword $(wildcard $(OUT_DIR)/tantra-*.iso))
TEST_DISK := tantra-test.img

.PHONY: build check run clean

build: ## Build the Tantra OS live/installer ISO into out/
	sudo mkarchiso -v -o $(OUT_DIR) .

check: ## Static validation (no root, no build): syntax + profile sanity
	bash -n profiledef.sh
	bash -n airootfs/root/customize_airootfs.sh
	bash -n airootfs/usr/local/bin/tantra-install
	@bash -c 'declare -A file_permissions; source ./profiledef.sh; \
		test -n "$$iso_name" && test -n "$$install_dir" && test -n "$$arch" || { echo "profiledef.sh: missing required vars"; exit 1; }; \
		echo "profiledef OK: iso_name=$$iso_name label=$$iso_label arch=$$arch bootmodes=$${bootmodes[*]}"'
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck -S warning profiledef.sh airootfs/root/customize_airootfs.sh airootfs/usr/local/bin/tantra-install; \
	else \
		echo "note: shellcheck not installed — bash -n passed, lint skipped"; \
	fi
	@awk -F: 'NF!=9 {print FILENAME": shadow line "NR" has "NF" fields (want 9)"; bad=1} END{exit bad}' airootfs/etc/shadow
	@awk -F: 'NF!=7 {print FILENAME": passwd line "NR" has "NF" fields (want 7)"; bad=1} END{exit bad}' airootfs/etc/passwd
	@echo "check OK"

$(TEST_DISK):
	qemu-img create -f qcow2 $@ 32G

run: $(TEST_DISK) ## Boot the built ISO in QEMU (KVM if available)
	@test -n "$(ISO)" || { echo "No ISO in $(OUT_DIR)/ — run 'make build' first"; exit 1; }
	qemu-system-x86_64 \
		-cpu host -m 4G -smp 2 -machine accel=kvm:tcg \
		-cdrom "$(ISO)" -boot order=d \
		-drive file=$(TEST_DISK),format=qcow2,if=virtio \
		-netdev user,id=net0 -device virtio-net-pci,netdev=net0

clean: ## Remove build output and the QEMU test disk
	sudo rm -rf work $(OUT_DIR)
	rm -f $(TEST_DISK)
