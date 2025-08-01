# Bash scripts collection

A collection of reusable, production-ready, and fun Bash scripts for automation, development, system admins, and Devops

## Scripts

| Category  | Script Idea  | Description               |
| --------- | ------------ | ------------------------- |
| ✅ System | `cleanup.sh` | Frees up system resources |

## Getting started

1. Clone the repository

```bash
git clone git@github.com:raphico/bash-scripts.git
cd bash-scripts
```

2. Run the setup script to make all files executable

```bash
chmod +x setup.sh
./setup.sh
```

## Note

To make globally linked scripts work ensure `~/bin` is in your `PATH`

1. For bash

```bash
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

2. For zsh

```zsh
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

## License

Licensed under the MIT License. Check the [LICENSE](./LICENSE) file for details.
