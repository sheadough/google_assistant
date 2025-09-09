"""
Tests for Gmail agent
"""
import pytest
from unittest.mock import AsyncMock

from agents.gmail_agent import GmailAgent


@pytest.mark.asyncio
async def test_gmail_agent_can_handle():
    """Test if Gmail agent can handle email tasks"""
    agent = GmailAgent()
    
    assert await agent.can_handle("send an email")
    assert await agent.can_handle("read my inbox")
    assert not await agent.can_handle("schedule a meeting")


@pytest.mark.asyncio
async def test_gmail_agent_execute():
    """Test Gmail agent execution"""
    agent = GmailAgent()
    
    result = await agent.execute("send an email", {})
    
    assert result.success is True
    assert "compose_email" in result.data["action"]
