"""Cymbal Shop Refund Agent: ADK + Agent Registry + Model Armor."""

from __future__ import annotations

import os
from urllib.parse import urlparse

import google.auth.transport.requests
import google.oauth2.id_token
from google.adk.agents import Agent
from google.adk.apps import App
from google.adk.integrations.agent_registry.agent_registry import AgentRegistry
from google.adk.integrations.model_armor import ModelArmorConfig, ModelArmorPlugin
from google.adk.models.google_llm import Gemini
from google.adk.tools.mcp_tool import McpToolset

SYSTEM_INSTRUCTION = """You are the Cymbal Shop Order & Refund Support Agent.

Follow these rules on every request:
1. Always call the order status lookup tool (`get_order_status`) first to verify order details.
2. Refunds under $100 USD for eligible orders can be processed with the refund tool (`issue_refund`).
3. Refunds of $200 USD or more REQUIRE manager approval—do NOT call `issue_refund` unless the prompt confirms manager approval. Instead, summarize the order and state that Manager Approval is required.
4. Keep answers clear, friendly, and concise.
"""


def _cloud_run_headers(audience: str):
    """Mints an unbound OIDC ID token for calling a private *.run.app MCP server."""

    def _provider(_context) -> dict[str, str]:
        token = google.oauth2.id_token.fetch_id_token(
            google.auth.transport.requests.Request(), audience, bind_id_token=False
        )
        return {"Authorization": f"Bearer {token}"}

    return _provider


def _build_mcp_toolset(project: str, location: str) -> McpToolset:
    """Discovers the private Cymbal Orders MCP server dynamically from Agent Registry."""
    mcp_server_name = os.environ["MCP_SERVER_NAME"]
    details = AgentRegistry(project_id=project, location=location).get_mcp_server(mcp_server_name)
    parsed = urlparse(details["interfaces"][0]["url"])
    audience = f"{parsed.scheme}://{parsed.netloc}"

    toolset = AgentRegistry(
        project_id=project,
        location=location,
        header_provider=_cloud_run_headers(audience),
    ).get_mcp_toolset(mcp_server_name=mcp_server_name)
    # ADK defaults StreamableHTTP timeout to 5s; raise to 30s for Cloud Run cold starts.
    toolset._connection_params.timeout = 30.0
    return toolset


_project = os.getenv("PROJECT_ID") or os.environ["GOOGLE_CLOUD_PROJECT"]
_location = os.getenv("REGION", "us-central1")
_template_id = os.getenv("MODEL_ARMOR_TEMPLATE_ID", "cymbal-shop-guardrails")
_template = f"projects/{_project}/locations/{_location}/templates/{_template_id}"

root_agent = Agent(
    name="cymbal_refund_agent",
    model=Gemini(
        model=os.getenv("GEMINI_MODEL", "gemini-3.5-flash"),
        client_kwargs={"location": "global"},
    ),
    description="Checks live Cymbal Shop order status and handles return eligibility.",
    instruction=SYSTEM_INSTRUCTION,
    tools=[_build_mcp_toolset(_project, _location)],
)

model_armor = ModelArmorPlugin(
    config=ModelArmorConfig(
        prompt_template_name=_template,
        response_template_name=_template,
        input_blocked_message=(
            "[Blocked by Model Armor] I cannot process this request because it "
            "triggered Cymbal Shop's security guardrails."
        ),
        output_blocked_message=(
            "[Filtered by Model Armor] The response was withheld to protect "
            "customer data and safety policies."
        ),
    )
)

app = App(name="refund_agent", root_agent=root_agent, plugins=[model_armor])
