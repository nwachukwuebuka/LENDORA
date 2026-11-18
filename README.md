# LENDORA

### A Decentralized Lending and Borrowing Protocol

Lendora is a decentralized finance (DeFi) protocol designed to enable users to lend digital assets, earn interest, and borrow against supported collateral.

The protocol is being developed with a focus on secure asset management, transparent lending positions, collateral valuation, controlled liquidity utilization, and robust smart-contract testing.

Lendora is built with Solidity and Foundry, with Chainlink price feeds providing external asset price data.

> **Development status:** Under active development. Lendora is not yet presented as a production-ready or audited protocol. Some mechanisms described below are implemented, while others remain under development or require further integration testing.

---

## Table of Contents

- [Overview](#overview)
- [Core Objectives](#core-objectives)
- [Protocol Architecture](#protocol-architecture)
- [Supported Assets](#supported-assets)
- [Lending Mechanism](#lending-mechanism)
- [Borrowing Mechanism](#borrowing-mechanism)
- [Collateral and Risk Management](#collateral-and-risk-management)
- [Interest Rate Model](#interest-rate-model)
- [Withdrawal and Position Lifecycle](#withdrawal-and-position-lifecycle)
- [Price Feed Oracle](#price-feed-oracle)
- [Security Considerations](#security-considerations)
- [Testing Strategy](#testing-strategy)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Environment Configuration](#environment-configuration)
- [Deployment](#deployment)
- [Roadmap](#roadmap)
- [Disclaimer](#disclaimer)

---

## Overview

Lendora aims to provide a structured lending and borrowing environment where each supported asset has its own lending liquidity.

Users can:

- Deposit supported assets into the protocol.
- Participate in organized lending positions.
- Earn interest from borrowing activity.
- Borrow supported assets by providing collateral.
- Monitor their lending and borrowing positions.
- Withdraw eligible funds when the applicable position and withdrawal conditions are satisfied.

Unlike a system that treats all deposited assets as one interchangeable pool, Lendora is designed around separate asset-specific liquidity accounting.

For example, users depositing USDC provide USDC liquidity, while users depositing WETH provide WETH liquidity.

This separation helps maintain clear asset accounting and prevents unrelated asset pools from being treated as interchangeable liquidity.

## Core Objectives

Lendora is being developed around the following principles:

1. **Asset isolation:** Each supported asset maintains its own lending liquidity.
2. **Collateral-backed borrowing:** Borrowing is supported by deposited collateral.
3. **Controlled liquidity:** Only a defined portion of available lending liquidity is intended to be available for borrowing.
4. **Transparent accounting:** Lending and borrowing positions are tracked independently.
5. **Oracle-based valuation:** Supported assets are valued using external price feeds.
6. **Security-first development:** Smart contracts are tested using unit, fuzz, invariant, and integration testing.

---

## Protocol Architecture

The protocol is organized around two primary components:

### 1. Lending Contract

The Lending contract manages the supply side of the protocol.

Its responsibilities include:

- Accepting deposits from lenders.
- Validating supported assets.
- Enforcing minimum deposit requirements.
- Organizing lenders into lending boxes.
- Tracking pending and completed lending positions.
- Managing lender balances and available liquidity.
- Processing repayment notifications.
- Managing withdrawal eligibility and position cancellation.

### 2. Borrowing Contract

The Borrowing contract manages the borrowing side.

Its responsibilities include:

- Accepting collateral from borrowers.
- Validating collateral and debt assets.
- Checking asset values through the oracle.
- Enforcing borrowing limits.
- Managing outstanding debt positions.
- Handling repayment.
- Coordinating collateral release and liquidation-related operations.

### 3. PriceFeedOracle Contract

The PriceFeedOracle provides asset valuation using Chainlink-compatible price feeds.

Its responsibilities include:

- Registering supported assets and their price feeds.
- Checking whether an asset is supported.
- Reading external price data.
- Validating price data.
- Normalizing prices to a common 18-decimal representation.
- Calculating token values in USD.
- Converting USD-denominated values back into token amounts.

The oracle currently supports USDC and WETH in the development setup.

---

## Supported Assets

| Asset | Token decimals | Oracle feed decimals | Development price |
|---|---:|---:|---:|
| USDC | 6 | 8 | $1 |
| WETH | 18 | 8 | $2,000 |

These prices are initialization values used by the mock oracle feeds in testing. Actual prices are obtained from the configured external feeds.

Additional assets may be introduced after their oracle configuration, decimal handling, and risk parameters have been properly evaluated.

---

## Lending Mechanism

Lendora uses an organized lending-box mechanism to group lenders into positions.

### Lending boxes

The current design uses the following parameters:

| Parameter | Value |
|---|---:|
| Minimum deposit value | $1,000 |
| Maximum lenders per box | 20 |
| Maximum boxes per debt position | 2 |

Each lending box groups lenders who supply the same supported asset.

A lender's deposit is recorded with information such as:

- Lender address.
- Deposited amount.
- Position identifier.
- Position status.
- Interest availability.
- Interest claim status.
- Position start time.

### Position creation

When a lender deposits:

1. The protocol checks whether the asset is supported.
2. The oracle calculates the USD value of the deposit.
3. The protocol enforces the minimum deposit requirement.
4. The lender transfers tokens into the Lending contract.
5. The deposit is recorded in the relevant pending lending box.
6. When the box reaches its maximum capacity, the position is marked as completed and lender position records are updated.

The position identifier is generated using a hash-based identifier derived from the protocol's timestamp and box number.

This allows the protocol to distinguish between different lending boxes for the same asset.

---

## Borrowing Mechanism

Borrowers supply collateral before borrowing supported assets.

The intended borrowing flow is:

1. The borrower selects a supported collateral asset.
2. The borrower deposits collateral.
3. The protocol obtains the collateral's USD value from the oracle.
4. The borrower requests a supported debt asset.
5. The protocol checks the borrowing limit.
6. If the request satisfies the protocol's risk parameters and liquidity conditions, the borrowing operation proceeds.
7. The outstanding debt and collateral position are recorded.

Borrowing and lending are connected through the protocol's internal accounting.

When a borrower repays, the Borrowing contract coordinates with the Lending contract so that repayment funds can be accounted for and made available to the relevant lending positions.

---

## Collateral and Risk Management

Lendora uses collateral valuation and borrowing limits to reduce the risk of undercollateralized positions.

The following are the working risk parameters discussed during development. They should be treated as configuration targets until confirmed against the final contract implementation.

| Parameter | Working value |
|---|---:|
| Loan-to-value (LTV) | 50% |
| Liquidation threshold | 80% |
| Liquidation bonus | 5% |
| Close factor | 50% |

### Loan-to-value

LTV determines the maximum borrowing amount relative to the value of a borrower's collateral.

For example, with a 50% LTV:

- Collateral value: $2,000
- Maximum borrowing value: $1,000

### Liquidation

Liquidation is intended to protect the protocol when a borrower's collateral value becomes insufficient relative to their outstanding debt.

The liquidation mechanism is designed around the liquidation threshold, close factor, and liquidation bonus.

These mechanisms require comprehensive testing before production use.

---

## Interest Rate Model

Lendora uses a utilization-based interest model.

The working interest-rate schedule is:

| Liquidity utilization | Interest rate |
|---|---:|
| 0%–29% | 2% |
| 30%–74% | 5% |
| 75%–100% | 10% |

The objective is to increase borrowing costs as available lending liquidity becomes more heavily utilized.

### Interest distribution

The intended interest distribution is:

- 90% allocated to lenders.
- 10% retained by the protocol.

This model is intended to reward liquidity providers while allowing the protocol to retain a portion of generated interest.

The final implementation must account for repayment, interest allocation, and lender claims consistently.

---

## Withdrawal and Position Lifecycle

Lendora distinguishes between funds committed to lending positions and funds that are available for withdrawal.

A lender cannot necessarily withdraw immediately after depositing.

### Position cancellation

A lender may request cancellation subject to the applicable position rules and cancellation penalty.

The current working cancellation penalty is 5%.

The penalty distribution is:

- 60% allocated to lenders.
- 40% retained by the protocol as liquidity.

### Maximum lock period

A lender may also become eligible to withdraw after the maximum lock period expires.

### Neutral balance

When a position is cancelled or reaches the applicable maturity condition, eligible funds are moved into the lender's neutral balance.

The neutral balance represents funds that are no longer committed to the original lending position and may become available for withdrawal.

### Withdrawal restrictions

The current withdrawal design includes:

- A 20% liquidity reserve that is not intended to be borrowed.
- A 12-hour waiting period for withdrawal requests exceeding the immediate withdrawal allowance.
- A proposed 5% early-withdrawal penalty where applicable.
- A maximum single withdrawal restriction of 30% of the lender's eligible neutral balance, as currently being developed and tested.

The final withdrawal rules must be enforced against the correct user-specific and asset-specific balances.

---

## Price Feed Oracle

The PriceFeedOracle is a core component of Lendora.

It uses Chainlink-compatible aggregators to retrieve asset prices.

### Main functionality

- `isTokenSupported()` — checks whether a token is supported.
- `calculateTokenWorthInUsd()` — calculates the USD value of a token amount.
- `usdWorthToTokenAmount()` — converts a USD value into a token amount.
- `getAllSupportedTokens()` — retrieves supported assets.

### Oracle safeguards

The oracle incorporates checks for:

- Unsupported tokens.
- Invalid feed addresses.
- Invalid or non-contract addresses.
- Zero or negative prices.
- Stale price data.
- Token decimal differences.
- Feed decimal normalization.

The current maximum price age is configured as one hour.

Prices are normalized to 18 decimals to simplify comparisons between assets with different token and oracle decimal configurations.

---

## Security Considerations

Security is a major development priority for Lendora.

The codebase uses established OpenZeppelin components where appropriate, including:

- `SafeERC20` for safer ERC20 token transfers.
- `ReentrancyGuard` for protection against reentrant calls.
- `IERC20` and `IERC20Metadata` for token interactions and metadata.
- `Math.mulDiv` for safer precision-aware multiplication and division.

The development process also considers:

- Checks-Effects-Interactions (CEI).
- Access control between protocol contracts.
- Oracle input validation.
- Decimal normalization.
- Integer overflow and underflow.
- Position accounting.
- Liquidity accounting.
- Withdrawal restrictions.
- Repayment accounting.
- Invalid state transitions.

These safeguards do not constitute a security audit. The protocol requires independent review and additional adversarial testing before handling real user funds.

---

## Testing Strategy

Lendora uses Foundry for smart-contract development and testing.

The testing approach is divided into several layers.

### 1. Unit testing

Unit tests verify individual functions and expected contract behavior.

Examples include:

- Token support validation.
- Oracle price calculations.
- Deposit restrictions.
- Minimum deposit enforcement.
- Position creation.
- Withdrawal behavior.
- Repayment accounting.
- Invalid input handling.

### 2. Fuzz testing

Fuzz tests supply a wide range of input values to identify unexpected behavior.

The tests cover areas such as:

- Token amounts.
- Oracle prices.
- Token decimals.
- USD conversions.
- Deposit boundaries.
- Invalid inputs.

Foundry's `bound()` utility is used to constrain fuzz inputs where the test requires a specific range.

### 3. Invariant testing

Invariant testing is used to verify properties that must remain true across sequences of protocol operations.

Dedicated handlers simulate user interactions with the protocol.

Examples of properties being developed include:

- Minimum deposit requirements are enforced regardless of supported asset price changes.
- Lending-box capacity is respected.
- Pool accounting remains consistent.
- Withdrawals cannot exceed the applicable user balance or withdrawal limit.
- Position transitions preserve accounting correctness.

### 4. Integration testing

Integration tests verify interactions between the Lending, Borrowing, and PriceFeedOracle contracts.

The goal is to test complete protocol workflows rather than isolated functions.

These include:

- Deposit and lending-position creation.
- Collateral deposits and borrowing.
- Debt repayment.
- Interest allocation.
- Position cancellation.
- Maturity and neutral-balance transitions.
- Withdrawals.

Testing is ongoing. Passing unit tests alone does not establish that the complete protocol is secure.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Solidity | Smart-contract development |
| Foundry | Compilation, testing, deployment and verification |
| OpenZeppelin | Reusable security-oriented contract components |
| Chainlink | External price feeds |
| Ethereum Sepolia | Testnet deployment |
| Alchemy | Ethereum RPC access |
| Git and GitHub | Version control and project management |
| Ubuntu / WSL2 | Development environment |
| Visual Studio Code | Code editor |

---

## Project Structure

The repository is organized around the following structure:

```text
Lendora/
├── src/
│   ├── Lending.sol
│   ├── Borrowing.sol
│   ├── PriceFeedOracle.sol
│   └── interfaces/
│       └── IPriceFeedOracle.sol
│
├── test/
│   ├── unit/
│   ├── fuzz/
│   ├── invariants/
│   │   └── handlers/
│   ├── integration/
│   └── mocks/
│
├── script/
│   └── DeployPriceFeedOracle.s.sol
│
├── lib/
│
├── foundry.toml
├── .env
├── .gitignore
└── README.md
```

The exact directory structure may evolve as additional contracts and tests are introduced.

---

## Getting Started

### Prerequisites

Install:

- Git
- Foundry
- Visual Studio Code
- Ubuntu or another compatible Linux environment

### Clone the repository

```bash
git clone <YOUR_REPOSITORY_URL>
cd Lendora
```

### Install dependencies

```bash
forge install
```

### Compile the contracts

```bash
forge build
```

### Run the tests

```bash
forge test
```

### Run tests with detailed traces

```bash
forge test -vvvv
```

### Run fuzz tests

```bash
forge test --match-path "test/fuzz/*"
```

### Run invariant tests

```bash
forge test --match-path "test/invariants/*"
```

### Generate test coverage

```bash
forge coverage
```

---

## Environment Configuration

Create a `.env` file in the project root.

```bash
SEPOLIA_RPC_URL=
PRIVATE_KEY=
ETHERSCAN_API_KEY=
```

Never commit private keys, API keys, or other secrets to GitHub.

Load the environment variables before deployment:

```bash
source .env
```

Ensure `.env` is included in `.gitignore`.

---

## Deployment

Lendora is being developed with Ethereum Sepolia as its testnet environment.

The PriceFeedOracle has been deployed and its deployment and verification workflow has been tested.

The deployment process uses Foundry scripts and an RPC provider.

Example:

```bash
forge script script/DeployPriceFeedOracle.s.sol:DeployPriceFeedOracle \
  --rpc-url "$SEPOLIA_RPC_URL" \
  --broadcast
```

Contract verification can be performed using Foundry's verification commands once the compiler settings, EVM version, constructor arguments, and verification configuration match the deployed contract.

**Important:** Deployment of an individual contract does not mean the entire Lendora protocol has been deployed or is ready for public use.

---

## Roadmap

### Phase 1 — Core infrastructure

- [x] Set up Foundry development environment.
- [x] Implement initial PriceFeedOracle.
- [x] Integrate Chainlink-compatible price feeds.
- [x] Implement token valuation and decimal normalization.
- [x] Create oracle mocks and initial tests.

### Phase 2 — Lending system

- [x] Develop initial Lending contract.
- [x] Implement supported-token validation.
- [x] Implement minimum deposit validation.
- [x] Develop lending-box accounting.
- [x] Implement lender position records.
- [ ] Complete lending lifecycle tests.
- [ ] Complete withdrawal and cancellation accounting tests.

### Phase 3 — Borrowing system

- [x] Develop initial Borrowing contract.
- [x] Connect Borrowing and Lending contracts.
- [ ] Complete collateral accounting.
- [ ] Complete borrowing-limit enforcement.
- [ ] Complete repayment integration.
- [ ] Complete liquidation implementation and testing.

### Phase 4 — Security and testing

- [x] Begin unit testing.
- [x] Develop fuzz tests.
- [x] Begin invariant testing.
- [ ] Complete lending invariants.
- [ ] Complete borrowing invariants.
- [ ] Complete cross-contract integration tests.
- [ ] Conduct independent security review.

### Phase 5 — Testnet release

- [x] Deploy PriceFeedOracle to Sepolia.
- [ ] Complete Lending and Borrowing deployment.
- [ ] Verify deployed contracts.
- [ ] Test complete lending and borrowing workflows on Sepolia.
- [ ] Prepare a testnet release.

### Future development

- [ ] Explore protocol upgrades and migration strategy.
- [ ] Explore decentralized swapping.
- [ ] Explore cross-chain bridging.
- [ ] Evaluate additional supported assets.

---

## Disclaimer

Lendora is an experimental DeFi protocol under active development.

It has not been represented as independently audited or production-ready. Smart-contract interactions may result in irreversible loss of funds.

Do not deposit real assets into development deployments or use the protocol in production until implementation, testing, and independent security review are complete.

---

**Built with Solidity and Foundry.**