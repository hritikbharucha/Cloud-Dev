from datetime import datetime, timezone

import redis
from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from .config import settings
from .db import Base, engine, get_session
from .models import Job

app = FastAPI(title="AWS DevOps Platform API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:8080"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
redis_client = redis.Redis.from_url(settings.redis_url, decode_responses=True)


class CreateJobRequest(BaseModel):
    filename: str = Field(min_length=1, max_length=255)
    operation: str = Field(default="checksum", pattern="^(checksum|uppercase|reverse)$")


class JobResponse(BaseModel):
    id: str
    filename: str
    operation: str
    status: str
    result: str | None
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}


@app.on_event("startup")
def startup() -> None:
    Base.metadata.create_all(bind=engine)


@app.get("/health")
def health() -> dict[str, str]:
    redis_client.ping()
    return {"status": "ok"}


@app.post("/jobs", response_model=JobResponse, status_code=201)
def create_job(payload: CreateJobRequest, session: Session = Depends(get_session)) -> Job:
    job = Job(filename=payload.filename, operation=payload.operation)
    session.add(job)
    session.commit()
    session.refresh(job)
    redis_client.lpush("jobs", job.id)
    return job


@app.get("/jobs", response_model=list[JobResponse])
def list_jobs(session: Session = Depends(get_session)) -> list[Job]:
    return list(session.scalars(select(Job).order_by(Job.created_at.desc())).all())


@app.get("/jobs/{job_id}", response_model=JobResponse)
def get_job(job_id: str, session: Session = Depends(get_session)) -> Job:
    job = session.get(Job, job_id)
    if not job:
        raise HTTPException(status_code=404, detail="Job not found")
    return job


@app.post("/jobs/{job_id}/retry", response_model=JobResponse)
def retry_job(job_id: str, session: Session = Depends(get_session)) -> Job:
    job = session.get(Job, job_id)
    if not job:
        raise HTTPException(status_code=404, detail="Job not found")
    job.status = "queued"
    job.result = None
    job.updated_at = datetime.now(timezone.utc)
    session.commit()
    session.refresh(job)
    redis_client.lpush("jobs", job.id)
    return job
