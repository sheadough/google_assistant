"""
Chat API routes
"""
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Any, Dict

from agents.gmail_agent import GmailAgent

router = APIRouter()


class ChatRequest(BaseModel):
    message: str
    context: Dict[str, Any] = {}


class ChatResponse(BaseModel):
    response: str
    agent_used: str
    data: Dict[str, Any] = {}


@router.post("/", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """Process chat message and route to appropriate agent"""
    
    # Simple routing logic - expand as needed
    gmail_agent = GmailAgent()
    
    if await gmail_agent.can_handle(request.message):
        result = await gmail_agent.execute(request.message, request.context)
        
        return ChatResponse(
            response=result.message,
            agent_used=gmail_agent.name,
            data=result.data or {}
        )
    
    # Default response if no agent can handle
    return ChatResponse(
        response="I'm not sure how to help with that yet. I can assist with Gmail operations.",
        agent_used="Default",
        data={}
    )
