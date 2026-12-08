"""Exercise the loopback preview with a pre-entitled disposable reader."""

import os
import re
from pathlib import Path
from tempfile import TemporaryDirectory

from playwright.sync_api import sync_playwright


PREVIEW = "http://127.0.0.1:32242/"


def open_preview(context, offline=False):
    context.set_offline(offline)
    page = context.new_page()
    page.set_default_timeout(30_000)
    page.goto(PREVIEW)
    semantics = page.locator("flt-semantics-placeholder")
    semantics.wait_for(state="attached", timeout=60_000)
    semantics.evaluate("(element) => element.click()")
    return page


def check(profile, chromium):
    options = dict(
        user_data_dir=profile,
        channel="chrome",
        viewport={"width": 900, "height": 1100},
        args=["--enable-unsafe-swiftshader", "--force-renderer-accessibility"],
    )
    with chromium.launch_persistent_context(**options) as context:
        page = open_preview(context)
        page.get_by_text("I already have an account", exact=True).click()
        fields = page.get_by_role("textbox")
        fields.first.click()
        page.keyboard.type(os.environ["NUMBERS_QA_LOGIN"])
        fields.last.click()
        page.keyboard.type(os.environ["NUMBERS_QA_PASSWORD"])
        page.get_by_text("Sign in", exact=True).last.click()
        page.get_by_text("Bible", exact=True).last.wait_for()
        page.goto(PREVIEW + "#/bible/numbers")
        page.get_by_text("Download ASV", exact=True).click()
        page.get_by_text("Downloaded", exact=True).first.wait_for()
        chapters, verses = page.evaluate("""() => {
            const key = Object.keys(localStorage).find(k => k.endsWith('offline_books.en-asv.numbers'));
            let book = JSON.parse(localStorage.getItem(key));
            if (typeof book === 'string') book = JSON.parse(book);
            return [book.chapters.length, book.chapters.reduce((n, chapter) => n + chapter.verses.length, 0)];
        }""")
        assert (chapters, verses) == (36, 1288), (chapters, verses)

    with chromium.launch_persistent_context(**options) as context:
        page = open_preview(context, offline=True)
        page.get_by_text("Bible", exact=True).last.click()
        page.get_by_text("Your downloaded books", exact=True).wait_for()
        page.get_by_text(re.compile("Numbers")).first.click()
        page.get_by_role("button", name="Chapter 36", exact=True).click()
        page.get_by_text(re.compile("in the plains of Moab by the Jordan at Jericho")).scroll_into_view_if_needed()
        print("Saved 36 chapters and 1,288 verses. Cold Chrome reopened Numbers 36:13 offline.")


if __name__ == "__main__":
    with TemporaryDirectory() as profile, sync_playwright() as playwright:
        check(Path(profile), playwright.chromium)
