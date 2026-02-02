; hello_console.asm (Win64)
; Assemble: nasm -f win64 hello_console.asm -o hello_console.obj
; Link:     golink /console /entry _start hello_console.obj kernel32.dll /fo hello_console.exe

default rel                 ; In x64, prefer RIP-relative addressing by default

%define NULL 0
%define STD_OUTPUT_HANDLE -11

extern GetStdHandle         ; WinAPI: returns handle (in RAX) :contentReference[oaicite:9]{index=9}
extern WriteFile            ; WinAPI: writes bytes to a handle :contentReference[oaicite:10]{index=10}
extern ExitProcess          ; WinAPI: terminates process :contentReference[oaicite:11]{index=11}

section .data
    message db "Hello from NASM on Windows x64!", 13, 10
    msg_len equ $ - message ; length in bytes (computed by NASM)

section .bss
    bytes_written resd 1    ; DWORD storage for WriteFile's output count

section .text
global _start
_start:
    ; Win64 ABI requirement: reserve 32-byte shadow space before calls
    ; + keep stack aligned. (40 = 32 + 8) :contentReference[oaicite:12]{index=12}
    sub rsp, 40

    ; GetStdHandle(STD_OUTPUT_HANDLE)
    mov ecx, STD_OUTPUT_HANDLE
    call GetStdHandle        ; RAX = stdout handle

    ; WriteFile(hFile, lpBuffer, nNumberOfBytesToWrite, lpNumberOfBytesWritten, lpOverlapped)
    mov rcx, rax             ; arg1: hFile
    lea rdx, [message]       ; arg2: pointer to bytes
    mov r8d, msg_len         ; arg3: byte count
    lea r9,  [bytes_written] ; arg4: pointer to DWORD result
    mov qword [rsp+32], NULL ; arg5 on stack (after shadow): lpOverlapped = NULL
    call WriteFile

    ; ExitProcess(0)
    xor ecx, ecx
    call ExitProcess
    