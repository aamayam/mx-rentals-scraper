# Dockerfile 
FROM python:3.10-slim

WORKDIR /app

RUN pip install --upgrade pip

# poetry install
RUN pip install poetry
RUN poetry self add poetry-plugin-export

# Copying poetry files
COPY pyproject.toml poetry.lock ./

# No venv for poetry
RUN poetry config virtualenvs.create false

# ENV PIP_TIMEOUT=600
# ENV PIP_RETRIES=5
# RUN poetry config installer.max-workers 1

RUN poetry export -f requirements.txt --output requirements.txt --only=main --without-hashes
RUN pip install -r requirements.txt --timeout=600 --retries=5

# Install dependencies from poetry
#RUN poetry install --only=main --no-interaction

# Copying the actual code
COPY . .

# env variables for Airflow
ENV AIRFLOW_HOME=/app
ENV AIRFLOW__CORE__DAGS_FOLDER=/app/dags
ENV AIRFLOW__CORE__LOAD_EXAMPLES=False

EXPOSE 8080

CMD ["poetry", "run", "airflow", "webserver"]