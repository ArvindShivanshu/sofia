"""Tests for LiveAgent target reference resolution in act() command lines."""

from __future__ import annotations

import asyncio
from io import BytesIO
from unittest.mock import AsyncMock

from PIL import Image

from sofia.config import Config
from sofia.live import match_ax
from sofia.server.session import Session
from sofia.types import Frame

FIXTURE = [
    dict(role="AXTextField", placeholder="Search", id="search-field", x=907, y=558, w=259, h=20),
    dict(role="AXButton", label="Search", id="search-button", x=1172, y=558, w=57, h=20),
    dict(role="AXButton", title="Jev result 1", id="result-1", x=907, y=612, w=90, h=16),
]


def _jpeg(w: int = 1280, h: int = 831) -> bytes:
    buf = BytesIO()
    Image.new("RGB", (w, h), "black").save(buf, "JPEG")
    return buf.getvalue()


def _session() -> Session:
    cfg = Config(provider="fake:scripted", decider="local", grounder="", live_provider="fake:fixture")
    s = Session(cfg)
    s.capabilities = {"ax.query"}
    s.ring.push(Frame(_jpeg(), 1280, 831, s.clock.now()))

    async def ax_query():
        return FIXTURE

    s.ax_query = ax_query
    return s


def test_text_commands_keep_at_refs_and_emails_verbatim():
    async def run():
        s = _session()
        await s.live_start()
        try:
            a = s.live
            found = await a.tool_find("Search button")
            assert found["ref"] == "t1"

            # Typing a word glued to @t1 (as in an address) or text mentioning @t1 / @"..." must not fail or substitute coordinates.
            for line in (
                'type "alice@t1"',
                'type "bob@t99, hi"',
                'type "ping @t1"',
                "type 'ask @\"Search button\"'",
                'say "Look at @t1"',
            ):
                resolved, err = await a._resolve_line(line)
                assert err is None, (line, err)
                assert resolved == line
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_drag_resolves_both_target_refs():
    async def run():
        s = _session()
        await s.live_start()
        try:
            a = s.live
            # Two inline @"..." descriptions in one drag line.
            resolved, err = await a._resolve_line('drag @"search field" @"Search button"')
            assert err is None, err
            assert resolved == "drag 1036 568 1200 568"

            # Two @tN refs in one drag line.
            resolved_refs, err_refs = await a._resolve_line("drag @t1 @t2")
            assert err_refs is None, err_refs
            assert resolved_refs == "drag 1036 568 1200 568"
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_point_resolves_target_refs():
    # point shows a place (Guide); its @tN and @"..." expand like a click's.
    async def run():
        s = _session()
        await s.live_start()
        try:
            a = s.live
            found = await a.tool_find("Search button")
            resolved, err = await a._resolve_line(f"point @{found['ref']}")
            assert err is None, err
            assert resolved == "point 1200 568"
            resolved, err = await a._resolve_line('point @"search field"')
            assert err is None, err
            assert resolved == "point 1036 568"
            resolved, err = await a._resolve_line('point @t1 "Press here, not @t2"')
            assert err is None, err
            assert resolved == 'point 1200 568 "Press here, not @t2"'
            # A point instruction is text: an @ inside it stays as written.
            resolved, err = await a._resolve_line('point "see @t1"')
            assert err is None, err
            assert resolved == 'point "see @t1"'
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_drag_rejects_ungrounded_destination_coordinates():
    async def run():
        s = _session()
        await s.live_start()
        try:
            a = s.live
            found = await a.tool_find("Search button")
            for bad in (f"drag @{found['ref']} 100 100", "drag 1200 568 100 100"):
                resolved, err = await a._resolve_line(bad)
                assert resolved is None, bad
                assert err is not None and "raw coordinates" in err, (bad, err)
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_open_is_a_button_name_even_when_cancel_is_higher():
    cancel = dict(role="AXButton", title="Cancel", y=10)
    open_button = dict(role="AXButton", title="Open", y=50)
    for target in ("Open", "the Open button"):
        assert match_ax(target, [cancel, open_button])[0] == open_button
        assert match_ax(target, [cancel]) is None


def test_local_choice_does_not_click_an_unrelated_control_by_default():
    async def run():
        s = _session()
        s.ax_query = AsyncMock(return_value=[dict(role="AXButton", title="Cancel", x=10, y=20, w=80, h=30)])
        await s.live_start()
        try:
            # The offline chooser gives Cancel and "none of these" equal scores.
            assert await s.live.resolver.find("Archive button", wait_s=0) is None
            assert (await s.live.resolver.find("Cancel button", wait_s=0)).label == "AXButton 'Cancel'"
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_quoted_click_uses_the_same_lookup_and_gate_as_an_explicit_target():
    async def run():
        s = _session()
        await s.live_start()
        try:
            s.live_act = AsyncMock(return_value=["click 1200 568 (denied: not confirmed)"])
            result = await s.live.tool_act(['click "Search button"', 'type "unwanted"'])
            assert not result["ok"] and "denied" in result["error"]
            s.live_act.assert_awaited_once_with(["click 1200 568"])
            assert (await s.live._resolve_line('click "Search button" "extra"'))[1]
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_changed_screen_expires_refs_and_raw_coordinates_without_reusing_ids():
    async def run():
        s = _session()
        await s.live_start()
        try:
            a = s.live
            assert (await a.tool_find("Search button"))["ref"] == "t1"
            s.ring.push(Frame(_jpeg(), 1280, 831, s.clock.now(), changed=False))
            assert await a._resolve_line("click @t1") == ("click 1200 568", None)
            s.ring.push(Frame(_jpeg(), 1280, 831, s.clock.now(), changed=True))
            s.live_act = AsyncMock()
            assert not (await a.tool_act(["click @t1"]))["ok"]
            assert not (await a.tool_act(["click 1200 568"]))["ok"]
            assert not (await a.tool_draw(["circle @t1 12"]))["ok"]
            s.live_act.assert_not_awaited()
            assert (await a.tool_find("Search field"))["ref"] == "t2"
            assert (await a._resolve_line("click @t1"))[1]
            assert await a._resolve_line("click @t2") == ("click 1036 568", None)
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_a_stale_client_reply_also_invalidates_refs_before_the_next_frame():
    async def run():
        s = _session()
        await s.live_start()
        try:
            a = s.live
            s.live_act = AsyncMock(return_value=["click 1200 568 (error: stale_target)"])
            ref = (await a.tool_find("Search button"))["ref"]
            assert not (await a.tool_act([f"click @{ref}", 'type "unwanted"']))["ok"]
            assert not (await a.tool_act([f"click @{ref}"]))["ok"]
            s.live_act.assert_awaited_once_with(["click 1200 568"])
        finally:
            await s.live_stop()

    asyncio.run(run())


def test_search_lookup_never_picks_message_composer():
    composer = dict(role="AXTextArea", placeholder="Type a message", y=600, w=300, h=40)
    search = dict(role="AXSearchField", placeholder="Search or start new chat", y=120, w=240, h=30)
    assert match_ax("searchbox", [composer]) is None
    assert match_ax("search bar", [composer]) is None
    assert match_ax("searchbox", [composer, search])[0] == search
    assert match_ax("search bar", [composer, search])[0] == search
