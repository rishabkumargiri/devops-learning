
from fastapi import FastAPI

app = FastAPI()

@app.get("/")
def home():
    return {"message": "Docker caching works!"}
@app.get("/health")
def health():
    return {"status": "healthy"}
