# docs: 03-TDD.md § Security and tenancy (Secrets); 09-Third-party-integrations.md (AWS KMS row); 05-Codebase-structure.md § Backend (security/crypto.py)
# paths: apps/api/app/security/crypto.py, apps/api/tests/unit/security/test_crypto.py
# done: Security-sensitive: reviewed by the tech lead
# done: How to try it: no screen or endpoint of its own; run pytest apps/api/tests/unit/security/test_crypto.py and read the first scenario: "A secret round-trips through the workspace data key". Its effect shows in the tasks that build on it.
@task:P1-PLAT-06 @phase:1 @module:platform @feature:platform @area:backend @size:M
@depends:P1-PLAT-01 @nfr:NFR-02
@skills:rls-and-tenancy,pytest-cases
Feature: Encrypt provider keys with a per-workspace data key
  As a tech lead
  I want envelope encryption with AES-256-GCM, a KMS-wrapped data key per workspace and a local master key for development
  So that LLM keys and Git tokens are write-only and never stored in plain text

  @positive
  Scenario: A secret round-trips through the workspace data key
    Given the workspace "Reckonsys" has a data key
    When the key "sk-test-a91F" is encrypted and then decrypted in memory
    Then the plain text equals the input
    And the stored ciphertext does not contain it

  @negative
  Scenario: A tampered ciphertext is rejected
    Given a stored ciphertext with one flipped byte
    When it is decrypted
    Then decryption fails with an authentication error

  @negative
  Scenario: KMS outage never falls back to plain text
    Given the KMS client raises an error
    When a request needs the workspace data key
    Then the API answers 503 and nothing is decrypted

  @affected
  Scenario: One workspace key cannot open another workspace's secret
    Given a ciphertext written for "Reckonsys"
    When "Acme" tries to decrypt it
    Then decryption fails
