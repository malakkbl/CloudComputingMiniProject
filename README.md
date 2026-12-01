# mini_container
**TEAM: KABLY Malak & FADEL Fatima Zahra**

A small container launcher written in Bash, using Linux namespaces and cgroups v2.

Docker is **only used to give us a Linux machine** (same setup on macOS and Windows).
Inside it, `mini_container` builds each container itself with `unshare`,
`pivot_root` and the cgroup files. It never calls `docker`.

    Mac / Windows
    └── Docker Desktop (Linux VM)
        └── "linux-host" (privileged Debian container = our Linux machine)
            └── mini_container "web1" (our namespaces + our cgroup + Alpine files)

## Files

| File | Role |
|---|---|
| `mini_container` | The launcher |
| `tests/cpu_test` | CPU load test (runs inside a container) |
| `tests/mem_test` | Memory load test (runs inside a container) |
| `Dockerfile`, `compose.yaml` | The Linux machine |

## Setup

Start Docker Desktop, then run these in this folder (same commands on Mac and Windows):

    docker info                        # check that it says "Cgroup Version: 2"
    docker compose up -d --build       # build and start the Linux machine
    docker compose exec linux-host bash

You are now on `linux-host`. After editing any file, run the `up` command again.

## Run a container

    mini_container run <name> <memory_MB> <cpu_percent> [command...]
    mini_container list
    mini_container stats <name>

- `run` starts a container (default command: `/bin/sh`).
- `list` shows the running containers with their limits.
- `stats` shows what the kernel reports for one running container.

Example (100 MB of memory, 50% of one CPU core):

    mini_container run web1 100 50

Type `exit` to stop it. Its files and cgroup are then deleted.

## Try the requirements

**Hostname and processes** (run on linux-host, then again inside web1):

    hostname
    ps                  # inside: the shell is PID 1
    ps -ef              # on linux-host

**Mounts and filesystem** (inside web1):

    cat /etc/os-release # Alpine, while linux-host is Debian
    mount               # only the container's mounts

**CPU limit** (inside web1):

    cpu_test 10         # should report about 50%

To watch it live, open a second terminal, run
`docker compose exec linux-host bash`, then:

    top                       # while cpu_test is running
    mini_container stats web1 # nr_throttled goes up

**Memory limit** (inside web1):

    mem_test 50         # under the limit: finishes
    mem_test 200        # over the limit: gets killed

Then run `mini_container stats web1`: `oom_kill` is now above 0.

## Stop the Linux machine

    exit
    docker compose down

## Known limitations

- No separate network: containers share the network of `linux-host`.
- No user namespace: root in the container is also root on `linux-host`.
- No capability dropping or seccomp filter, so this is **not a secure sandbox**.
- The root filesystem is fully copied each time (no image layers).
