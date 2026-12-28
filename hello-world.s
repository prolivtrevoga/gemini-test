.global _start

.section .rodata
msg:
    .asciz "hello world!\n"
    msg_len = . - msg - 1       # длина строки без учета завершающего нулевого байта

.section .text
_start:
    # sys_write(fd: 1, buf: msg, count: msg_len)
    # системный вызов write на Linux x86_64: номер 1
    mov $1, %rax        # syscall: sys_write
    mov $1, %rdi        # fd: stdout (1)
    lea msg(%rip), %rsi # указатель на строку
    mov $msg_len, %rdx  # длина строки
    syscall

    # sys_exit(status: 0)
    # системный вызов exit на Linux x86_64: номер 60
    mov $60, %rax       # syscall: sys_exit
    xor %rdi, %rdi      # status: 0
    syscall
