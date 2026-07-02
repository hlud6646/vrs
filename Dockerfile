FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends libpq-dev build-essential && rm -rf /var/lib/apt/lists/*
RUN pip install uv
RUN uv pip install --system 'ga4gh.vrs[extras]' jupyterlab
WORKDIR /notebooks
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--no-browser", "--allow-root", "--ServerApp.token=", "--ServerApp.disable_check_xsrf=True"]
