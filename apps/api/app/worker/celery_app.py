from celery import Celery  # type: ignore[import-untyped]

app = Celery("copilot")
