# Ansible Workstation Setup

## Completed By

Emmnuel Yeboah

## Project Objective

This project prepares a local Ansible controller workstation for developing and validating automation in a repeatable way. The tools and project settings are kept with the repository so the setup can be reproduced without relying on globally installed Python packages.

## Controller Environment

- **Operating system:** Linux Mint 22.1 (Xia), based on Ubuntu 24.04 (Noble)
- **Python:** 3.11.15
- **Workstation type:** Native Linux Mint workstation

## Installed Tools

The project virtual environment provides:

- **Ansible:** ansible-core 2.19.15
- **Ansible Lint:** 26.11.0
- **YAML Lint:** 1.38.0
- **Pre-commit:** 4.7.0

The system tools are:

- **Git:** 2.43.0
- **OpenSSH:** 9.6p1

## Python Virtual Environment

The repository's `.venv` isolates Ansible and its Python dependencies from the operating system's Python packages. This keeps project tools consistent and avoids changing or depending on globally installed Python packages.

From the repository directory, create and activate it with:

```sh
python3 -m venv .venv
source .venv/bin/activate
```

To activate it in a later shell:

```sh
cd ~/ansible-onboarding
source .venv/bin/activate
```

Install the project's pinned Python tools with:

```sh
python -m pip install -r requirements.txt
```

## VS Code Configuration

The relevant installed extensions are:

- `redhat.ansible`
- `redhat.vscode-yaml`
- `ms-python.python`
- `ms-python.vscode-pylance`
- `editorconfig.editorconfig`

The workspace settings in `.vscode/settings.json` point both Python and Ansible at `${workspaceFolder}/.venv/bin/python`. VS Code therefore uses the repository's isolated interpreter for Python features and Ansible validation.

## Ansible Configuration

`ansible.cfg` selects the repository's `inventories/` directory, defines the roles path, and sets controller defaults such as the Python interpreter behavior and SSH connection options. Host-key checking is disabled for this controlled training environment only; do not carry that setting into production or untrusted environments.

## SSH Configuration

The SSH identity is stored at `~/.ssh/id_ed25519` (with its public key at `~/.ssh/id_ed25519.pub`). Keep the private key private and never add its contents to this repository.

The SSH agent holds the unlocked key for use by SSH connections without repeatedly entering its passphrase. `known_hosts` records server host keys so SSH can recognize hosts and detect unexpected key changes. Review host-key prompts rather than accepting unknown keys blindly.

## Git and Pre-commit

`.gitignore` keeps local or sensitive material such as `.venv/`, Ansible's `.ansible/` directory, Python caches, and common private-key files out of version control.

The configured pre-commit hooks are:

- `yamllint` (v1.38.0)
- `ansible-lint` (v26.8.0)

After installing the hooks with `pre-commit install`, they run automatically on files included in a Git commit. They can also be run manually across the repository with `pre-commit run --all-files`.

## Verification Commands

Run these commands from the repository with `.venv` activated:

```sh
ansible --version
ansible-lint --version
yamllint --version
pre-commit --version
git --version
ssh -V
ssh-add -l
pre-commit run --all-files
```

`ssh-add -l` should show the loaded public-key fingerprint when the SSH agent is running and the key has been added.

## Team-Friendly Feature

The dependency list, VS Code interpreter settings, Ansible defaults, and pinned pre-commit hook revisions are stored in the repository. Teammates can use the same tool versions and validation behavior instead of recreating those settings by hand.

## Pitfall Avoided

Keeping Ansible and its Python dependencies in `.venv` avoids installing project packages globally. The ignore rules also keep the virtual environment and private keys out of Git, preventing accidental commits of local files or secrets.

## New Machine? Do This

- [ ] Prepare the operating system and install its supported Python, Git, and OpenSSH packages.
- [ ] Check that `python3`, `git`, and `ssh` are available and record their versions.
- [ ] Create the `~/ansible-onboarding` workspace and enter it.
- [ ] Initialize Git in the workspace.
- [ ] Add `.gitignore` rules for `.venv/`, Ansible working files, caches, and private keys.
- [ ] Create `.venv` with `python3 -m venv .venv` and activate it.
- [ ] Install the pinned Ansible and validation packages with `python -m pip install -r requirements.txt`.
- [ ] Install the Ansible, YAML, Python, Pylance, and EditorConfig extensions in VS Code, and open the workspace.
- [ ] Configure `.vscode/settings.json` to select `.venv/bin/python` for Python and Ansible.
- [ ] Add `ansible.cfg` with the project inventory and roles paths, and keep training-only settings out of production.
- [ ] Create or safely reuse an SSH key, add it to the SSH agent, and verify host entries in `known_hosts`; never overwrite an existing key or share its private contents.
- [ ] Install the Git hooks with `pre-commit install`, run the verification commands above, and confirm `.venv/` is ignored and not staged.