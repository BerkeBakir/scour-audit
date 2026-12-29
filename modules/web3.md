---
module: web3
title: Web3
model: opus
trigger: "ethers|viem|wagmi|web3|@solana/|stellar-sdk|soroban|hardhat|foundry[.]toml|[.]sol$|@coral-xyz/anchor|anchor-lang|walletconnect|thirdweb|openzeppelin"
---
# Module — Web3

## Purpose
Verifies everything that touches a blockchain: wallet keys held by the server, wallet-signature login, on-chain payment verification, smart contracts, token approvals, RPC access and price data. Mistakes here are usually irreversible and directly move money, so each check looks for the path from an attacker to funds or to free entitlements.

## Where to look
- Contract sources (`*.sol`, Anchor/Rust programs, Soroban/Stellar contracts), deploy scripts and `hardhat.config.*` / `foundry.toml`
- Server code that creates wallets, holds keys, signs or sends transactions
- Sign-in with wallet flows (nonce endpoints, message building, signature verification)
- Payment/deposit verification code that reads chain data (receipts, logs, transfers)
- Frontend code using ethers, viem, wagmi, web3.js, `@solana/*`, stellar-sdk (approvals, RPC URLs, hard-coded addresses)
- Environment/config files holding RPC URLs, chain IDs, contract addresses
- Price feeds and oracle integrations

## Checks
- [ ] C-W3-01 Where do private keys and seed phrases live (code, env files, database, logs); what balance and permissions does a server-side wallet hold
- [ ] C-W3-02 Signature verification: does the signed message include domain, chain ID, nonce and expiry (replay protection)
- [ ] C-W3-03 On-chain payment verification: is the transaction really on chain, to the right recipient, for the right amount and token, with enough confirmations, and can the same transaction be redeemed twice
- [ ] C-W3-04 Contract: access control, reentrancy, overflow, ownership transfer, upgradeability keys
- [ ] C-W3-05 Does the app ask users for unlimited token approvals
- [ ] C-W3-06 Is the RPC endpoint key exposed in the client, and what is its quota
- [ ] C-W3-07 Testnet/mainnet confusion and hard-coded contract addresses
- [ ] C-W3-08 Trust in price/oracle data and its manipulation
- [ ] C-W3-09 Is the chain ID checked before sending or accepting a transaction or signature (wrong-network signing, cross-chain replay)
- [ ] C-W3-10 Are chain reads trusted without handling reorgs, failed or reverted transactions, or RPC errors (a reverted transaction treated as paid)
- [ ] C-W3-11 Is a privileged contract role (owner, admin, minter, upgrade admin) held by a single externally owned account rather than a multisig or timelock
- [ ] C-W3-12 Are user-supplied addresses, amounts and decimals validated (checksum, zero address, decimals mismatch between tokens, BigInt vs floating-point math)

## Suspicious patterns
- `\b(PRIVATE_KEY|MNEMONIC|SEED_PHRASE|secretKey|privateKey|fromMnemonic|Keypair\.fromSecretKey)\b`
- `\b(verifyMessage|recoverAddress|verifyTypedData|nacl\.sign\.detached\.verify|SiweMessage|verifySignature)\b`
- `\b(approve|setApprovalForAll|increaseAllowance)\(.*(MaxUint256|maxUint256|2 ?\*\* ?256|0xffffffff)`
- `\b(tx\.origin|delegatecall|selfdestruct|onlyOwner|transferOwnership|initialize\()`
- `\.call\{value|\.call\.value|\.send\(|\.transfer\(`
- `\b(getTransactionReceipt|waitForTransaction|getTransaction|confirmations)\b`
- `(alchemy|infura|quicknode|ankr|helius)[A-Za-z.]*/(v2|v3)?/?[A-Za-z0-9_-]{16,}`
- `\b(goerli|sepolia|holesky|devnet|testnet|localhost:8545)\b|0x[0-9a-fA-F]{40}\b`

## Live checks
- Read-only chain reads are allowed through a public RPC endpoint or block explorer GET request: the balance of a wallet address found in the code, the `owner()` of a contract, an `allowance` value. Record the value; do not interpret it as a finding without the code evidence.
- Confirm the network of a found contract address (mainnet vs testnet) with one explorer GET request.
- Never sign a message or a transaction, never send a transaction, never request faucet funds, never import or use a found key, never move or spend funds.
- If a private key or seed phrase is found, do not derive its address and do not query balances for it beyond the address the app itself publishes; report the location only and mask the value.

## Not a finding
- Public addresses (wallets, contracts, token mints) hard-coded in code or config: they are public by design
- RPC URLs without an embedded key, or with a key that is domain-restricted and rate-limited by the provider (a public-by-design frontend key)
- Testnet keys and addresses clearly confined to test/dev configuration and never used for mainnet
- `onlyOwner` and similar owner-restricted functions where ownership is a multisig/timelock or the function is intentionally privileged and documented
- Unlimited approval to the app's own contract when the user explicitly chooses it and the contract is audited or minimal (still mention as info if no cap option exists)
