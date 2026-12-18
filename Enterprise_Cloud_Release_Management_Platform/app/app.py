import os, time
from flask import Flask, jsonify, request
from prometheus_client import Counter, Gauge, generate_latest, CONTENT_TYPE_LATEST
app = Flask(__name__)
START = time.time()
REQS = Counter("ecrmp_http_requests_total", "HTTP requests", ["path","method","status"])
INFO = Gauge("ecrmp_app_info", "Application version", ["version","environment"])
VERSION = os.getenv("APP_VERSION","local")
ENV = os.getenv("APP_ENV","development")
INFO.labels(VERSION, ENV).set(1)
@app.after_request
def metrics(response):
    path = request.path if request.path in ("/","/health","/ready","/metrics") else "other"
    REQS.labels(path, request.method, str(response.status_code)).inc()
    return response
@app.get("/")
def home():
    return jsonify(service="enterprise-release-demo", status="running", version=VERSION, environment=ENV)
@app.get("/health")
def health(): return jsonify(status="healthy", version=VERSION), 200
@app.get("/ready")
def ready(): return jsonify(status="ready", version=VERSION), 200
@app.get("/about")
def about(): return jsonify(version=VERSION, environment=ENV, uptime_seconds=round(time.time()-START,2))
@app.get("/metrics")
def metrics(): return generate_latest(), 200, {"Content-Type":CONTENT_TYPE_LATEST}
if __name__ == "__main__": app.run(host="0.0.0.0", port=int(os.getenv("PORT","8080")))
