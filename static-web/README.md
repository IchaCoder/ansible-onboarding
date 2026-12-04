# Multi-Play Ansible Static Website Deployment

## Project Overview

This project uses a multi-play Ansible playbook to install and start Nginx on
two AWS virtual machines, deploy a static `index.html` page to each server, and
verify that both websites respond successfully over HTTP.

## Environment

- **Cloud platform:** AWS
- **Operating system:** Ubuntu
- **Number of managed servers:** 2
- **Web server:** Nginx

## How to Run the Playbook

From the `static-web` directory, run:

```sh
ansible-playbook -i inventory.ini site.yml
```

Ensure that the SSH private key specified in `inventory.ini` is available and
that both servers are reachable before running the playbook.

## Issue Faced and Solution

The website verification runs on the Ansible controller, not on the web
servers. To check each server from the controller, the playbook loops over the
`web` inventory group and reads each host's `ansible_host` value through
`hostvars`. This lets the URI request reach both server IPs and register each
response for assertion.

## What I Learned

This assignment demonstrates how to organize a deployment into distinct plays,
use handlers to react to file changes, and verify remote services from the
controller. It also shows how inventory groups and host variables can drive
checks across multiple hosts.

## Why Installation and Deployment Are Separate

Installing Nginx and deploying the website are separate plays because they are
distinct responsibilities. This makes the playbook easier to understand and
maintain, and allows the website deployment to be changed independently of the
web server installation.

## Benefit of the Ansible Copy Module

The copy module distributes the controller's known website file to each
managed server. This avoids requiring Git or repository access on every server
and ensures each server receives the same content from the playbook source.

## Idempotency

Idempotency means that rerunning the playbook keeps the servers in the desired
state without making unnecessary changes. On a second run, Nginx is already
installed and running, and the copied file is unchanged, so those tasks should
report no changes and the reload handler should not run. The HTTP checks still
run to verify both sites.

## Website Verification Using the URI Module

In Play 3, the `ansible.builtin.uri` module sends an HTTP GET request to each
web server. The playbook expects status code `200`, meaning the server
successfully returned the website. A separate assertion checks each registered
response and reports the server name and returned HTTP status.