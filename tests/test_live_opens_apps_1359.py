"""public #1359: Live talked but never acted ("open the Notes app").

Live's act tool listed click, type, press, scroll and wait, but not `open`,
so on a Mac the only way to open an app was app search (cmd+space), which
Background mode refuses; a typed request works because the planner's prompt
has `open "App Name"`. Live now lists `open "App Name"` on the Mac, `open`
reaches the app in Background mode, and every Live tool call and its outcome
is printed to the brain console (brain.log), never its arguments.

No TCP, model or OS input: real WebSocket frames against the session.
"""

import asyncio
import sys
from contextlib import contextmanager
from types import SimpleNamespace
from unittest.mock import AsyncMock

import pytest
from brain_host import as_brain_host
from test_server import ack, client, until

from sofia.capture.ring import FrameRing
from sofia.clock import SessionClock
from sofia.live.agent import LIVE_PROMPT, TOOLS, LiveAgent
from sofia.live.base import LiveEvent
from sofia.live.fake import FakeLiveBackend


@pytest.mark.skipif(sys.platform == "win32", reason="the Mac prompt")
def test_live_is_told_to_open_apps_and_not_to_use_app_search():
    assert 'open "App Name"' in LIVE_PROMPT and "Never press cmd+space" in LIVE_PROMPT
    act = next(t for t in TOOLS if t.name == "act")
    assert 'open "App Name"' in act.description


def test_a_live_open_reaches_the_app_in_background_mode(monkeypatch):
    as_brain_host(monkeypatch, "macos")

    async def run():
        async with client("background") as (ws, s):
            done = asyncio.create_task(s.live_act(['open "Notes"']))
            c = (await until(ws, "computer.commands"))["cmds"][0]
            await ack(ws, c)
            return c, await done

    c, done = asyncio.run(run())
    assert c["line"] == 'open "Notes"'
    assert done[-1].startswith('open "Notes"') and "(ok" in done[-1]


def test_every_live_tool_call_is_logged_without_its_arguments(capsys):
    @contextmanager
    def live_turn():
        yield True

    act = AsyncMock(return_value=['open "Notes" (ok)'])
    session = SimpleNamespace(ring=FrameRing(), clock=SessionClock(), live_act=act, live_turn=live_turn)
    agent = LiveAgent(session, FakeLiveBackend(), None, None)

    async def run():
        await agent._on_event(LiveEvent("tool_call", name="act", call_id="a", args={"lines": ['open "Notes"']}))
        await agent._on_event(LiveEvent("tool_call", name="act", call_id="b", args={"lines": ['type "secret words"']}))
        await asyncio.gather(*list(agent.tasks))

    act.side_effect = [['open "Notes" (ok)'], ['type "secret words" (denied: background mode)']]
    asyncio.run(run())
    out = capsys.readouterr().out
    assert "live tool act: ok (" in out
    assert 'live tool act: error: type "..." (denied: background mode)' in out
    assert "Notes" not in out and "secret words" not in out  # no argument, no typed text


def test_failed_lookups_and_escaped_quotes_do_not_log_private_text(capsys):
    @contextmanager
    def live_turn():
        yield True

    act = AsyncMock(return_value=[r'type "Say \"private words\" now" (error: no_target_app)'])
    session = SimpleNamespace(ring=FrameRing(), clock=SessionClock(), live_act=act, live_turn=live_turn)
    agent = LiveAgent(session, FakeLiveBackend(), SimpleNamespace(find=AsyncMock(return_value=None)), None)

    async def run():
        for i, line in enumerate(['click "private target"', r'type "Say \"private words\" now"']):
            await agent._tool(LiveEvent("tool_call", name="act", call_id=str(i), args={"lines": [line]}))

    asyncio.run(run())
    out = capsys.readouterr().out
    assert "could not find" in out and "no_target_app" in out
    assert "private" not in out


def test_live_prompt_and_vad_guard_against_hallucinations():
    from sofia.live.gemini import GeminiLiveBackend

    assert "Always respond in English" in LIVE_PROMPT
    assert "stay completely silent" in LIVE_PROMPT
    assert "Never claim an action succeeded" in LIVE_PROMPT
    assert "NOT a message composer" in LIVE_PROMPT
    assert "do NOT press enter/return after typing a search query" in LIVE_PROMPT
    assert "Prefer cursor clicks for every UI action" in LIVE_PROMPT
    assert "already contains previous text, clear it FIRST" in LIVE_PROMPT
    assert "misheard phonetically" in LIVE_PROMPT
    backend = GeminiLiveBackend(api_key="test-key")
    assert backend.config.silence_duration_ms == 900
