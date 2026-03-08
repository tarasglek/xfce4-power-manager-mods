# TARAS.md

## Install

Install the built package:

```bash
sudo dpkg -i ./out/xfce4-power-manager_*.deb
```

Prevent Ubuntu from replacing it:

```bash
sudo apt-mark hold xfce4-power-manager
```

---

## Verify

Check XFCE Power Manager UI for **Suspend then Hibernate** in:
- inactivity mode
- lid action
- button actions
- critical battery action

Also verify startup logs show this is the patched build, with a message containing:
- `Taras version`

Watch logs:

```bash
journalctl -b -f | grep -iE 'taras version|suspend-then-hibernate|systemd-sleep|logind|hibernate'
```

---

## Roll back

```bash
sudo apt-mark unhold xfce4-power-manager
sudo apt install --reinstall xfce4-power-manager
```
