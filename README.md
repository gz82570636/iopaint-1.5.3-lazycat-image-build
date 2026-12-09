# Private build context for the IOPaint 1.5.3 CPU image

This context rebuilds the patched IOPaint 1.5.3 wheel on Python 3.10 and CPU PyTorch. It does not use the IOPaint 1.6.0 application image. The wheel SHA-256 is checked in the Dockerfile; `requirements-lock.txt` records the dependency versions from the working 1.5.3 image.

The GitHub Actions workflow publishes `ghcr.io/<GitHub owner>/iopaint-chenlab:1.5.3` for `linux/amd64`. The build repository can remain private; the resulting GHCR package must be switched to public before Lazycat's server-side `copy-image` can pull it.

Required GitHub token scopes for creating the workflow and publishing the package: `repo`, `workflow`, and `write:packages`. Never put the token in this directory or commit it.
