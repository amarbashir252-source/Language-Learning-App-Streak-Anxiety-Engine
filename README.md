# Language Learning App Streak Anxiety Engine

## Overview

The **Language Learning App Streak Anxiety Engine** is a blockchain-based system designed to monitor and quantify the psychological dynamics of language learning app engagement. This project uses smart contracts to track the fear-based completion patterns and financial dependencies that keep users locked into daily learning streaks.

## Purpose

Language learning apps have perfected the art of streak-based gamification, often creating more anxiety than actual learning. This system provides transparent, immutable tracking of:

- **Fear-based lesson completion** at the last minute (11:58 PM syndrome)
- **Streak freeze purchases** that enable users to maintain progress illusion
- **Guilt trip notifications** vs. actual conversation ability gained

## Architecture

The system consists of two independent smart contracts deployed on the Stacks blockchain:

### 1. Owl Notification Terror Level Contract
Monitors and quantifies the fear-based motivation behind lesson completion, specifically tracking:
- Late-night lesson completion patterns
- Time-based terror metrics
- User panic levels correlated with approaching midnight
- Historical terror score tracking

### 2. Streak Freeze Dependency Ratio Contract
Tracks the financial relationship between streak maintenance and actual progress:
- In-app purchase tracking for streak freezes
- Dependency ratios between purchases and continued engagement
- Progress illusion metrics
- Spending patterns vs. learning outcomes

## Technical Stack

- **Language**: Clarity (Smart Contract Language for Stacks)
- **Framework**: Clarinet
- **Blockchain**: Stacks
- **Testing**: Clarinet Test Suite

## Smart Contract Features

Both contracts implement:
- Transparent data storage on-chain
- User-specific tracking mechanisms
- Historical data aggregation
- Read-only query functions
- Administrative controls where appropriate
- Event emission for off-chain tracking

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/amarbashir252-source/Language-Learning-App-Streak-Anxiety-Engine.git

# Navigate to project directory
cd Language-Learning-App-Streak-Anxiety-Engine

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local development console
clarinet console
```

## Contract Interactions

### Owl Notification Terror Level

Record terror events when users complete lessons under pressure:
```clarity
(contract-call? .owl-notification-terror-level record-terror-event u11 u58)
```

Query terror levels:
```clarity
(contract-call? .owl-notification-terror-level get-terror-score tx-sender)
```

### Streak Freeze Dependency Ratio

Track streak freeze purchases:
```clarity
(contract-call? .streak-freeze-dependency-ratio purchase-streak-freeze u100)
```

Check dependency ratio:
```clarity
(contract-call? .streak-freeze-dependency-ratio get-dependency-ratio tx-sender)
```

## Use Cases

1. **Personal Accountability**: Track your own anxiety-driven learning patterns
2. **Research**: Aggregate anonymous data on gamification psychology
3. **App Developer Insights**: Understand user behavior patterns
4. **Behavioral Economics**: Study the intersection of fear, money, and habit formation

## Project Structure

```
Language-Learning-App-Streak-Anxiety-Engine/
├── contracts/
│   ├── owl-notification-terror-level.clar
│   └── streak-freeze-dependency-ratio.clar
├── tests/
│   ├── owl-notification-terror-level_test.ts
│   └── streak-freeze-dependency-ratio_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

All contracts include comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test tests/owl-notification-terror-level_test.ts
```

## Deployment

Contracts can be deployed to:
- **Devnet**: Local development environment
- **Testnet**: Public test network
- **Mainnet**: Production Stacks blockchain

Configuration files for each network are in the `settings/` directory.

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet check`
5. Submit a pull request

## Data Privacy

While blockchain data is public, the system is designed to:
- Use pseudonymous addresses
- Avoid storing personally identifiable information
- Enable voluntary participation
- Provide aggregated insights without individual exposure

## Future Enhancements

- Cross-app compatibility tracking
- Comparative analysis across platforms
- Machine learning integration for pattern prediction
- Gamification awareness metrics
- Community challenges and shared accountability features

## License

MIT License - See LICENSE file for details

## Acknowledgments

Inspired by the millions of users worldwide who've experienced the 11:58 PM Duolingo panic, the guilt of broken streaks, and the realization that 500 days of practice doesn't always equal fluency.

## Contact

- **GitHub**: [@amarbashir252-source](https://github.com/amarbashir252-source)
- **Project Issues**: [GitHub Issues](https://github.com/amarbashir252-source/Language-Learning-App-Streak-Anxiety-Engine/issues)

## Disclaimer

This project is a satirical exploration of gamification psychology in educational apps. It is not affiliated with or endorsed by any language learning platform. Use responsibly and remember: actual conversation practice beats streak maintenance every time.

---

**Co-Authored-By: Warp <agent@warp.dev>**
