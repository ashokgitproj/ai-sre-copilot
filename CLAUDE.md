# AI-SRE Copilot (interview project)
Goal: AKS + Istio + CI/CD + RAG/LangGraph demo, built fast and cheap.

## Rules
- Azure only via az CLI scripts in infra/ (no Terraform). Region: uaenorth. Tag every resource project=ai-istio.
- Keep cost minimal: smallest SKUs, AKS free tier. Never create Azure Firewall, Bastion or ACR Premium.
- Never write secrets to files or commit them. Use env vars or Key Vault.
- LLM: Anthropic API (claude-haiku-5-5 for dev). Embeddings: fastembed, local.
- Explain changes in plain language. The owner is learning.
- Ask before running anything that creates or deletes Azure resources.