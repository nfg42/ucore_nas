# Usage: install `just` (https://github.com/casey/just) then run `just -l`
set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

venv := "venv"
PY := "{{venv}}/bin/python"
PIP := "{{venv}}/bin/pip"
ANS := "{{venv}}/bin/ansible"
ANS_PLAY := "{{venv}}/bin/ansible-playbook"
ANS_GALAXY := "{{venv}}/bin/ansible-galaxy"
ANS_LINT := "{{venv}}/bin/ansible-lint"

# --- bootstrap & deps ---
bootstrap:
	python3 -m venv {{venv}}
	{{PIP}} install -U pip wheel
	{{PIP}} install "ansible>=9.0.0" ansible-lint ruamel.yaml

galaxy:
	{{ANS_GALAXY}} collection install -r requirements.yml

# --- convenience targets ---
env:
	{{ANS}} --version
	{{ANS}} -m setup localhost | head -n 20 || true

ping:
	{{ANS}} all -m ping -o

check:
	{{ANS_PLAY}} playbooks/site.yml --check -v

run:
	{{ANS_PLAY}} playbooks/site.yml -v

tags TAGS="+net":
	{{ANS_PLAY}} playbooks/site.yml -t {{TAGS}} -v

limit HOSTS:
	{{ANS_PLAY}} playbooks/site.yml -l {{HOSTS}} -v

lint:
	{{ANS_LINT}} -v
