# NetLogo Complex Network Modeling — Swarma College Course Notes

Course notes and models from the **Swarma College (集智学院)** course: **"Practical NetLogo Complex Network Modeling" (实战NetLogo复杂网络建模)**.

This course covers agent-based modeling of complex networks using NetLogo, including epidemic models (SIR/SIE), evolutionary game theory on networks, and practical implementation techniques.

## Repository Structure

```
.
├── README.md
├── notes/                                        # Course notes (Markdown)
│   ├── chapter2-network-modeling-practice.md      # Ch.2: Network Modeling Practice
│   ├── chapter3-complex-network-modeling.md       # Ch.3: Complex Network Modeling (SIR)
│   ├── chapter4-evolutionary-game-theory.md       # Ch.4: Evolutionary Game Theory
│   ├── sie-model-virus-spread-on-networks.md      # SIE Model: Virus Spread on Networks
│   └── images/                                    # Figures & screenshots
│       ├── quantitative-social-science.jpg
│       ├── quarantine-model.jpg
│       ├── scale-free-network.png
│       ├── sir-model-design.jpg
│       ├── tit-for-tat.jpg / tit-for-tat-1.png / tit-for-tat-2.png
│       ├── two-player-game.jpg
│       ├── turtle01.jpg
│       └── screenshot-*.jpg
│
├── models/                                       # NetLogo model files
│   ├── chapter2-course.nlogo                      # Ch.2 lecture model
│   ├── chapter2-exercise-2d-lattice.nlogo         # Ch.2 exercise: 2D regular lattice
│   ├── chapter3-epidemic-model.nlogo               # Ch.3 epidemic model
│   ├── chapter3-sir-model.nlogo                    # Ch.3 SIR model
│   ├── chapter3-epidemic-experiment-table.csv      # Ch.3 BehaviorSpace experiment
│   ├── chapter4-tit-for-tat.nlogo                  # Ch.4 Tit-for-Tat strategy
│   ├── chapter4-two-player-game.nlogo              # Ch.4 two-player game
│   ├── chapter4-multiplayer-evolutionary-game.nlogo # Ch.4 multiplayer evolutionary game
│   ├── chapter4-evolutionary-game-on-network.nlogo  # Ch.4 evolutionary game on network
│   ├── chapter4-exercise-deception-strategy.nlogo   # Ch.4 exercise: deception strategy
│   └── sie-model-virus-spread-on-networks.nlogo     # SIE model on networks
│
└── course-materials/                             # Original course slides & demo codes
    ├── Lec_1.nlogo
    ├── Lec_2.nlogo
    ├── Lec_3.nlogo
    ├── Network_1.pptx
    ├── Network_2.pptx
    ├── Network_3.pptx
    └── SIE-model-virus-spread-on-networks.pptx
```

## Course Content

| Chapter | Topic | Key Concepts |
|:-------:|-------|--------------|
| 1 | Introduction (see `course-materials/`) | Complex vs. complicated systems, ABM foundations |
| 2 | **Network Modeling Practice** | Network creation in NetLogo, 2D regular lattices, link primitives, layout algorithms |
| 3 | **Complex Network Modeling** | SIR epidemic model, BehaviorSpace experiments, scale-free networks, quarantine strategies |
| 4 | **Evolutionary Game Theory** | Lists in NetLogo, two-player games, Tit-for-Tat, multiplayer evolutionary games, games on networks |
| * | **SIE Model** | Virus spread using links for network dynamics, SIE variant of epidemic modeling |

## Key Topics

### Chapter 2 — Network Modeling Practice
- Why Agent-Based Modeling? (complex vs. complicated systems)
- Creating agents and networks in NetLogo
- 2D regular lattice construction
- Link primitives and network visualization

### Chapter 3 — Complex Network Modeling
- SIR (Susceptible-Infected-Recovered) model design
- Agent properties and state transitions
- BehaviorSpace parameter sweep experiments
- Quarantine model as an extension

### Chapter 4 — Evolutionary Game Theory
- NetLogo list operations
- Two-player game payoff matrices
- Tit-for-Tat strategy implementation
- Multiplayer evolutionary game dynamics
- Evolutionary games on complex networks

### SIE Model — Virus Spread on Networks
- SIE (Susceptible-Infected-Exposed) model
- Modeling network dynamics with NetLogo links
- Comparison with SIR model

## How to Use

1. Install **NetLogo** from [https://ccl.northwestern.edu/netlogo/](https://ccl.northwestern.edu/netlogo/)
2. Open `.nlogo` files from `models/` or `course-materials/` in NetLogo
3. Read the corresponding notes in `notes/` for theoretical background and implementation details
4. For experiments: load `.csv` files via **Tools → BehaviorSpace** in NetLogo

## Source

- **Course**: Swarma College (集智学院) — 实战NetLogo复杂网络建模
- **Instructor's Note**: These are personal study notes; refer to the original Swarma course for official materials.
