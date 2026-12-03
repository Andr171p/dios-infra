ENVIRONMENT ?= internal
INVENTORY := ansible/inventories/$(ENVIRONMENT)/hosts.yml
VENV := .venv-bootstrap
ANSIBLE := $(VENV)/bin/ansible-playbook
export ANSIBLE_CONFIG := ansible/ansible.cfg

.PHONY: bootstrap status verify wipe-help

bootstrap:
	./bootstrap.sh $(ENVIRONMENT)

$(VENV)/bin/ansible-playbook: bootstrap/requirements.txt bootstrap/requirements.yml
	python3 -m venv $(VENV)
	$(VENV)/bin/python -m pip install -r bootstrap/requirements.txt
	$(VENV)/bin/ansible-galaxy collection install -r bootstrap/requirements.yml

status: $(VENV)/bin/ansible-playbook
	$(ANSIBLE) -i $(INVENTORY) ansible/playbooks/verify.yml --tags status \
		--vault-id $(ENVIRONMENT)@prompt

verify: $(VENV)/bin/ansible-playbook
	$(ANSIBLE) -i $(INVENTORY) ansible/playbooks/verify.yml --tags verify \
		--vault-id $(ENVIRONMENT)@prompt

wipe-help:
	@sed -n '1,120p' recovery/runbooks/internal-wipe.md
