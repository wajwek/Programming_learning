"""Start the REST API server with FastAPI and Uvicorn.

Run in a terminal:
    python run.py

Interactive OpenAPI/Swagger UI documentation:
    http://127.0.0.1:8000/docs
"""
import uvicorn

if __name__ == "__main__":
    uvicorn.run("app.main:app", host="127.0.0.1", port=8000, reload=True)
