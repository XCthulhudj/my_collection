# <div align="center">pyenv</div>

[← 返回 Python 笔记](../README.md)

> `pyenv` is primarily used to manage Python interpreters, allowing you to handle multiple versions of Python on your system.  
> It works by placing the path to a chosen interpreter at the beginning of the `PATH` environment variable; this effectively "overrides" any existing Python executables, enabling you to switch between different interpreters.  
> `pyenv-virtualenv` functions in a similar way: it uses "shims" to manage the paths for commands within each virtual environment.  
> By inserting the path to these shims at the very front of the system's `PATH` environment variable, it allows you to switch between different virtual environments.  

---

## 1. How to install pyenv

1. Install using a script written by someone else

```bash
curl -L https://github.com/pyenv/pyenv-installer/raw/master/bin/pyenv-installer | bash
```

2. Configure environment variables

Open the `~/.bashrc` file: ***`nano ~/.bashrc`***

Append in the end of the file:

```bash
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - bash)"
```

Reload configuration: ***`source ~/.bashrc`***

Check the version of the pyenv: If the output is `pyenv 2.9.1`, it indicates that the installation was successful.
```bash
ubuntu@DESKTOP-NUN3FF0:~$ pyenv --version
pyenv 2.9.1
```

3. Install python

Install dependencies: ***`sudo apt update`***

```bash
sudo apt install -y \
build-essential \
libssl-dev \
zlib1g-dev \
libbz2-dev \
libreadline-dev \
libsqlite3-dev \
libncurses-dev \
xz-utils \
tk-dev \
libxml2-dev \
libxmlsec1-dev \
libffi-dev \
liblzma-dev \
uuid-dev
```

Once the dependencies have been successfully installed, execute: ***`pyenv install 3.14.7`***

4. Verify whether it was successful

```bash
pyenv versions
pyenv shell 3.14.7
python --version
python -c "import ssl, bz2, ctypes, curses, readline; print('All modules OK')"
```

## 2. Guide to using `pyenv`

The format is as follows:
> ***pyenv*** ...

| parameters | function |
| --- | --- |
| ***`global system`*** | Explicitly selects system Python globally |
| ***`shell system`*** | Same as above, but it only applies to the current shell |
| ***`versions`*** | Check all installed Python environments |
| ***`global --unset`*** | Removes the global version setting |
| ***`shell --unset`*** | Removes the current shell's version override |
