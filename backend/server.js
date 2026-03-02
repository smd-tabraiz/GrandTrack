const express = require('express');
const cors = require('cors');
const nodemailer = require('nodemailer');

const app = express();
app.use(cors());
app.use(express.json());

// ─── In-memory mock DB ────────────────────────────────────────────────────────
const projects = [];
const submissions = [];
const transactions = [];

// ─── Email transporter (configure with real SMTP in production) ───────────────
const transporter = nodemailer.createTransport({
  host: process.env.SMTP_HOST || 'smtp.gmail.com',
  port: 587,
  auth: {
    user: process.env.SMTP_USER || 'granttrack@example.com',
    pass: process.env.SMTP_PASS || 'yourpassword',
  },
});

async function sendEmail(to, subject, html) {
  try {
    await transporter.sendMail({ from: '"GrantTrack" <granttrack@example.com>', to, subject, html });
    console.log(`📧 Email sent to ${to}`);
  } catch (err) {
    console.error('Email error:', err.message);
  }
}

// ─── Routes ───────────────────────────────────────────────────────────────────

// Health check
app.get('/health', (req, res) => res.json({ status: 'ok', service: 'GrantTrack API', timestamp: new Date() }));

// ── Projects ──────────────────────────────────────────────────────────────────
app.get('/api/projects', (req, res) => {
  const { status, sponsorId } = req.query;
  let result = [...projects];
  if (status) result = result.filter(p => p.status === status);
  if (sponsorId) result = result.filter(p => p.sponsorId === sponsorId);
  res.json({ success: true, data: result });
});

app.post('/api/projects', async (req, res) => {
  const { title, description, sponsorId, sponsorEmail, totalFunding, category } = req.body;
  if (!title || !totalFunding || !sponsorId) {
    return res.status(400).json({ success: false, error: 'Missing required fields' });
  }

  const perMilestone = totalFunding / 3;
  const project = {
    id: `proj_${Date.now()}`,
    title, description, sponsorId, category,
    totalFunding: parseFloat(totalFunding),
    fundedSoFar: 0,
    status: 'open',
    createdAt: new Date(),
    milestones: [
      { id: `m_${Date.now()}_1`, name: 'Ideation', index: 0, amount: perMilestone, status: 'pending' },
      { id: `m_${Date.now()}_2`, name: 'Prototype', index: 1, amount: perMilestone, status: 'pending' },
      { id: `m_${Date.now()}_3`, name: 'Final Deployment', index: 2, amount: totalFunding - perMilestone * 2, status: 'pending' },
    ],
  };

  projects.push(project);

  // Notify sponsor
  if (sponsorEmail) {
    await sendEmail(sponsorEmail, '🎉 Grant Project Created – GrantTrack', `
      <h2>Your grant project "${title}" has been created!</h2>
      <p>Total Funding: <strong>${totalFunding} ALGO</strong></p>
      <p>Please deposit funds into the Algorand escrow smart contract to activate the grant.</p>
      <p>Smart Contract: <code>ESCROW_CONTRACT_ADDRESS</code></p>
    `);
  }

  res.status(201).json({ success: true, data: project });
});

// ── Milestone Submissions ─────────────────────────────────────────────────────
app.post('/api/submissions', async (req, res) => {
  const { projectId, milestoneId, studentId, studentEmail, text, githubLink, documentUrl } = req.body;

  const submission = {
    id: `sub_${Date.now()}`,
    projectId, milestoneId, studentId,
    text, githubLink, documentUrl,
    submittedAt: new Date(),
    status: 'submitted',
  };

  submissions.push(submission);

  // Call AI agent for evaluation
  let aiEval = null;
  try {
    const response = await fetch('http://localhost:8001/evaluate', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ submissionId: submission.id, text, githubLink, documentUrl }),
    });
    aiEval = await response.json();
  } catch (err) {
    console.error('AI agent unavailable, using fallback evaluation');
    aiEval = fallbackEvaluate(submission);
  }

  submission.aiEval = aiEval;
  submission.status = aiEval.decision === 'reject' ? 'rejected' : 'under_review';

  // Email student
  if (studentEmail) {
    await sendEmail(studentEmail, '📬 Milestone Submitted – GrantTrack', `
      <h2>Your milestone submission has been received!</h2>
      <p>AI Grade: <strong>${aiEval.grade}</strong> (Score: ${aiEval.score}/100)</p>
      <p>Decision: <strong>${aiEval.decision.toUpperCase()}</strong></p>
      <p>${aiEval.recommendation}</p>
      ${aiEval.flags.length > 0 ? `<p>⚠️ Flags: ${aiEval.flags.join(', ')}</p>` : ''}
    `);
  }

  // Notify mentor if approved/flagged
  if (aiEval.decision !== 'reject') {
    await sendEmail('mentor@university.edu', '🔔 Milestone Needs Review – GrantTrack', `
      <h2>A milestone submission requires your review!</h2>
      <p>AI Grade: <strong>${aiEval.grade}</strong></p>
      <p>AI Summary: ${aiEval.summary}</p>
      <p>Login to GrantTrack to approve or reject.</p>
    `);
  }

  res.status(201).json({ success: true, data: submission });
});

