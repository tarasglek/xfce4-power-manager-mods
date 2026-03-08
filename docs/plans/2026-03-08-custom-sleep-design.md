# XFCE Suspend-Then-Hibernate Ubuntu Package Plan

## TL;DR

This plan is for the **build and patch workflow**.

We want a custom Ubuntu `.deb` package for `xfce4-power-manager` that:
- starts from the **Ubuntu source package** (`4.20.0-1` on this system)
- adds **Suspend then Hibernate** everywhere XFCE offers sleep-like actions
- logs clearly on startup that this is the **Taras version**
- logs clearly **right before executing** the custom suspend command
- is built only in **Docker**

`TARAS.md` should contain only:
- install
- verify
- rollback

---

## What to do

### 1. Make a Docker build environment
Add a small `Dockerfile` in this repo.

It should install tools for:
- downloading Ubuntu source packages
- installing Ubuntu build-deps
- building `.deb` packages

Goal: **no host build pollution**.

---

### 2. Use Ubuntu source package, not random upstream git
Inside Docker, fetch the Ubuntu source package for:
- `xfce4-power-manager`
- version `4.20.0-1`

That becomes the base for the patch.

---

### 3. Patch the source
Add a new action:
- **Suspend then Hibernate**

It should show up everywhere relevant:
- inactivity sleep mode
- lid action
- power button
- sleep button
- hibernate button
- battery button
- critical battery action

Backend behavior should directly run:

```bash
systemctl suspend-then-hibernate
```

because the current XFCE stack does not support this action natively.

Also add logging in two places:
1. a clear startup log message so journal/debug output makes it obvious that the patched binary is running, with text containing:
   - `Taras version`
2. a clear log message immediately before executing the custom command, with text containing something like:
   - `Taras version: executing systemctl suspend-then-hibernate`

Likely source files to patch:
- `common/xfpm-enum-glib.h`
- `settings/xfpm-settings.c`
- `src/xfpm-manager.c`
- `src/xfpm-power.c`
- maybe `src/xfpm-power.h`
- likely startup/init path such as `src/xfpm-main.c`

---

### 4. Bump package version
Give the package a custom version that is **newer than Ubuntu’s**, so apt prefers it.

Example idea:
- Ubuntu: `4.20.0-1`
- custom: `4.20.0-1taras1`

Use a version string that sorts higher in Debian/Ubuntu version ordering.

---

### 5. Build the `.deb` in Docker
The output should be a real package file on the host, for example in `./out/`.

The plan repo should document/build:
- source fetch step
- patch apply step
- package build step
- output location

Also fix the current Docker-host ownership issue:
- `src/` is currently created as `root` on the host
- adjust the container/run strategy so generated source/build artifacts are writable by the host user, or add a documented cleanup step

---

## Files this repo should contain

- `Dockerfile`
- this plan file
- patch files and/or packaging notes/scripts
- `TARAS.md` for install/use only

---

## End state

A clean packaging repo that lets you:
- rebuild your custom XFCE power manager safely
- produce a real Ubuntu `.deb`
- keep the build workflow isolated from the host
- maintain the patch over time
- confirm from logs that the Taras build started and that it is about to run the custom suspend command
