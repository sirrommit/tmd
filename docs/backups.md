## Backup tool comparison

| Tool | Language | Dedup | Encryption | Remote targets | Notes |
|---|---|---|---|---|---|
| restic | Go | yes | always on | S3, B2, SFTP, REST, rclone | Single static binary; snapshots are easy to browse and mount with FUSE |
| borg | Python/C | yes | optional | SSH only (borg serve) | Very fast and space efficient; remote repositories need borg on the server |
| rsnapshot | Perl | hard links | none | SSH via rsync | Simple and transparent; every snapshot is a plain directory you can cp from |
| duplicity | Python | no | GPG | S3, SFTP, WebDAV, many more | Full plus incremental chains; restoring an old file can be slow |
