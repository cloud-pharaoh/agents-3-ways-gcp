# Cymbal Shop: Building AI Agents 3 Ways for Production with Google Cloud

Companion starter repository for the 2-hour hands-on workshop **Building AI Agents 3 Ways for Production with Google Cloud**.

Designed for **mixed technical and non-technical audiences**: clean one-line scripts automate the heavy terminal plumbing so everyone can focus on **production security and governance**, while engineers can inspect every line of Python and `gcloud` code underneath.

## Guided 1-Line Commands (Cloud Shell)

| Command | What It Does |
|---|---|
| `./scripts/bootstrap.sh` | Sets up APIs, BigQuery data + Row-Level Security + Safe Views, Return Policy PDF, and Model Armor. |
| `./scripts/1_deploy_tool.sh` | Deploys the private Cloud Run refund tool, proves public traffic gets `403`, and registers it in **Agent Registry**. |
| `./scripts/2_deploy_agent.sh` | Deploys the Python ADK Refund Agent to **Agent Runtime** with its own **Agent Identity** and least-privilege access. |
| `./scripts/3_test_agent.sh` | Runs a live order lookup AND a live \$5,000 fake-refund jailbreak blocked by **Model Armor**. |
| `./scripts/cleanup.sh` | Deletes all workshop resources to keep cost under \$5 USD. |
