from datetime import datetime, timezone
from hashlib import sha256
import logging
import time

import redis

from .config import settings
from .db import Base, SessionLocal, engine
from .models import Job

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)

redis_client = redis.Redis.from_url(settings.redis_url, decode_responses=True)


def process(job: Job) -> str:
    content = f"{job.filename}:{job.operation}"
    if job.operation == "checksum":
        return sha256(content.encode("utf-8")).hexdigest()
    if job.operation == "uppercase":
        return content.upper()
    if job.operation == "reverse":
        return content[::-1]
    raise ValueError(f"Unsupported operation: {job.operation}")


def handle_job(job_id: str) -> None:
    with SessionLocal() as session:
        job = session.get(Job, job_id)
        if not job:
            logger.warning("job %s not found", job_id)
            return

        job.status = "running"
        job.updated_at = datetime.now(timezone.utc)
        session.commit()

        try:
            result = process(job)
            job.status = "completed"
            job.result = result
            logger.info("completed job %s", job.id)
        except Exception as exc:
            job.status = "failed"
            job.result = str(exc)
            logger.exception("failed job %s", job.id)
        finally:
            job.updated_at = datetime.now(timezone.utc)
            session.commit()


def main() -> None:
    Base.metadata.create_all(bind=engine)
    logger.info("worker started")
    while True:
        item = redis_client.brpop("jobs", timeout=10)
        if not item:
            time.sleep(1)
            continue
        _, job_id = item
        handle_job(job_id)


if __name__ == "__main__":
    main()

