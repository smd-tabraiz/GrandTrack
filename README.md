# GrantTrack – AI Agent-Based Transparent Grant & Fund Tracking System
### Powered by Algorand Blockchain

---

## 🏗️ Project Structure

```
App/
├── flutter_app/          # 📱 Flutter Mobile App (Dart)
│   └── lib/
│       ├── main.dart
│       ├── theme/app_theme.dart
│       ├── models/models.dart
│       ├── widgets/glass_card.dart
│       └── screens/
│           ├── splash_screen.dart
│           ├── login_screen.dart
│           ├── sponsor_dashboard.dart
│           ├── student_dashboard.dart
│           ├── mentor_dashboard.dart
│           ├── milestone_submission_screen.dart
│           ├── create_project_screen.dart
│           └── transaction_history_screen.dart
│
├── backend/              # 🖥️ Node.js Express API
│   ├── server.js
│   └── package.json
│
├── ai_agent/             # 🤖 Python FastAPI AI Agent
│   ├── agent.py
│   └── requirements.txt
│
└── smart_contracts/      # ⛓️ Algorand Smart Contracts (PyTeal)
    ├── escrow.py
    └── deploy.py
```

---

## 🚀 Running the Project

### 1. Flutter Mobile App
```bash
cd flutter_app
flutter pub get
flutter run
```

### 2. Node.js Backend
```bash
cd backend
npm install
npm run dev
# API: http://localhost:3001
```

### 3. Python AI Agent
```bash
cd ai_agent
pip install -r requirements.txt
python agent.py
# API: http://localhost:8001
```

### 4. Deploy Smart Contract (TestNet)
```bash
cd smart_contracts
pip install py-algorand-sdk pyteal
python escrow.py   # compiles TEAL
export SPONSOR_MNEMONIC="your 25-word mnemonic"
python deploy.py deploy
python deploy.py fund <app_id>
```

---

## 👤 Role Login (Demo)
| Role | Navigates to |
|---|---|
| Student | Student Dashboard → Milestones → Wallet |
| Sponsor | Sponsor Dashboard → Projects → Transactions |
| Mentor | Mentor Panel → Review Queue → Analytics |

---

## 🤖 AI Agent Scoring (5 Dimensions)

| Dimension | Max Points |
|---|---|
| Content Quality | 30 |
| Completeness | 25 |
| GitHub Activity | 20 |
| Documentation | 15 |
| Fraud Penalty | −30 |

**Grades:**
- A (85–100): Auto-approve  
- B (70–84): Approve w/ notes  
- C (50–69): Flag for mentor  
- F (0–49): Reject  

---

## ⛓️ Smart Contract Fund Flow

```
Sponsor → fund_escrow() → ALGO locked in contract
Student → submits milestone
AI Agent → grades + decides
Mentor → approves
Contract → release_milestone(1/2/3) → ALGO sent to student wallet
```

Each release is an **inner transaction** stored immutably on Algorand.

---

## 📧 Automated Notifications
- Student submits → AI result emailed to student + mentor notified
- Mentor approves → Fund release TX ID emailed to student + sponsor
- Rejection → Resubmission guidance emailed to student

---

## 🛡️ Fraud Detection Signals
- Submission < 5 minutes after grant creation
- Text word repetition ratio > 50%
- No GitHub link (missing proof-of-work)
- No document uploaded
- Regex pattern matching (copy-paste indicators)
- Multiple resubmissions (> 2)
