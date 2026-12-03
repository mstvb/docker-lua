# Security Policy

## Supported Versions

We recommend always using the latest version of this project, as only that version receives security-relevant updates. Older versions are not actively patched.

## Reporting a Vulnerability

**Please do not report security issues through public GitHub issues, discussions, or pull requests.**

We use **GitHub Private Vulnerability Reporting** so that vulnerabilities can be reported confidentially:

1. Open the **Security** tab of this repository.
2. Select **Report a vulnerability**.
3. Describe the issue in as much detail as possible:
   - Affected version, commit, tag, or Docker image tag (including digest)
   - Steps to reproduce (ideally with a proof of concept)
   - Potential impact
   - If available: a suggested fix or patch

GitHub also offers an anonymous reporting option if you do not have a GitHub account.

## What to Expect

- **Acknowledgement:** We typically respond to your report within **5 business days**.
- **Assessment:** We review the report, assign a severity rating (e.g. based on CVSS), and keep you informed of progress.
- **Resolution:** Once a fix is available, we publish it together with a security advisory and, where applicable, a CVE. You will be credited as the reporter unless you prefer to remain anonymous.
- **Confidentiality:** Details of the vulnerability remain confidential until a fix is released.

## Security Updates

Security fixes take priority over regular changes and are released as soon as possible as a patch release — both in the code and as an updated Docker image on the registry. Important announcements appear in the GitHub releases and, where necessary, as GitHub Security Advisories.

## Scope

Please report vulnerabilities that affect the integrity, confidentiality, or availability of this project or its users — in particular:

### Lua

- Sandbox escapes: breaking out of restricted Lua environments (e.g. via `load`, `loadstring`, `dofile`, `require` in unintended ways, or manipulation of exposed upvalues/metatables)
- Code injection through unfiltered interpolation in generated code (`load("return " .. user_input)`)
- Uncontrolled access to dangerous standard libraries: `os.execute`, `io.popen`, `io.open` with externally supplied paths, `os.remove`, `os.rename`
- Vulnerabilities in bundled C modules or native extensions (FFI issues, buffer overflows in C bindings)
- Unsafe handling of serialized data (`load` on third-party data, unsafe `dofile` constructs)

### Docker & Containerization

- Container-to-host breakout techniques: abuse of exposed sockets (Docker daemon socket), kernel exploits
- Secrets leaked into images, build arguments, or layer history (tokens, certificates, passwords)
- Unsafe default configuration: `--privileged`, `--net=host` without need, retained capabilities (`CAP_SYS_ADMIN` and others)
- Vulnerabilities in base images or in system packages installed inside the container

### General

- Bypass of authentication or authorization
- Leakage of sensitive data (API keys, personal data)
- Vulnerabilities in dependencies with a direct impact on this project

**Out of scope** are generally:

- Brute-force or denial-of-service attempts against hosted instances without prior arrangement
- Reports about outdated packages/base images without a realistic exploit path in this project
- Purely theoretical issues without a concrete attack vector
- Issues in forks or incompatible downstream versions

## Secure Development Notes for Contributors

### Lua

- Never use `load`/`loadstring` on untrusted data; use a proper data serialization library instead.
- Restrict Lua sandboxes rigorously: remove or wrap dangerous functions (`os.execute`, `io.popen`, `require` of C modules) — also consider `_G`, metatables, and upvalues.
- Keep C modules and native extensions up to date and source them only from trusted registries (e.g. LuaRocks, official repositories).
- Never pass user input concatenated into command strings to `os.execute`/`io.popen` (shell injection).

### Docker

- Secrets never belong in an image or in `docker build --build-arg` (build arguments end up in layer history). Use secret mounts or an external secret store instead.
- Build images on a minimal base (e.g. Alpine or distroless) and rebuild regularly to pick up system updates.
- Containers should run as a non-root user; drop unnecessary capabilities (`--cap-drop=all`, then grant back only what is needed).
- Run as root at container start only if technically unavoidable — if so, drop privileges as early as possible.
- Never mount the Docker socket (`/var/run/docker.sock`) into containers without strict safeguards — it is equivalent to root access on the host.
- Define health checks and set resource limits so that a compromised instance stays contained.
- Pin base images by digest (not just by tag) to mitigate supply-chain attacks via retagged images.

## Privacy

When handling a report, we process only the information necessary to triage and fix the vulnerability. For further details, see the [GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

---

*Thank you for helping keep this project secure.* 💜
