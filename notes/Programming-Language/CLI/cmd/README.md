# CMD 批处理片段

[← 返回笔记索引](../../../README.md)

## Get the user's input

> 1. `set /p val=Please enter xxx:` Get one line of input from the keyboard.  
> `/p`: Prompts the user for input.  
> 2. Get input from a button.
> ```bat
> @echo off
> choice /c YN /m "Continue?"
> echo Your choice: %errorlevel%
> ```  
> `/c`: Specifies the allowed choices.  
> `/m`: Display a message.  

## Waits for 1 second without accepting keyboard input, then suppresses the output.

> ```bat
> timeout /t 1 /nobreak >nul
> ```
> `/t` Specifies the timeout period.  
> `1` Waits for 1 second.  
> `/nobreak` Prevents the user from skipping the wait by pressing a key.  
> `>nul` Redirects standard output to nul, effectively discarding it.  
