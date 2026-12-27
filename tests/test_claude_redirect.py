"""Claude's OAuth callback is allowed; anything else on those hosts is not."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from oauth_server import is_redirect_uri_allowed  # noqa: E402


def test_claude_callback_allowed() -> None:
    for host in ("claude.ai", "claude.com"):
        assert is_redirect_uri_allowed(f"https://{host}/api/mcp/auth_callback")[0]


def test_other_claude_uris_rejected() -> None:
    for uri in (
        "http://claude.ai/api/mcp/auth_callback",
        "https://claude.ai/other",
        "https://claude.ai/api/mcp/auth_callback/extra",
        "https://evil.claude.ai/api/mcp/auth_callback",
        "https://claude.ai.evil.example/api/mcp/auth_callback",
    ):
        assert not is_redirect_uri_allowed(uri)[0], uri
