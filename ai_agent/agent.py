"""
GrantTrack AI Agent
====================
Python FastAPI service that evaluates milestone submissions,
detects fraud, assigns grades (A/B/C/F), and decides to
Approve / Reject / Flag for mentor review.
"""

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional, List
import re
import math
import uvicorn
from datetime import datetime, timedelta

app = FastAPI(title="GrantTrack AI Agent", version="1.0.0")

# ─── Request / Response models ────────────────────────────────────────────────

class EvaluationRequest(BaseModel):
    submissionId: str
    text: Optional[str] = ""
    githubLink: Optional[str] = None
    documentUrl: Optional[str] = None
    submittedAt: Optional[str] = None      # ISO timestamp
    projectCreatedAt: Optional[str] = None # ISO timestamp
    previousSubmissions: Optional[int] = 0

class EvaluationResponse(BaseModel):
    grade: str
    decision: str
    score: float
    flags: List[str]
    summary: str
    recommendation: str
    evaluatedAt: str
    breakdown: dict

# ─── AI Grading Engine ────────────────────────────────────────────────────────

class AIGradingEngine:
    """
    Rule-based NLP agent for milestone evaluation.
    Assigns scores across 5 dimensions:
      1. Content Quality      (0–30 pts)
      2. Completeness         (0–25 pts)
      3. GitHub Activity      (0–20 pts)
      4. Documentation        (0–15 pts)
      5. Fraud Risk Penalty   (0 to -30 pts)
    """

    # High-quality keywords (domain-relevant vocabulary signals project depth)
    QUALITY_KEYWORDS = [
        "implemented", "designed", "deployed", "tested", "integrated", "developed",
        "algorithm", "architecture", "database", "api", "prototype", "evaluation",
        "results", "performance", "accuracy", "blockchain", "smart contract",
        "algorand", "validation", "authentication", "encryption", "scalability",
    ]

    # Red-flag fraud indicators
    FRAUD_PATTERNS = [
        r"\bcopy\b", r"\bpaste\b", r"\btemplate\b", r"\bfake\b",
        r"\btest\b.*\btest\b.*\btest\b",   # repeated "test" (copy-paste sign)
    ]

    def evaluate(self, req: EvaluationRequest) -> EvaluationResponse:
        flags = []
        breakdown = {}

        text = (req.text or "").strip()
        words = text.split()

        # ── 1. Content Quality Score (0–30) ───────────────────────────────────
        word_count = len(words)
        keyword_hits = sum(1 for kw in self.QUALITY_KEYWORDS if kw in text.lower())
        unique_ratio = len(set(words)) / max(len(words), 1)

        content_score = min(30, (
            min(15, word_count / 20) +          # up to 15 for length
            min(10, keyword_hits * 1.5) +        # up to 10 for keywords
            min(5, unique_ratio * 5)             # up to 5 for uniqueness
        ))
        breakdown["content_quality"] = round(content_score, 1)

        if word_count < 30:
            flags.append("Submission text too short (< 30 words)")
        if unique_ratio < 0.5:
            flags.append("High word repetition detected – possible copy-paste")

        # ── 2. Completeness Score (0–25) ──────────────────────────────────────
        completeness = 0
        if req.text and len(req.text) > 50:
            completeness += 10
        if req.githubLink:
            completeness += 10
        if req.documentUrl:
            completeness += 5

        if not req.githubLink:
            flags.append("No GitHub link provided – proof of work missing")
        if not req.documentUrl:
            flags.append("No supporting document uploaded")

        breakdown["completeness"] = completeness

        # ── 3. GitHub Score (0–20) ────────────────────────────────────────────
        github_score = 0
        if req.githubLink:
            link = req.githubLink.lower()
            if "github.com" in link:
                github_score += 12
                if "/tree/" in link or "/blob/" in link or "#" in link:
                    github_score += 5   # specific branch/commit reference = more credible
                if "demo" in link or "live" in link:
                    github_score += 3
            elif "demo" in link or "vercel" in link or "netlify" in link:
                github_score += 8       # live demo counts
            else:
                flags.append("GitHub link format unrecognised")

        breakdown["github_activity"] = github_score

        # ── 4. Documentation Score (0–15) ─────────────────────────────────────
        doc_score = 0
        if req.documentUrl:
            doc_score += 15
        breakdown["documentation"] = doc_score

        # ── 5. Fraud Detection / Penalty (0 to -30) ───────────────────────────
        fraud_penalty = 0

        # Fast submission check
        if req.submittedAt and req.projectCreatedAt:
            try:
                sub_time = datetime.fromisoformat(req.submittedAt.replace("Z", "+00:00"))
                proj_time = datetime.fromisoformat(req.projectCreatedAt.replace("Z", "+00:00"))
                elapsed_minutes = (sub_time - proj_time).total_seconds() / 60
                if elapsed_minutes < 5:
                    flags.append(f"Suspiciously fast submission ({elapsed_minutes:.0f} min after grant creation)")
                    fraud_penalty += 20
                elif elapsed_minutes < 30:
                    flags.append("Submission was unusually fast – verify authenticity")
                    fraud_penalty += 10
            except Exception:
                pass

        # Repeated submissions
        if req.previousSubmissions and req.previousSubmissions > 2:
            flags.append(f"Multiple resubmissions detected ({req.previousSubmissions} previous)")
            fraud_penalty += 10

        # Regex fraud pattern check on text
        for pattern in self.FRAUD_PATTERNS:
            if re.search(pattern, text, re.IGNORECASE):
                flags.append("Suspicious content pattern detected in submission text")
                fraud_penalty += 15
                break

        breakdown["fraud_penalty"] = -fraud_penalty

        # ── Final Score Calculation ────────────────────────────────────────────
        raw_score = content_score + completeness + github_score + doc_score - fraud_penalty
        final_score = max(0, min(100, raw_score))

        # ── Grade Assignment ───────────────────────────────────────────────────
        if final_score >= 85:
            grade = "A"
            decision = "approve"
            summary = "Excellent submission. Comprehensive description, supporting documentation, and strong GitHub evidence."
            recommendation = "Approve and release milestone funds."
        elif final_score >= 70:
            grade = "B"
            decision = "approve"
            summary = "Good submission with solid progress evidence. Minor gaps in documentation."
            recommendation = "Approve. Student may optionally provide test coverage reports."
        elif final_score >= 50:
            grade = "C"
            decision = "flag"
            summary = "Acceptable submission but missing key elements. Mentor verification recommended."
            recommendation = "Flag for mentor review. Ask student to add more proof-of-work."
        else:
            grade = "F"
            decision = "reject"
            summary = "Submission lacks sufficient evidence of progress. Possible fraud indicators detected."
            recommendation = "Reject submission. Request resubmission with complete documentation and GitHub history."

        # Force flag if fraud signals are strong
        if fraud_penalty >= 20 and decision == "approve":
            decision = "flag"
            flags.insert(0, "🚨 Strong fraud signals – escalated for mentor review")

        return EvaluationResponse(
            grade=grade,
            decision=decision,
            score=round(final_score, 1),
            flags=flags,
            summary=summary,
            recommendation=recommendation,
            evaluatedAt=datetime.utcnow().isoformat() + "Z",
            breakdown=breakdown,
        )


engine = AIGradingEngine()

# ─── API Endpoints ────────────────────────────────────────────────────────────

@app.get("/health")
def health():
    return {"status": "ok", "service": "GrantTrack AI Agent", "timestamp": datetime.utcnow().isoformat()}

@app.post("/evaluate", response_model=EvaluationResponse)
def evaluate_submission(req: EvaluationRequest):
    """
    Main AI evaluation endpoint.
    Called by the Node.js backend for each new milestone submission.
    """
    try:
        return engine.evaluate(req)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/batch-evaluate")
def batch_evaluate(requests: List[EvaluationRequest]):
    """Evaluate multiple submissions at once."""
    return [engine.evaluate(r) for r in requests]

@app.get("/")
def root():
    return {
        "service": "GrantTrack AI Agent",
        "version": "1.0.0",
        "description": "Grades milestone submissions (A/B/C/F), detects fraud, and decides approve/reject/flag.",
        "endpoints": {
            "POST /evaluate": "Evaluate a single submission",
            "POST /batch-evaluate": "Evaluate multiple submissions",
            "GET /health": "Service health check",
        }
    }

if __name__ == "__main__":
    uvicorn.run("agent:app", host="0.0.0.0", port=8001, reload=True)
