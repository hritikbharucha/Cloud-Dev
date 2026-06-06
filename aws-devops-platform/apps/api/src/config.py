from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    database_url: str
    redis_url: str
    aws_region: str = "us-east-1"
    s3_bucket: str
    use_local_storage: bool = False


settings = Settings()

