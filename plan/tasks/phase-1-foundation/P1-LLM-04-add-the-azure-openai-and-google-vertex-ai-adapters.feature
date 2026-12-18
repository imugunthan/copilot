# docs: 09-Third-party-integrations.md (Azure OpenAI, Google Gemini rows); 08-Data-hierarchy.md § Alignment with the prototype (Google provider); 02-PRD.md § LLM providers (item 1)
# paths: packages/llm/adapters/azure_openai.py, packages/llm/adapters/google.py, packages/llm/tests/test_adapters_b.py
# done: How to try it: run pytest packages/llm/tests/test_adapters_b.py (fake provider, recorded fixtures) and read the output for "Azure uses the configured endpoint and deployment name". In the app the result shows through the feature's screen once its frontend task is merged; wording is placeholder text unless a real provider key is set locally.
@task:P1-LLM-04 @phase:1 @module:llm @feature:configure-llm-providers @area:ai @size:M
@depends:P1-LLM-03 @nfr:NFR-03
@skills:llm-gateway-call,pytest-cases
Feature: Add the Azure OpenAI and Google Vertex AI adapters
  As an engineer
  I want adapters for Azure OpenAI (endpoint and deployment) and Google Gemini through Vertex AI
  So that clients who need Azure or Google can use their own account

  @positive
  Scenario: Azure uses the configured endpoint and deployment name
    Given the Azure config has endpoint "https://reckonsys.openai.azure.com" and deployment "gpt-prod"
    When a chat call runs
    Then the request goes to that endpoint and deployment

  @positive
  Scenario: Google uses project, region and a service-account key
    Given the Google config has project "trackonomy-ai", region "europe-west4" and a service-account key
    When a chat call runs
    Then the Vertex AI client is built from those values

  @negative
  Scenario: Missing config fields are a configuration error
    When the Azure config has no deployment name
    Then the adapter raises a configuration error naming "deployment"

  @affected
  Scenario: Fallback can cross providers
    Given the default is "azure_openai" and the fallback is "google"
    When Azure fails after 3 retries
    Then the call completes on "google"
