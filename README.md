# Design-Feedback-Translator

> Converts 'make it pop' into actionable tickets.

## Overview

Design-Feedback-Translator is a smart contract system built on Stacks blockchain using Clarity language. It transforms subjective design feedback into concrete, actionable development tasks by mapping abstract concepts (like "vibes" and "taste") to quantifiable design tokens and generating multiple design options to facilitate consensus.

## Problem Statement

Design feedback often comes in vague, subjective terms like:
- "Make it pop"
- "It doesn't feel right"
- "Can we make it more modern?"
- "I'll know it when I see it"

These phrases are difficult to translate into concrete development tasks, leading to:
- Miscommunication between designers and stakeholders
- Endless revision cycles
- Project delays
- Designer frustration

## Solution

This system uses two specialized smart contracts to bridge the gap between subjective feedback and concrete implementation:

### 1. **taste-to-token-mapper**
Maps subjective design preferences to objective design tokens:
- **Color scales**: Converts mood descriptors to specific color palettes
- **Spacing scales**: Translates density preferences to spacing systems
- **Typography scales**: Maps tone requirements to font hierarchies

### 2. **pixel-nitpicker-pacifier**
Generates multiple design variations automatically:
- Creates options A/B/C (or more) for any design decision
- Reduces back-and-forth by presenting choices upfront
- Helps stakeholders articulate preferences through comparison
- Maintains design system consistency across all options

## Architecture

```
┌─────────────────────────────────────────┐
│   Subjective Design Feedback            │
│   ("Make it pop", "More modern", etc.)  │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│   taste-to-token-mapper.clar            │
│   • Processes vibe/taste descriptors    │
│   • Maps to concrete design tokens      │
│   • Returns color/space/type values     │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│   pixel-nitpicker-pacifier.clar         │
│   • Generates multiple design options   │
│   • Applies token variations            │
│   • Creates A/B/C alternatives          │
└────────────────┬────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────┐
│   Actionable Design Tickets             │
│   • Specific token values               │
│   • Multiple concrete options           │
│   • Clear implementation path           │
└─────────────────────────────────────────┘
```

## Smart Contracts

### taste-to-token-mapper.clar

Maintains mappings between subjective descriptors and design tokens:

**Key Functions:**
- `register-taste-profile`: Store new taste-to-token mappings
- `map-vibe-to-tokens`: Convert vibe descriptors to design tokens
- `get-token-values`: Retrieve specific token values for implementation
- `update-taste-mapping`: Modify existing mappings as design systems evolve

**Data Structures:**
- Taste profiles with color, spacing, and typography values
- Vibe-to-profile lookup tables
- Token scale definitions

### pixel-nitpicker-pacifier.clar

Generates and manages design option sets:

**Key Functions:**
- `create-option-set`: Generate A/B/C alternatives for a design decision
- `get-design-options`: Retrieve all options for a specific decision
- `record-selection`: Track which options are chosen (analytics)
- `generate-variations`: Automatically create token variations

**Data Structures:**
- Option sets with multiple variations
- Decision history and selection tracking
- Variation generation rules

## Use Cases

### 1. **Stakeholder Feedback Processing**
```
Input:  "The button needs more energy"
Output: 3 button variants with different color saturations, 
        border weights, and animation timings
```

### 2. **Design System Onboarding**
```
Input:  Brand adjectives ("bold", "trustworthy", "innovative")
Output: Complete token set (colors, spacing, typography)
```

### 3. **Rapid Prototyping**
```
Input:  High-level direction ("minimalist", "dark mode")
Output: Multiple complete theme variations ready for review
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/ibrahimyahya11355-prog/Design-Feedback-Translator.git

# Navigate to project directory
cd Design-Feedback-Translator

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/taste-to-token-mapper_test.ts
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet (requires configuration)
clarinet deploy --testnet

# Deploy to mainnet (requires configuration)
clarinet deploy --mainnet
```

## Configuration

Edit `Clarinet.toml` to configure:
- Contract names and paths
- Network settings
- Initial contract state

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Development Workflow

1. Main branch contains stable releases
2. Development branch for active development
3. Feature branches for new capabilities
4. All contracts must pass `clarinet check` before merging

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Contract Files**: `.clar` extension
- **Testing Framework**: Clarinet + TypeScript
- **Minimum Contract Size**: 150+ lines per contract

## Design Principles

- **No Cross-Contract Calls**: Each contract operates independently
- **No Traits**: Simple, direct implementations
- **Clean Syntax**: Readable and maintainable code
- **Pure Functions**: Predictable, testable logic
- **Data Integrity**: Immutable design token definitions

## Future Enhancements

- Machine learning integration for better vibe-to-token mapping
- Community-driven taste profile library
- Integration with popular design tools (Figma, Sketch)
- Real-time collaboration features
- Analytics dashboard for design decision patterns

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Contact: ibrahimyahya11355@gmail.com
- Documentation: [Full docs coming soon]

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, enabling designers and developers to finally speak the same language – or at least have a reliable translator.

---

**Remember**: "Make it pop" is no longer a death sentence. It's just another input to the system. 🎨✨