// ── Mentor Approval → triggers on-chain release ───────────────────────────────
app.post('/api/approve', async (req, res) => {
  const { submissionId, milestoneId, mentorId, approved, studentWallet, amount, studentEmail, sponsorEmail } = req.body;

  const tx = {
    id: `tx_${Date.now()}`,
    submissionId, milestoneId, mentorId,
    approved,
    timestamp: new Date(),
  };

  if (approved) {
    // Trigger Algorand smart contract fund release (call to blockchain service)
    let txId = null;
    try {
      const response = await fetch('http://localhost:8002/release-funds', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ milestoneId, studentWallet, amount }),
      });
      const result = await response.json();
      txId = result.txId;
    } catch (err) {
      // Simulate TX ID for demo
      txId = `ALGO${Math.random().toString(36).substring(2, 40).toUpperCase()}`;
    }

    tx.txId = txId;
    transactions.push(tx);

    // Email student about fund release
    if (studentEmail) {
      await sendEmail(studentEmail, '💰 Funds Released – GrantTrack', `
        <h2>🎉 Your milestone has been approved!</h2>
        <p>Amount Released: <strong>${amount} ALGO</strong></p>
        <p>Transaction ID: <code>${txId}</code></p>
        <p><a href="https://algoexplorer.io/tx/${txId}">View on Algorand Explorer</a></p>
      `);
    }

    // Email sponsor
    if (sponsorEmail) {
      await sendEmail(sponsorEmail, '✅ Milestone Approved – GrantTrack', `
        <h2>A milestone has been approved and funds released</h2>
        <p>Amount: <strong>${amount} ALGO</strong></p>
        <p>TX ID: <code>${txId}</code></p>
      `);
    }
  } else {
    if (studentEmail) {
      await sendEmail(studentEmail, '❌ Milestone Rejected – GrantTrack', `
        <h2>Your milestone was not approved</h2>
        <p>Please review the AI feedback and resubmit with additional documentation.</p>
      `);
    }
  }

  res.json({ success: true, data: tx });
});

// ── Transactions ───────────────────────────────────────────────────────────────
app.get('/api/transactions', (req, res) => {
  const { projectId, studentId } = req.query;
  let result = [...transactions];
  if (projectId) result = result.filter(t => t.projectId === projectId);
  res.json({ success: true, data: result });
});

// ── Fallback AI evaluation ─────────────────────────────────────────────────────
function fallbackEvaluate(submission) {
  const text = (submission.text || '').toLowerCase();
  const score = Math.min(100, (text.length / 5) + (submission.githubLink ? 20 : 0) + (submission.documentUrl ? 20 : 0));
  const grade = score >= 85 ? 'A' : score >= 70 ? 'B' : score >= 50 ? 'C' : 'F';
  const decision = score >= 50 ? 'approve' : 'reject';
  return {
    grade, decision, score,
    flags: submission.githubLink ? [] : ['No GitHub link provided'],
    summary: `Submission evaluated with score ${score}/100`,
    recommendation: grade === 'A' ? 'Excellent work! Approve.' : 'Request additional proof.',
  };
}

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => console.log(`🚀 GrantTrack API running on port ${PORT}`));
module.exports = app;
