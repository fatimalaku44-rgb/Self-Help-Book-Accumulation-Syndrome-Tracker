# Self-Help Book Accumulation Syndrome Tracker

A blockchain-based solution that chronicles the endless cycle of buying life-changing books, reading the first chapter, and convincing yourself the purchase counts as progress.

## 📚 Project Overview

The Self-Help Book Accumulation Syndrome Tracker is a Clarity smart contract system designed to track the universal phenomenon of self-help book accumulation. This system provides transparent, immutable tracking of book purchases versus actual reading completion rates, exposing the gap between our aspirations and reality.

## 🎯 Problem Statement

Modern self-help culture promotes the illusion that buying books equals personal growth. This system addresses:

- **The Purchase Paradox**: High-speed acquisition of transformational literature
- **Bookmark Archaeology**: Books forever frozen on page 23
- **Amazon One-Click Enlightenment**: The correlation between purchase speed and completion inversely proportional relationship

## 🏗️ Architecture

### Smart Contracts

1. **bookmark-archaeology-expedition**
   - Excavates bookmarks forever frozen on page 23 of transformational books
   - Tracks reading progress and bookmark positions
   - Records abandonment patterns and reading streaks
   - Manages reading goals and completion rewards

2. **amazon-one-click-enlightenment-engine**
   - Correlates purchase speed with completion rates
   - Tracks the inverse relationship between buying frequency and reading success
   - Monitors financial investment vs knowledge acquisition
   - Analyzes purchasing patterns and reading behavior

## ✨ Key Features

### Bookmark Archaeology
- **Progress Tracking**: Monitor exact page positions and reading sessions
- **Abandonment Analytics**: Track where and when books get abandoned
- **Reading Streaks**: Gamify consistent reading habits
- **Bookmark Recovery**: Resurrection system for long-abandoned books

### Enlightenment Engine
- **Purchase Analytics**: Real-time correlation between buying and reading
- **Investment Tracking**: Monitor money spent vs knowledge gained
- **Completion Rates**: Transparent success metrics
- **Behavioral Insights**: Pattern recognition for improvement

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/fatimalaku44-rgb/Self-Help-Book-Accumulation-Syndrome-Tracker.git
   cd Self-Help-Book-Accumulation-Syndrome-Tracker
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Check contract validity:
   ```bash
   clarinet check
   ```

### Usage

#### Tracking Book Progress
```clarity
;; Add a new book to track
(contract-call? .bookmark-archaeology-expedition add-book "Atomic Habits" u256 tx-sender)

;; Update reading progress
(contract-call? .bookmark-archaeology-expedition update-progress "Atomic Habits" u23 tx-sender)
```

#### Monitoring Purchase Behavior
```clarity
;; Record a new book purchase
(contract-call? .amazon-one-click-enlightenment-engine record-purchase 
  "The 7 Habits of Highly Effective People" u2999 tx-sender)

;; Track completion
(contract-call? .amazon-one-click-enlightenment-engine mark-completed 
  "The 7 Habits of Highly Effective People" tx-sender)
```

## 📊 Data Models

### Book Structure
```clarity
{
  title: (string-ascii 100),
  total-pages: uint,
  current-page: uint,
  purchase-date: uint,
  last-read: uint,
  completion-status: (string-ascii 20),
  owner: principal
}
```

### Purchase Analytics
```clarity
{
  book-title: (string-ascii 100),
  purchase-price: uint,
  purchase-timestamp: uint,
  completion-timestamp: (optional uint),
  reading-duration: (optional uint),
  buyer: principal
}
```

## 🔧 Development

### Running Tests
```bash
npm test
```

### Contract Deployment
```bash
clarinet deployments generate --devnet
clarinet deployments apply --devnet
```

## 📈 Roadmap

- [ ] Integration with popular e-book platforms
- [ ] Advanced analytics dashboard
- [ ] Social features for accountability
- [ ] AI-powered reading recommendations
- [ ] Mobile companion app
- [ ] Integration with reading tracking apps

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- The countless self-help authors whose books remain unfinished
- Amazon's one-click purchasing for enabling this syndrome
- Everyone with a bookshelf full of good intentions
- The Stacks blockchain for providing the infrastructure to track our reading failures transparently

## 📞 Support

For support, email support@self-help-tracker.com or create an issue in this repository.

---

*"The journey of a thousand miles begins with buying a book about journeys and reading the first chapter."* - Ancient Proverb (probably)