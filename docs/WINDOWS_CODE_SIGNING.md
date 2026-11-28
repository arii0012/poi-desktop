# Windows release signing

Windows SmartScreen may warn about an unsigned or newly distributed application. The project cannot safely suppress that warning in code.

To sign release builds, obtain a legitimate code-signing certificate for the publisher and add these GitHub Actions repository secrets:

- `WINDOWS_CERTIFICATE_BASE64`: base64-encoded PFX certificate.
- `WINDOWS_CERTIFICATE_PASSWORD`: password for that PFX.

The Windows packaging workflow passes these values to electron-builder. If the secrets are absent, the build remains unsigned and SmartScreen may continue to show a warning. Even correctly signed new applications can require reputation to build over time; signing does not guarantee an immediate warning-free download.

Do not download certificates from unofficial sources or disable Windows security checks to install the application.
