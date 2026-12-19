# Tetrahedron Thinking (三角錐の思考)

**A Conceptual Framework for Multidimensional Value Creation**

> Abstract: Tetrahedron Thinking is a conceptual and mathematical framework for how three interacting elements give rise to a fourth, emergent value. Emergence is defined as a non-zero three-way synergy (Σ ≠ 0, computed by inclusion–exclusion over all combinations of the three elements), and Σ is represented as the volume of a tetrahedron by a construction that is formally proven in Lean ([`lean/`](lean/README.md)). Building on systems thinking and complexity science, this work introduces a vector representation for quantitative analysis and outlines applications across business, innovation, and social systems. See citation below.

*Note (v1.1, December 2026): the documents have been revised in light of the Lean proofs; each revised point is marked "注（v1.1）" / "Note (v1.1)" in the documents. v1.1.1: citations in VSN-003 and VSN-004-SUPP were checked against the original sources, and the documents were checked for consistency with one another; the references in VSN-002 and VSN-004 have not yet been checked.*

## Formal Proofs

The mathematical core is formally proven in Lean 4 + Mathlib, with no `sorry` and only standard axioms. See [`lean/README.md`](lean/README.md) and Section 2.4.2 of the vector representation paper ([JA](docs/LRQ-L1-VSN-004-JA.md#242-体積と創発強度) / [EN](docs/LRQ-L1-VSN-004-EN.md#242-volume-and-emergence-intensity)).

- **Definition**: the three-way synergy Σ = f(BCD) − f(BC) − f(BD) − f(CD) + f(B) + f(C) + f(D) − f(∅). Σ = 0 exactly when the value is a sum of single and pairwise effects, so emergence is defined as Σ ≠ 0.
- **Construction (proven)**: for a non-degenerate base, choosing the apex height from Σ makes the tetrahedron volume exactly Σ; in any dimension n ≥ 3 such an apex exists for every Σ ≥ 0 (`exists_apex_vol_eq_synergy`). This fails in two dimensions, where no direction orthogonal to the base exists (an elementary fact, not formalized in Lean).
- **Interpretation**: the volume *represents* Σ; it does not *measure* emergence. The volume of given element vectors measures diversity/independence. Measuring Σ from real data has not been validated.

## Overview

Tetrahedron Thinking (三角錐の思考) is a philosophical framework developed by Tomoharu Nakanishi that explains how three interconnected elements can collectively support and create a qualitatively different fourth dimension of value. Just as three points on a plane support a fourth point to form a three-dimensional tetrahedron, this framework visualizes how interconnected elements can generate emergent value beyond their individual contributions.

## Core Concept

The framework is based on the geometric structure of a tetrahedron (三角錐; a general, not necessarily regular, tetrahedron), the simplest three-dimensional figure composed of four vertices, six edges, and four triangular faces. This geometric structure serves as an ideal metaphor for expressing the complex dynamics of interconnected systems.

## Key Documents

### Japanese Documents (日本語)

1. **[三角錐の思考：多次元的価値創造のフレームワーク](docs/LRQ-L1-VSN-002-JA.md)**
   - Core conceptual framework and practical applications
   - LiveReQuest ecosystem implementation
   - Design principles and measurement frameworks

2. **[テトラヘドロン・シンキング：理論的基盤と普遍的価値創造の力学](docs/LRQ-L1-VSN-003-JA.md)**
   - Theoretical foundations and universal value creation mechanisms
   - Integration of systems thinking, emergence theory, and value co-creation theory
   - Classical "people, goods, money" reinterpretation
   - Digital age amplification mechanisms

3. **[三角錐の思考のベクトル表現：数理モデル化による応用拡張](docs/LRQ-L1-VSN-004-JA.md)**
   - Mathematical formalization using vector algebra
   - Quantitative analysis tools for complex systems
   - High-dimensional extensions and practical applications

4. **[三角錐の思考のベクトル表現：関連理論分析と独自性評価](docs/LRQ-L1-VSN-004-SUPP-JA.md)**
   - Comparative analysis with existing academic methodologies
   - Uniqueness evaluation and academic positioning
   - Future research directions

### English Documents

1. **[Tetrahedron Thinking: A Framework for Multidimensional Value Creation](docs/LRQ-L1-VSN-002-EN.md)**
2. **[Tetrahedron Thinking: Theoretical Foundations and Universal Value Creation Dynamics](docs/LRQ-L1-VSN-003-EN.md)**
3. **[Vector Representation of Tetrahedron Thinking: Mathematical Modeling and Application Extension](docs/LRQ-L1-VSN-004-EN.md)**

## Visual Model

![Tetrahedron Model](images/Tetrahedron.png)

**Figure Description:**
- Vertex A: Pull-type Information Economy (emergent value vertex)
- Vertex B: Users (Requesters)
- Vertex C: Providers (Information Providers)
- Vertex D: Technology Platform

The B-C-D triangle forms the base plane ("Ecosystem Foundation Plane"), representing the three core elements. The lines toward vertex A (AB, AC, AD) can be read as emergent relationships through which emergent value is generated from the three base elements.

Mathematically, vertex A is not given in advance (that would make "A emerges" circular): it is constructed from the three base elements and the synergy Σ, which fixes only its height above the base, not its position within the base plane. The edges AB, AC, AD and the side faces have no proven mathematical counterpart; reading them as emergent relationships is an interpretation.

## Theoretical Foundations

Tetrahedron Thinking integrates several established philosophical and academic concepts:

1. **Hegelian Dialectics**: Thesis-Antithesis-Synthesis progression
2. **Emergence Theory**: Properties that cannot be explained by individual components alone
3. **Systems Thinking**: Understanding that relationships and feedback loops determine system behavior
4. **Value Co-creation Theory**: Value emerges from interactions between different stakeholders
5. **Complex Adaptive Systems**: Interacting elements that adaptively evolve to create complex structures
6. **Design Thinking**: Human-centered problem-solving approach

## Practical Applications

### Design Principles

1. **Balance**: All elements must develop harmoniously (mathematically: non-degeneracy, i.e. the base triangle is not degenerate, which the construction assumes, and, for a trilinear value, no element is zero, since a zero element gives Σ = 0; see the note in 4.1 of VSN-002)
2. **Mutual Reinforcement**: Relationships should form positive feedback loops
3. **Emergence Recognition**: Focus on emergent value rather than individual component optimization
4. **Perspective Shifting**: Problem-solving approach from multiple dimensions
5. **Holistic Optimization**: Optimize overall system performance
6. **Comprehensive Measurement**: Evaluate progress and impact from multiple perspectives

### Analysis Applications

- **System Diagnosis**: Identify which relationships or planes need attention
- **Intervention Prioritization**: Determine highest-leverage improvement points
- **Communication Enhancement**: Facilitate discussions about complex relationships
- **Gap Analysis**: Identify weak connections or undeveloped relationships
- **Impact Assessment**: Anticipate effects of changes on different stakeholder groups (a proposal; predictions require validation on real data)
- **Risk Management**: Evaluate system vulnerabilities and potential failure points

## Mathematical Formalization

The framework has been formalized using vector algebra. Its core, the definition of emergence as Σ ≠ 0 and the construction that represents Σ as the volume of a tetrahedron, is formally proven in Lean (see [Formal Proofs](#formal-proofs) and [`lean/`](lean/README.md)). This moves the framework from a qualitative conceptual model toward a quantitative one; applying it to predict or control real systems requires measuring Σ from data, which has not yet been validated.

## Social Impact and Applications

Tetrahedron Thinking serves as a meta-framework for sustainable value creation in various contexts, contributing to:

- **Value Democratization**: Transition from centralized to decentralized value creation and distribution
- **System Resilience**: Reduction of single points of failure and improved self-healing capabilities
- **Creative Adaptation**: Leveraging collective intelligence for environmental changes
- **Participation Expansion**: Meaningful participation of more diverse stakeholders

## Citation

- Recommended citation (BibTeX in `docs/cite.bib`):

```
@misc{Nakanishi2025TetrahedronThinking,
  author       = {Tomoharu Nakanishi},
  title        = {Tetrahedron Thinking: A Conceptual and Mathematical Framework for Emergence},
  year         = {2025},
  howpublished = {GitHub repository},
  note         = {Version 1.1.1, revised 2026},
  url          = {https://github.com/bartomo/Tetrahedron-Thinking}
}
```

- Citation metadata: see `CITATION.cff` (GitHub renders “Cite this repository”)

## Repository Structure

```
Tetrahedron-Thinking/
├── README.md                 # This file
├── LICENSE                   # License information
├── docs/                     # Documentation
│   ├── LRQ-L1-VSN-002-JA.md # Core framework (Japanese)
│   ├── LRQ-L1-VSN-002-EN.md # Core framework (English)
│   ├── LRQ-L1-VSN-003-JA.md # Theoretical foundations (Japanese)
│   ├── LRQ-L1-VSN-003-EN.md # Theoretical foundations (English)
│   ├── LRQ-L1-VSN-004-JA.md # Vector representation (Japanese)
│   ├── LRQ-L1-VSN-004-EN.md # Vector representation (English)
│   └── LRQ-L1-VSN-004-SUPP-JA.md # Related theory analysis (Japanese)
├── lean/                     # Formal proofs in Lean 4 + Mathlib
├── images/                   # Visual materials
│   └── Tetrahedron.png      # Main visual model
└── examples/                 # Application examples (future)
```

## Contributing

This framework is part of the LiveReQuest project's philosophical foundation. For questions, feedback, or collaboration opportunities, please contact:

- **Author**: Tomoharu Nakanishi (CEO, LiveReQuest)
- **Email**: tomoharu.nakanishi@liverequest.io

## License

- Text and images: CC BY 4.0 (to enable scholarly reuse and citation)
- Code and scripts (if any): MIT (see `LICENSE-CODE`)

## Related Projects

- [LiveReQuest Project](https://github.com/liverequest) - The main project implementing this framework
- [LiveReQuest Documentation](https://github.com/liverequest/docs) - Complete project documentation

---

**Note**: This repository contains the independent documentation for Tetrahedron Thinking, extracted from the broader LiveReQuest project documentation for focused study and application.
