from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "FinCore API"
    app_env: str = "development"
    database_url: str = "postgresql+psycopg://fincore:fincore_dev_only@localhost:5432/fincore"
    frontend_origin: str = "http://localhost:3000"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
