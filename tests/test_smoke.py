"""Smoke test: the image can start Chromium through Selenium and read a page."""

from selenium import webdriver
from selenium.webdriver.common.by import By


def test_chromium_loads_a_page():
    options = webdriver.ChromeOptions()
    options.add_argument("--headless=new")
    # Containers usually have no user namespaces for Chrome's sandbox and a small /dev/shm.
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")

    driver = webdriver.Chrome(options=options)
    try:
        driver.get("data:text/html,<title>glowing-vein</title><h1 id='ok'>ready</h1>")
        assert driver.title == "glowing-vein"
        assert driver.find_element(By.ID, "ok").text == "ready"
    finally:
        driver.quit()
