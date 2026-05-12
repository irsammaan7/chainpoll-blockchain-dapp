# ChainPoll — Decentralized Polling (Solidity + Web UI)

## Overview

**ChainPoll** is a small **decentralized poll and survey** system: a **Solidity** contract stores polls, options, deadlines, and votes; a static **web front end** uses **ethers.js** to connect a wallet, create polls, and cast votes on-chain.

## Technologies

Solidity (^0.8.19) · HTML / CSS / JavaScript · ethers.js · Chart.js (UI)

## Features

- Create polls with multiple options and a voting deadline  
- One vote per address per poll (enforced on-chain)  
- Read poll state and visualize results in the browser  
- Responsive, modern UI for demos and coursework  

## How to run

**Contract**

1. Install a Solidity toolchain (e.g. **Remix**, **Hardhat**, or **Foundry**) per your course setup.  
2. Compile and deploy `ChainPoll.sol` to your target network (local chain or testnet).  
3. Copy the deployed **contract address** and **ABI** for the front end.

**Front end**

1. Serve `index.html` over HTTP (many browsers block `file://` wallet calls):

   ```bash
   # example with Python
   python -m http.server 8080
   ```

2. Open the served URL, connect **MetaMask** (or compatible wallet) to the same network.  
3. Paste the **contract address** (and configure ABI) as required by the page’s connection flow.

Exact wiring may match your assignment’s injected address or build step.

## Learning outcomes

- Designed **on-chain state** and events for a simple voting domain  
- Connected a **wallet-based client** to read and write contract data  
- Reasoned about **trust boundaries** between UI, RPC provider, and smart contract  
