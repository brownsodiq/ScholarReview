# ScholarReview

ScholarReview is a decentralized peer evaluation platform for academic paper acceptance and journal decisions built on the Stacks blockchain using Clarity smart contracts.

## Overview

ScholarReview provides a transparent, immutable, and decentralized system for academic peer review. The platform enables authors to submit papers for review, allows authorized reviewers to evaluate submissions, and automatically determines acceptance or rejection based on review scores.

## Features

- **Decentralized Paper Submission**: Authors can submit academic papers with title and abstract
- **Authorized Reviewer System**: Only contract-owner authorized reviewers can evaluate papers
- **Scoring System**: 1-10 scale scoring with automatic acceptance/rejection determination
- **Review Period Management**: Time-limited review periods (24 hours) for fair evaluation
- **Transparent Evaluation**: All reviews and scores are recorded on-chain
- **Automatic Decision Making**: Papers are automatically accepted (average score >= 6) or rejected after minimum reviews
- **Anti-Double Review**: Prevents reviewers from reviewing the same paper twice

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v2
- **Minimum Reviews Required**: 3 reviews per paper
- **Review Period**: 144 blocks (~24 hours with 10-minute blocks)
- **Score Range**: 1-10 (inclusive)
- **Acceptance Threshold**: Average score of 6 or higher

## Installation

### Prerequisites

- [Clarinet](https://docs.stacks.co/docs/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ScholarReview
```

2. Navigate to the contract directory:
```bash
cd ScholarReview_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Contract Functions

### Public Functions

#### submit-paper
Submits a new academic paper for review.

**Parameters:**
- `title` (string-ascii 256): Paper title
- `abstract` (string-ascii 1024): Paper abstract

**Returns:** Paper ID (uint)

**Example:**
```clarity
(contract-call? .ScholarReview submit-paper
  "Machine Learning in Academic Review Systems"
  "This paper explores the application of ML techniques...")
```

#### authorize-reviewer
Authorizes a principal to review papers (contract owner only).

**Parameters:**
- `reviewer` (principal): Address to authorize as reviewer

**Returns:** Boolean success

**Example:**
```clarity
(contract-call? .ScholarReview authorize-reviewer 'SP1234567890ABCDEF...)
```

#### submit-review
Submits a review for a specific paper.

**Parameters:**
- `paper-id` (uint): ID of paper to review
- `score` (uint): Score from 1-10
- `comments` (string-ascii 512): Review comments

**Returns:** Review ID (uint)

**Example:**
```clarity
(contract-call? .ScholarReview submit-review u1 u8
  "Well-written paper with solid methodology and clear results.")
```

### Read-Only Functions

#### get-paper
Retrieves paper details by ID.

**Parameters:**
- `paper-id` (uint): Paper ID

**Returns:** Paper data map or none

#### get-review
Retrieves review details by ID.

**Parameters:**
- `review-id` (uint): Review ID

**Returns:** Review data map or none

#### get-paper-average-score
Calculates the average score for a paper.

**Parameters:**
- `paper-id` (uint): Paper ID

**Returns:** Average score (uint) or error

#### is-reviewer-authorized
Checks if a principal is authorized to review papers.

**Parameters:**
- `reviewer` (principal): Address to check

**Returns:** Boolean authorization status

#### get-paper-review
Gets a specific review by paper ID and reviewer.

**Parameters:**
- `paper-id` (uint): Paper ID
- `reviewer` (principal): Reviewer address

**Returns:** Review data or none

#### is-review-period-active
Checks if the review period for a paper is still active.

**Parameters:**
- `paper-id` (uint): Paper ID

**Returns:** Boolean active status

## Paper Statuses

The contract uses the following status codes:

- `0` (STATUS-SUBMITTED): Paper submitted, awaiting reviews
- `1` (STATUS-UNDER-REVIEW): Paper has reviews but less than minimum required
- `2` (STATUS-ACCEPTED): Paper accepted (average score >= 6 with minimum reviews)
- `3` (STATUS-REJECTED): Paper rejected (average score < 6 with minimum reviews)

## Deployment

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
```bash
clarinet deployments apply --mainnet
```

## Security Considerations

### Access Control
- Only the contract owner can authorize reviewers
- Reviewers must be explicitly authorized before submitting reviews
- Authors cannot review their own papers

### Review Integrity
- Each reviewer can only review a paper once
- Reviews are immutable once submitted
- Review periods are time-limited to prevent indefinite delays

### Data Validation
- Paper titles and abstracts must be non-empty
- Review scores must be within 1-10 range
- Review comments are limited to 512 characters

### Potential Risks
- **Centralized Authorization**: The contract owner has sole authority to authorize reviewers
- **Score Manipulation**: While individual reviews are protected, the authorization system could be misused
- **Review Period**: Fixed 24-hour review period may not suit all academic workflows

## Error Codes

- `u100` - ERR-NOT-AUTHORIZED: Unauthorized access attempt
- `u101` - ERR-PAPER-NOT-FOUND: Paper does not exist
- `u102` - ERR-ALREADY-REVIEWED: Reviewer has already reviewed this paper
- `u103` - ERR-INVALID-SCORE: Score outside valid range (1-10)
- `u104` - ERR-PAPER-ALREADY-EXISTS: Paper with this ID already exists
- `u105` - ERR-INSUFFICIENT-REVIEWS: Not enough reviews for decision
- `u106` - ERR-REVIEW-PERIOD-ENDED: Review period has expired

## Testing

Run the test suite:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Watch mode for continuous testing:
```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## License

[Specify your license here]

## Support

For questions, issues, or contributions, please open an issue on the repository or contact the development team.