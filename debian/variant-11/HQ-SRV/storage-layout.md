# HQ-SRV storage and SFTP layout — variant 11 / S1

## Access model

| Role | Materials-A | Materials-B | Reference | SFTP |
|---|---|---|---|---|
| Group A | Read/write | No access | Read-only | Not required |
| Group B | No access | Read/write | Read-only | Not required |
| Remote consultant | No SMB access | No access | No access | SFTP only to A |
| Branch account | No SMB access | No access | No access | Separate chroot, /incoming |
| Guest | No access | No access | No access | No access |

The Samba share configuration grants A/B write access only to their own groups. The reference share is read-only. The consultant is deliberately placed in a separate Unix group (materials-a-sftp), not in the Samba group materials-a, so the consultant does not gain SMB access. The consultant's SFTP /A directory is a bind mount of /srv/materials/A.

## Directories

- /srv/materials/A — root:materials-a, setgid, writable by materials-a and materials-a-sftp.
- /srv/materials/B — root:materials-b, setgid, writable only by materials-b.
- /srv/materials/reference — root-owned, read-only ACL for materials-a and materials-b.
- /srv/sftp/consultant — root:root 0755 chroot; /A is the bind mount of the real A workspace.
- /srv/sftp/branch — root:root 0755 chroot; /incoming is writable by branch-sftp.

## Provisioning

1. Review the group names and confirm the actual existing account names.
2. Run provision-storage.sh.example only after saving the current filesystem ACLs and reviewing the script.
3. Set CONSULTANT_USER and BRANCH_USER to existing account names only; the script does not create accounts or passwords.
4. Install srv-sftp-consultant-A.mount.example as /etc/systemd/system/srv-sftp-consultant-A.mount, run systemctl daemon-reload, then enable/start the mount.
5. Install the SSH Match blocks only after replacing the user placeholders and checking that the chroot directories are root-owned.
6. Validate Samba with testparm -s and test allowed and denied access using separate non-administrative accounts.

No usernames, passwords, SSH private keys or Samba password database are stored in Git. The .example files are not activated automatically.
