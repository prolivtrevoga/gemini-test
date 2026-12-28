.global _start

.section .data
prompt:
    .asciz "Enter your name: "
    prompt_len = . - prompt - 1

greeting:
    .asciz "hello "
    greeting_len = . - greeting - 1

exclamation:
    .asciz "!\n"
    exclamation_len = . - exclamation - 1

.section .bss
.lcomm buffer, 64

.section .text
_start:
    # 1. Вывод приглашения "Enter your name: " (sys_write)
    mov $1, %rax
    mov $1, %rdi
    lea prompt(%rip), %rsi
    mov $prompt_len, %rdx
    syscall

    # 2. Чтение ввода из stdin (sys_read)
    mov $0, %rax        # syscall: sys_read
    mov $0, %rdi        # fd: stdin (0)
    lea buffer(%rip), %rsi
    mov $64, %rdx       # максимальное количество байт для чтения
    syscall

    # Сохраняем реальное количество прочитанных байт в %r8
    mov %rax, %r8
    
    # Проверяем, прочитали ли что-то
    cmp $0, %r8
    jle .L_exit_zero

    # Удаляем символ новой строки '\n' в конце ввода, если он там есть
    lea buffer(%rip), %rsi
    mov %r8, %rcx
    dec %rcx            # индекс последнего байта
    movb (%rsi,%rcx,1), %al
    cmp $10, %al        # сравниваем с '\n' (код 10)
    jne .L_print
    # Если был '\n', уменьшаем длину на 1
    dec %r8

.L_print:
    # 3. Вывод "hello " (sys_write)
    mov $1, %rax
    mov $1, %rdi
    lea greeting(%rip), %rsi
    mov $greeting_len, %rdx
    syscall

    # 4. Вывод введенного имени (sys_write)
    mov $1, %rax
    mov $1, %rdi
    lea buffer(%rip), %rsi
    mov %r8, %rdx       # длина имени
    syscall

    # 5. Вывод "!\n" (sys_write)
    mov $1, %rax
    mov $1, %rdi
    lea exclamation(%rip), %rsi
    mov $exclamation_len, %rdx
    syscall

.L_exit_zero:
    # 6. sys_exit(status: 0)
    mov $60, %rax
    xor %rdi, %rdi
    syscall
