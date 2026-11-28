# glowing-vein

A small Docker image that is ready to run Python + Selenium browser tests.

It ships Python 3.14, Selenium, pytest, Chromium and the matching chromedriver
on Debian 13 (trixie) slim. Chromium and chromedriver both come from the Debian
archive, so their versions always match, the image builds on amd64 and arm64,
and each rebuild picks up Debian's security fixes.

## Use it

```sh
docker build -t glowing-vein .
docker run --rm --shm-size=1g -v "$PWD:/tests" glowing-vein
```

The container runs `pytest` in `/tests` as an unprivileged user (uid 1000).
Pass any pytest arguments after the image name, for example
`docker run --rm -v "$PWD:/tests" glowing-vein pytest -k login`.

In your tests, start Chrome like this:

```python
from selenium import webdriver

options = webdriver.ChromeOptions()
options.add_argument("--headless=new")
options.add_argument("--no-sandbox")             # containers have no sandbox namespaces
options.add_argument("--disable-dev-shm-usage")  # or run with --shm-size=1g
driver = webdriver.Chrome(options=options)
```

`SE_CHROMEDRIVER` is set in the image, so Selenium uses the packaged driver
directly and never downloads one at test time.

## Build options

| Build arg | Default | What it does |
|---|---|---|
| `PYTHON_VERSION` | `3.14` | Python version of the base image |
| `WITH_JAVA` | `false` | `true` adds a headless Java runtime (Selenium Grid, Allure) |

Add more Python packages by editing `requirements.txt`.

## What changed from the 2018 image

- Ubuntu `latest` + `apt-key` + a hard-coded chromedriver 85 download replaced
  by Debian Chromium and chromedriver, which always match.
- PhantomJS removed (abandoned in 2018, no longer supported by Selenium).
- The `chromium-browser` package removed; on Ubuntu it is only a snap wrapper and
  does not run in Docker.
- Xvfb, the JDK, compilers and `-dev` headers removed; headless Chrome needs no
  X server and current Python packages ship wheels.
- One cached apt layer, no recommended packages, non-root user.
- CI builds the image, runs a real Chromium smoke test in it and lints the
  Dockerfile; it rebuilds weekly and Dependabot keeps pins current.
