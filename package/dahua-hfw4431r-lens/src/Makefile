# lensctl carries its own _start and system calls (no libc), in ARM state: its
# syscall wrapper needs r7, which is the frame pointer in Thumb.
LENSCTL_FLAGS = -marm -ffreestanding -fno-builtin -fno-pic -fno-stack-protector \
	-nostdlib -static -Wl,--gc-sections -Wl,-e,_start -Wl,-z,noexecstack

lensctl: lensctl.c
	$(CC) $(CFLAGS) $(LENSCTL_FLAGS) -o $@ $< -lgcc
