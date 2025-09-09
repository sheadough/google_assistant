"""
Base agent class for Google Suite AI Assistant
"""
from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional

from pydantic import BaseModel


class AgentResponse(BaseModel):
    """Standard response format for agents"""
    success: bool
    message: str
    data: Optional[Dict[str, Any]] = None
    error: Optional[str] = None


class BaseAgent(ABC):
    """Base class for all Google Suite agents"""
    
    def __init__(self, name: str, description: str):
        self.name = name
        self.description = description
        self.capabilities: List[str] = []
    
    @abstractmethod
    async def execute(self, task: str, context: Dict[str, Any]) -> AgentResponse:
        """Execute a task with given context"""
        pass
    
    @abstractmethod
    def get_capabilities(self) -> List[str]:
        """Return list of agent capabilities"""
        pass
    
    async def can_handle(self, task: str) -> bool:
        """Check if agent can handle the given task"""
        task_lower = task.lower()
        return any(capability in task_lower for capability in self.capabilities)
