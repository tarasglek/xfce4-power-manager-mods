# Pre-Blank Command Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add a new XFCE Power Manager setting that runs a user-specified command immediately before power-manager-driven screen blanking and inactivity sleep flows, but only while the screen is still on.

**Architecture:** Add one new xfconf string property and one settings textbox, then call a shared helper from the earliest common pre-blank path(s). If the command is empty, do nothing. If it fails, log and continue with normal blanking/sleep.

**Tech Stack:** xfce4-power-manager C code, xfconf, GTK settings UI, Ubuntu quilt patch packaging, Docker-based `.deb` build.

---

### Task 1: Find the earliest shared pre-blank hook

**Files:**
- Inspect: `src/xfpm-dpms*.c`, `src/xfpm-manager.c`, `src/xfpm-power.c`, related idle/display code

1. Trace the code path for DPMS/display blanking.
2. Trace the inactivity sleep path and identify where the screen is blanked before sleep.
3. Pick the earliest hook that still guarantees the display is on.
4. Confirm whether one shared helper can cover both paths.
5. Commit notes/code when the hook location is decided.

### Task 2: Add xfconf property for pre-blank command

**Files:**
- Modify: `common/xfpm-config.h`
- Modify: `src/xfpm-xfconf.c`

1. Add a new string property name such as `pre-blank-command`.
2. Define default as empty string.
3. Register the property in xfconf object/property definitions.
4. Verify empty string round-trips cleanly.
5. Commit.

### Task 3: Add settings UI textbox

**Files:**
- Modify: settings UI source, likely `settings/xfpm-settings.c`
- Inspect related UI builder/resources if needed

1. Add a labeled text entry for the new command.
2. Bind it to the xfconf property.
3. Make empty value mean disabled.
4. Keep wording explicit that it runs before blanking while the screen is still on.
5. Commit.

### Task 4: Implement shared pre-blank command runner

**Files:**
- Modify: likely `src/xfpm-power.c` and/or the chosen pre-blank call site file(s)
- Modify: headers as needed

1. Add a helper that fetches the configured command.
2. Trim/ignore empty command.
3. Execute non-empty command via shell.
4. Log the exact command before execution with the Taras build stamp.
5. On failure, log warning and continue.
6. Commit.

### Task 5: Invoke helper from both blanking scopes

**Files:**
- Modify: exact pre-blank hook file(s) identified in Task 1

1. Call the helper before DPMS/display blanking.
2. Call the helper before inactivity-triggered sleep blanking path.
3. Ensure it does not run after the screen is already blank.
4. Avoid duplicate invocation for one logical blank event if both paths overlap.
5. Commit.

### Task 6: Rebuild Ubuntu package in Docker

**Files:**
- Modify: `patches/0001-add-suspend-then-hibernate.patch` or add a new patch file
- Use: `scripts/docker-build.sh`

1. Refresh quilt patch(es).
2. Rebuild with Docker.
3. Confirm `.deb` artifacts land in `out/`.
4. Commit packaging updates.

### Task 7: Install and verify live behavior

**Files:**
- Use built packages in `out/`

1. Install rebuilt packages.
2. Restart xfce4-power-manager in-session.
3. Verify startup log still shows the Taras build stamp.
4. Set a test pre-blank command and confirm it runs before blanking while the screen is still on.
5. Verify empty command does nothing.
6. Verify failures do not block blanking/sleep.
7. Commit any final fixes.
